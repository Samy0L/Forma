import 'account_models.dart';

/// Ce nu e în regulă la un câmp din formular.
enum FieldProblem {
  /// Câmp obligatoriu gol.
  missing,

  /// Prea lung (numele: peste 40 de caractere).
  tooLong,

  /// Prea scurtă (parola: sub 8 caractere).
  tooShort,

  /// Format greșit (email, telefon, caractere nepermise în nume).
  invalid,
}

/// Regulile formularului de cont, aceleași ca pe server (`profiles`, `config.jsonc`).
/// Cât de des se schimbă localitatea din profil (ca `private.check_profile_change` de pe server):
/// cel mult o dată la 30 de zile, cu excepția primelor 24 de ore de la crearea contului. Ultima
/// schimbare din primele 24 de ore pornește totuși cele 30 de zile.
abstract final class LocalityChangeRule {
  static const Duration interval = Duration(days: 30);
  static const Duration freeWindow = Duration(hours: 24);

  /// De când se poate schimba din nou; `null` dacă se poate schimba acum.
  static DateTime? lockedUntil({required DateTime createdAt, required DateTime? changedAt, required DateTime now}) {
    if (changedAt == null || now.isBefore(createdAt.add(freeWindow))) return null;
    final from = changedAt.add(interval);
    return now.isBefore(from) ? from : null;
  }
}

abstract final class AccountRules {
  static const int nameMaxLength = 40;
  static const int passwordMinLength = 8;

  /// Literă la început; apoi litere, spații, apostrof, punct și cratimă (ca pe server).
  static final RegExp _name = RegExp(r"^\p{L}[\p{L} '.\-]*$", unicode: true);
  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  /// Spațiile de la capete scoase, cele din interior unite.
  static String cleanName(String value) => value.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String cleanEmail(String value) => value.trim().toLowerCase();

  static FieldProblem? firstName(String value) => _nameProblem(cleanName(value), required: true);

  /// Opțional.
  static FieldProblem? lastName(String value) => _nameProblem(cleanName(value), required: false);

  static FieldProblem? _nameProblem(String name, {required bool required}) {
    if (name.isEmpty) return required ? FieldProblem.missing : null;
    if (name.runes.length > nameMaxLength) return FieldProblem.tooLong;
    if (!_name.hasMatch(name)) return FieldProblem.invalid;
    return null;
  }

  static FieldProblem? email(String value) {
    final email = cleanEmail(value);
    if (email.isEmpty) return FieldProblem.missing;
    return _email.hasMatch(email) ? null : FieldProblem.invalid;
  }

  static FieldProblem? password(String value) {
    if (value.isEmpty) return FieldProblem.missing;
    return value.runes.length < passwordMinLength ? FieldProblem.tooShort : null;
  }

  /// Opțional. Numărul fără prefix („7xx xxx xxx”), cu sau fără 0 în față; spațiile, punctele și
  /// cratimele nu contează.
  static FieldProblem? phone(String value) {
    if (_digits(value).isEmpty && value.trim().isEmpty) return null;
    return phoneE164(value) == null ? FieldProblem.invalid : null;
  }

  /// „0722 123 456” / „722123456” → „+40722123456”; `null` dacă e gol sau greșit.
  /// Doar numere românești: 9 cifre după prefix, începând cu 2, 3 (fix) sau 7 (mobil).
  static String? phoneE164(String value) {
    if (RegExp(r'[^0-9 .\-()]').hasMatch(value.trim())) return null;
    var digits = _digits(value);
    if (digits.length == 10 && digits.startsWith('0')) digits = digits.substring(1);
    if (digits.length != 9 || !'237'.contains(digits[0])) return null;
    return '+40$digits';
  }

  static String _digits(String value) => value.replaceAll(RegExp(r'[^0-9]'), '');

  /// Cum apare în Comunitate: „Andrei P.” (doar prenumele dacă nu are nume).
  static String communityName(String firstName, String lastName) {
    final first = cleanName(firstName);
    final last = cleanName(lastName);
    if (last.isEmpty) return first;
    return '$first ${String.fromCharCode(last.runes.first).toUpperCase()}.';
  }

  /// „Scrie ȘTERGE”: cuvântul [word], cu orice majuscule și fără spațiile de la capete. Merge și
  /// fără diacritice („STERGE”) sau cu „Ş” cu sedilă (tastaturile vechi): contează intenția.
  static bool isDeleteConfirmation(String input, String word) {
    final typed = _plain(input);
    return typed.isNotEmpty && typed == _plain(word);
  }

  static String _plain(String value) => value
      .trim()
      .toUpperCase()
      .replaceAll(RegExp('[ȘŞ]'), 'S')
      .replaceAll(RegExp('[ȚŢ]'), 'T')
      .replaceAll(RegExp('[ĂÂ]'), 'A')
      .replaceAll('Î', 'I');
}

/// Câmpurile din ContNou cu care se ajunge la „Acordurile tale”, ca problemele lor.
enum SignUpField { firstName, lastName, email, password, phone, locality }

/// Ce a completat utilizatorul în ContNou (păstrat cât timp merge la „Acordurile tale”).
class SignUpDraft {
  const SignUpDraft({
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.password = '',
    this.phone = '',
    this.locality,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String password;

  /// Fără prefix, cum a fost scris („722 123 456”).
  final String phone;
  final Locality? locality;

  static const SignUpDraft empty = SignUpDraft();

  /// Problemele fiecărui câmp; gol dacă formularul e bun.
  Map<SignUpField, FieldProblem> get problems => {
    SignUpField.firstName: ?AccountRules.firstName(firstName),
    SignUpField.lastName: ?AccountRules.lastName(lastName),
    SignUpField.email: ?AccountRules.email(email),
    SignUpField.password: ?AccountRules.password(password),
    SignUpField.phone: ?AccountRules.phone(phone),
    if (locality == null) SignUpField.locality: FieldProblem.missing,
  };

  bool get isValid => problems.isEmpty;

  /// Cererea pentru server, cu documentele acceptate. Doar pentru un formular valid.
  SignUpRequest toRequest(List<LegalDocument> consents) {
    assert(isValid, 'formularul are probleme: $problems');
    final last = AccountRules.cleanName(lastName);
    return SignUpRequest(
      firstName: AccountRules.cleanName(firstName),
      lastName: last.isEmpty ? null : last,
      email: AccountRules.cleanEmail(email),
      password: password,
      phone: AccountRules.phoneE164(phone),
      locality: locality!,
      consents: consents,
    );
  }

  SignUpDraft copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? password,
    String? phone,
    Locality? locality,
  }) => SignUpDraft(
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    email: email ?? this.email,
    password: password ?? this.password,
    phone: phone ?? this.phone,
    locality: locality ?? this.locality,
  );

  /// Fără parolă (după ce contul a fost creat, parola nu mai stă în memorie).
  SignUpDraft withoutPassword() =>
      SignUpDraft(firstName: firstName, lastName: lastName, email: email, phone: phone, locality: locality);
}

/// Documentele de trimis pentru [choices]: versiunea în vigoare a fiecărui acord dat.
/// `null` dacă lipsește vreun document (ex. lista nu s-a încărcat): contul nu se poate crea.
List<LegalDocument>? consentDocuments(ConsentChoices choices, List<LegalDocument> current) {
  final byKind = {for (final d in current) d.kind: d};
  final result = <LegalDocument>[];
  for (final kind in choices.granted) {
    final document = byKind[kind];
    if (document == null) return null;
    result.add(document);
  }
  return result;
}

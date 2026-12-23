import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/account/data/account_repository.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/domain/account_rules.dart';

const cluj = Locality(
  siruta: 54984,
  name: 'Cluj-Napoca',
  uatName: 'Cluj-Napoca',
  uatKind: UatKind.municipality,
  countyName: 'Cluj',
);

final documents = [
  for (final kind in ConsentKind.values)
    LegalDocument(kind: kind, version: 'v-${kind.wire}', url: Uri.parse('https://x/${kind.wire}')),
];

void main() {
  group('schimbarea localității (ca pe server)', () {
    final created = DateTime.utc(2026, 12, 1, 10);

    test('în primele 24 de ore se schimbă oricât', () {
      expect(
        LocalityChangeRule.lockedUntil(
          createdAt: created,
          changedAt: DateTime.utc(2026, 12, 1, 18),
          now: DateTime.utc(2026, 12, 2, 9, 59),
        ),
        isNull,
      );
    });

    test('ultima schimbare din primele 24 de ore pornește totuși cele 30 de zile', () {
      expect(
        LocalityChangeRule.lockedUntil(
          createdAt: created,
          changedAt: DateTime.utc(2026, 12, 1, 18),
          now: DateTime.utc(2026, 12, 2, 10),
        ),
        DateTime.utc(2026, 12, 31, 18),
      );
    });

    test('după 30 de zile, sau dacă n-a schimbat-o niciodată, se poate schimba', () {
      final now = DateTime.utc(2027, 2, 1);
      expect(LocalityChangeRule.lockedUntil(createdAt: created, changedAt: null, now: now), isNull);
      expect(LocalityChangeRule.lockedUntil(createdAt: created, changedAt: DateTime.utc(2027, 1, 2), now: now), isNull);
      expect(
        LocalityChangeRule.lockedUntil(createdAt: created, changedAt: DateTime.utc(2027, 1, 3), now: now),
        DateTime.utc(2027, 2, 2),
      );
    });
  });

  group('numele (ca pe server)', () {
    test('prenumele e obligatoriu, numele nu', () {
      expect(AccountRules.firstName(''), FieldProblem.missing);
      expect(AccountRules.firstName('   '), FieldProblem.missing);
      expect(AccountRules.lastName(''), isNull);
    });

    test('litere cu diacritice, spații, apostrof, punct și cratimă', () {
      for (final name in ['Andrei', 'Ștefan', 'Ana-Maria', "O'Neil", 'Ioan Al.', 'Zoë', 'Ádám']) {
        expect(AccountRules.firstName(name), isNull, reason: name);
      }
    });

    test('cifre, simboluri sau un început care nu e literă sunt refuzate', () {
      for (final name in ['Andrei1', 'An@drei', '-Ana', ".Ion", 'Ion_Pop', '😀']) {
        expect(AccountRules.firstName(name), FieldProblem.invalid, reason: name);
      }
    });

    test('cel mult 40 de caractere, după ce se scot spațiile de la capete', () {
      expect(AccountRules.firstName('a' * 40), isNull);
      expect(AccountRules.firstName('  ${'a' * 40}  '), isNull);
      expect(AccountRules.firstName('a' * 41), FieldProblem.tooLong);
      expect(AccountRules.cleanName('  Ana   Maria '), 'Ana Maria');
    });
  });

  test('emailul: format simplu, fără spații, cu domeniu', () {
    expect(AccountRules.email(''), FieldProblem.missing);
    expect(AccountRules.email('andrei@exemplu.ro'), isNull);
    expect(AccountRules.email('  Andrei@Exemplu.RO '), isNull);
    expect(AccountRules.cleanEmail('  Andrei@Exemplu.RO '), 'andrei@exemplu.ro');
    for (final bad in ['andrei', 'andrei@', '@exemplu.ro', 'andrei@exemplu', 'an drei@exemplu.ro', 'a@b.c']) {
      expect(AccountRules.email(bad), FieldProblem.invalid, reason: bad);
    }
  });

  test('parola: minimum 8 caractere (ca minimum_password_length din config)', () {
    expect(AccountRules.password(''), FieldProblem.missing);
    expect(AccountRules.password('1234567'), FieldProblem.tooShort);
    expect(AccountRules.password('12345678'), isNull);
  });

  group('telefonul', () {
    test('e opțional', () {
      expect(AccountRules.phone(''), isNull);
      expect(AccountRules.phoneE164(''), isNull);
    });

    test('mobil sau fix românesc, cu sau fără 0, cu spații', () {
      expect(AccountRules.phoneE164('722 123 456'), '+40722123456');
      expect(AccountRules.phoneE164('0722123456'), '+40722123456');
      expect(AccountRules.phoneE164('0722-123-456'), '+40722123456');
      expect(AccountRules.phoneE164('264 123 456'), '+40264123456');
      expect(AccountRules.phoneE164('312345678'), '+40312345678');
      // Ca regula de pe server: + urmat de 8–15 cifre.
      expect(RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(AccountRules.phoneE164('722123456')!), isTrue);
    });

    test('lungime greșită, prefix greșit sau litere sunt refuzate', () {
      for (final bad in ['72212345', '7221234567', '922123456', '122123456', '+40722123456', '72a123456']) {
        expect(AccountRules.phone(bad), FieldProblem.invalid, reason: bad);
      }
    });
  });

  test('numele din comunitate: prenumele și inițiala numelui', () {
    expect(AccountRules.communityName('Andrei', 'Popescu'), 'Andrei P.');
    expect(AccountRules.communityName(' Andrei ', ''), 'Andrei');
    expect(AccountRules.communityName('Ana', 'ștefănescu'), 'Ana Ș.');
  });

  group('formularul', () {
    const valid = SignUpDraft(
      firstName: ' Andrei ',
      lastName: '',
      email: ' Andrei@Exemplu.ro',
      password: 'parola-buna',
      phone: '0722 123 456',
      locality: cluj,
    );

    test('arată fiecare problemă, inclusiv localitatea lipsă', () {
      expect(SignUpDraft.empty.problems, {
        SignUpField.firstName: FieldProblem.missing,
        SignUpField.email: FieldProblem.missing,
        SignUpField.password: FieldProblem.missing,
        SignUpField.locality: FieldProblem.missing,
      });
      expect(valid.isValid, isTrue);
    });

    test('cererea are datele curățate, fără câmpurile opționale goale', () {
      final request = valid.toRequest(documents.take(2).toList());
      expect(request.firstName, 'Andrei');
      expect(request.lastName, isNull);
      expect(request.email, 'andrei@exemplu.ro');
      expect(request.phone, '+40722123456');
      expect(request.locality.siruta, 54984);
      expect(request.consents.map((d) => d.kind), [ConsentKind.terms, ConsentKind.privacy]);
    });

    test('fără parolă după crearea contului', () {
      final forgotten = valid.withoutPassword();
      expect(forgotten.password, '');
      expect(forgotten.email, valid.email);
      expect(forgotten.locality, cluj);
    });
  });

  group('acordurile', () {
    test('Termenii și Politica merg împreună; celelalte doar dacă sunt bifate', () {
      expect(const ConsentChoices().granted, isEmpty);
      expect(const ConsentChoices().canCreateAccount, isFalse);
      expect(const ConsentChoices(termsAndPrivacy: true).granted, [ConsentKind.terms, ConsentKind.privacy]);
      expect(const ConsentChoices(termsAndPrivacy: true, healthData: true, marketing: true).granted, [
        ConsentKind.terms,
        ConsentKind.privacy,
        ConsentKind.healthData,
        ConsentKind.marketing,
      ]);
    });

    test('fiecare acord dat primește versiunea în vigoare a documentului lui', () {
      final sent = consentDocuments(const ConsentChoices(termsAndPrivacy: true, analytics: true), documents)!;
      expect(sent.map((d) => d.version), ['v-terms', 'v-privacy', 'v-analytics']);
    });

    test('fără documentul unui acord dat, contul nu se poate crea', () {
      final withoutHealth = documents.where((d) => d.kind != ConsentKind.healthData).toList();
      expect(consentDocuments(const ConsentChoices(termsAndPrivacy: true, healthData: true), withoutHealth), isNull);
      expect(consentDocuments(const ConsentChoices(termsAndPrivacy: true), withoutHealth), hasLength(2));
    });

    test('numele de pe server', () {
      expect(ConsentKind.values.map((k) => k.wire), [
        'terms',
        'privacy',
        'health_data',
        'analytics',
        'marketing',
        'equipment_recognition',
      ]);
      expect(ConsentKind.fromWire('health_data'), ConsentKind.healthData);
      expect(ConsentKind.fromWire('altceva'), isNull);
    });
  });

  test('confirmarea ștergerii contului', () {
    bool ok(String input, [String word = 'ȘTERGE']) => AccountRules.isDeleteConfirmation(input, word);
    expect(ok('ȘTERGE'), isTrue);
    expect(ok('  șterge '), isTrue);
    expect(ok('STERGE'), isTrue);
    expect(ok('ŞTERGE'), isTrue, reason: 'Ş cu sedilă, de pe tastaturile vechi');
    expect(ok(''), isFalse);
    expect(ok('   '), isFalse);
    expect(ok('ȘTERG'), isFalse);
    expect(ok('ȘTERGE CONTUL'), isFalse);
    expect(ok('DA'), isFalse);
    expect(ok('delete', 'DELETE'), isTrue);
    expect(ok('ȘTERGE', 'DELETE'), isFalse);
  });

  test('erorile serverului', () {
    AccountFailure of(String? code, [String? status]) => SupabaseAccountRepository.failureOf(code, status);
    expect(of('invalid_credentials'), AccountFailure.invalidCredentials);
    expect(of('email_not_confirmed'), AccountFailure.emailNotConfirmed);
    expect(of('weak_password'), AccountFailure.weakPassword);
    expect(of('over_email_send_rate_limit'), AccountFailure.rateLimited);
    expect(of(null, '429'), AccountFailure.rateLimited);
    expect(of('otp_expired'), AccountFailure.linkExpired);
    expect(of('flow_state_not_found'), AccountFailure.linkExpired);
    expect(of('unexpected_failure', '500'), AccountFailure.rejected);
    // Triggerul de înregistrare (ex. fără acordurile obligatorii): codul SQL, status 500.
    expect(of('23514', '500'), AccountFailure.rejected);
    expect(of('23503', '500'), AccountFailure.rejected);
    expect(of('22P02', '500'), AccountFailure.rejected);
    expect(of('ceva_nou', '400'), AccountFailure.unknown);
  });
}

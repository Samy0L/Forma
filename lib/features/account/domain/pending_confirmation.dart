/// Un cont creat pe acest telefon care așteaptă confirmarea emailului.
///
/// Serverul șterge un cont neconfirmat după 7 zile de la ultimul email de confirmare (jobul zilnic
/// `forma-retention`). Fără sesiune, telefonul nu poate întreba serverul dacă mai există contul fără
/// un punct de acces care ar spune oricui ce adrese au cont, așa că numără singur: după [lifetime]
/// (cele 7 zile plus o zi pentru jobul de noapte) consideră contul șters.
class PendingConfirmation {
  const PendingConfirmation({required this.email, required this.since});

  final String email;

  /// Când a plecat ultimul email de confirmare (la crearea contului sau la „Retrimite emailul”).
  final DateTime since;

  static const Duration lifetime = Duration(days: 8);

  /// Contul nu mai există pe server: linkul de confirmare a expirat definitiv.
  bool isExpiredAt(DateTime now) => !now.isBefore(since.add(lifetime));

  /// După „Retrimite emailul”, serverul numără din nou cele 7 zile.
  PendingConfirmation resentAt(DateTime now) => PendingConfirmation(email: email, since: now);

  @override
  bool operator ==(Object other) => other is PendingConfirmation && other.email == email && other.since == since;

  @override
  int get hashCode => Object.hash(email, since);

  @override
  String toString() => 'PendingConfirmation($email, $since)';
}

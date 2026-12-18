import 'package:flutter_riverpod/flutter_riverpod.dart';

/// `true` dacă la pornire planul salvat n-a putut fi citit și aplicația a pornit de la zero
/// (`main` îl setează după `AppStorage.load`).
final initialDataLossProvider = Provider<bool>((ref) => false);

/// Mesajul „Nu am putut citi datele salvate…” se arată o singură dată, pe Bun venit.
class DataLossNotice {
  DataLossNotice(this._pending);

  bool _pending;

  /// `true` doar la primul apel; după aceea mesajul nu mai apare.
  bool take() {
    final pending = _pending;
    _pending = false;
    return pending;
  }
}

final dataLossNoticeProvider = Provider<DataLossNotice>(
  (ref) => DataLossNotice(ref.read(initialDataLossProvider)),
);

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ora curentă. Testele o înlocuiesc ca să controleze datele și numărătorile.
typedef Clock = DateTime Function();

final clockProvider = Provider<Clock>((ref) => DateTime.now);

/// Ziua de azi (la miezul nopții), care se schimbă singură: la miezul nopții, cu aplicația deschisă,
/// și la revenirea în aplicație ([CurrentDay.refresh], chemat de `FormaApp`). Ce depinde de ziua de
/// azi (Azi, Progres, programul, pozele) îl urmărește, ca să nu rămână pe ziua de ieri.
final currentDayProvider = NotifierProvider<CurrentDay, DateTime>(CurrentDay.new);

class CurrentDay extends Notifier<DateTime> {
  Timer? _midnight;

  @override
  DateTime build() {
    ref.onDispose(() => _midnight?.cancel());
    final today = dateOnly(ref.watch(clockProvider)());
    _scheduleMidnight(today);
    return today;
  }

  /// Citește din nou ziua; o schimbă doar dacă e alta.
  void refresh() {
    final today = dateOnly(ref.read(clockProvider)());
    if (today != state) state = today;
    _scheduleMidnight(today);
  }

  void _scheduleMidnight(DateTime today) {
    _midnight?.cancel();
    final next = DateTime(today.year, today.month, today.day + 1);
    final wait = next.difference(ref.read(clockProvider)()) + const Duration(seconds: 1);
    _midnight = Timer(wait.isNegative ? const Duration(seconds: 1) : wait, refresh);
  }
}

/// Data de azi, la miezul nopții (ora locală).
DateTime dateOnly(DateTime moment) => DateTime(moment.year, moment.month, moment.day);

/// Câte zile calendaristice sunt de la [from] la [to] (fără efectul orei de vară).
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

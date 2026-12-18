import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ora curentă. Testele o înlocuiesc ca să controleze datele și numărătorile.
typedef Clock = DateTime Function();

final clockProvider = Provider<Clock>((ref) => DateTime.now);

/// Data de azi, la miezul nopții (ora locală).
DateTime dateOnly(DateTime moment) => DateTime(moment.year, moment.month, moment.day);

/// Câte zile calendaristice sunt de la [from] la [to] (fără efectul orei de vară).
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

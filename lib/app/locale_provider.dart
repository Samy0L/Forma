import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Limbile aplicației: română (implicit) și engleză.
abstract final class AppLocales {
  static const Locale ro = Locale('ro');
  static const Locale en = Locale('en');
  static const List<Locale> supported = [ro, en];
}

/// Limba curentă. Comutatorul „RO · EN” din Bun venit o schimbă.
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => AppLocales.ro;

  void set(Locale locale) => state = locale;

  void toggle() => state = state == AppLocales.ro ? AppLocales.en : AppLocales.ro;
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);

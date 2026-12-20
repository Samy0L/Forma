import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/features/progress/presentation/progress_l10n.dart';
import 'package:forma/l10n/app_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ro');
    await initializeDateFormatting('en');
  });

  final ro = lookupAppLocalizations(AppLocales.ro);
  final en = lookupAppLocalizations(AppLocales.en);

  test('titlul lunii', () {
    expect(monthTitle(ro, DateTime(2026, 12)), 'Decembrie 2026');
    expect(monthTitle(en, DateTime(2027, 1)), 'January 2027');
  });

  test('data recordului: ziua întreagă și luna scurtă', () {
    expect(recordDate(ro, DateTime(2026, 12, 14, 18)), 'Luni, 14 dec.');
    expect(recordDate(en, DateTime(2026, 12, 14, 18)), 'Monday, Dec 14');
  });

  group('subtitlul „Compară pozele”', () {
    test('fără poze', () {
      expect(comparePhotosSubtitle(ro, const []), 'Încă nicio poză · privat');
      expect(comparePhotosSubtitle(en, const []), 'No photos yet · private');
    });

    test('o singură sesiune', () {
      expect(comparePhotosSubtitle(ro, [DateTime(2026, 12, 18)]), '18 decembrie · privat');
    });

    test('mai multe sesiuni din același an: prima și ultima, după dată', () {
      final days = [DateTime(2026, 10, 1), DateTime(2026, 10, 29), DateTime(2026, 11, 26)];
      expect(comparePhotosSubtitle(ro, days), '1 octombrie → 26 noiembrie · privat');
      expect(comparePhotosSubtitle(en, days), 'October 1 → November 26 · private');
    });

    test('ani diferiți: apare și anul', () {
      final days = [DateTime(2026, 12, 6), DateTime(2027, 1, 3)];
      expect(comparePhotosSubtitle(ro, days), '6 dec. 2026 → 3 ian. 2027 · privat');
      expect(comparePhotosSubtitle(en, days), 'Dec 6, 2026 → Jan 3, 2027 · private');
    });
  });
}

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

    test('o singură lună', () {
      expect(comparePhotosSubtitle(ro, [DateTime(2026, 12)]), 'Decembrie · privat');
    });

    test('mai multe luni din același an: prima și ultima, ca în design', () {
      final months = [DateTime(2026, 10), DateTime(2026, 11), DateTime(2026, 12)];
      expect(comparePhotosSubtitle(ro, months), 'Octombrie → decembrie · privat');
      expect(comparePhotosSubtitle(en, months), 'October → December · private');
    });

    test('ani diferiți: apare și anul', () {
      final months = [DateTime(2026, 12), DateTime(2027, 3)];
      expect(comparePhotosSubtitle(ro, months), 'Dec. 2026 → mar. 2027 · privat');
      expect(comparePhotosSubtitle(en, months), 'Dec 2026 → Mar 2027 · private');
    });
  });
}

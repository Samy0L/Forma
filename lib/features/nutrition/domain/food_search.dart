import '../../onboarding/domain/equipment_search.dart' show EquipmentSearch;
import 'food.dart';
import 'nutrition_journal.dart';

/// De câte ori și când ultima dată a fost folosit un aliment.
typedef FoodUse = ({int count, DateTime last});

/// Căutarea alimentelor, pe telefon: fără diacritice și majuscule, în română și engleză, cu cele
/// folosite recent și des sus.
abstract final class FoodSearch {
  /// Zilele din jurnal din care se numără folosirile.
  static const int recentDays = 30;
  static const int maxResults = 50;

  /// Folosirile din ultimele [recentDays] zile.
  static Map<String, FoodUse> usesIn(NutritionJournal journal, DateTime today) {
    final from = DateTime(today.year, today.month, today.day - recentDays);
    final uses = <String, FoodUse>{};
    for (final day in journal.days.values) {
      if (day.date.isBefore(from)) continue;
      for (final entry in day.entries) {
        final before = uses[entry.foodId];
        uses[entry.foodId] = (
          count: (before?.count ?? 0) + 1,
          last: before == null || entry.addedAt.isAfter(before.last) ? entry.addedAt : before.last,
        );
      }
    }
    return uses;
  }

  /// Fără căutare: alimentele folosite, apoi cele obișnuite. Cu căutare: toate cele potrivite, întâi
  /// cele folosite, apoi cele al căror nume începe cu ce s-a scris.
  static List<Food> search(FoodCatalog catalog, String query, {Map<String, FoodUse> uses = const {}}) {
    final words = _words(query);
    final ranked = <(Food, int, int)>[];
    for (final (index, food) in catalog.foods.indexed) {
      final int match;
      if (words.isEmpty) {
        if (!food.common && !uses.containsKey(food.id)) continue;
        match = 0;
      } else {
        final found = _rank(food, words);
        if (found == null) continue;
        match = found;
      }
      ranked.add((food, match, index));
    }
    ranked.sort((a, b) {
      final ua = uses[a.$1.id];
      final ub = uses[b.$1.id];
      if ((ua == null) != (ub == null)) return ua == null ? 1 : -1;
      if (ua != null && ub != null) {
        if (ua.count != ub.count) return ub.count.compareTo(ua.count);
        final last = ub.last.compareTo(ua.last);
        if (last != 0) return last;
      }
      if (a.$2 != b.$2) return a.$2.compareTo(b.$2);
      return a.$3.compareTo(b.$3);
    });
    return [for (final (food, _, _) in ranked.take(maxResults)) food];
  }

  static List<String> _words(String text) =>
      EquipmentSearch.fold(text).split(RegExp(r'[^a-z0-9%]+')).where((w) => w.isNotEmpty).toList();

  /// 0: numele e chiar căutarea; 1: începe cu ea; 2: fiecare cuvânt căutat începe un cuvânt din nume;
  /// 3: la fel, cu detaliul și celelalte nume; `null`: nu se potrivește.
  static int? _rank(Food food, List<String> query) {
    final names = [_words(food.name.ro), _words(food.name.en)];
    final joined = query.join(' ');
    if (names.any((n) => n.join(' ') == joined)) return 0;
    if (names.any((n) => n.join(' ').startsWith(joined))) return 1;
    bool covers(List<String> words) => query.every((q) => words.any((w) => w.startsWith(q)));
    if (names.any(covers)) return 2;
    final all = [
      for (final n in names) ...n,
      if (food.detail case final detail?) ...[..._words(detail.ro), ..._words(detail.en)],
      for (final alias in food.aliases) ..._words(alias),
    ];
    return covers(all) ? 3 : null;
  }
}

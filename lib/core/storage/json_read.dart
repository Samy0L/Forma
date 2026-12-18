import 'json_document_store.dart';

/// Citire strictă din JSON: orice câmp lipsă sau de alt tip aruncă [StoreFormatException],
/// iar `JsonDocumentStore` tratează documentul ca stricat (îl păstrează și pornește curat).
extension JsonRead on JsonMap {
  Object? _required(String key) {
    if (!containsKey(key)) throw StoreFormatException('lipsește „$key”');
    return this[key];
  }

  T _typed<T>(String key) {
    final value = _required(key);
    if (value is! T) throw StoreFormatException('„$key” nu e $T');
    return value;
  }

  String string(String key) => _typed<String>(key);

  int integer(String key) => _typed<int>(key);

  bool boolean(String key) => _typed<bool>(key);

  /// Acceptă și numere întregi (`20` în loc de `20.0`).
  double number(String key) => _typed<num>(key).toDouble();

  JsonMap object(String key) => _typed<JsonMap>(key);

  List<Object?> list(String key) => _typed<List<Object?>>(key);

  /// Ca [object], dar câmpul poate lipsi (se întoarce [fallback]).
  JsonMap objectOr(String key, JsonMap fallback) => containsKey(key) ? object(key) : fallback;

  /// Ca [list], dar câmpul poate lipsi (se întoarce o listă goală).
  List<Object?> listOrEmpty(String key) => containsKey(key) ? list(key) : const [];

  T enumValue<T extends Enum>(String key, List<T> values) => parseEnum(values, string(key));

  /// O dată calendaristică `aaaa-ll-zz`, la miezul nopții, ora locală.
  DateTime date(String key) => parseDate(string(key));

  /// Un moment exact, ISO 8601 (scris cu [formatInstant]), în ora locală.
  DateTime instant(String key) {
    final parsed = DateTime.tryParse(string(key));
    if (parsed == null) throw StoreFormatException('„$key” nu e o dată');
    return parsed.toLocal();
  }

  /// Ca [instant], dar câmpul poate lipsi.
  DateTime? instantOrNull(String key) => containsKey(key) ? instant(key) : null;

  /// Ca [number], dar câmpul poate lipsi.
  double? numberOrNull(String key) => containsKey(key) ? number(key) : null;

  /// Ca [enumValue], dar câmpul poate lipsi.
  T? enumOrNull<T extends Enum>(String key, List<T> values) => containsKey(key) ? enumValue(key, values) : null;
}

/// Un element dintr-o listă JSON care trebuie să fie obiect.
JsonMap asObject(Object? value) => value is JsonMap ? value : throw const StoreFormatException('se aștepta un obiect');

T parseEnum<T extends Enum>(List<T> values, Object? name) {
  if (name is! String) throw StoreFormatException('„$name” nu e un nume');
  for (final value in values) {
    if (value.name == name) return value;
  }
  throw StoreFormatException('valoare necunoscută „$name”');
}

/// Lista de nume de enum → mulțime de valori.
Set<T> parseEnumSet<T extends Enum>(List<T> values, List<Object?> names) => {
  for (final name in names) parseEnum(values, name),
};

/// Numele valorilor, în ordinea din enum (deci fișierul rămâne stabil între salvări).
List<String> enumNames<T extends Enum>(Iterable<T> values) =>
    ([...values]..sort((a, b) => a.index.compareTo(b.index))).map((v) => v.name).toList();

DateTime parseDate(String text) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
  if (match == null) throw StoreFormatException('„$text” nu e o dată aaaa-ll-zz');
  final date = DateTime(int.parse(match[1]!), int.parse(match[2]!), int.parse(match[3]!));
  if (date.month != int.parse(match[2]!) || date.day != int.parse(match[3]!)) {
    throw StoreFormatException('„$text” nu e o dată validă');
  }
  return date;
}

/// Momentul în UTC, ISO 8601 (`2026-12-18T07:30:00.000Z`).
String formatInstant(DateTime moment) => moment.toUtc().toIso8601String();

String formatDate(DateTime date) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-${two(date.month)}-${two(date.day)}';
}

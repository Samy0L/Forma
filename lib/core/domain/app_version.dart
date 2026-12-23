/// Versiunea aplicației („1.4.2”, cu numărul build-ului), pentru actualizarea forțată:
/// serverul spune versiunea minimă, iar telefonul compară.
class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.major, this.minor, this.patch, [this.build = 0]);

  final int major;
  final int minor;
  final int patch;

  /// Numărul build-ului (după „+” în pubspec); 0 dacă lipsește.
  final int build;

  /// „1.4.2”, „1.4.2+17” sau versiunea și build-ul separat (ca în `PackageInfo`).
  /// Sufixele de tip „-beta” sunt ignorate. `null` dacă textul nu e o versiune.
  static AppVersion? tryParse(String version, {String? buildNumber}) {
    final plus = version.trim().split('+');
    if (plus.length > 2) return null;
    final core = plus.first.split('-').first;
    final parts = core.split('.');
    if (parts.isEmpty || parts.length > 3) return null;
    final numbers = <int>[];
    for (final part in parts) {
      final n = _nonNegative(part);
      if (n == null) return null;
      numbers.add(n);
    }
    while (numbers.length < 3) {
      numbers.add(0);
    }
    final buildText = buildNumber ?? (plus.length == 2 ? plus[1] : null);
    final build = buildText == null || buildText.trim().isEmpty ? 0 : _nonNegative(buildText.trim());
    if (build == null) return null;
    return AppVersion(numbers[0], numbers[1], numbers[2], build);
  }

  static int? _nonNegative(String text) {
    if (text.isEmpty || !RegExp(r'^\d+$').hasMatch(text)) return null;
    return int.tryParse(text);
  }

  /// Mai veche decât [minimum]. Build-ul contează doar dacă [minimum] are unul.
  bool isOlderThan(AppVersion minimum) {
    final byVersion = _compareVersion(minimum);
    if (byVersion != 0) return byVersion < 0;
    return minimum.build > 0 && build < minimum.build;
  }

  /// Actualizarea forțată: doar dacă se știu și versiunea instalată, și o versiune minimă validă
  /// (de pe server, de ex. „1.3.0”), iar cea instalată e mai veche. Altfel nu blochează nimic.
  static bool mustUpdate({required AppVersion? installed, required String? minimum}) {
    final required = minimum == null ? null : tryParse(minimum);
    return installed != null && required != null && installed.isOlderThan(required);
  }

  int _compareVersion(AppVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  @override
  int compareTo(AppVersion other) {
    final byVersion = _compareVersion(other);
    return byVersion != 0 ? byVersion : build.compareTo(other.build);
  }

  @override
  bool operator ==(Object other) =>
      other is AppVersion &&
      other.major == major &&
      other.minor == minor &&
      other.patch == patch &&
      other.build == build;

  @override
  int get hashCode => Object.hash(major, minor, patch, build);

  @override
  String toString() => build > 0 ? '$major.$minor.$patch+$build' : '$major.$minor.$patch';
}

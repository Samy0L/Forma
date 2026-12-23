import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/device/installed_version.dart';
import 'package:forma/core/domain/app_version.dart';

void main() {
  AppVersion v(String text) => AppVersion.tryParse(text)!;

  test('citește versiunea din pubspec și din PackageInfo', () {
    expect(v('1.4.2'), const AppVersion(1, 4, 2));
    expect(v('1.4.2+17'), const AppVersion(1, 4, 2, 17));
    expect(AppVersion.tryParse('1.4.2', buildNumber: '17'), const AppVersion(1, 4, 2, 17));
    expect(AppVersion.tryParse('1.4.2', buildNumber: ''), const AppVersion(1, 4, 2));
    expect(v('2'), const AppVersion(2, 0, 0));
    expect(v('1.4.2-beta.3+5'), const AppVersion(1, 4, 2, 5));
    expect(v(' 1.0.0 ').toString(), '1.0.0');
    expect(v('1.0.0+3').toString(), '1.0.0+3');
  });

  test('textul care nu e versiune dă null', () {
    for (final bad in ['', 'abc', '1..2', '1.2.3.4', '1.2.x', '1.2.3+a', '1.2.3+1+2', '-1.0.0']) {
      expect(AppVersion.tryParse(bad), isNull, reason: bad);
    }
  });

  test('comparația cu versiunea minimă', () {
    expect(v('1.4.2').isOlderThan(v('1.5.0')), isTrue);
    expect(v('1.10.0').isOlderThan(v('1.9.9')), isFalse);
    expect(v('2.0.0').isOlderThan(v('1.99.99')), isFalse);
    expect(v('1.5.0').isOlderThan(v('1.5.0')), isFalse);
    // Build-ul contează doar dacă minimul are unul.
    expect(v('1.5.0+3').isOlderThan(v('1.5.0+4')), isTrue);
    expect(v('1.5.0+3').isOlderThan(v('1.5.0')), isFalse);
    expect(v('1.5.0').isOlderThan(v('1.5.0+1')), isTrue);
  });

  test('ordinea versiunilor', () {
    final sorted = [v('1.10.0'), v('1.2.0+9'), v('1.2.0+1'), v('0.9.9')]..sort();
    expect(sorted.map((e) => e.toString()), ['0.9.9', '1.2.0+1', '1.2.0+9', '1.10.0']);
  });

  test('actualizarea forțată cere ambele versiuni', () {
    expect(AppVersion.mustUpdate(installed: v('1.2.0+7'), minimum: '1.3.0'), isTrue);
    expect(AppVersion.mustUpdate(installed: v('1.3.0+7'), minimum: '1.3.0'), isFalse);
    expect(AppVersion.mustUpdate(installed: v('1.4.0'), minimum: '1.3.0'), isFalse);
    // Fără versiune minimă, cu una greșită sau fără versiunea instalată: nu blochează.
    expect(AppVersion.mustUpdate(installed: v('1.2.0'), minimum: null), isFalse);
    expect(AppVersion.mustUpdate(installed: v('1.2.0'), minimum: 'nouă'), isFalse);
    expect(AppVersion.mustUpdate(installed: null, minimum: '9.0.0'), isFalse);
  });

  test('fără citire la pornire, versiunea e necunoscută', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(installedVersionProvider), isNull);
  });
}

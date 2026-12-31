import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/presentation/equipment_image.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';
import 'package:forma/features/onboarding/presentation/onboarding_l10n.dart';

import '../../support/app_harness.dart';

/// Un bundle din care nicio imagine nu se poate citi.
class _BrokenBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      key.endsWith('.webp') ? throw FlutterError('lipsă: $key') : rootBundle.load(key);
}

Finder _row(String title) => find.ancestor(of: find.text(title), matching: find.byType(EquipmentListRow));

void main() {
  setUpAll(loadAppFonts);

  test('fiecare imagine din design e în aplicație, identică, la tipul cu același nume de fișier', () {
    final readme = File('design/iconita/aparate/README.md').readAsStringSync();
    final names = {
      for (final m in RegExp(r'^\| `([a-z0-9_]+)\.svg` \| `([A-Za-z]+)` \|', multiLine: true).allMatches(readme))
        EquipmentType.values.byName(m[2]!): m[1]!,
    };
    expect(names, hasLength(EquipmentType.values.length));
    Set<String> files(String dir) => {for (final f in Directory(dir).listSync()) f.uri.pathSegments.last};
    final design = files('design/iconita/aparate-imagini');
    expect(files('assets/equipment'), design);
    for (final type in EquipmentType.values) {
      final file = '${names[type]}.webp';
      expect(type.imageAsset, design.contains(file) ? 'assets/equipment/$file' : null, reason: '$type');
      if (type.imageAsset case final asset?) {
        expect(
          File(asset).readAsBytesSync(),
          File('design/iconita/aparate-imagini/$file').readAsBytesSync(),
          reason: '$type',
        );
      }
    }
    expect([for (final t in EquipmentType.values) if (t.imageAsset == null) t], [EquipmentType.seatedRowMachine]);
  });

  testWidgets('fiecare imagine e în pachetul aplicației și se decodează (512 × 512)', (tester) async {
    await tester.runAsync(() async {
      for (final type in EquipmentType.values) {
        final asset = type.imageAsset;
        if (asset == null) continue;
        final image = await decodeImageFromList((await rootBundle.load(asset)).buffer.asUint8List());
        expect((image.width, image.height), (512, 512), reason: asset);
        image.dispose();
      }
    });
  });

  testWidgets('Echipament: miniatura de 56 (rază 10) în rândul de 68; fără imagine, iconița pe 40', (tester) async {
    await pumpForma(
      tester,
      route: AppRoutes.equipment,
      setup: (c) {
        final n = c.read(onboardingProvider.notifier);
        n.addEquipment(EquipmentType.chestPressMachine);
        n.addEquipment(EquipmentType.seatedRowMachine);
      },
    );
    for (final title in ['Presă piept', 'Aparat ramat']) {
      expect(tester.getSize(_row(title)).height, 68);
      expect(
        tester.getSize(find.descendant(of: _row(title), matching: find.byType(EquipmentImageThumb))),
        const Size(56, 56),
      );
    }
    final image = find.descendant(of: _row('Presă piept'), matching: find.byType(Image));
    expect(image, findsOneWidget);
    expect(tester.widget<Image>(image).excludeFromSemantics, isTrue, reason: 'numele e chiar lângă');
    expect(find.descendant(of: _row('Presă piept'), matching: find.byType(ListRowIcon)), findsNothing);

    expect(find.descendant(of: _row('Aparat ramat'), matching: find.byType(Image)), findsNothing);
    final icon = find.descendant(of: _row('Aparat ramat'), matching: find.byType(ListRowIcon));
    expect(tester.widget<ListRowIcon>(icon).icon, same(EquipmentType.seatedRowMachine.icon));
    expect(tester.getSize(icon), const Size(40, 40));
    // Numele rămân aliniate, cu sau fără imagine.
    expect(tester.getTopLeft(find.text('Aparat ramat')).dx, tester.getTopLeft(find.text('Presă piept')).dx);
  });

  testWidgets('o imagine care nu se poate citi: iconița cu linii, fără eroare', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DefaultAssetBundle(
          bundle: _BrokenBundle(),
          child: const Center(child: EquipmentImageThumb(EquipmentType.treadmill)),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.widget<ListRowIcon>(find.byType(ListRowIcon)).icon, same(AppIcons.treadmill));
    expect(tester.getSize(find.byType(EquipmentImageThumb)), const Size(56, 56));
  });
}

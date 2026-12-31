import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/presentation/equipment_image.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';
import 'package:forma/features/onboarding/presentation/onboarding_l10n.dart';

import '../../support/app_harness.dart';
import '../../support/broken_images.dart';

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
    expect([for (final t in EquipmentType.values) if (t.imageAsset == null) t], isEmpty, reason: 'toate au imagine');
  });

  testWidgets('Echipament: miniatura de 56 (rază 10) în rândul de 68, cu imaginea; ramatul are și el imaginea lui', (tester) async {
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
    for (final title in ['Presă piept', 'Aparat ramat']) {
      final image = find.descendant(of: _row(title), matching: find.byType(Image));
      expect(image, findsOneWidget);
      expect(tester.widget<Image>(image).excludeFromSemantics, isTrue, reason: 'numele e chiar lângă');
      expect(find.descendant(of: _row(title), matching: find.byType(ListRowIcon)), findsNothing);
    }
    expect(tester.getTopLeft(find.text('Aparat ramat')).dx, tester.getTopLeft(find.text('Presă piept')).dx);
  });

  testWidgets('rezerva, la orice tip: o imagine care nu se poate citi dă iconița pe 40, în același loc de 56', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DefaultAssetBundle(
          bundle: BrokenImagesBundle(),
          child: SingleChildScrollView(
            child: Column(children: [for (final t in EquipmentType.values) EquipmentImageThumb(t)]),
          ),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final icons = find.byType(ListRowIcon);
    expect(tester.widgetList<ListRowIcon>(icons).map((i) => i.icon), [for (final t in EquipmentType.values) t.icon]);
    for (final e in icons.evaluate()) {
      expect(e.size, const Size(40, 40));
    }
    for (final e in find.byType(EquipmentImageThumb).evaluate()) {
      expect(e.size, const Size(56, 56));
    }
  });
}

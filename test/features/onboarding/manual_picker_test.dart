import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';
import 'package:forma/features/onboarding/presentation/onboarding_l10n.dart';
import 'package:forma/l10n/app_localizations.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/fake_recognition_gateway.dart';

const _user = AccountUser(id: 'u1', email: 'ana@example.com', emailConfirmed: true);

/// Alegerea manuală: lista celor 21 de aparate, cu iconițele pe tip (Etapa 13).
void main() {
  late FakeAccountRepository account;

  setUp(() {
    account = FakeAccountRepository()
      ..consents = const ConsentState({
        ConsentKind.terms: true,
        ConsentKind.privacy: true,
        ConsentKind.equipmentRecognition: false,
      });
  });
  tearDown(() => account.dispose());

  /// Scanare cu acordul pentru cloud oprit: poza duce direct la alegerea manuală.
  Future<ProviderContainer> openPicker(WidgetTester tester, {Size size = designScreen, double textScale = 1}) async {
    account.emitUser(_user);
    final container = await pumpForma(
      tester,
      route: AppRoutes.scan,
      size: size,
      textScale: textScale,
      accountRepository: account,
      services: TestServices(realRecognizer: true, recognitionGateway: FakeRecognitionGateway()),
    );
    await tester.tap(find.bySemanticsLabel('Fotografiază'));
    await tester.pumpAndSettle();
    expect(find.text('CE APARAT E?'), findsOneWidget);
    return container;
  }

  group('iconițele pe tip', () {
    testWidgets('fiecare din cele 21 de rânduri are iconița tipului lui, fără repetări', (tester) async {
      final ro = lookupAppLocalizations(const Locale('ro'));
      await openPicker(tester);
      final icons = tester.widgetList<ListRowIcon>(find.byType(ListRowIcon)).map((w) => w.icon).toList();
      expect(icons, hasLength(EquipmentType.values.length));
      expect(icons.toSet(), {for (final t in EquipmentType.values) t.icon});
      for (final t in EquipmentType.values) {
        final row = find.ancestor(of: find.text(t.variantName(ro)), matching: find.byType(ListRow));
        final icon = tester.widget<ListRowIcon>(find.descendant(of: row.first, matching: find.byType(ListRowIcon)));
        expect(icon.icon, same(t.icon), reason: EnumName(t).name);
      }
    });

    testWidgets('aparatul ales apare pe Scanare și în Echipament cu aceeași iconiță', (tester) async {
      final container = await openPicker(tester);
      await tester.enterText(find.byType(EditableText), 'reglabile');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gantere reglabile'));
      await tester.pumpAndSettle();
      expect(container.read(onboardingProvider).items, [const EquipmentItem.confirmed(EquipmentType.adjustableDumbbells)]);
      expect(tester.widget<EquipmentThumb>(find.byType(EquipmentThumb)).icon, same(AppIcons.adjustableDumbbells));

      container.read(routerProvider).go(AppRoutes.equipment);
      await tester.pumpAndSettle();
      final row = find.ancestor(of: find.text('Gantere reglabile'), matching: find.byType(ListRow));
      expect(
        tester.widget<ListRowIcon>(find.descendant(of: row.first, matching: find.byType(ListRowIcon))).icon,
        same(AppIcons.adjustableDumbbells),
      );
    });
  });
}

import 'package:cupertino_ui/cupertino_ui.dart' show cupertinoTextSelectionHandleControls;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/app_theme.dart';
import 'package:forma/core/theme/theme.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, TextSelectionTheme, materialTextSelectionHandleControls;

import '../support/app_harness.dart';

/// Câmpul de mesaj din Comunitate: mânerele de selecție ale sistemului (Etapa 9).
void main() {
  setUpAll(loadAppFonts);

  Future<TextEditingController> pumpComposer(WidgetTester tester, String text) async {
    final controller = TextEditingController(text: text);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('ro'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Align(
          alignment: Alignment.bottomCenter,
          child: ChatComposer(
            controller: controller,
            placeholder: 'Scrie un mesaj grupului…',
            fieldLabel: 'Mesaj',
            attachLabel: 'Atașează',
            sendLabel: 'Trimite',
            onAttach: () {},
            onSend: () {},
          ),
        ),
      ),
    );
    return controller;
  }

  EditableTextState editable(WidgetTester tester) => tester.state<EditableTextState>(find.byType(EditableText));

  testWidgets('apăsarea lungă pe un cuvânt: selecția și mânerele sistemului, în culoarea ink', (tester) async {
    final controller = await pumpComposer(tester, 'Salut grupului de dimineață');
    final field = find.byType(EditableText);
    await tester.longPressAt(tester.getTopLeft(field) + const Offset(20, 10));
    await tester.pumpAndSettle();

    expect(controller.selection.isCollapsed, isFalse, reason: 'cuvântul e selectat');
    final state = editable(tester);
    expect(state.widget.showSelectionHandles, isTrue);
    expect(state.selectionOverlay?.handlesAreVisible, isTrue);
    expect(
      state.widget.selectionControls,
      defaultTargetPlatform == TargetPlatform.iOS
          ? same(cupertinoTextSelectionHandleControls)
          : same(materialTextSelectionHandleControls),
    );
    expect(TextSelectionTheme.of(tester.element(field)).selectionHandleColor, AppColors.ink);
  }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));

  testWidgets('cursorul mutat de pe tastatură nu arată mânerele', (tester) async {
    final controller = await pumpComposer(tester, '');
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await tester.enterText(find.byType(EditableText), 'Bună');
    editable(tester).userUpdateTextEditingValue(
      controller.value.copyWith(selection: const TextSelection.collapsed(offset: 2)),
      SelectionChangedCause.keyboard,
    );
    await tester.pump();
    expect(editable(tester).widget.showSelectionHandles, isFalse);
  }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));

  testWidgets('meniul copiere / lipire (Android): pastila de 44, la 8 px de margini, se derulează pe 320 px', (
    tester,
  ) async {
    tester.view.physicalSize = smallScreen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpComposer(tester, 'Salut grupului de dimineață');
    await tester.longPressAt(tester.getTopLeft(find.byType(EditableText)) + const Offset(20, 10));
    await tester.pumpAndSettle();

    final pill = find.descendant(of: find.byType(ChatContextMenu), matching: find.byType(SingleChildScrollView));
    expect(pill, findsOneWidget);
    final rect = tester.getRect(pill);
    expect(rect.height, AppSizes.minTouchTarget);
    expect(rect.left, greaterThanOrEqualTo(8));
    expect(rect.right, lessThanOrEqualTo(smallScreen.width - 8));
    expect(rect.bottom, lessThanOrEqualTo(tester.getRect(find.byType(EditableText)).top), reason: 'deasupra rândului');
    expect(find.text('Copiați'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

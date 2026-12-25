import 'dart:ui' show CheckedState, SemanticsAction, Tristate;

import 'package:flutter/semantics.dart' show DebugSemanticsDumpOrder, SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/theme/theme.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

/// Montează [child] cu localizare ro și paleta cerută, într-o coloană de lățime [width].
Widget _host(
  Widget child, {
  AppPalette palette = AppPalette.light,
  bool disableAnimations = false,
  double width = 350,
}) {
  return MaterialApp(
    locale: const Locale('ro'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, _) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: disableAnimations),
      child: AppPaletteScope(
        palette: palette,
        child: DefaultTextStyle(
          style: AppTypography.body,
          child: Center(child: SizedBox(width: width, child: child)),
        ),
      ),
    ),
  );
}

/// Culoarea de fundal a primului `Container` din [of] (`color` sau `decoration.color`).
Color? _background(WidgetTester tester, Finder of) {
  final container = tester
      .widgetList<Container>(find.descendant(of: of, matching: find.byType(Container)))
      .first;
  return container.color ?? (container.decoration as BoxDecoration?)?.color;
}

Finder _inside(Finder of, Type type) => find.descendant(of: of, matching: find.byType(type));

void main() {
  group('PrimaryButton', () {
    testWidgets('pe deschis e ink, pe închis devine volt', (tester) async {
      await tester.pumpWidget(_host(PrimaryButton(label: 'Continuă', onPressed: () {})));
      expect(_background(tester, find.byType(PrimaryButton)), AppColors.ink);

      await tester.pumpWidget(
        _host(PrimaryButton(label: 'Continuă', onPressed: () {}), palette: AppPalette.dark),
      );
      expect(_background(tester, find.byType(PrimaryButton)), AppColors.volt);
    });

    testWidgets('are înălțimea 56 și apelează onPressed', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(PrimaryButton(label: 'Continuă', onPressed: () => taps++)));
      expect(tester.getSize(find.byType(PrimaryButton)).height, 56);
      await tester.tap(find.text('Continuă'));
      expect(taps, 1);
    });
  });

  group('Starea dezactivată: opacitate 40% și anunțată ca dezactivată', () {
    final disabled = <String, Widget>{
      'PrimaryButton': const PrimaryButton(label: 'Continuă', onPressed: null),
      'SecondaryButton': const SecondaryButton(label: 'Înlocuiește', onPressed: null),
      'CompactButton': const CompactButton(label: 'Confirmă', onPressed: null),
      'GhostLink': const GhostLink(label: 'Am deja cont', onPressed: null),
      'AppIconButton': const AppIconButton(
        icon: AppIcons.bookmark,
        semanticLabel: 'Favorit',
        onPressed: null,
      ),
      'AppChip': const AppChip(label: 'Aparat ocupat', selected: false, onTap: null),
      'ChoiceCard.numbered': const ChoiceCard.numbered(
        index: '01',
        title: 'Slăbesc',
        subtitle: 'Ard grăsime, păstrez mușchii',
        selected: false,
        onTap: null,
      ),
      'ChoiceCard.radio': const ChoiceCard.radio(
        title: 'Fluturări la scripete',
        subtitle: 'Scripete cu cablu',
        selected: true,
        onTap: null,
      ),
      'DayToggleRow': DayToggleRow(selected: List.filled(7, false), onChanged: null),
      'AppStepper.inline': const AppStepper.inline(
        valueText: '10 rep.',
        decrementLabel: 'Mai puține repetări',
        incrementLabel: 'Mai multe repetări',
        onDecrement: null,
        onIncrement: null,
      ),
      'AppStepper.card': const AppStepper.card(
        label: 'Repetări',
        valueText: '10',
        decrementLabel: 'Mai puține repetări',
        incrementLabel: 'Mai multe repetări',
        onDecrement: null,
        onIncrement: null,
      ),
      'ToggleSwitch': const ToggleSwitch(
        value: true,
        onChanged: null,
        semanticLabel: 'Reminder lunar',
      ),
      'SegmentedControl': const SegmentedControl<int>(
        options: [
          SegmentedOption(value: 0, label: 'Deloc'),
          SegmentedOption(value: 1, label: 'Puțin'),
        ],
        value: 0,
        onChanged: null,
      ),
      'ActivityCard': const ActivityCard(
        initials: 'MP',
        title: 'Mara a terminat',
        subtitle: '6 exerciții',
        actionLabel: 'Bravo · 12',
        onAction: null,
      ),
    };

    for (final MapEntry(key: name, value: widget) in disabled.entries) {
      testWidgets(name, (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(widget));
        final nodes = find.semantics
            .byPredicate((node) => node.flagsCollection.isEnabled != Tristate.none)
            .evaluate()
            .toList();
        expect(nodes, isNotEmpty, reason: 'are stare de activare în Semantics');
        for (final node in nodes) {
          expect(node.flagsCollection.isEnabled, Tristate.isFalse, reason: node.toString());
        }
        expect(
          find.byWidgetPredicate((w) => w is Opacity && w.opacity == AppOpacity.disabled),
          findsWidgets,
        );
        // Apăsat: nicio schimbare vizuală.
        final gesture = await tester.startGesture(tester.getCenter(find.byWidget(widget)));
        await tester.pump();
        expect(find.byWidgetPredicate((w) => w is AnimatedOpacity && w.opacity < 1), findsNothing);
        await gesture.up();
        handle.dispose();
      });
    }
  });

  group('Starea apăsată', () {
    double opacity(WidgetTester tester, Finder of) =>
        tester.widget<AnimatedOpacity>(_inside(of, AnimatedOpacity).first).opacity;
    double scale(WidgetTester tester, Finder of) =>
        tester.widget<AnimatedScale>(_inside(of, AnimatedScale).first).scale;

    testWidgets('butonul primar: opacitate 85% și scalare 0.98, vizibile cel puțin 100 ms', (
      tester,
    ) async {
      final button = find.byType(PrimaryButton);
      await tester.pumpWidget(_host(PrimaryButton(label: 'Continuă', onPressed: () {})));
      expect(opacity(tester, button), 1);
      expect(scale(tester, button), 1);

      // Atingere scurtă: apăsarea și ridicarea vin în același cadru.
      await tester.tap(button);
      await tester.pump();
      expect(opacity(tester, button), AppOpacity.pressed);
      expect(scale(tester, button), AppMotion.pressScale);
      await tester.pump(const Duration(milliseconds: 60));
      expect(opacity(tester, button), AppOpacity.pressed);
      await tester.pump(const Duration(milliseconds: 50));
      expect(opacity(tester, button), 1);
      expect(scale(tester, button), 1);
    });

    testWidgets('ținut apăsat rămâne apăsat până la ridicare', (tester) async {
      final button = find.byType(PrimaryButton);
      await tester.pumpWidget(_host(PrimaryButton(label: 'Continuă', onPressed: () {})));
      final gesture = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(milliseconds: 400));
      expect(opacity(tester, button), AppOpacity.pressed);
      await gesture.up();
      await tester.pump();
      expect(opacity(tester, button), 1);
    });

    testWidgets('cu „Reduce Motion”: doar opacitate, fără scalare și fără tranziție', (
      tester,
    ) async {
      final button = find.byType(PrimaryButton);
      await tester.pumpWidget(
        _host(PrimaryButton(label: 'Continuă', onPressed: () {}), disableAnimations: true),
      );
      await tester.tap(button);
      await tester.pump();
      expect(opacity(tester, button), AppOpacity.pressed);
      expect(scale(tester, button), 1);
      expect(
        tester.widget<AnimatedOpacity>(_inside(button, AnimatedOpacity).first).duration,
        Duration.zero,
      );
      await tester.pump(AppMotion.press);
    });

    for (final (name, palette, pressed) in [
      ('deschis', AppPalette.light, AppColors.pressed),
      ('închis', AppPalette.dark, AppColors.darkPressed),
    ]) {
      testWidgets('rândul și cardul apăsate pe fundal $name își schimbă fundalul', (tester) async {
        await tester.pumpWidget(
          _host(
            Column(
              children: [
                ListCard(children: [ListRow(title: 'Presă piept', onTap: () {})]),
                const SizedBox(height: 8),
                ChoiceCard.numbered(
                  index: '01',
                  title: 'Slăbesc',
                  subtitle: 'Ard grăsime',
                  selected: false,
                  onTap: () {},
                ),
              ],
            ),
            palette: palette,
          ),
        );
        for (final target in [find.byType(ListRow), find.byType(ChoiceCard)]) {
          final before = _background(tester, target);
          final gesture = await tester.startGesture(tester.getCenter(target));
          await tester.pump();
          expect(_background(tester, target), pressed);
          await gesture.up();
          await tester.pump(AppMotion.press);
          expect(_background(tester, target), before);
        }
      });
    }

    testWidgets('chip: neselectat → fundal, selectat → opacitate', (tester) async {
      await tester.pumpWidget(
        _host(
          Wrap(
            children: [
              AppChip(label: 'Aparat ocupat', selected: false, onTap: () {}),
              AppChip(label: 'Nu-mi place', selected: true, onTap: () {}),
            ],
          ),
        ),
      );
      final idle = find.widgetWithText(AppChip, 'Aparat ocupat');
      final selected = find.widgetWithText(AppChip, 'Nu-mi place');
      await tester.tap(idle);
      await tester.tap(selected);
      await tester.pump();
      expect(_background(tester, idle), AppColors.pressed);
      expect(opacity(tester, idle), 1);
      expect(_background(tester, selected), AppColors.ink);
      expect(opacity(tester, selected), AppOpacity.pressed);
      await tester.pump(AppMotion.press);
    });
  });

  testWidgets('„Am terminat seria” vibrează ușor; butoanele obișnuite nu', (tester) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      call,
    ) async {
      if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(
      _host(
        Column(
          children: [
            PrimaryButton.centered(
              label: 'Am terminat seria',
              icon: AppIcons.check,
              haptic: true,
              onPressed: () {},
            ),
            PrimaryButton(label: 'Continuă', onPressed: () {}),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Continuă'));
    expect(haptics, isEmpty);
    await tester.tap(find.text('Am terminat seria'));
    expect(haptics, ['HapticFeedbackType.lightImpact']);
    await tester.pump(AppMotion.press);
  });

  test('etichetele accesibile ale stepper-ului sunt în ARB, în ambele limbi', () {
    final ro = lookupAppLocalizations(const Locale('ro'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(ro.weightIncreaseFor('Presă piept'), 'Crește greutatea la Presă piept');
    expect(ro.weightDecreaseFor('Presă piept'), 'Scade greutatea la Presă piept');
    expect(ro.repsIncreaseFor('Presă piept'), 'Mai multe repetări la Presă piept');
    expect(ro.repsDecreaseFor('Presă piept'), 'Mai puține repetări la Presă piept');
    expect(en.weightIncreaseFor('Chest press'), 'Increase weight for Chest press');
    expect(en.repsDecreaseFor('Chest press'), 'Fewer reps for Chest press');
  });

  group('Locul de minim 44×44 și zona de atingere de 48×48', () {
    testWidgets('butonul înapoi are etichetă accesibilă și 44×44', (tester) async {
      await tester.pumpWidget(_host(Center(child: AppBackButton(onPressed: () {}))));
      expect(find.bySemanticsLabel('Înapoi'), findsOneWidget);
      expect(tester.getSize(find.byType(AppBackButton)), const Size(44, 44));
    });

    testWidgets('butonul de 36 (calendar) ocupă 44×44, cu vizualul centrat, iar zona are 48×48', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          Center(
            child: AppIconButton(
              icon: AppIcons.chevronLeft,
              semanticLabel: 'Luna anterioară',
              variant: AppIconButtonVariant.ghostOutlined,
              size: 36,
              onPressed: () => taps++,
            ),
          ),
        ),
      );
      final zone = tester.getRect(find.byType(AppIconButton));
      final visual = tester.getRect(_inside(find.byType(AppIconButton), Container).first);
      expect(zone.size, const Size(44, 44));
      expect(visual.size, const Size(36, 36));
      expect(visual.center, zone.center);
      // Zona de 48 trece cu 2 px peste locul de 44.
      final touch = zone.inflate(2);
      await tester.tapAt(touch.topLeft + const Offset(0.5, 0.5));
      await tester.tapAt(touch.bottomRight - const Offset(0.5, 0.5));
      expect(taps, 2);
      await tester.tapAt(touch.centerLeft - const Offset(1, 0));
      expect(taps, 2);
      await tester.pump(AppMotion.press);
    });

    testWidgets('chip-ul de 32 ocupă 44 pe înălțime', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          Center(
            child: AppChip(
              label: 'Nu știu încă',
              size: AppChipSize.small,
              role: AppChipRole.toggle,
              selected: false,
              onTap: () => taps++,
            ),
          ),
        ),
      );
      final zone = tester.getRect(find.byType(AppChip));
      final visual = tester.getRect(_inside(find.byType(AppChip), Container).first);
      expect(zone.height, 44);
      expect(zone.width, greaterThanOrEqualTo(44));
      expect(visual.height, 32);
      await tester.tapAt(Offset(zone.center.dx, zone.top + 1));
      expect(taps, 1);
      await tester.pump(AppMotion.press);
    });

    testWidgets('ToggleSwitch: 52×32 vizual, 52×44 zonă; comută și expune starea', (tester) async {
      var value = false;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => Center(
              child: ToggleSwitch(
                value: value,
                semanticLabel: 'Reminder lunar',
                onChanged: (v) => setState(() => value = v),
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(ToggleSwitch)), const Size(52, 44));
      expect(
        tester.getSize(_inside(find.byType(ToggleSwitch), AnimatedContainer)),
        const Size(52, 32),
      );
      await tester.tap(find.byType(ToggleSwitch));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      final semantics = tester.getSemantics(find.bySemanticsLabel('Reminder lunar'));
      expect(semantics.flagsCollection.isToggled, Tristate.isTrue);
    });

    testWidgets('stepper inline: zonele de 44 includ marginea, butoanele rămân la 4 px', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          AppStepper.inline(
            valueText: '10 rep.',
            decrementLabel: 'Mai puține repetări',
            incrementLabel: 'Mai multe repetări',
            onDecrement: () {},
            onIncrement: () {},
          ),
        ),
      );
      final stepper = tester.getRect(find.byType(AppStepper));
      expect(stepper.height, 44);
      final targets = _inside(find.byType(AppStepper), MinTouchTarget);
      expect(tester.getRect(targets.first), Rect.fromLTWH(stepper.left, stepper.top, 44, 44));
      expect(tester.getRect(targets.last), Rect.fromLTWH(stepper.right - 44, stepper.top, 44, 44));
      expect(
        tester.getRect(_inside(targets.first, Container).first),
        Rect.fromLTWH(stepper.left + 4, stepper.top + 4, 36, 36),
      );
      expect(
        tester.getRect(_inside(targets.last, Container).first),
        Rect.fromLTWH(stepper.right - 40, stepper.top + 4, 36, 36),
      );
    });

    testWidgets('zilele: poziții ca în design, zone egale care acoperă și golurile', (
      tester,
    ) async {
      const width = 342.0; // 390 − 2 × 24
      const day = (width - 6 * 6) / 7;
      final days = List.filled(7, false);
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) =>
                DayToggleRow(selected: days, onChanged: (i, v) => setState(() => days[i] = v)),
          ),
          width: width,
        ),
      );
      final row = tester.getRect(find.byType(DayToggleRow));
      for (var i = 0; i < 7; i++) {
        final toggle = find.byType(DayToggle).at(i);
        final zone = tester.getRect(toggle);
        expect(zone.width, closeTo(width / 7, 0.01));
        expect(zone.width, greaterThanOrEqualTo(44));
        final visual = tester.getRect(_inside(toggle, Container).first);
        expect(visual.left - row.left, closeTo(i * (day + 6), 0.01));
        expect(visual.width, closeTo(day, 0.01));
        expect(visual.height, 64);
      }
      // În golul dintre luni și marți, mai aproape de luni.
      await tester.tapAt(Offset(row.left + day + 1, row.center.dy));
      await tester.pump();
      expect(days, [true, false, false, false, false, false, false]);
      await tester.tap(find.bySemanticsLabel('Marți'));
      await tester.pump();
      expect(days[1], isTrue);
      await tester.pump(AppMotion.press);
    });

    testWidgets('SegmentedControl: zona acoperă tot track-ul, pastila rămâne ca în design', (
      tester,
    ) async {
      String? picked;
      var actions = 0;
      await tester.pumpWidget(
        _host(
          SegmentedControl<String>(
            value: 'gym',
            onChanged: (v) => picked = v,
            options: [
              const SegmentedOption(value: 'gym', label: 'Sală'),
              const SegmentedOption(value: 'home', label: 'Acasă'),
              SegmentedOption.action(label: '+ Profil nou', onAction: () => actions++),
            ],
          ),
        ),
      );
      final track = tester.getRect(find.byType(SegmentedControl<String>));
      expect(track.height, 44);
      final segment = (track.width - 6) / 3;
      final pill = tester.getRect(
        find.ancestor(of: find.text('Sală'), matching: find.byType(Container)).first,
      );
      expect(pill.left - track.left, closeTo(3, 0.01));
      expect(pill.top - track.top, 3);
      expect(pill.width, closeTo(segment, 0.01));
      expect(pill.height, 38);

      await tester.tap(find.text('Acasă'));
      expect(picked, 'home');
      // Pe marginea de 3 px a track-ului, sub al doilea segment.
      picked = null;
      await tester.tapAt(Offset(track.left + 3 + segment * 1.5, track.top + 1));
      expect(picked, 'home');
      await tester.tap(find.text('+ Profil nou'));
      expect(actions, 1);
      await tester.pump(AppMotion.press);
    });

    testWidgets('butonul play/pauză rămâne de 44 când playerul e mai îngust de 350', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const ExercisePlayer(
            animation: ShoulderPressMannequin(),
            index: '05',
            title: 'Împins umeri',
            dose: '3 × 10',
            semanticLabel: 'Manechin în buclă',
          ),
          width: 300,
          disableAnimations: true,
        ),
      );
      const scale = 300 / 350;
      final player = tester.getRect(find.byType(ExercisePlayer));
      final target = _inside(find.byType(ExercisePlayer), MinTouchTarget);
      expect(tester.getSize(target), const Size(44, 44));
      final visual = tester.getRect(_inside(target, Container).first);
      expect(visual.width, closeTo(44 * scale, 0.01));
      expect(visual.left - player.left, closeTo(12 * scale, 0.01));
      expect(player.bottom - visual.bottom, closeTo(12 * scale, 0.01));
    });
  });

  testWidgets('ChoiceCard selectat are contur 2 px și e marcat bifat', (tester) async {
    await tester.pumpWidget(
      _host(
        ChoiceCard.numbered(
          index: '02',
          title: 'Prind forță',
          subtitle: 'Ridic mai mult, lună de lună',
          selected: true,
          onTap: () {},
        ),
      ),
    );
    expect(tester.getSize(find.byType(ChoiceCard)).height, 58);
    final container = tester
        .widgetList<Container>(_inside(find.byType(ChoiceCard), Container))
        .first;
    final border = (container.decoration! as BoxDecoration).border! as Border;
    expect(border.top.width, 2);
    expect(border.top.color, AppColors.ink);
    final semantics = tester.getSemantics(find.bySemanticsLabel(RegExp('Prind forță')));
    expect(semantics.flagsCollection.isChecked, CheckedState.isTrue);
  });

  group('DayToggleRow sub 360 px (Zile320.dc.html)', () {
    Future<void> pumpOn(WidgetTester tester, double screen, List<bool> days) async {
      tester.view.physicalSize = Size(screen * 3, 640 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) =>
                DayToggleRow(selected: days, onChanged: (i, v) => setState(() => days[i] = v)),
          ),
          width: screen - 40,
        ),
      );
    }

    testWidgets('pe 320: 4 + 3 pe aceleași coloane, 52 înălțime, ziua și punctul pe un rând, zone ≥ 48', (
      tester,
    ) async {
      final days = [true, false, true, false, true, false, false];
      await pumpOn(tester, 320, days);
      const width = 280.0;
      const column = (width - 3 * 8) / 4;
      final row = tester.getRect(find.byType(DayToggleRow));
      expect(row.width, width);
      final visuals = [
        for (var i = 0; i < 7; i++) tester.getRect(_inside(find.byType(DayToggle).at(i), Container).first),
      ];
      for (var i = 0; i < 7; i++) {
        final (line, col) = (i ~/ 4, i % 4);
        expect(visuals[i].left - row.left, closeTo(col * (column + 8), 0.01), reason: 'ziua $i');
        expect(visuals[i].top - row.top, closeTo(line * (52 + 8), 0.01), reason: 'ziua $i');
        expect(visuals[i].width, closeTo(column, 0.01));
        expect(visuals[i].height, 52);
        final zone = tester.getRect(find.byType(DayToggle).at(i));
        expect(zone.width, greaterThanOrEqualTo(48));
        expect(zone.height, greaterThanOrEqualTo(48));
      }
      // Ziua și punctul pe același rând.
      final label = tester.getCenter(find.text('Lu'));
      final dot = find.descendant(
        of: find.byType(DayToggle).first,
        matching: find.byWidgetPredicate((w) => w is Container && w.constraints?.maxWidth == 6),
      );
      expect(tester.getCenter(dot).dy, closeTo(label.dy, 1));
      expect(tester.getCenter(dot).dx, greaterThan(label.dx));
      expect(row.height, closeTo(52 * 2 + 8, 0.01));

      await tester.tap(find.bySemanticsLabel('Duminică'));
      await tester.pump();
      expect(days[6], isTrue);
    });

    testWidgets('de la 360 în sus rămâne rândul de 7, cu ziua deasupra punctului', (tester) async {
      await pumpOn(tester, 360, List.filled(7, false));
      final row = tester.getRect(find.byType(DayToggleRow));
      final first = tester.getRect(_inside(find.byType(DayToggle).first, Container).first);
      final last = tester.getRect(_inside(find.byType(DayToggle).last, Container).first);
      expect(first.top, last.top);
      expect(first.height, 64);
      expect(row.height, 64);
    });

    for (final scale in [1.3, 2.0]) {
      testWidgets('cu textul mărit ($scale×) eticheta și punctul încap în zi', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpOn(tester, 320, List.filled(7, true));
        expect(tester.takeException(), isNull);
        for (var i = 0; i < 7; i++) {
          final visual = tester.getRect(_inside(find.byType(DayToggle).at(i), Container).first);
          final label = tester.getRect(find.descendant(of: find.byType(DayToggle).at(i), matching: find.byType(Text)));
          expect(visual.height, greaterThanOrEqualTo(52));
          expect(visual.top <= label.top && label.bottom <= visual.bottom, isTrue, reason: 'ziua $i');
          expect(visual.left <= label.left && label.right <= visual.right, isTrue, reason: 'ziua $i');
        }
      });
    }
  });

  testWidgets('DayToggleRow: ziua se comută după eticheta completă', (tester) async {
    final days = [true, false, true, false, true, false, false];
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) =>
              DayToggleRow(selected: days, onChanged: (i, v) => setState(() => days[i] = v)),
        ),
      ),
    );
    expect(find.text('Lu'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Marți'));
    await tester.pump();
    expect(days[1], isTrue);
  });

  testWidgets('AppStepper: butoanele + / − și starea dezactivată', (tester) async {
    var value = 10;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => AppStepper.inline(
            valueText: '$value rep.',
            decrementLabel: 'Mai puține repetări',
            incrementLabel: 'Mai multe repetări',
            onDecrement: value <= 9 ? null : () => setState(() => value--),
            onIncrement: () => setState(() => value++),
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Mai multe repetări'));
    await tester.pump();
    expect(find.text('11 rep.'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Mai puține repetări'));
    await tester.tap(find.bySemanticsLabel('Mai puține repetări'));
    await tester.pump();
    expect(value, 9);
    await tester.tap(find.bySemanticsLabel('Mai puține repetări'));
    await tester.pump();
    expect(value, 9, reason: 'butonul e dezactivat la minim');
  });

  testWidgets('AppTabBar marchează tabul activ', (tester) async {
    AppTab? selected;
    await tester.pumpWidget(
      _host(AppTabBar(current: AppTab.today, onSelected: (t) => selected = t)),
    );
    final today = tester.getSemantics(find.bySemanticsLabel('Azi'));
    expect(today.flagsCollection.isSelected, Tristate.isTrue);
    await tester.tap(find.bySemanticsLabel('Progres'));
    expect(selected, AppTab.progress);
  });

  group('ExercisePlayer', () {
    Widget player({bool reduceMotion = false}) => _host(
      const ExercisePlayer(
        animation: ShoulderPressMannequin(),
        index: '05',
        title: 'Împins umeri',
        dose: '3 × 10',
        semanticLabel: 'Manechin în buclă',
      ),
      disableAnimations: reduceMotion,
    );

    testWidgets('rulează în buclă și se poate opri', (tester) async {
      await tester.pumpWidget(player());
      expect(find.bySemanticsLabel('Oprește animația'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.bySemanticsLabel('Oprește animația'));
      await tester.pump(AppMotion.press);
      expect(find.bySemanticsLabel('Pornește animația'), findsOneWidget);
      // Oprit: nu mai sunt cadre programate.
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('cu „Reduce Motion” pornește oprit', (tester) async {
      await tester.pumpWidget(player(reduceMotion: true));
      expect(find.bySemanticsLabel('Pornește animația'), findsOneWidget);
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(find.bySemanticsLabel('Manechin în buclă'), findsOneWidget);
    });

    testWidgets('păstrează proporția scenei 350×380', (tester) async {
      await tester.pumpWidget(player(reduceMotion: true));
      final size = tester.getSize(find.byType(ExercisePlayer));
      expect(size.width, 350);
      expect(size.height, closeTo(380, 0.01));
    });
  });

  testWidgets('BeforeAfterSlider se mișcă la drag și din Semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        const BeforeAfterSlider(
          before: SizedBox.expand(),
          after: SizedBox.expand(),
          beforeLabel: '1 octombrie',
          afterLabel: '1 decembrie',
          semanticLabel: 'Comparator',
        ),
      ),
    );
    final node = tester.getSemantics(find.bySemanticsLabel('Comparator'));
    expect(node.value, '50%');
    final rect = tester.getRect(find.byType(BeforeAfterSlider));
    await tester.dragFrom(rect.center, Offset(rect.width * 0.25, 0));
    await tester.pump();
    expect(tester.getSemantics(find.bySemanticsLabel('Comparator')).value, '75%');
    tester.semantics.performAction(find.semantics.byLabel('Comparator'), SemanticsAction.decrease);
    await tester.pump();
    expect(tester.getSemantics(find.bySemanticsLabel('Comparator')).value, '70%');
    handle.dispose();
  });

  group('Cititorul de ecran (Etapa 8, pasul 8C)', () {
    testWidgets('un buton care își ascunde copiii păstrează dublul tap (TalkBack / VoiceOver)', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      var holds = 0;
      await tester.pumpWidget(
        _host(
          Pressable(
            semanticLabel: 'Înapoi',
            excludeChildSemantics: true,
            onTap: () => taps++,
            onLongPress: () => holds++,
            child: const SizedBox(width: 24, height: 24),
          ),
        ),
      );
      tester.semantics.tap(find.semantics.byLabel('Înapoi'));
      tester.semantics.longPress(find.semantics.byLabel('Înapoi'));
      expect((taps, holds), (1, 1));
      handle.dispose();
    });

    testWidgets('pasul din Ghidat: eticheta și valoarea împreună, apoi butoanele lui', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          Row(
            children: [
              Expanded(
                child: AppStepper.card(
                  label: 'Greutate',
                  valueText: '20',
                  unit: 'kg',
                  decrementLabel: 'Scade greutatea',
                  incrementLabel: 'Crește greutatea',
                  onDecrement: () {},
                  onIncrement: () {},
                ),
              ),
              Expanded(
                child: AppStepper.card(
                  label: 'Repetări',
                  valueText: '10',
                  decrementLabel: 'Mai puține repetări',
                  incrementLabel: 'Mai multe repetări',
                  onDecrement: () {},
                  onIncrement: () {},
                ),
              ),
            ],
          ),
        ),
      );
      final weight = tester.getSemantics(find.bySemanticsLabel('Greutate'));
      expect(weight.value, '20 kg');
      expect(weight.flagsCollection.isLiveRegion, isTrue);
      expect(find.bySemanticsLabel('Repetări'), findsOneWidget);
      final order = <String>[];
      void visit(SemanticsNode node) {
        if (node.label.isNotEmpty) order.add(node.label);
        node.debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder).forEach(visit);
      }

      visit(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
      expect(order, [
        'Greutate',
        'Scade greutatea',
        'Crește greutatea',
        'Repetări',
        'Mai puține repetări',
        'Mai multe repetări',
      ]);
      handle.dispose();
    });

    testWidgets('eticheta de secțiune: titlu, cu literele ei; ascunsă când grupul o are deja', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const Column(
            children: [
              SectionLabel('Cont'),
              SectionLabel('Timp pe antrenament', semantics: false),
            ],
          ),
        ),
      );
      expect(find.text('CONT'), findsOneWidget);
      expect(tester.getSemantics(find.bySemanticsLabel('Cont')).flagsCollection.isHeader, isTrue);
      expect(find.bySemanticsLabel(RegExp('antrenament', caseSensitive: false)), findsNothing);
      handle.dispose();
    });

    testWidgets('mesajul tău din chat se citește cu „Tu”, fără nume pe ecran', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const ChatBubble.outgoing(text: 'Vin și eu', time: '08:24', author: 'Tu')));
      expect(find.text('Tu'), findsNothing);
      expect(find.bySemanticsLabel(RegExp(r'^Tu\nVin și eu\n08:24$')), findsOneWidget);
      handle.dispose();
    });
  });

  group('Zona de atingere de 48 (Etapa 9)', () {
    /// [child] sus în stânga, sub un [TouchZoneScope] (ca în aplicație) dacă [scope].
    Widget zoneHost(Widget child, {bool scope = true}) {
      final content = Align(alignment: Alignment.topLeft, child: child);
      return _host(SizedBox(height: 400, child: scope ? TouchZoneScope(child: content) : content));
    }

    Widget button(String label, VoidCallback onTap, {Alignment zone = Alignment.center}) => AppIconButton(
      icon: AppIcons.plus,
      semanticLabel: label,
      onPressed: onTap,
      touchZoneAlignment: zone,
    );

    testWidgets('banda de 2 px sub un rând de 44 ajunge la buton prin TouchZoneScope', (tester) async {
      for (final scope in [true, false]) {
        var taps = 0;
        await tester.pumpWidget(
          zoneHost(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 44, child: Row(children: [button('Adaugă', () => taps++)])),
                const SizedBox(height: 20, width: 100, child: Text('sub rând')),
              ],
            ),
            scope: scope,
          ),
        );
        final layout = tester.getRect(find.byType(AppIconButton));
        expect(layout.size, const Size(44, 44));
        await tester.tapAt(layout.bottomCenter + const Offset(0, 1.5));
        await tester.pump(AppMotion.press);
        expect(taps, scope ? 1 : 0, reason: 'cu TouchZoneScope: $scope');
        await tester.tapAt(layout.bottomCenter + const Offset(0, 2.5));
        await tester.pump(AppMotion.press);
        expect(taps, scope ? 1 : 0, reason: 'în afara zonei de 48');
      }
    });

    testWidgets('între doi vecini lipiți câștigă cel atins direct', (tester) async {
      final taps = <String>[];
      await tester.pumpWidget(
        zoneHost(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [button('A', () => taps.add('A')), button('B', () => taps.add('B'))],
          ),
        ),
      );
      final a = tester.getRect(find.bySemanticsLabel('A'));
      // 1 px în B, dar în zona de 48 a lui A.
      await tester.tapAt(Offset(a.right - 2 + 1, a.center.dy));
      await tester.pump(AppMotion.press);
      expect(taps, ['B']);
    });

    testWidgets('butonul dintr-un card apăsabil câștigă în banda lui, în fața cardului', (tester) async {
      final taps = <String>[];
      await tester.pumpWidget(
        zoneHost(
          Pressable(
            onTap: () => taps.add('card'),
            child: Container(
              width: 200,
              padding: const EdgeInsets.all(20),
              alignment: Alignment.centerLeft,
              child: SizedBox(height: 44, child: Row(children: [button('Buton', () => taps.add('buton'))])),
            ),
          ),
        ),
      );
      final b = tester.getRect(find.byType(AppIconButton));
      await tester.tapAt(b.topCenter - const Offset(0, 1.5));
      await tester.pump(AppMotion.press);
      await tester.tapAt(b.topCenter - const Offset(0, 4));
      await tester.pump(AppMotion.press);
      expect(taps, ['buton', 'card']);
    });

    testWidgets('marginea unei liste taie zona: deasupra listei, atingerea nu ajunge la primul rând', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        zoneHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 30, width: 100, child: Text('antet')),
              SizedBox(
                width: 200,
                height: 120,
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    Row(children: [button('Primul', () => taps++)]),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      final b = tester.getRect(find.byType(AppIconButton));
      await tester.tapAt(b.topCenter - const Offset(0, 1.5));
      await tester.pump(AppMotion.press);
      expect(taps, 0);
      await tester.tapAt(b.bottomCenter + const Offset(0, 1.5));
      await tester.pump(AppMotion.press);
      expect(taps, 1);
    });

    testWidgets('nodul citit de TalkBack / VoiceOver are zona întreagă, inclusiv cu zona aliniată', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        zoneHost(
          SizedBox(
            width: 88,
            height: 44,
            child: Stack(
              children: [
                Positioned(left: 0, top: 0, child: button('Înapoi', () {}, zone: Alignment.centerRight)),
                Positioned(left: 44, top: 0, child: button('Înainte', () {}, zone: Alignment.centerLeft)),
              ],
            ),
          ),
        ),
      );
      final back = tester.getSemantics(find.bySemanticsLabel('Înapoi')).rect;
      final next = tester.getSemantics(find.bySemanticsLabel('Înainte')).rect;
      expect(back.size, const Size(48, 48));
      expect(next.size, const Size(48, 48));
      // Zonele cresc spre exterior: cea din stânga spre stânga, cea din dreapta spre dreapta.
      final backBox = tester.getRect(find.byType(AppIconButton).first);
      final nextBox = tester.getRect(find.byType(AppIconButton).last);
      // Dreptunghiurile sunt în coordonatele fiecărui buton.
      expect(back.right, moreOrLessEquals(backBox.width, epsilon: 0.01));
      expect(next.left, moreOrLessEquals(0, epsilon: 0.01));
      expect(nextBox.left - backBox.right, 0);
      handle.dispose();
    });

    testWidgets('butoanele − / + din antrenament: 48×44 pe ecran, zona și nodul 48×48', (tester) async {
      final handle = tester.ensureSemantics();
      var plus = 0;
      await tester.pumpWidget(
        zoneHost(
          AppStepper.card(
            label: 'Greutate',
            valueText: '20',
            unit: 'kg',
            decrementLabel: 'Scade greutatea',
            incrementLabel: 'Crește greutatea',
            onDecrement: () {},
            onIncrement: () => plus++,
          ),
        ),
      );
      for (final label in ['Scade greutatea', 'Crește greutatea']) {
        final target = find.ancestor(of: find.bySemanticsLabel(label), matching: find.byType(MinTouchTarget)).first;
        final visual = find.descendant(of: target, matching: find.byType(Container)).first;
        expect(tester.getSize(visual), const Size(48, 44), reason: label);
        expect(tester.getSemantics(find.bySemanticsLabel(label)).rect.size, const Size(48, 48), reason: label);
      }
      final plusTarget = find.ancestor(
        of: find.bySemanticsLabel('Crește greutatea'),
        matching: find.byType(MinTouchTarget),
      );
      final plusBox = tester.getRect(find.descendant(of: plusTarget.first, matching: find.byType(Container)).first);
      await tester.tapAt(plusBox.topCenter - const Offset(0, 1.5));
      await tester.pump(AppMotion.press);
      await tester.tapAt(plusBox.bottomCenter + const Offset(0, 1.5));
      await tester.pump(AppMotion.press);
      expect(plus, 2);
      handle.dispose();
    });
  });
}

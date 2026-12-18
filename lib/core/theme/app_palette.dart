import 'package:flutter/widgets.dart';

import 'app_colors.dart';

/// Rolurile de culoare folosite de componente, pentru fundal deschis sau închis.
///
/// Majoritatea ecranelor sunt deschise. Zonele închise (Scanare, Antrenament ghidat,
/// cardul „Azi”, cardul din Plan) învelesc conținutul în `AppPaletteScope.dark`,
/// iar componentele își iau automat varianta închisă (ex. PrimaryButton devine `volt`).
///
/// Valorile pentru tema închisă vin din Ghidat/Scanare/ModelExercitiu acolo unde designul le are;
/// cele marcate „derivat” nu apar în design și sunt alese doar din tokenurile existente.
@immutable
class AppPalette {
  const AppPalette._({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.surfaceSubtle,
    required this.track,
    required this.line,
    required this.lineStrong,
    required this.lineSoft,
    required this.chipLine,
    required this.text,
    required this.text2,
    required this.text3,
    required this.progressTodo,
    required this.choiceIdle,
    required this.radioRing,
    required this.selectedFill,
    required this.onSelectedFill,
    required this.selectedMark,
    required this.segmentActive,
    required this.bodyBase,
    required this.pressedFill,
  });

  final bool isDark;

  /// Fundalul ecranului.
  final Color background;

  /// Carduri, butoane secundare, butoane icon.
  final Color surface;
  final Color surfaceSubtle;

  /// Fundalul controlului segmentat, chip-uri neutre.
  final Color track;

  /// Contur carduri, separatoare.
  final Color line;

  /// Contur butoane icon / înapoi, carduri de opțiuni neselectate.
  final Color lineStrong;

  /// Separatoare în interiorul cardurilor.
  final Color lineSoft;

  /// Contur chip-uri neselectate, switch oprit, butoanele stepper-ului închis.
  final Color chipLine;

  final Color text;
  final Color text2;
  final Color text3;

  /// Segmente încă neparcurse în barele de progres.
  final Color progressTodo;

  /// Fundal ChoiceCard neselectat.
  final Color choiceIdle;

  /// Contur bulină radio neselectată / serie care urmează.
  final Color radioRing;

  /// Fundal element selectat (chip, zi, timp) și textul de pe el.
  final Color selectedFill;
  final Color onSelectedFill;

  /// Punctul de pe o zi selectată (DayToggle).
  final Color selectedMark;

  /// Segmentul activ din SegmentedControl.
  final Color segmentActive;

  /// Mușchii nelucrați din BodyMap.
  final Color bodyBase;

  /// Fundalul rândurilor, cardurilor și butoanelor deschise cât timp sunt apăsate.
  final Color pressedFill;

  static const AppPalette light = AppPalette._(
    isDark: false,
    background: AppColors.bg,
    surface: AppColors.surface,
    surfaceSubtle: AppColors.surfaceSubtle,
    track: AppColors.track,
    line: AppColors.line,
    lineStrong: AppColors.lineStrong,
    lineSoft: AppColors.lineSoft,
    chipLine: AppColors.chipLine,
    text: AppColors.ink,
    text2: AppColors.ink2,
    text3: AppColors.ink3,
    progressTodo: AppColors.progressTrack,
    choiceIdle: AppColors.choiceIdle,
    radioRing: AppColors.radioRing,
    selectedFill: AppColors.ink,
    onSelectedFill: AppColors.bg,
    selectedMark: AppColors.volt,
    segmentActive: AppColors.surface,
    // derivat: designul are BodyMap doar pe fundal închis.
    bodyBase: AppColors.track,
    pressedFill: AppColors.pressed,
  );

  static const AppPalette dark = AppPalette._(
    isDark: true,
    background: AppColors.darkBg,
    surface: AppColors.darkSurface,
    surfaceSubtle: AppColors.darkSurface, // derivat
    track: AppColors.darkSurface, // derivat
    line: AppColors.darkLine,
    lineStrong: AppColors.darkLineMid,
    lineSoft: AppColors.darkLine,
    chipLine: AppColors.darkLineStrong,
    text: AppColors.onDark,
    text2: AppColors.onDark2,
    text3: AppColors.onDark3,
    progressTodo: AppColors.darkLineStrong,
    choiceIdle: AppColors.darkSurface, // derivat
    radioRing: AppColors.ink2,
    // Pe fundal închis, selecția activă e `volt` (DESIGN.md §1), cu text `ink`.
    selectedFill: AppColors.volt,
    onSelectedFill: AppColors.ink,
    selectedMark: AppColors.ink, // derivat
    segmentActive: AppColors.darkLineStrong, // derivat
    bodyBase: AppColors.darkLineStrong,
    pressedFill: AppColors.darkPressed,
  );

  /// Paleta din cel mai apropiat [AppPaletteScope]; implicit cea deschisă.
  static AppPalette of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppPaletteScope>()?.palette ?? light;
}

/// Setează paleta pentru un subarbore și culoarea implicită a textului.
class AppPaletteScope extends InheritedWidget {
  AppPaletteScope({super.key, required this.palette, required Widget child})
    : super(
        child: DefaultTextStyle.merge(
          style: TextStyle(color: palette.text),
          child: child,
        ),
      );

  /// Zonă închisă (ex. cardul „Azi”, ecranul Ghidat).
  AppPaletteScope.dark({Key? key, required Widget child})
    : this(key: key, palette: AppPalette.dark, child: child);

  /// Zonă deschisă (ex. bottom sheet peste un ecran închis).
  AppPaletteScope.light({Key? key, required Widget child})
    : this(key: key, palette: AppPalette.light, child: child);

  final AppPalette palette;

  @override
  bool updateShouldNotify(AppPaletteScope oldWidget) => palette != oldWidget.palette;
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => AppPalette.of(this);
}

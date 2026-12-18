import 'package:material_ui/material_ui.dart';

import '../core/theme/theme.dart';

/// Tema Material, doar ca să nu apară stiluri Material implicite (ripple, culori, umbre)
/// dacă vreun widget din framework o folosește. Componentele noastre nu depind de ea:
/// culorile vin din [AppColors] / [AppPalette], textul din [AppTypography].
ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.ink,
    onPrimary: AppColors.bg,
    secondary: AppColors.volt,
    onSecondary: AppColors.ink,
    surface: AppColors.bg,
    onSurface: AppColors.ink,
    error: AppColors.muscle,
    onError: AppColors.ink,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    fontFamily: AppFonts.text,
    splashFactory: NoSplash.splashFactory,
    splashColor: AppColors.transparent,
    highlightColor: AppColors.transparent,
    hoverColor: AppColors.transparent,
    focusColor: AppColors.transparent,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.ink,
      selectionColor: AppColors.volt,
      selectionHandleColor: AppColors.ink,
    ),
  );
}

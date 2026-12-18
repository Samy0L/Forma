import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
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
    // Aceeași tranziție pe iOS și Android (fără zoom-ul Material), cu gestul de întoarcere.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: AppPageTransitionsBuilder(),
        TargetPlatform.iOS: AppPageTransitionsBuilder(),
        TargetPlatform.windows: AppPageTransitionsBuilder(),
        TargetPlatform.macOS: AppPageTransitionsBuilder(),
        TargetPlatform.linux: AppPageTransitionsBuilder(),
        TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
      },
    ),
  );
}

/// Glisarea iOS între ecrane. Cu „Reduce Motion” ecranul apare direct, fără mișcare.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  static const _slide = CupertinoPageTransitionsBuilder();

  @override
  Duration get transitionDuration => _slide.transitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition => _delegated;

  static Widget? _delegated(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    bool allowSnapshotting,
    Widget? child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return _slide.delegatedTransition?.call(context, animation, secondaryAnimation, allowSnapshotting, child);
  }

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return _slide.buildTransitions(route, context, animation, secondaryAnimation, child);
  }
}

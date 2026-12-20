import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/theme/theme.dart';

double? _axis(List<FontVariation>? v, String axis) {
  for (final f in v ?? const <FontVariation>[]) {
    if (f.axis == axis) return f.value;
  }
  return null;
}

void main() {
  group('AppTypography', () {
    test('titlurile display folosesc Archivo condensat, wght 850', () {
      final s = AppTypography.displayScreen;
      expect(s.fontFamily, AppFonts.display);
      expect(s.fontSize, 38);
      expect(_axis(s.fontVariations, 'wght'), 850);
      expect(_axis(s.fontVariations, 'wdth'), 68);
      expect(s.height, 1);
    });

    test('cifrele sunt tabulare', () {
      expect(AppTypography.numberXL.fontFeatures, contains(const FontFeature.tabularFigures()));
      expect(AppTypography.numberS.fontFeatures, contains(const FontFeature.tabularFigures()));
    });

    test('line-height din CSS (px) e convertit în raport', () {
      expect(AppTypography.lead.fontSize, 16);
      expect(AppTypography.lead.height, closeTo(22 / 16, 1e-9));
      expect(AppTypography.lead.leadingDistribution, TextLeadingDistribution.even);
    });

    test('letter-spacing din em e convertit în px', () {
      expect(AppTypography.eyebrow.letterSpacing, closeTo(13 * 0.06, 1e-9));
    });

    test('withWeight schimbă și fontWeight, și axa wght, fără să piardă wdth', () {
      final s = AppTypography.numberS.withWeight(700);
      expect(s.fontWeight, const FontWeight(700));
      expect(_axis(s.fontVariations, 'wght'), 700);
      expect(_axis(s.fontVariations, 'wdth'), 80);
      expect(s.fontVariations!.where((v) => v.axis == 'wght'), hasLength(1));
    });
  });

  group('AppPalette', () {
    test('tema deschisă folosește tokenurile din DESIGN.md §1', () {
      expect(AppPalette.light.background, AppColors.bg);
      expect(AppPalette.light.text, AppColors.ink);
      expect(AppPalette.light.selectedFill, AppColors.ink);
    });

    test('pe închis, selecția activă e volt cu text ink', () {
      expect(AppPalette.dark.background, AppColors.darkBg);
      expect(AppPalette.dark.text, AppColors.onDark);
      expect(AppPalette.dark.selectedFill, AppColors.volt);
      expect(AppPalette.dark.onSelectedFill, AppColors.ink);
    });
  });

  test('danger (#B3261E): contrast de cel puțin 4,5:1 pe fundalurile deschise ale foilor', () {
    double contrast(Color a, Color b) {
      final (la, lb) = (a.computeLuminance(), b.computeLuminance());
      return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
    }

    expect(AppColors.danger, const Color(0xFFB3261E));
    for (final background in [AppColors.bg, AppColors.surface, AppColors.pressed]) {
      expect(contrast(AppColors.danger, background), greaterThanOrEqualTo(4.5), reason: '$background');
    }
  });
}

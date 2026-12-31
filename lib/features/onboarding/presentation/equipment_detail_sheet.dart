import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/equipment.dart';
import 'equipment_image.dart';
import 'onboarding_l10n.dart';

/// Foaia cu imaginea mare (AparatDetaliu.dc.html), deschisă din miniatura unui aparat.
///
/// Întoarce `true` la „Am acest aparat”, `false` la „Nu e acesta” și `null` dacă e închisă. Foaia nu
/// schimbă nimic singură: cine o deschide hotărăște ce înseamnă răspunsul.
Future<bool?> showEquipmentDetailSheet(BuildContext context, EquipmentType type) =>
    showAppBottomSheet<bool>(context: context, builder: (context) => EquipmentDetailSheet(type));

class EquipmentDetailSheet extends StatelessWidget {
  const EquipmentDetailSheet(this.type, {super.key});

  final EquipmentType type;

  /// Cât urcă foaia: în design, până la 44 de marginea de sus.
  static const double _top = 44;

  /// Sub această înălțime a foii (ecranele joase), imaginea și titlul se micșorează, ca „Cum îl
  /// recunoști” să se vadă fără derulare.
  static const double _compactBelow = 650;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    var height = media.size.height - math.max(_top, media.padding.top);
    final compact = height < _compactBelow;
    if (compact) height = media.size.height - media.padding.top - AppSpacing.s12;
    final name = type.variantName(l10n);
    return AppPaletteScope.light(
      child: Builder(
        builder: (context) {
          final p = context.palette;
          return Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: name,
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: p.background,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
              ),
              padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s10, AppSpacing.s20, 0),
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: AppSpacing.s20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(color: p.chipLine, borderRadius: AppRadii.circular(3)),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: AppIconButton(
                        icon: AppIcons.close,
                        semanticLabel: l10n.actionClose,
                        variant: AppIconButtonVariant.soft,
                        shape: AppIconButtonShape.circle,
                        iconSize: 16,
                        iconStrokeWidth: 2.2,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Expanded(
                      child: BottomScrollFade(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _BigImage(type, maxHeight: compact ? height * 0.32 : double.infinity),
                              const SizedBox(height: AppSpacing.s16),
                              Semantics(
                                header: true,
                                child: Text(
                                  name.toUpperCase(),
                                  style: (compact ? AppTypography.displaySheetCompact : AppTypography.displaySheet)
                                      .withColor(p.text),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              Text(type.placeDetail(l10n), style: AppTypography.inter(size: 14).withColor(p.text2)),
                              const SizedBox(height: AppSpacing.s14),
                              Text(
                                l10n.equipmentRecognizeTitle.toUpperCase(),
                                style: AppTypography.eyebrowSmall.withColor(p.text2),
                              ),
                              const SizedBox(height: AppSpacing.s6),
                              Text(type.recognize(l10n), style: AppTypography.body.withColor(p.text)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    _Actions(
                      no: l10n.equipmentNotThis,
                      yes: l10n.equipmentHaveThis,
                      onAnswer: (value) => Navigator.of(context).pop(value),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Imaginea pătrată, pe toată lățimea, rază 22. Cu [maxHeight] mai mic decât lățimea rămâne întreagă,
/// centrată. Fără imagine: iconița cu linii, mare, pe un card (decorativă: numele e dedesubt).
class _BigImage extends StatelessWidget {
  const _BigImage(this.type, {required this.maxHeight});

  final EquipmentType type;
  final double maxHeight;

  static const double _fallbackHeight = 160;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final fallback = Container(
      height: _fallbackHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.circular(AppRadii.heroLarge),
        border: Border.all(color: p.line),
      ),
      child: AppIcon(type.icon, size: 96, color: p.text),
    );
    final asset = type.imageAsset;
    final description = type.imageDescription(l10n);
    if (asset == null) return fallback;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth, maxHeight);
        return Image.asset(
          asset,
          height: side,
          excludeFromSemantics: true,
          // Descrierea doar cât se vede imaginea, nu și pe iconița de rezervă.
          frameBuilder: (context, child, frame, _) => Semantics(
            image: true,
            label: description == null ? null : l10n.equipmentImageAlt(type.variantName(l10n), description),
            child: Center(
              child: ClipRRect(
                borderRadius: AppRadii.circular(AppRadii.heroLarge),
                child: SizedBox.square(dimension: side, child: child),
              ),
            ),
          ),
          errorBuilder: (context, error, stack) => fallback,
        );
      },
    );
  }
}

/// „Nu e acesta” / „Am acest aparat”: 52 înălțime, alăturate dacă textele încap pe un rând, altfel
/// unul sub altul (ecrane înguste, text mărit), cu „Am acest aparat” primul.
class _Actions extends StatelessWidget {
  const _Actions({required this.no, required this.yes, required this.onAnswer});

  final String no;
  final String yes;
  final ValueChanged<bool> onAnswer;

  static const double _padding = AppSpacing.s12;
  static const double _iconSpace = 16 + AppSpacing.s8;
  static final TextStyle _style = AppTypography.inter(size: 15, weight: 700);

  double _width(BuildContext context, String text) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: _style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget box({required Color? color, required bool line, required Widget child}) => Container(
      constraints: const BoxConstraints(minHeight: 52),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: _padding, vertical: AppSpacing.s6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadii.circular(AppRadii.button),
        border: line ? Border.all(color: p.chipLine, width: 1.5) : null,
      ),
      child: child,
    );
    final noButton = Pressable.builder(
      onTap: () => onAnswer(false),
      builder: (context, pressed) => box(
        color: pressed ? p.pressedFill : null,
        line: true,
        child: Text(no, textAlign: TextAlign.center, style: _style.withColor(p.text)),
      ),
    );
    final yesButton = Pressable(
      onTap: () => onAnswer(true),
      feedback: PressFeedback.fadeScale,
      child: box(
        color: p.selectedFill,
        line: false,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppIcon(AppIcons.check, size: 16, strokeWidth: 2.6, color: AppColors.volt),
            const SizedBox(width: AppSpacing.s8),
            Flexible(
              child: Text(yes, textAlign: TextAlign.center, style: _style.withColor(p.onSelectedFill)),
            ),
          ],
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final half = (constraints.maxWidth - AppSpacing.s8) / 2 - 2 * _padding;
        final fits = _width(context, yes) + _iconSpace <= half && _width(context, no) <= half;
        if (!fits) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [yesButton, const SizedBox(height: AppSpacing.s8), noButton],
          );
        }
        return Row(
          children: [
            Expanded(child: noButton),
            const SizedBox(width: AppSpacing.s8),
            Expanded(child: yesButton),
          ],
        );
      },
    );
  }
}

import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'pressable.dart';

/// Stepper „− valoare +”. Nu ține valoarea și nu știe pasul: ecranul calculează
/// valoarea (pasul diferă pe echipament, vezi DESIGN.md §5) și trimite textul gata formatat.
///
/// - [AppStepper.inline] — Forță: 44 înălțime, rază 12, fundal `bg`, butoane albe 36×36.
///   Zona de atingere a fiecărui buton e 44×44: include cei 4 px de margine ai stepper-ului,
///   așa că butoanele apar exact ca în design.
/// - [AppStepper.card] — Antrenament ghidat: card cu etichetă, cifră 52 și butoane 48×44.
class AppStepper extends StatelessWidget {
  const AppStepper.inline({
    super.key,
    required this.valueText,
    required this.onDecrement,
    required this.onIncrement,
    required this.decrementLabel,
    required this.incrementLabel,
  }) : label = null,
       unit = null,
       _card = false;

  const AppStepper.card({
    super.key,
    required String this.label,
    required this.valueText,
    required this.onDecrement,
    required this.onIncrement,
    required this.decrementLabel,
    required this.incrementLabel,
    this.unit,
  }) : _card = true;

  /// Ex. „Greutate” (doar [AppStepper.card]).
  final String? label;

  /// Ex. „17,5 kg”, „15 rep.”, „20”.
  final String valueText;

  /// Ex. „kg”, afișat mai mic, în `text3` (doar [AppStepper.card]).
  final String? unit;

  /// `null` = buton dezactivat (ex. la minim).
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  /// Etichete accesibile, ex. „Scade greutatea la Presă piept”.
  final String decrementLabel;
  final String incrementLabel;

  final bool _card;

  @override
  Widget build(BuildContext context) => _card ? _buildCard(context) : _buildInline(context);

  Widget _buildInline(BuildContext context) {
    final p = context.palette;
    // Fără padding: marginea de 4 px din design face parte din zona de 44 a butoanelor.
    return Container(
      height: AppSizes.control,
      decoration: BoxDecoration(
        color: p.background,
        borderRadius: AppRadii.circular(AppRadii.control),
      ),
      child: Row(
        children: [
          _InlineButton(glyph: AppGlyphs.minus, label: decrementLabel, onTap: onDecrement),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                valueText,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: AppTypography.numberS.withColor(p.text),
              ),
            ),
          ),
          _InlineButton(glyph: AppGlyphs.plus, label: incrementLabel, onTap: onIncrement),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context) {
    final p = context.palette;
    final unit = this.unit;
    // Cititorul de ecran parcurge cardul întreg (etichetă, valoare, butoane) înainte de cardul vecin,
    // iar eticheta și valoarea se citesc împreună: „Greutate, 20 kg”.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s14),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: AppRadii.circular(AppRadii.cardLarge),
          border: Border.all(color: p.line),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: Text(label!, style: AppTypography.inter(size: 13).withColor(p.text3))),
            const SizedBox(height: AppSpacing.s8),
            Semantics(
              container: true,
              liveRegion: true,
              label: label,
              value: unit == null ? valueText : '$valueText $unit',
              excludeSemantics: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: valueText),
                    if (unit != null)
                      TextSpan(
                        text: ' $unit',
                        style: AppTypography.numberXL.copyWith(fontSize: 20, color: p.text3),
                      ),
                  ],
                ),
                maxLines: 1,
                style: AppTypography.numberXL.withColor(p.text),
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CardButton(glyph: AppGlyphs.minus, label: decrementLabel, onTap: onDecrement),
                const SizedBox(width: AppSpacing.s8),
                _CardButton(glyph: AppGlyphs.plus, label: incrementLabel, onTap: onIncrement),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 36×36, rază 9, alb; „−” / „+” la 18. Zona de atingere: 44×44, cu butonul centrat.
/// Apăsat: fundal `pressedFill`.
class _InlineButton extends StatelessWidget {
  const _InlineButton({required this.glyph, required this.label, required this.onTap});

  final String glyph;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable.builder(
      onTap: onTap,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, pressed) => Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: pressed ? p.pressedFill : p.surface, borderRadius: AppRadii.circular(AppRadii.inner)),
        child: Text(glyph, style: AppTypography.inter(size: 18).withColor(p.text)),
      ),
    );
  }
}

/// 48×44, rază 12, contur `chipLine`; „−” / „+” la 22/500. Apăsat: fundal `pressedFill`.
class _CardButton extends StatelessWidget {
  const _CardButton({required this.glyph, required this.label, required this.onTap});

  final String glyph;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable.builder(
      onTap: onTap,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, pressed) => Container(
        width: 48,
        height: AppSizes.control,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: pressed ? p.pressedFill : null,
          borderRadius: AppRadii.circular(AppRadii.control),
          border: Border.all(color: p.chipLine),
        ),
        child: Text(glyph, style: AppTypography.inter(size: 22, weight: 500).withColor(p.text)),
      ),
    );
  }
}

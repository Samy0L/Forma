import 'package:flutter/widgets.dart';

import '../domain/body_figure.dart';
import '../theme/theme.dart';
import 'before_after_slider.dart' show BodySilhouette;
import 'dashed_box.dart';
import 'pressable.dart';

/// Slotul unei poze de start (PozeCorp): 150 înălțime, rază 14.
///
/// Gol: contur punctat 1.5 px, siluetă și etichetă („Față”). Cu poză: poza decupată,
/// cu eticheta pe o pastilă închisă jos.
class PhotoSlot extends StatelessWidget {
  const PhotoSlot({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    this.image,
    this.height = 150,
    this.figure = BodyFigure.neutral,
  });

  final String label;

  /// Ex. „Adaugă poza din față” / „Refă poza din față”.
  final String semanticLabel;
  final VoidCallback? onTap;
  final ImageProvider? image;
  final double height;
  final BodyFigure figure;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      child: SizedBox(
        height: height,
        child: image == null
            ? DashedBox(
                color: AppColors.dashedSlot,
                radius: AppRadii.button,
                fill: p.surface,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BodySilhouette(color: AppColors.silhouetteStroke, filled: false, figure: figure),
                      const SizedBox(height: AppSpacing.s8),
                      Text(label, style: AppTypography.captionStrong.withColor(p.text)),
                    ],
                  ),
                ),
              )
            : ClipRRect(
                borderRadius: AppRadii.circular(AppRadii.button),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image(image: image!, fit: BoxFit.cover, gaplessPlayback: true),
                    Positioned(
                      left: AppSpacing.s8,
                      bottom: AppSpacing.s8,
                      child: Container(
                        height: 22,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.photoLabel,
                          borderRadius: AppRadii.circular(AppRadii.tag),
                        ),
                        child: Text(label, style: AppTypography.microStrong.withColor(AppColors.onDark)),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

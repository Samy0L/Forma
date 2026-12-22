import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/icons/svg_path.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/avatars.dart';

/// Un avatar din Avatar.dc.html: cerc pe fundalul ales, cu silueta (corp, cap, păr) sau cu
/// inițialele (Archivo 850). Desenat în viewBox 64, la [size].
class AvatarView extends StatelessWidget {
  const AvatarView({super.key, required this.avatar, required this.initials, required this.size});

  final AvatarChoice avatar;

  /// „AP”; folosite doar de avatarele cu inițiale.
  final String initials;
  final double size;

  static Color background(AvatarBackground background) => switch (background) {
    AvatarBackground.lime => AppColors.volt,
    AvatarBackground.ink => AppColors.ink,
    AvatarBackground.violet => AppColors.holoViolet,
    AvatarBackground.blue => AppColors.holoBlue,
    AvatarBackground.coral => AppColors.muscleSoft,
    AvatarBackground.grey => AppColors.track,
    AvatarBackground.pink => AppColors.holoPink,
  };

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _AvatarPainter(avatar, initials)),
  );
}

/// Descrierea pentru cititorul de ecran („Siluetă, păr scurt, fundal lime”).
String avatarLabel(AppLocalizations l10n, AvatarChoice avatar) {
  final background = switch (avatar.background) {
    AvatarBackground.lime => l10n.avatarBgLime,
    AvatarBackground.ink => l10n.avatarBgInk,
    AvatarBackground.violet => l10n.avatarBgViolet,
    AvatarBackground.blue => l10n.avatarBgBlue,
    AvatarBackground.coral => l10n.avatarBgCoral,
    AvatarBackground.grey => l10n.avatarBgGrey,
    AvatarBackground.pink => l10n.avatarBgPink,
  };
  final hair = avatar.hair;
  if (hair == null) return l10n.avatarInitials(background);
  final hairLabel = switch (hair) {
    HairStyle.short => l10n.avatarHairShort,
    HairStyle.long => l10n.avatarHairLong,
    HairStyle.bun => l10n.avatarHairBun,
    HairStyle.curly => l10n.avatarHairCurly,
    HairStyle.sidePart => l10n.avatarHairSidePart,
    HairStyle.none => l10n.avatarHairNone,
  };
  return l10n.avatarSilhouette(hairLabel, background);
}

class _AvatarPainter extends CustomPainter {
  _AvatarPainter(this.avatar, this.initials);

  final AvatarChoice avatar;
  final String initials;

  static const _short = 'M21 25 Q21 13 32 13 Q43 13 43 25 Q40 18 32 18 Q24 18 21 25Z';
  static final Map<HairStyle, Path> _hair = {
    HairStyle.short: parseSvgPath(_short),
    HairStyle.bun: parseSvgPath('$_short M27 12 A5 5 0 1 0 37 12 A5 5 0 1 0 27 12Z'),
    HairStyle.long: parseSvgPath(
      'M20 27 Q19 12 32 12 Q45 12 44 27 L46 42 Q40 38 40 30 Q38 19 32 19 Q26 19 24 30 Q24 38 18 42Z',
    ),
    HairStyle.curly: parseSvgPath(
      'M20 24 Q18 14 26 13 Q29 9 34 11 Q40 9 42 15 Q46 19 44 25 Q41 19 36 19 Q32 16 28 19 Q23 18 20 24Z',
    ),
    HairStyle.sidePart: parseSvgPath('M21 26 Q20 13 33 13 Q44 14 43 26 Q42 19 36 17 Q28 21 21 26Z'),
  };
  static final Path _body = parseSvgPath('M12 60 Q14 42 32 42 Q50 42 52 60 Z');

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 64;
    canvas.save();
    canvas.scale(scale);
    final dark = avatar.background.isDark;
    final circle = Path()..addOval(const Rect.fromLTWH(0, 0, 64, 64));
    canvas.drawPath(circle, Paint()..color = AvatarView.background(avatar.background));
    // Silueta rămâne în cerc (în design, colțurile de jos ale corpului ies puțin din el).
    canvas.clipPath(circle);
    if (avatar.initials) {
      final painter = TextPainter(
        text: TextSpan(
          text: initials,
          style: AppTypography.archivo(
            size: 24,
            weight: 850,
            width: 75,
          ).copyWith(color: dark ? AppColors.volt : AppColors.ink),
        ),
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
      )..layout();
      final baseline = painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      painter.paint(canvas, Offset(32 - painter.width / 2, 40 - baseline));
      painter.dispose();
    } else {
      final figure = Paint()..color = dark ? AppColors.onDark : AppColors.surface;
      canvas.drawPath(_body, figure);
      canvas.drawCircle(const Offset(32, 26), 11, figure);
      final hair = _hair[avatar.hair];
      if (hair != null) canvas.drawPath(hair, Paint()..color = dark ? AppColors.volt : AppColors.ink);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AvatarPainter oldDelegate) =>
      oldDelegate.avatar.id != avatar.id || oldDelegate.initials != initials;
}

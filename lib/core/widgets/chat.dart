import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'icons/app_icon.dart';
import 'pressable.dart';
import 'tags.dart';

/// Avatar cu inițiale: 36, rotund, `track` (sau `volt` pentru mentori).
class ChatAvatar extends StatelessWidget {
  const ChatAvatar({super.key, required this.initials, this.highlighted = false});

  final String initials;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: highlighted ? AppColors.volt : context.palette.track,
        ),
        child: Text(
          initials,
          style: AppTypography.inter(size: 13, weight: 700).withColor(AppColors.ink),
        ),
      ),
    );
  }
}

/// Mesaj de chat (Comunitate).
///
/// - [ChatBubble.incoming]: avatar + nume (+ badge „MENTOR”) + oră; bulă albă cu contur,
///   rază 4 16 16 16.
/// - [ChatBubble.outgoing]: aliniat la dreapta, max 260, bulă `ink`, rază 16 4 16 16, meta dedesubt.
///
/// [onLongPress] deschide raportarea („Ține apăsat un mesaj ca să-l raportezi”).
class ChatBubble extends StatelessWidget {
  const ChatBubble.incoming({
    super.key,
    required String this.author,
    required String this.initials,
    required this.time,
    required this.text,
    this.mentorLabel,
    this.onLongPress,
  }) : _outgoing = false;

  const ChatBubble.outgoing({
    super.key,
    required this.text,
    required this.time,
    this.onLongPress,
  }) : author = null,
       initials = null,
       mentorLabel = null,
       _outgoing = true;

  final String? author;
  final String? initials;

  /// Ex. „08:12”; la mesajele proprii, „08:24 · Văzut”.
  final String time;
  final String text;

  /// Dacă autorul e mentor: textul badge-ului („MENTOR”); avatarul devine `volt`.
  final String? mentorLabel;
  final VoidCallback? onLongPress;
  final bool _outgoing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bubbleText = AppTypography.small;
    if (_outgoing) {
      return Pressable(
        onLongPress: onLongPress,
        isButton: false,
        dimWhenDisabled: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s10),
                decoration: const BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(4),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Text(text, style: bubbleText.withColor(AppColors.onDark)),
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            Text(time, style: AppTypography.micro.withColor(p.text3)),
          ],
        ),
      );
    }
    return Pressable(
      onLongPress: onLongPress,
      isButton: false,
      dimWhenDisabled: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChatAvatar(initials: initials!, highlighted: mentorLabel != null),
          const SizedBox(width: AppSpacing.s10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        author!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.captionStrong.withColor(p.text),
                      ),
                    ),
                    if (mentorLabel != null) ...[
                      const SizedBox(width: AppSpacing.s6),
                      AppTag(label: mentorLabel!, variant: AppTagVariant.outlined, size: AppTagSize.xs),
                    ],
                    const SizedBox(width: AppSpacing.s6),
                    Text(time, style: AppTypography.inter(size: 13).withColor(p.text3)),
                  ],
                ),
                const SizedBox(height: AppSpacing.s4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s10),
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border.all(color: p.line),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Text(text, style: bubbleText.withColor(p.text)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Card de activitate în chat („Mara a terminat Corp întreg A”): avatar + card alb cu
/// iconiță bifă `volt` pe `ink` și buton „Bravo · 12”.
class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.initials,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
    this.actionSemanticLabel,
  });

  final String initials;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback? onAction;
  final String? actionSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChatAvatar(initials: initials),
        const SizedBox(width: AppSpacing.s10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.s12),
            decoration: BoxDecoration(
              color: p.surface,
              border: Border.all(color: p.line),
              borderRadius: AppRadii.circular(AppRadii.card),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: AppRadii.circular(AppRadii.innerLarge),
                  ),
                  child: const AppIcon(AppIcons.check, size: 20, color: AppColors.volt, strokeWidth: 2.2),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.label.withColor(p.text)),
                      const SizedBox(height: 1),
                      Text(subtitle, style: AppTypography.micro.withColor(p.text2)),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Pressable.builder(
                  onTap: onAction,
                  semanticLabel: actionSemanticLabel,
                  builder: (context, pressed) => Container(
                    height: AppSizes.chipMedium,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: pressed ? p.pressedFill : null,
                      border: Border.all(color: p.chipLine),
                      borderRadius: AppRadii.circular(AppRadii.innerLarge),
                    ),
                    child: Text(actionLabel, style: AppTypography.captionStrong.withColor(p.text)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'pressable.dart';

/// O opțiune din [SegmentedControl].
class SegmentedOption<T> {
  const SegmentedOption({required this.value, required this.label}) : onAction = null;

  /// Segment-acțiune, nu opțiune (ex. „+ Profil nou” în Echipament): text `ink2`, nu se selectează.
  const SegmentedOption.action({required this.label, required VoidCallback this.onAction})
    : value = null;

  final T? value;
  final String label;
  final VoidCallback? onAction;

  bool get isAction => onAction != null;
}

/// Control segmentat: track `track`, înălțime 44, rază 12, padding 3;
/// segmentul activ e alb, rază 9, cu umbră fină 0 1px 2px rgba(20,21,24,0.12).
///
/// Zonele de atingere acoperă tot track-ul (44 înălțime): padding-ul de 3 px aparține
/// segmentelor de la margini, iar pastila activă rămâne exact ca în design.
/// Apăsat: segmentul trece la opacitate 85%.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final List<SegmentedOption<T>> options;
  final T value;

  /// `null` = dezactivat.
  final ValueChanged<T>? onChanged;

  /// Numele grupului (ex. „Nivel”).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final enabled = onChanged != null;
    Widget control = Container(
      height: AppSizes.control,
      decoration: BoxDecoration(color: p.track, borderRadius: AppRadii.circular(AppRadii.control)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          assert(constraints.hasBoundedWidth, 'SegmentedControl are nevoie de lățime finită.');
          const pad = AppSpacing.s3;
          final n = options.length;
          final segment = (constraints.maxWidth - 2 * pad) / n;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < n; i++)
                SizedBox(
                  width: segment + (i == 0 ? pad : 0) + (i == n - 1 ? pad : 0),
                  child: _Segment<T>(
                    option: options[i],
                    selected: !options[i].isAction && options[i].value == value,
                    onChanged: onChanged,
                    margin: EdgeInsets.fromLTRB(i == 0 ? pad : 0, pad, i == n - 1 ? pad : 0, pad),
                  ),
                ),
            ],
          );
        },
      ),
    );
    if (!enabled) control = Opacity(opacity: AppOpacity.disabled, child: control);
    return Semantics(container: true, label: semanticLabel, child: control);
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.option,
    required this.selected,
    required this.onChanged,
    required this.margin,
  });

  final SegmentedOption<T> option;
  final bool selected;
  final ValueChanged<T>? onChanged;

  /// Partea din padding-ul track-ului care aparține segmentului (zonă de atingere).
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final VoidCallback? onTap = onChanged == null
        ? null
        : option.isAction
        ? option.onAction
        : () => onChanged!(option.value as T);
    return Pressable(
      onTap: onTap,
      dimWhenDisabled: false,
      checked: option.isAction ? null : selected,
      inMutuallyExclusiveGroup: !option.isAction,
      child: Padding(
        padding: margin,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? p.segmentActive : AppColors.transparent,
            borderRadius: AppRadii.circular(AppRadii.inner),
            boxShadow: selected && !p.isDark
                ? const [
                    BoxShadow(color: AppColors.segmentShadow, offset: Offset(0, 1), blurRadius: 2),
                  ]
                : null,
          ),
          child: Text(
            option.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label.withColor(option.isAction ? p.text2 : p.text),
          ),
        ),
      ),
    );
  }
}

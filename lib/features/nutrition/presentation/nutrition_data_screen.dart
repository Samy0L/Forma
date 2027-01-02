import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/domain/onboarding_answers.dart' show Sex;
import '../../plan/presentation/saved_plan_controller.dart';
import '../domain/nutrition_profile.dart';
import 'nutrition_controller.dart';
import 'nutrition_l10n.dart';
import 'nutrition_widgets.dart';

/// NutritieDate (1/2): greutatea, înălțimea, vârsta, sexul pentru formulă și activitatea.
class NutritionDataScreen extends ConsumerStatefulWidget {
  const NutritionDataScreen({super.key});

  @override
  ConsumerState<NutritionDataScreen> createState() => _NutritionDataScreenState();
}

class _NutritionDataScreenState extends ConsumerState<NutritionDataScreen> {
  late final NutritionBody? _before = ref.read(nutritionDraftProvider) ?? ref.read(nutritionSettingsProvider)?.body;
  late final Sex _planSex = ref.read(savedPlanProvider)?.input.sex ?? Sex.unspecified;

  late final TextEditingController _weight = TextEditingController();
  late final TextEditingController _height = TextEditingController(text: _before?.heightCm.toString());
  late final TextEditingController _age = TextEditingController(
    text: _before?.ageOn(ref.read(currentDayProvider)).toString(),
  );

  /// „Nu specific” există doar când profilul nu spune sexul (sau a fost ales cât nu-l spunea).
  late final bool _offersUnspecified = _planSex == Sex.unspecified || _before?.sex == Sex.unspecified;
  late Sex _sex = _before?.sex ?? _planSex;
  late DailyActivity? _activity = _before?.activity;

  /// Erorile apar după prima atingere pe „Continuă”.
  bool _checked = false;
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Greutatea are virgulă sau punct, după limbă.
    if (_filled) return;
    _filled = true;
    if (_before != null) _weight.text = decimal(AppLocalizations.of(context), _before.weightKg);
  }

  @override
  void dispose() {
    _weight.dispose();
    _height.dispose();
    _age.dispose();
    super.dispose();
  }

  void _continue() {
    final weight = NutritionLimits.parseWeight(_weight.text);
    final height = NutritionLimits.parseHeight(_height.text);
    final age = NutritionLimits.parseAge(_age.text);
    final activity = _activity;
    if (weight == null || height == null || age == null || activity == null) {
      setState(() => _checked = true);
      return;
    }
    final today = ref.read(currentDayProvider);
    final before = _before;
    // Vârsta neschimbată își păstrează data: altfel, fiecare trecere pe aici ar întârzia ziua de naștere.
    final sameAge = before != null && before.ageOn(today) == age;
    ref
        .read(nutritionDraftProvider.notifier)
        .set(
          NutritionBody(
            weightKg: weight,
            heightCm: height,
            age: sameAge ? before.age : age,
            ageSetOn: sameAge ? before.ageSetOn : today,
            sex: _sex,
            activity: activity,
          ),
        );
    FocusManager.instance.primaryFocus?.unfocus();
    context.push(AppRoutes.nutritionGoal);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;

    Widget field({
      required String label,
      required TextEditingController controller,
      required String unit,
      required String error,
      required bool Function(String) valid,
      bool decimals = false,
      bool last = false,
    }) => AppTextField(
      label: label,
      controller: controller,
      unit: unit,
      error: _checked && !valid(controller.text) ? error : null,
      keyboardType: TextInputType.numberWithOptions(decimal: decimals),
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(decimals ? r'[0-9.,]' : r'[0-9]')),
        LengthLimitingTextInputFormatter(decimals ? 5 : 3),
      ],
      onChanged: (_) => setState(() {}),
    );

    final weight = field(
      label: l10n.nutritionWeight,
      controller: _weight,
      unit: l10n.nutritionUnitKg,
      error: l10n.nutritionWeightError,
      valid: (t) => NutritionLimits.parseWeight(t) != null,
      decimals: true,
    );
    final height = field(
      label: l10n.nutritionHeight,
      controller: _height,
      unit: l10n.nutritionUnitCm,
      error: l10n.nutritionHeightError,
      valid: (t) => NutritionLimits.parseHeight(t) != null,
    );
    final age = field(
      label: l10n.nutritionAge,
      controller: _age,
      unit: l10n.nutritionUnitYears,
      error: l10n.nutritionAgeError,
      valid: (t) => NutritionLimits.parseAge(t) != null,
      last: true,
    );
    final sex = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(l10n.nutritionSexLabel, style: AppTypography.inter(size: 13, weight: 600).withColor(p.text)),
        ),
        const SizedBox(height: AppSpacing.s6),
        ChoiceSegments<Sex>(
          semanticLabel: l10n.nutritionSexLabel,
          value: _sex,
          segments: [
            (value: Sex.female, label: l10n.sexFemale, enabled: true),
            (value: Sex.male, label: l10n.sexMale, enabled: true),
            if (_offersUnspecified) (value: Sex.unspecified, label: l10n.nutritionSexUnspecified, enabled: true),
          ],
          onChanged: (sex) => setState(() => _sex = sex),
        ),
      ],
    );
    // Trei variante sau textul mult mărit nu încap lângă vârstă: trec pe rândul lor.
    final stacked = _offersUnspecified || MediaQuery.textScalerOf(context).scale(14) > 16;

    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: PrimaryButton(label: l10n.actionContinue, onPressed: _continue),
      children: [
        OnboardingProgress(
          step: 1,
          total: 2,
          onBack: () => context.canPop() ? context.pop() : context.go(AppRoutes.profile),
        ),
        const SizedBox(height: AppSpacing.s18),
        Semantics(
          header: true,
          child: Text(l10n.nutritionDataTitle.toUpperCase(), style: AppTypography.displayHero.withColor(p.text)),
        ),
        const SizedBox(height: AppSpacing.s6),
        Text(l10n.nutritionDataLead, style: AppTypography.body.withColor(p.text2)),
        const SizedBox(height: AppSpacing.s16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: weight),
            const SizedBox(width: AppSpacing.s10),
            Expanded(child: height),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        if (stacked) ...[
          age,
          const SizedBox(height: AppSpacing.s12),
          sex,
          if (_sex == Sex.unspecified) ...[
            const SizedBox(height: AppSpacing.s6),
            Text(l10n.nutritionSexUnspecifiedNote, style: AppTypography.caption.withColor(p.text2)),
          ],
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 100, child: age),
              const SizedBox(width: AppSpacing.s10),
              Expanded(child: sex),
            ],
          ),
        const SizedBox(height: AppSpacing.s16),
        NutritionEyebrow(l10n.nutritionActivityLabel),
        const SizedBox(height: AppSpacing.s8),
        for (final activity in DailyActivity.values) ...[
          if (activity.index > 0) const SizedBox(height: AppSpacing.s8),
          _ActivityCard(
            title: activity.title(l10n),
            hint: activity.hint(l10n),
            selected: _activity == activity,
            onTap: () => setState(() => _activity = activity),
          ),
        ],
        if (_checked && _activity == null) ...[
          const SizedBox(height: AppSpacing.s6),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.nutritionActivityError,
              style: AppTypography.inter(size: 12, lineHeight: 16).withColor(AppColors.danger),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s10),
        Text(
          l10n.nutritionWorkoutsFromPlan(ref.watch(workoutsPerWeekProvider)),
          style: AppTypography.caption.withColor(p.text2),
        ),
        const SizedBox(height: AppSpacing.s10),
        InlineNote(icon: AppIcons.lock, text: l10n.nutritionLocalNote),
      ],
    );
  }
}

/// O variantă de activitate: minimum 58, rază 14, bulina de 22.
class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.title, required this.hint, required this.selected, required this.onTap});

  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable.builder(
      onTap: onTap,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      builder: (context, pressed) => Container(
        constraints: const BoxConstraints(minHeight: 58),
        // Conturul ales e mai gros cu 1: padding-ul scade cu tot atât, ca textul să nu se miște.
        padding: EdgeInsets.symmetric(horizontal: selected ? 13 : 14, vertical: selected ? 7 : 8),
        decoration: BoxDecoration(
          color: pressed ? p.pressedFill : p.surface,
          borderRadius: AppRadii.circular(AppRadii.button),
          border: Border.all(color: selected ? p.text : p.line, width: selected ? 2 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: p.text, width: 2),
              ),
              child: selected
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: p.text),
                    )
                  : null,
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.interNormal(size: 15, weight: 600).withColor(p.text)),
                  const SizedBox(height: AppSpacing.s2),
                  Text(hint, style: AppTypography.interNormal(size: 13).withColor(p.text2)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

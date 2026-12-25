import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/domain/equipment.dart';
import '../../plan/domain/saved_plan.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../workout/presentation/workout_history_controller.dart';
import '../domain/plan_usage.dart';
import 'health_sync_controller.dart';

/// „Ai două planuri” (AduPlanul.dc.html, DESIGN-ajustari.md §3), din Profil › Datele de antrenament:
/// planul din cont și cel de pe telefon, ca grup radio. Implicit e selectat cel cu mai multe
/// antrenamente. Nota și butonul se schimbă cu selecția. Istoricul de pe ambele rămâne.
class TwoPlansScreen extends ConsumerStatefulWidget {
  const TwoPlansScreen({super.key});

  @override
  ConsumerState<TwoPlansScreen> createState() => _TwoPlansScreenState();
}

class _TwoPlansScreenState extends ConsumerState<TwoPlansScreen> {
  PlanChoice? _choice;
  bool _busy = false;
  bool _failed = false;

  void _leave() => context.canPop() ? context.pop() : context.go(AppRoutes.profile);

  Future<void> _confirm(PlanChoice choice) async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    final done = await ref.read(healthSyncProvider.notifier).resolvePlans(choice);
    if (!mounted) return;
    if (done) {
      _leave();
    } else {
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  /// „azi”, „ieri”, ziua săptămânii (în ultimele 6 zile) sau data.
  String _when(AppLocalizations l10n, DateTime moment) {
    final today = dateOnly(ref.read(clockProvider)());
    final day = dateOnly(moment);
    final days = today.difference(day).inDays;
    if (days <= 0) return l10n.twoPlansToday;
    if (days == 1) return l10n.twoPlansYesterday;
    if (days < 7) {
      final name = DateFormat.EEEE(l10n.localeName).format(day);
      return l10n.localeName == 'ro' ? name.toLowerCase() : name;
    }
    return DateFormat('d MMM', l10n.localeName).format(day);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final conflict = ref.watch(healthSyncProvider.select((s) => s.conflict));
    final local = ref.watch(savedPlanProvider);
    final history = ref.watch(workoutHistoryProvider);
    if (conflict == null || local == null) {
      // Nimic de ales (rezolvat între timp, de pe alt ecran sau de o sincronizare): înapoi.
      if (!_busy) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _leave() : null);
      return const ScreenLayout(children: []);
    }
    final accountUsage = PlanUsage.of(conflict.remotePlan, history);
    final phoneUsage = PlanUsage.of(local, history);
    final choice =
        _choice ?? (PlanUsage.preferAccount(accountUsage, phoneUsage) ? PlanChoice.account : PlanChoice.phone);
    final created = _when(l10n, local.startedOn);
    final savedAt = conflict.savedAt;

    Widget card(PlanChoice option) {
      final (plan, usage, where, saved) = switch (option) {
        PlanChoice.account => (
          conflict.remotePlan,
          accountUsage,
          l10n.twoPlansFromAccount,
          l10n.twoPlansSavedAccount(_when(l10n, savedAt ?? conflict.remotePlan.startedOn)),
        ),
        PlanChoice.phone => (local, phoneUsage, l10n.twoPlansOnPhone, l10n.twoPlansCreatedPhone(created)),
      };
      return _PlanCard(
        key: Key('two-plans-${option.name}'),
        where: where,
        saved: saved,
        plan: plan,
        usage: usage,
        last: usage.lastWorkout == null
            ? l10n.twoPlansNone
            : DateFormat('d MMM', l10n.localeName).format(usage.lastWorkout!),
        selected: choice == option,
        onTap: _busy ? null : () => setState(() => _choice = option),
      );
    }

    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_failed) ...[
            Semantics(
              liveRegion: true,
              child: Text(l10n.twoPlansFailed, style: AppTypography.small.withColor(AppColors.danger)),
            ),
            const SizedBox(height: AppSpacing.s10),
          ],
          PrimaryButton(
            key: const Key('two-plans-confirm'),
            label: choice == PlanChoice.account ? l10n.twoPlansUseAccount : l10n.twoPlansKeepPhone,
            onPressed: _busy ? null : () => _confirm(choice),
          ),
        ],
      ),
      children: [
        Row(
          children: [
            AppBackButton(onPressed: _leave),
            const SizedBox(width: AppSpacing.s14),
            Expanded(child: Text(l10n.profileHealthData, style: AppTypography.bodyStrong.withColor(p.text))),
          ],
        ),
        const SizedBox(height: 22),
        Semantics(
          header: true,
          child: Text(l10n.twoPlansTitle.toUpperCase(), style: AppTypography.displayHero.withColor(p.text)),
        ),
        const SizedBox(height: AppSpacing.s6),
        Text(l10n.twoPlansLead, style: AppTypography.body.withColor(p.text2)),
        const SizedBox(height: 18),
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: l10n.twoPlansGroupLabel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              card(PlanChoice.account),
              const SizedBox(height: AppSpacing.s10),
              card(PlanChoice.phone),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s14),
        InlineNote(
          icon: AppIcons.alert,
          style: InlineNoteStyle.body,
          text: choice == PlanChoice.account ? l10n.twoPlansNoteAccount(created) : l10n.twoPlansNotePhone,
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    super.key,
    required this.where,
    required this.saved,
    required this.plan,
    required this.usage,
    required this.last,
    required this.selected,
    required this.onTap,
  });

  final String where;
  final String saved;
  final SavedPlan plan;
  final PlanUsage usage;
  final String last;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final split = plan.generate().split;
    final name = split == null ? l10n.planTitle : split.label(l10n);
    final profile = switch (plan.input.profile) {
      EquipmentProfileKind.gym => l10n.equipmentProfileGym,
      EquipmentProfileKind.home => l10n.equipmentProfileHome,
    };
    final meta = l10n.twoPlansMeta(plan.input.days.length, profile);
    final number = AppTypography.archivo(size: 22, weight: 850, width: 72, height: 1).withColor(p.text);
    final label = AppTypography.micro.withColor(p.text2);
    // Antrenamentele și recordurile se numără de la începutul planului ([PlanUsage]).
    final since = l10n.twoPlansSince(DateFormat('d MMM', l10n.localeName).format(plan.startedOn));
    Widget stat(Widget value, String caption, {bool counted = false}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          value,
          const SizedBox(height: 2),
          Text(caption, style: label),
          if (counted) Text(since, style: AppTypography.micro.withColor(p.text3)),
        ],
      ),
    );
    return Pressable.builder(
      onTap: onTap,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      excludeChildSemantics: true,
      semanticLabel: l10n.twoPlansCardSemantics(
        where,
        saved,
        name,
        meta,
        '${usage.workouts}',
        l10n.twoPlansWorkouts,
        '${usage.records}',
        l10n.twoPlansRecords,
        since,
        l10n.twoPlansLast,
        last,
      ),
      builder: (context, pressed) => Container(
        padding: EdgeInsets.all(selected ? AppSpacing.s14 - 1 : AppSpacing.s14),
        decoration: BoxDecoration(
          color: pressed ? p.pressedFill : p.surface,
          borderRadius: AppRadii.circular(AppRadii.cardLarge),
          border: Border.all(color: selected ? p.text : p.line, width: selected ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: p.text, width: 2),
                  ),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? p.text : AppColors.transparent),
                  ),
                ),
                const SizedBox(width: AppSpacing.s10),
                Expanded(child: Text(where.toUpperCase(), style: AppTypography.eyebrowSmall.withColor(p.text2))),
                const SizedBox(width: AppSpacing.s8),
                // Lipit de marginea din dreapta (ca în design); cel mult jumătate din rând.
                Flexible(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(saved, textAlign: TextAlign.end, style: label),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s10),
            Text(
              name.toUpperCase(),
              style: AppTypography.archivo(size: 24, weight: 850, width: 70, height: 1).withColor(p.text),
            ),
            const SizedBox(height: 3),
            Text(meta, style: AppTypography.caption.withColor(p.text2)),
            const SizedBox(height: AppSpacing.s10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                stat(Text('${usage.workouts}', style: number), l10n.twoPlansWorkouts, counted: true),
                const SizedBox(width: AppSpacing.s8),
                stat(Text('${usage.records}', style: number), l10n.twoPlansRecords, counted: true),
                const SizedBox(width: AppSpacing.s8),
                stat(
                  Text(last, style: AppTypography.inter(size: 14, weight: 600, lineHeight: 22).withColor(p.text)),
                  l10n.twoPlansLast,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

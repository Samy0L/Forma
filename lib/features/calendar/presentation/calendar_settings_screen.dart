import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../plan/presentation/schedule_controller.dart';
import '../../today/presentation/today_l10n.dart';
import '../data/calendar_gateway.dart';
import '../data/calendar_syncer.dart';
import 'calendar_controller.dart';

/// SetariCalendar (Profil › Calendar): sincronizarea, calendarul, ora (−/+ din 30 în 30 de
/// minute), durata din plan, „Sugerează zile libere”, cum apare evenimentul și „Oprește și șterge
/// evenimentele Forma”, cu nota despre dezinstalare.
///
/// Accesul se cere doar la pornirea unui switch: întâi PermisiuneCalendar, apoi dialogul
/// sistemului. Fără acces, ecranul spune de ce și duce la Setările telefonului.
class CalendarSettingsScreen extends ConsumerStatefulWidget {
  const CalendarSettingsScreen({super.key});

  @override
  ConsumerState<CalendarSettingsScreen> createState() => _CalendarSettingsScreenState();
}

class _CalendarSettingsScreenState extends ConsumerState<CalendarSettingsScreen> {
  CalendarAccess? _access;
  List<DeviceCalendarInfo> _calendars = const [];
  bool _busy = false;

  /// Un switch a fost pornit, dar Forma n-are acces: nota spune de ce.
  bool _refused = false;
  late final AppLifecycleListener _lifecycle;

  CalendarController get _calendar => ref.read(calendarProvider.notifier);

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
    // Întors din Setările telefonului: accesul se poate fi schimbat.
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_reload()));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final access = await _calendar.access();
    final calendars = await _calendar.writableCalendars();
    if (!mounted) return;
    setState(() {
      _access = access;
      _calendars = calendars;
    });
  }

  /// PermisiuneCalendar și dialogul sistemului, dacă accesul n-a fost încă cerut. `true` dacă
  /// Forma are acces complet.
  Future<bool> _ensureAccess() async {
    var access = await _calendar.access();
    if (access == CalendarAccess.notDetermined) {
      if (!mounted) return false;
      final go = await context.push<bool>(AppRoutes.calendarAccess);
      if (go != true) return false;
      access = await _calendar.requestAccess();
    }
    await _reload();
    final granted = access == CalendarAccess.granted;
    if (mounted) setState(() => _refused = !granted && access != CalendarAccess.notDetermined);
    return granted;
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleSync(bool on) => _run(() async {
    if (!on) {
      await _calendar.stop();
      return;
    }
    if (!await _ensureAccess() || _calendars.isEmpty) return;
    final current = ref.read(calendarProvider).settings.calendarId;
    final chosen =
        _calendars.where((c) => c.id == current).firstOrNull ??
        _calendars.where((c) => c.isPrimary).firstOrNull ??
        _calendars.first;
    await _calendar.enable(chosen.id);
  });

  Future<void> _toggleSuggest(bool on) => _run(() async {
    if (on && !await _ensureAccess()) return;
    await _calendar.setSuggestFreeDays(on);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final state = ref.watch(calendarProvider);
    final settings = state.settings;
    final plan = ref.watch(savedWeeklyPlanProvider);
    final minutes = plan?.input.sessionLength.minutes ?? 45;
    final locale = l10n.localeName;
    final time = DateFormat.Hm(locale);
    final today = dateOnly(ref.watch(clockProvider)());
    final eventDay = ref.watch(currentWeekScheduleProvider)?.nextPlanned()?.date ?? today;
    final start = eventDay.add(Duration(minutes: settings.startMinutes));
    final end = start.add(Duration(minutes: minutes));
    final granted = _access == CalendarAccess.granted;
    final selected = _calendars.where((c) => c.id == settings.calendarId).firstOrNull;
    final problem = _problem(l10n, state);

    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: settings.enabled
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                SecondaryButton(
                  label: l10n.calendarStop,
                  variant: SecondaryButtonVariant.subtle,
                  height: 48,
                  onPressed: _busy ? null : () => _toggleSync(false),
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.deleteAccountCalendarNote,
                  textAlign: TextAlign.center,
                  style: AppTypography.inter(size: 12, lineHeight: 17).withColor(p.text2),
                ),
              ],
            )
          : null,
      children: [
        ScreenHeader(title: l10n.calendarSettingsTitle),
        const SizedBox(height: AppSpacing.s18),
        _SwitchCard(
          title: l10n.calendarSyncTitle,
          subtitle: l10n.calendarSyncSubtitle,
          value: settings.enabled,
          onChanged: _busy ? null : _toggleSync,
        ),
        if (problem != null) ...[
          const SizedBox(height: AppSpacing.s12),
          Semantics(
            liveRegion: true,
            child: InlineNote(icon: AppIcons.alert, text: problem.text),
          ),
          if (problem.openSettings)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: GhostLink(label: l10n.calendarOpenSettings, onPressed: () => unawaited(_calendar.openSettings())),
            ),
        ],
        if (settings.enabled && granted) ...[
          const SizedBox(height: AppSpacing.s16),
          Text(l10n.calendarWhich.toUpperCase(), style: AppTypography.eyebrowSmall.withColor(p.text2)),
          const SizedBox(height: AppSpacing.s8),
          if (_calendars.isEmpty)
            InlineNote(icon: AppIcons.info, text: l10n.calendarNoCalendars)
          else
            _CalendarList(
              calendars: _calendars,
              selectedId: settings.calendarId,
              onSelected: _busy ? null : (id) => _run(() => _calendar.chooseCalendar(id).then((_) {})),
            ),
        ],
        const SizedBox(height: AppSpacing.s16),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _SmallCard(
                  label: l10n.calendarTime,
                  child: Row(
                    children: [
                      _StepButton(
                        symbol: '−',
                        semanticLabel: l10n.calendarEarlier,
                        onTap: settings.canStartEarlier && !_busy
                            ? () => _run(() => _calendar.earlier().then((_) {}))
                            : null,
                      ),
                      Expanded(
                        child: Text(
                          time.format(start),
                          textAlign: TextAlign.center,
                          style: AppTypography.archivo(
                            size: 22,
                            weight: 800,
                            width: 80,
                            tabular: true,
                          ).withColor(p.text),
                        ),
                      ),
                      _StepButton(
                        symbol: '+',
                        semanticLabel: l10n.calendarLater,
                        onTap: settings.canStartLater && !_busy
                            ? () => _run(() => _calendar.later().then((_) {}))
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: _SmallCard(
                  label: l10n.calendarDuration,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: AppSizes.minTouchTarget,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            l10n.minutesShort(minutes),
                            style: AppTypography.archivo(size: 22, weight: 800, width: 80).withColor(p.text),
                          ),
                        ),
                      ),
                      Text(l10n.calendarFromPlan, style: AppTypography.inter(size: 11).withColor(p.text2)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s8),
        _SwitchCard(
          title: l10n.calendarSuggestTitle,
          subtitle: l10n.calendarSuggestSubtitle,
          value: settings.suggestFreeDays && granted,
          onChanged: _busy ? null : _toggleSuggest,
        ),
        const SizedBox(height: AppSpacing.s14),
        Text(l10n.calendarPreviewTitle.toUpperCase(), style: AppTypography.eyebrowSmall.withColor(p.text2)),
        const SizedBox(height: AppSpacing.s8),
        Semantics(
          container: true,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: _colorOf(selected) ?? AppColors.holoBlue,
                    borderRadius: AppRadii.circular(2),
                  ),
                ),
                const SizedBox(width: AppSpacing.s10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.calendarEventTitle,
                          style: AppTypography.inter(size: 15, weight: 600).withColor(p.text),
                        ),
                        Text(
                          l10n.calendarPreviewWhen(
                            capitalize(DateFormat('EEEE, d MMM', locale).format(eventDay)),
                            time.format(start),
                            time.format(end),
                          ),
                          style: AppTypography.inter(size: 13).withColor(p.text2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s8),
        Text(l10n.calendarPreviewNote, style: AppTypography.inter(size: 12, lineHeight: 17).withColor(p.text2)),
      ],
    );
  }

  /// De ce calendarul nu merge acum: fără acces (cu „Deschide Setările”), calendarul ales
  /// lipsește, nu se poate scrie în el sau altă eroare.
  ({String text, bool openSettings})? _problem(AppLocalizations l10n, CalendarState state) {
    final settings = state.settings;
    final wanted = settings.enabled || settings.suggestFreeDays;
    switch (_access) {
      case CalendarAccess.writeOnly:
        return (text: l10n.calendarWriteOnly, openSettings: true);
      case CalendarAccess.denied || CalendarAccess.restricted:
        if (wanted || _refused || state.status == CalendarSyncStatus.noAccess) {
          return (text: l10n.calendarNoAccess, openSettings: _access == CalendarAccess.denied);
        }
      case CalendarAccess.granted || CalendarAccess.notDetermined || null:
        break;
    }
    return switch (state.status) {
      CalendarSyncStatus.calendarMissing when settings.enabled => (text: l10n.calendarMissing, openSettings: false),
      CalendarSyncStatus.readOnly when settings.enabled => (text: l10n.calendarReadOnly, openSettings: false),
      CalendarSyncStatus.failed => (text: l10n.calendarFailed, openSettings: false),
      _ => null,
    };
  }

  static Color? _colorOf(DeviceCalendarInfo? calendar) {
    final hex = calendar?.colorHex?.replaceFirst('#', '');
    if (hex == null || (hex.length != 6 && hex.length != 8)) return null;
    final value = int.tryParse(hex, radix: 16);
    if (value == null) return null;
    return Color(hex.length == 6 ? 0xFF000000 | value : value);
  }
}

/// Card alb cu titlu, subtitlu și switch (sincronizarea, „Sugerează zile libere”).
class _SwitchCard extends StatelessWidget {
  const _SwitchCard({required this.title, required this.subtitle, required this.value, required this.onChanged});

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.circular(AppRadii.card),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.inter(size: 15, weight: 600).withColor(p.text)),
                  Text(subtitle, style: AppTypography.inter(size: 13, lineHeight: 18).withColor(p.text2)),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          ToggleSwitch(value: value, onChanged: onChanged, semanticLabel: title),
        ],
      ),
    );
  }
}

/// Calendarele în care se poate scrie: pătrățelul de culoare, numele, contul și bulina radio.
class _CalendarList extends StatelessWidget {
  const _CalendarList({required this.calendars, required this.selectedId, required this.onSelected});

  final List<DeviceCalendarInfo> calendars;
  final String? selectedId;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.circular(AppRadii.card),
        border: Border.all(color: p.line),
      ),
      child: Column(
        children: [
          for (final (i, c) in calendars.indexed)
            Pressable.builder(
              onTap: onSelected == null ? null : () => onSelected!(c.id),
              checked: c.id == selectedId,
              inMutuallyExclusiveGroup: true,
              semanticLabel: '${c.name}, ${c.account ?? l10n.calendarOnThisPhone}',
              excludeChildSemantics: true,
              builder: (context, pressed) => Container(
                constraints: const BoxConstraints(minHeight: 54),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s6),
                decoration: BoxDecoration(
                  color: pressed ? p.pressedFill : null,
                  border: i < calendars.length - 1 ? Border(bottom: BorderSide(color: p.lineSoft)) : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _CalendarSettingsScreenState._colorOf(c) ?? p.track,
                        borderRadius: AppRadii.circular(3),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name, style: AppTypography.inter(size: 15, weight: 600).withColor(p.text)),
                          Text(
                            c.account ?? l10n.calendarOnThisPhone,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.inter(size: 12).withColor(p.text2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    RadioDot(selected: c.id == selectedId),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Cardul mic („Ora antrenamentului”, „Durata”): eticheta 12 și conținutul.
class _SmallCard extends StatelessWidget {
  const _SmallCard({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.s12, AppSpacing.s10, AppSpacing.s12, AppSpacing.s10),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.circular(AppRadii.card),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: AppTypography.inter(size: 12).withColor(p.text2)),
          const SizedBox(height: AppSpacing.s6),
          child,
        ],
      ),
    );
  }
}

/// −/+ pentru oră: 44×44 (în design 36, dar zona de atingere nu coboară sub 44).
class _StepButton extends StatelessWidget {
  const _StepButton({required this.symbol, required this.semanticLabel, required this.onTap});

  final String symbol;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable.builder(
      onTap: onTap,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      builder: (context, pressed) => Container(
        width: AppSizes.minTouchTarget,
        height: AppSizes.minTouchTarget,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: pressed ? p.pressedFill : p.background,
          borderRadius: AppRadii.circular(AppRadii.inner),
        ),
        child: Text(symbol, style: AppTypography.inter(size: 18).withColor(p.text)),
      ),
    );
  }
}

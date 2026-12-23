import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../data/admin_auth.dart';
import '../domain/admin_models.dart';
import 'admin_providers.dart';

/// Textele panoului (Admin.dc.html), din fonturile aplicației.
abstract final class AdminText {
  static TextStyle get h1 => AppTypography.archivo(size: 40, weight: 850, width: 70, height: 1);
  static TextStyle get h2 => AppTypography.archivo(size: 28, weight: 850, width: 72, height: 1);
  static TextStyle get stat => AppTypography.archivo(size: 30, weight: 850, width: 75, height: 1);
  static TextStyle get count => AppTypography.archivo(size: 16, weight: 800, width: 80);
  static TextStyle get logo => AppTypography.archivo(size: 20, weight: 900, width: 72, letterSpacingEm: 0.06);
  static TextStyle get sub => AppTypography.inter(size: 15, lineHeight: 21);
  static TextStyle get body => AppTypography.inter(size: 14, lineHeight: 20);
  static TextStyle get bodyStrong => AppTypography.inter(size: 14, weight: 600, lineHeight: 20);
  static TextStyle get small => AppTypography.inter(size: 13, lineHeight: 18);
  static TextStyle get micro => AppTypography.inter(size: 12, lineHeight: 16);
  static TextStyle get th => AppTypography.inter(size: 12, weight: 600, letterSpacingEm: 0.05);
  static TextStyle get button => AppTypography.inter(size: 13, weight: 600);
  static TextStyle get tag => AppTypography.inter(size: 12, weight: 700);
}

/// Datele din panou: „18 dec. 2026”, „cont din dec. 2026”, „18 dec. 2026, 09:14”.
abstract final class AdminDates {
  static String day(AppLocalizations l10n, DateTime at) => DateFormat('d MMM y', l10n.localeName).format(at);

  static String month(AppLocalizations l10n, DateTime at) => DateFormat('MMM y', l10n.localeName).format(at);

  static String dayTime(AppLocalizations l10n, DateTime at) =>
      '${day(l10n, at)}, ${DateFormat.Hm(l10n.localeName).format(at)}';
}

enum AdminButtonVariant {
  /// Fundal `ink`, text `onDark` („Aprobă”, „Ascunde”).
  primary,

  /// Transparent, contur `lineStrong` („Respinge…”, „Restabilește”).
  secondary,

  /// Ca [secondary], cu text `danger` („Suspendă autorul…”).
  danger,
}

/// Butoanele din tabele: 36 înălțime, rază 9, 13/600 (zona de atingere rămâne 44).
class AdminButton extends StatelessWidget {
  const AdminButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AdminButtonVariant.secondary,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final AdminButtonVariant variant;

  /// Eticheta pentru cititorul de ecran, cu contextul rândului („Aprobă Florești”).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final primary = variant == AdminButtonVariant.primary;
    final color = switch (variant) {
      AdminButtonVariant.primary => AppColors.onDark,
      AdminButtonVariant.secondary => AppColors.ink,
      AdminButtonVariant.danger => AppColors.danger,
    };
    return Pressable.builder(
      onTap: onPressed,
      semanticLabel: semanticLabel ?? label,
      excludeChildSemantics: true,
      feedback: primary ? PressFeedback.fade : PressFeedback.none,
      builder: (context, pressed) => Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
        decoration: BoxDecoration(
          color: primary ? AppColors.ink : (pressed ? AppColors.pressed : AppColors.transparent),
          borderRadius: AppRadii.circular(AppRadii.inner),
          border: primary ? null : Border.all(color: AppColors.lineStrong),
        ),
        // Cât textul, nu cât rândul.
        child: Center(widthFactor: 1, child: Text(label, maxLines: 1, style: AdminText.button.withColor(color))),
      ),
    );
  }
}

enum AdminTagVariant {
  /// `volt` („DA”).
  volt,

  /// Fundal `ink` („ASCUNS AUTOMAT”).
  ink,

  /// Contur `ink` („ÎN VERIFICARE”).
  outlined,

  /// Contur `chipLine`, text `ink2` („NU”, „VIZIBIL”).
  muted,
}

/// Etichetele din tabele: 24 înălțime, rază 6, 12/700, majuscule.
class AdminTag extends StatelessWidget {
  const AdminTag(this.label, {super.key, this.variant = AdminTagVariant.muted});

  final String label;
  final AdminTagVariant variant;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color? border, Color fg) = switch (variant) {
      AdminTagVariant.volt => (AppColors.volt, null, AppColors.ink),
      AdminTagVariant.ink => (AppColors.ink, null, AppColors.onDark),
      AdminTagVariant.outlined => (AppColors.transparent, AppColors.ink, AppColors.ink),
      AdminTagVariant.muted => (AppColors.transparent, AppColors.chipLine, AppColors.ink2),
    };
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.circular(AppRadii.tag),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AdminText.tag.withColor(fg),
        ),
      ),
    );
  }
}

/// O coloană din [AdminTable]: lățimea relativă și alinierea (acțiunile și cifrele la dreapta).
class AdminColumn {
  const AdminColumn(this.label, {this.flex = 10, this.end = false});

  final String label;
  final int flex;
  final bool end;
}

/// Tabelul din design: alb, contur `line`, rază 16; antet 12/600 majuscule pe `surfaceSubtle`;
/// rânduri cu padding 14/16 și linie `lineSoft`. Sub [minWidth] derulează pe orizontală.
class AdminTable extends StatelessWidget {
  const AdminTable({super.key, required this.columns, required this.rows, this.emptyText, this.minWidth = 760});

  final List<AdminColumn> columns;
  final List<List<Widget>> rows;
  final String? emptyText;
  final double minWidth;

  Widget _cells(List<Widget> cells, {required EdgeInsets padding}) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      for (var i = 0; i < columns.length; i++)
        Expanded(
          flex: columns[i].flex,
          child: Padding(
            padding: padding,
            child: Align(
              alignment: columns[i].end ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
              child: i < cells.length ? cells[i] : const SizedBox.shrink(),
            ),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final table = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.line),
        borderRadius: AppRadii.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.surfaceSubtle,
              border: Border(bottom: BorderSide(color: AppColors.line)),
            ),
            child: _cells([
              for (final column in columns)
                Text(
                  column.label.toUpperCase(),
                  textAlign: column.end ? TextAlign.end : TextAlign.start,
                  style: AdminText.th.withColor(AppColors.ink2),
                ),
            ], padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s12)),
          ),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Text(emptyText ?? '', style: AdminText.body.withColor(AppColors.ink2)),
            ),
          for (var r = 0; r < rows.length; r++)
            DecoratedBox(
              decoration: BoxDecoration(
                border: r == rows.length - 1 ? null : const Border(bottom: BorderSide(color: AppColors.lineSoft)),
              ),
              child: DefaultTextStyle.merge(
                style: AdminText.body.withColor(AppColors.ink),
                child: _cells(
                  rows[r],
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s14),
                ),
              ),
            ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= minWidth
          ? table
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: math.max(minWidth, constraints.maxWidth), child: table),
            ),
    );
  }
}

/// Două rânduri într-o celulă: numele 600 și un detaliu 12 `ink2` („Andrei P.” / „cont din dec. 2026”).
class AdminCellLines extends StatelessWidget {
  const AdminCellLines({super.key, required this.title, this.detail, this.strong = true});

  final String title;
  final String? detail;
  final bool strong;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(title, style: (strong ? AdminText.bodyStrong : AdminText.body).withColor(AppColors.ink)),
      if (detail case final detail?) ...[
        const SizedBox(height: AppSpacing.s2),
        Text(detail, style: AdminText.micro.withColor(AppColors.ink2)),
      ],
    ],
  );
}

/// Butoanele de la capătul unui rând, la 8 px, aliniate la dreapta.
class AdminActions extends StatelessWidget {
  const AdminActions({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      Wrap(alignment: WrapAlignment.end, spacing: AppSpacing.s8, runSpacing: AppSpacing.s8, children: children);
}

/// O cifră din antetul paginii: Archivo 30/850 și eticheta 13 `ink2`.
class AdminStat extends StatelessWidget {
  const AdminStat({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: AdminText.stat.withColor(AppColors.ink)),
        Text(label, style: AdminText.small.withColor(AppColors.ink2)),
      ],
    ),
  );
}

/// Titlul paginii (Archivo 40, majuscule), explicația și cifrele din dreapta.
class AdminPageHeader extends StatelessWidget {
  const AdminPageHeader({super.key, required this.title, required this.subtitle, this.stats = const []});

  final String title;
  final String subtitle;
  final List<Widget> stats;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.end,
    spacing: AppSpacing.s12,
    runSpacing: AppSpacing.s12,
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(header: true, child: Text(title.toUpperCase(), style: AdminText.h1.withColor(AppColors.ink))),
            const SizedBox(height: AppSpacing.s6),
            Text(subtitle, style: AdminText.sub.withColor(AppColors.ink2)),
          ],
        ),
      ),
      if (stats.isNotEmpty) Wrap(spacing: AppSpacing.s24, runSpacing: AppSpacing.s12, children: stats),
    ],
  );
}

/// Subtitlu de secțiune (Archivo 28, majuscule) cu o notă 13 `ink2` în dreapta.
class AdminSubheader extends StatelessWidget {
  const AdminSubheader({super.key, required this.title, this.note, this.trailing});

  final String title;
  final String? note;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.s8,
    runSpacing: AppSpacing.s8,
    children: [
      Semantics(header: true, child: Text(title.toUpperCase(), style: AdminText.h2.withColor(AppColors.ink))),
      if (note case final note?) Text(note, style: AdminText.small.withColor(AppColors.ink2)),
      ?trailing,
    ],
  );
}

/// „Fiecare acțiune se scrie în jurnal…”, cu scutul.
class AdminShieldNote extends StatelessWidget {
  const AdminShieldNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.only(top: 1),
        child: AppIcon(AppIcons.shield, size: 16, color: AppColors.ink2),
      ),
      const SizedBox(width: AppSpacing.s10),
      Expanded(child: Text(text, style: AdminText.small.withColor(AppColors.ink2))),
    ],
  );
}

/// Mesajul unei acțiuni refuzate.
String adminFailureText(AppLocalizations l10n, AdminFailure failure) => switch (failure) {
  AdminFailure.notAdmin => l10n.adminFailureNotAdmin,
  AdminFailure.mfaRequired => l10n.adminFailureMfa,
  AdminFailure.stale => l10n.adminFailureStale,
  AdminFailure.reasonRequired => l10n.adminFailureReasonRequired,
  AdminFailure.reasonTooLong => l10n.adminFailureReasonTooLong,
  AdminFailure.invalidUntil => l10n.adminFailureInvalidUntil,
  AdminFailure.cannotSuspendSelf => l10n.adminFailureSuspendSelf,
  AdminFailure.cannotSuspendAdmin => l10n.adminFailureSuspendAdmin,
  AdminFailure.alreadySuspended => l10n.adminFailureAlreadySuspended,
  AdminFailure.suspensionNotFound => l10n.adminFailureNoSuspension,
  AdminFailure.userNotFound => l10n.adminFailureUserNotFound,
  AdminFailure.queryTooShort => l10n.adminFailureQueryTooShort,
  AdminFailure.titleRequired => l10n.adminFailureTitleRequired,
  AdminFailure.titleTooLong => l10n.adminFailureTitleTooLong,
  AdminFailure.bodyRequired => l10n.adminFailureBodyRequired,
  AdminFailure.bodyTooLong => l10n.adminFailureBodyTooLong,
  AdminFailure.areaNotFound => l10n.adminFailureAreaNotFound,
  AdminFailure.announcementAlreadyEnded => l10n.adminFailureAnnouncementEnded,
  AdminFailure.invalidVersion => l10n.adminFailureInvalidVersion,
  AdminFailure.moderatorRequiresAdult => l10n.adminFailureModeratorAdult,
  AdminFailure.moderatorOutsideArea => l10n.adminFailureModeratorArea,
  AdminFailure.groupMissing => l10n.adminFailureGroupMissing,
  AdminFailure.alreadyLocalModerator => l10n.adminFailureAlreadyModerator,
  AdminFailure.network => l10n.adminFailureNetwork,
};

String adminAuthFailureText(AppLocalizations l10n, AdminAuthFailure failure) => switch (failure) {
  AdminAuthFailure.invalidCredentials => l10n.adminSignInFailed,
  AdminAuthFailure.invalidCode => l10n.adminCodeFailed,
  AdminAuthFailure.rateLimited => l10n.adminRateLimited,
  AdminAuthFailure.network => l10n.adminFailureNetwork,
};

/// Mesajul de eroare de sub o acțiune (anunțat cititorului de ecran).
class AdminError extends StatelessWidget {
  const AdminError(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: InlineNote(icon: AppIcons.alert, style: InlineNoteStyle.body, text: text),
  );
}

/// Starea unei liste din panou: se încarcă, eroare cu „Încearcă din nou”, sau datele. Un refuz
/// pentru rol sau pentru al doilea pas trimite panoul înapoi la verificare.
class AdminAsync<T> extends ConsumerWidget {
  const AdminAsync({super.key, required this.value, required this.onRetry, required this.builder});

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (value.hasValue) return builder(value.requireValue);
    if (value.error case final error?) {
      final failure = error is AdminException ? error.failure : AdminFailure.network;
      if (failure == AdminFailure.notAdmin || failure == AdminFailure.mfaRequired) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => unawaited(ref.read(adminSessionProvider.notifier).recheck()),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AdminError(adminFailureText(l10n, failure)),
          const SizedBox(height: AppSpacing.s8),
          AdminButton(label: l10n.accountRetry, onPressed: onRetry),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s24),
      child: Text(l10n.adminLoading, style: AdminText.body.withColor(AppColors.ink2)),
    );
  }
}

/// Un dialog în mijlocul paginii (fără Material): alb, rază 16, cel mult 480 lățime.
Future<T?> showAdminDialog<T>(BuildContext context, {required WidgetBuilder builder}) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: true,
  barrierLabel: AppLocalizations.of(context).actionCancel,
  barrierColor: AppColors.darkGlass,
  transitionDuration: AppMotion.of(context, const Duration(milliseconds: 150)),
  pageBuilder: (context, _, _) => builder(context),
);

/// Conținutul unui dialog: titlu, explicație, câmpuri, eroare și butoane („Renunță” + acțiunea).
class AdminDialog extends StatelessWidget {
  const AdminDialog({
    super.key,
    required this.title,
    required this.confirmLabel,
    required this.onConfirm,
    this.subtitle,
    this.children = const [],
    this.error,
    this.danger = false,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final String? error;
  final String confirmLabel;
  final VoidCallback? onConfirm;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: title,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.s24),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadii.circular(AppRadii.card)),
                child: DefaultTextStyle(
                  style: AdminText.body.withColor(AppColors.ink),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(title.toUpperCase(), style: AdminText.h2.withColor(AppColors.ink)),
                      ),
                      if (subtitle case final subtitle?) ...[
                        const SizedBox(height: AppSpacing.s8),
                        Text(subtitle, style: AdminText.body.withColor(AppColors.ink2)),
                      ],
                      if (children.isNotEmpty) const SizedBox(height: AppSpacing.s20),
                      ...children,
                      if (error case final error?) ...[const SizedBox(height: AppSpacing.s16), AdminError(error)],
                      const SizedBox(height: AppSpacing.s24),
                      AdminActions(
                        children: [
                          AdminButton(label: l10n.actionCancel, onPressed: () => Navigator.of(context).pop()),
                          AdminButton(
                            label: confirmLabel,
                            variant: danger ? AdminButtonVariant.danger : AdminButtonVariant.primary,
                            onPressed: onConfirm,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dialogul cu un singur câmp de motiv (obligatoriu): „Respinge…”, ridicarea suspendării.
/// `true` după ce [action] a mers; eroarea serverului rămâne în dialog.
Future<bool> showReasonDialog(
  BuildContext context, {
  required String title,
  String? subtitle,
  required String fieldLabel,
  required String confirmLabel,
  required Future<void> Function(String reason) action,
  bool danger = false,
}) async =>
    await showAdminDialog<bool>(
      context,
      builder: (context) => _ReasonDialog(
        title: title,
        subtitle: subtitle,
        fieldLabel: fieldLabel,
        confirmLabel: confirmLabel,
        action: action,
        danger: danger,
      ),
    ) ??
    false;

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.subtitle,
    required this.fieldLabel,
    required this.confirmLabel,
    required this.action,
    required this.danger,
  });

  final String title;
  final String? subtitle;
  final String fieldLabel;
  final String confirmLabel;
  final Future<void> Function(String reason) action;
  final bool danger;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _reason = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    if (_reason.text.trim().isEmpty) {
      setState(() => _error = l10n.adminFailureReasonRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.action(_reason.text.trim());
      if (mounted) Navigator.of(context).pop(true);
    } on AdminException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = adminFailureText(l10n, e.failure);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AdminDialog(
    title: widget.title,
    subtitle: widget.subtitle,
    confirmLabel: widget.confirmLabel,
    danger: widget.danger,
    error: _error,
    onConfirm: _busy ? null : () => unawaited(_confirm()),
    children: [
      AppTextField(
        label: widget.fieldLabel,
        controller: _reason,
        maxLength: 300,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => unawaited(_confirm()),
      ),
    ],
  );
}

/// Un dialog de confirmare, fără câmpuri („Oprești anunțul?”, „Retragi rolul?”). `true` după ce
/// [action] a mers; eroarea serverului rămâne în dialog.
Future<bool> showActionDialog(
  BuildContext context, {
  required String title,
  String? subtitle,
  required String confirmLabel,
  required Future<void> Function() action,
  bool danger = false,
}) async =>
    await showAdminDialog<bool>(
      context,
      builder: (context) =>
          _ActionDialog(title: title, subtitle: subtitle, confirmLabel: confirmLabel, action: action, danger: danger),
    ) ??
    false;

class _ActionDialog extends StatefulWidget {
  const _ActionDialog({
    required this.title,
    required this.subtitle,
    required this.confirmLabel,
    required this.action,
    required this.danger,
  });

  final String title;
  final String? subtitle;
  final String confirmLabel;
  final Future<void> Function() action;
  final bool danger;

  @override
  State<_ActionDialog> createState() => _ActionDialogState();
}

class _ActionDialogState extends State<_ActionDialog> {
  bool _busy = false;
  String? _error;

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.action();
      if (mounted) Navigator.of(context).pop(true);
    } on AdminException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = adminFailureText(l10n, e.failure);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AdminDialog(
    title: widget.title,
    subtitle: widget.subtitle,
    confirmLabel: widget.confirmLabel,
    danger: widget.danger,
    error: _error,
    onConfirm: _busy ? null : () => unawaited(_confirm()),
  );
}

/// Eticheta unui câmp din panou (13/600), ca la [AppTextField].
class AdminFieldLabel extends StatelessWidget {
  const AdminFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s8),
    child: Text(text, style: AppTypography.inter(size: 13, weight: 600).withColor(AppColors.ink)),
  );
}

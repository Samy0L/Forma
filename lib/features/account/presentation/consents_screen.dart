import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/device/email_app.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../telemetry/domain/telemetry_event.dart';
import '../../telemetry/presentation/telemetry_providers.dart';
import '../data/account_repository.dart';
import '../domain/account_models.dart';
import '../domain/account_rules.dart';
import 'account_providers.dart';
import 'account_widgets.dart';
import 'consent_renewal_sheet.dart';
import 'pending_confirmation.dart';

/// Consimtaminte (2/3): Termenii (obligatoriu), datele de sănătate (separat, explicit) și cele
/// opționale. „Creează contul” trimite formularul și acordurile, cu versiunea fiecăruia.
///
/// Cu [manage] (Profil › Acorduri): aceleași carduri, cu Termenii deja acceptați (se retrag doar
/// ștergând contul) și „Salvează acordurile”, care trimite doar ce s-a schimbat. Când unele
/// acorduri au „da” pentru un text vechi (AcorduriTextNou), ele urcă primele, în grupul „Au text
/// nou”, cu „Accept” / „Nu accept” (niciunul ales la început); restul stau sub „Celelalte”.
class ConsentsScreen extends ConsumerStatefulWidget {
  const ConsentsScreen({super.key, this.manage = false});

  final bool manage;

  @override
  ConsumerState<ConsentsScreen> createState() => _ConsentsScreenState();
}

class _ConsentsScreenState extends ConsumerState<ConsentsScreen> {
  ConsentChoices _choices = const ConsentChoices();

  /// Acordurile de pe server, la deschiderea ecranului (doar cu [ConsentsScreen.manage]).
  ConsentChoices? _saved;

  /// Acordurile cu „da” pentru un text vechi, la deschiderea ecranului (doar cu
  /// [ConsentsScreen.manage]). Rămân în grupul „Au text nou” până la salvare.
  List<ConsentKind> _renewals = const [];

  /// Răspunsul ales pentru fiecare acord din [_renewals] (`null`: încă nu).
  Map<ConsentKind, bool?> _answers = const {};
  bool _busy = false;
  String? _error;
  late final TapGestureRecognizer _termsTap = TapGestureRecognizer();
  late final TapGestureRecognizer _privacyTap = TapGestureRecognizer();

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  void _openDocument(List<LegalDocument>? documents, ConsentKind kind) {
    final url = documents?.where((d) => d.kind == kind).firstOrNull?.url;
    if (url != null) unawaited(ref.read(linkOpenerProvider).open(url));
  }

  Future<void> _create(AccountRepository repository, List<LegalDocument> current) async {
    final l10n = AppLocalizations.of(context);
    final draft = ref.read(signUpDraftProvider);
    final documents = consentDocuments(_choices, current);
    if (!draft.isValid || documents == null) {
      setState(() => _error = l10n.accountFailureRejected);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final outcome = await repository.signUp(draft.toRequest(documents));
      ref.read(signUpDraftProvider.notifier).forgetPassword();
      if (!mounted) return;
      switch (outcome) {
        case SignUpOutcome.confirmationSent:
          // Fără să aștepte confirmarea: ConfirmaEmail are „Continuă cu planul”, iar Azi amintește.
          await ref.read(pendingConfirmationProvider.notifier).set(AccountRules.cleanEmail(draft.email));
          if (mounted) context.go(AppRoutes.accountConfirm);
        case SignUpOutcome.signedIn:
          ref.read(signUpDraftProvider.notifier).clear();
          ref.read(telemetryProvider).trackWhenOn(TelemetryEvent.accountCreated());
          // Contul e nou: fără plan, urmează chestionarul.
          context.go(ref.read(savedPlanProvider) == null ? AppRoutes.goal : AppRoutes.today);
      }
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = accountErrorText(l10n, error);
      });
    }
  }

  Future<void> _saveChanges(AccountRepository repository, List<LegalDocument> current, ConsentChoices saved) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await repository.recordConsents(ConsentState.changesWithRenewals(saved, _choices, _answers), current);
      ref.invalidate(accountConsentsProvider);
      if (mounted) context.canPop() ? context.pop() : context.go(AppRoutes.profile);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = accountErrorText(l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final repository = ref.watch(accountRepositoryProvider);
    final manage = widget.manage;
    if (manage && _saved == null) {
      final state = ref.watch(accountConsentsProvider).value;
      if (state != null) {
        _saved = state.choices;
        _choices = state.choices;
        _renewals = state.renewals;
        _answers = {for (final kind in _renewals) kind: null};
      }
    }
    final saved = _saved;
    final documentsState = ref.watch(legalDocumentsProvider);
    final documents = documentsState.value;
    final documentsFailed = documentsState.hasError && documents == null;
    _termsTap.onTap = () => _openDocument(documents, ConsentKind.terms);
    _privacyTap.onTap = () => _openDocument(documents, ConsentKind.privacy);
    final canCreate = _choices.canCreateAccount && documents != null && repository != null && !_busy;
    final changed = saved != null && ConsentState.changesWithRenewals(saved, _choices, _answers).isNotEmpty;
    final canSave = manage && changed && documents != null && repository != null && !_busy;

    final terms = _ConsentCard(
      color: p.surface,
      border: p.line,
      checkbox: AccountCheckbox(
        value: manage || _choices.termsAndPrivacy,
        semanticLabel: l10n.consentsTermsSemantic,
        onChanged: manage ? null : (value) => setState(() => _choices = _choices.copyWith(termsAndPrivacy: value)),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.consentsTermsTitle, style: AppTypography.inter(size: 14, weight: 600, lineHeight: 20)),
              Container(
                height: 20,
                padding: const EdgeInsets.symmetric(horizontal: 7),
                decoration: BoxDecoration(
                  border: Border.all(color: p.text),
                  borderRadius: AppRadii.circular(AppRadii.badge),
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(l10n.consentsRequired, style: AppTypography.inter(size: 11, weight: 700)),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Text.rich(
            TextSpan(
              children: templateSpans(l10n.consentsTermsText('{terms}', '{privacy}'), {
                'terms': linkSpan(l10n.consentsTermsLink, p.text, _termsTap),
                'privacy': linkSpan(l10n.consentsPrivacyLink, p.text, _privacyTap),
              }),
            ),
            style: AppTypography.inter(size: 14, lineHeight: 20).withColor(p.text2),
          ),
          if (manage) ...[
            const SizedBox(height: AppSpacing.s6),
            Text(l10n.consentsTermsAccepted, style: AppTypography.inter(size: 12, lineHeight: 16).withColor(p.text3)),
          ],
        ],
      ),
    );

    final health = _ConsentCard(
      color: AppColors.ink,
      checkbox: AccountCheckbox(
        value: _choices.healthData,
        onDark: true,
        semanticLabel: l10n.consentsHealthSemantic,
        onChanged: (value) => setState(() => _choices = _choices.copyWith(healthData: value)),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.consentsHealthTitle,
            style: AppTypography.inter(size: 14, weight: 600, lineHeight: 20).withColor(AppColors.onDark),
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            l10n.consentsHealthBody,
            style: AppTypography.inter(size: 14, lineHeight: 20).withColor(AppColors.onDark2),
          ),
          const SizedBox(height: AppSpacing.s8),
          Row(
            children: [
              const AppIcon(AppIcons.lock, size: 13, color: AppColors.volt, strokeWidth: 2.2),
              const SizedBox(width: AppSpacing.s6),
              Expanded(
                child: Text(
                  l10n.consentsHealthPhotos,
                  style: AppTypography.inter(size: 12).withColor(AppColors.onDark3),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return ScreenLayout(
      footerGap: AppSpacing.s20,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error?) AccountErrorLine(error),
          if (documentsFailed) ...[
            AccountErrorLine(l10n.consentsDocumentsError),
            SecondaryButton(
              label: l10n.accountRetry,
              variant: SecondaryButtonVariant.subtle,
              onPressed: () => ref.invalidate(legalDocumentsProvider),
            ),
            const SizedBox(height: AppSpacing.s8),
          ],
          if (manage && saved?.healthData == true && !_choices.healthData) ...[
            Semantics(
              liveRegion: true,
              child: InlineNote(icon: AppIcons.alert, text: l10n.consentsHealthWithdrawNote),
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
          // „Nu accept” la textul nou pentru datele de sănătate șterge copia din cont, ca retragerea.
          if (_answers[ConsentKind.healthData] == false) ...[
            Semantics(
              liveRegion: true,
              child: InlineNote(icon: AppIcons.alert, text: l10n.healthRenewalDeclineNote),
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
          if (manage && saved?.equipmentRecognition == true && !_choices.equipmentRecognition) ...[
            Semantics(
              liveRegion: true,
              child: InlineNote(icon: AppIcons.alert, text: l10n.consentsRecognitionWithdrawNote),
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
          if (manage)
            PrimaryButton.centered(
              label: l10n.consentsManageSave,
              onPressed: canSave ? () => _saveChanges(repository, documents, saved) : null,
            )
          else
            PrimaryButton.centered(
              label: l10n.consentsCreate,
              onPressed: canCreate ? () => _create(repository, documents) : null,
            ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            manage || _choices.canCreateAccount ? l10n.consentsHintSaved : l10n.consentsHintRequired,
            textAlign: TextAlign.center,
            style: AppTypography.inter(size: 12, lineHeight: 17).withColor(p.text2),
          ),
        ],
      ),
      children: [
        if (manage)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppBackButton(onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.profile)),
          )
        else
          const OnboardingProgress(step: 2, total: 3),
        const SizedBox(height: 22),
        ScreenTitle(title: l10n.consentsTitle, lead: l10n.consentsLead),
        if (_renewals.isNotEmpty)
          ..._renewalLayout(context, l10n)
        else ...[
        const SizedBox(height: AppSpacing.s16),
        terms,
        const SizedBox(height: AppSpacing.s8),
        health,
        const SizedBox(height: AppSpacing.s14),
        Text(
          l10n.consentsOptional.toUpperCase(),
          style: AppTypography.inter(size: 12, weight: 600, letterSpacingEm: 0.06).withColor(p.text2),
        ),
        const SizedBox(height: AppSpacing.s6),
        _OptionalRow(
          title: l10n.consentsAnalyticsTitle,
          subtitle: l10n.consentsAnalyticsBody,
          value: _choices.analytics,
          onChanged: (value) => setState(() => _choices = _choices.copyWith(analytics: value)),
        ),
        _OptionalRow(
          title: l10n.consentsMarketingTitle,
          subtitle: l10n.consentsMarketingBody,
          value: _choices.marketing,
          onChanged: (value) => setState(() => _choices = _choices.copyWith(marketing: value)),
        ),
        // Cerut la prima scanare (nu la crearea contului); aici se retrage sau se dă din nou.
        if (manage)
          _OptionalRow(
            title: l10n.consentsRecognitionTitle,
            subtitle: l10n.consentsRecognitionBody,
            value: _choices.equipmentRecognition,
            onChanged: (value) => setState(() => _choices = _choices.copyWith(equipmentRecognition: value)),
          ),
        ],
      ],
    );
  }

  /// Grupul „Au text nou” și cardul „Celelalte” (AcorduriTextNou).
  List<Widget> _renewalLayout(BuildContext context, AppLocalizations l10n) {
    final p = context.palette;
    final groupStyle = AppTypography.inter(size: 12, weight: 600, letterSpacingEm: 0.06).withColor(p.text2);
    Widget group(String text) => Semantics(
      header: true,
      label: text,
      excludeSemantics: true,
      child: Text(text.toUpperCase(), style: groupStyle),
    );

    String title(ConsentKind kind) => switch (kind) {
      ConsentKind.healthData => l10n.consentsHealthTitle,
      ConsentKind.analytics => l10n.consentsAnalyticsTitle,
      ConsentKind.marketing => l10n.consentsMarketingTitle,
      _ => l10n.consentsRecognitionTitle,
    };
    String body(ConsentKind kind) => switch (kind) {
      ConsentKind.healthData => l10n.consentsHealthShort,
      ConsentKind.analytics => l10n.consentsAnalyticsBody,
      ConsentKind.marketing => l10n.consentsMarketingBody,
      _ => l10n.consentsRecognitionBody,
    };
    String pending(ConsentKind kind) => switch (kind) {
      ConsentKind.healthData => l10n.consentsRenewalPendingHealth,
      ConsentKind.analytics => l10n.consentsRenewalPendingAnalytics,
      ConsentKind.marketing => l10n.consentsRenewalPendingMarketing,
      _ => l10n.consentsRenewalPendingRecognition,
    };
    bool value(ConsentKind kind) => switch (kind) {
      ConsentKind.healthData => _choices.healthData,
      ConsentKind.analytics => _choices.analytics,
      ConsentKind.marketing => _choices.marketing,
      _ => _choices.equipmentRecognition,
    };
    void toggle(ConsentKind kind, bool on) => setState(
      () => _choices = switch (kind) {
        ConsentKind.healthData => _choices.copyWith(healthData: on),
        ConsentKind.analytics => _choices.copyWith(analytics: on),
        ConsentKind.marketing => _choices.copyWith(marketing: on),
        _ => _choices.copyWith(equipmentRecognition: on),
      },
    );
    void answer(ConsentKind kind, bool accepted) => setState(() => _answers = {..._answers, kind: accepted});

    final others = [
      for (final kind in const [
        ConsentKind.healthData,
        ConsentKind.analytics,
        ConsentKind.marketing,
        ConsentKind.equipmentRecognition,
      ])
        if (!_renewals.contains(kind)) kind,
    ];

    return [
      const SizedBox(height: AppSpacing.s20),
      group(l10n.consentsChangedGroup),
      const SizedBox(height: AppSpacing.s8),
      for (final (i, kind) in _renewals.indexed) ...[
        if (i > 0) const SizedBox(height: AppSpacing.s10),
        _RenewalCard(
          key: Key('consents-renewal-${kind.name}'),
          title: title(kind),
          text: body(kind),
          status: switch (_answers[kind]) {
            null => pending(kind),
            true => l10n.consentsRenewalWillAccept,
            false => l10n.consentsRenewalStaysOff,
          },
          answer: _answers[kind],
          onAnswer: (accepted) => answer(kind, accepted),
          onRead: () async {
            final chosen = await showConsentRenewalSheet(context, kind);
            if (chosen != null && mounted) answer(kind, chosen);
          },
        ),
      ],
      const SizedBox(height: 22),
      group(l10n.consentsOthersGroup),
      const SizedBox(height: AppSpacing.s8),
      Container(
        key: const Key('consents-others'),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: AppRadii.circular(AppRadii.cardLarge),
          border: Border.all(color: p.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TermsRow(
              title: l10n.consentsTermsTitle,
              text: l10n.consentsTermsRowText,
              accepted: l10n.consentsTermsAcceptedIcon,
            ),
            for (final kind in others) ...[
              Container(height: 1, color: p.lineSoft),
              _SwitchRow(
                title: title(kind),
                text: body(kind),
                value: value(kind),
                onChanged: (on) => toggle(kind, on),
              ),
            ],
          ],
        ),
      ),
    ];
  }
}

/// Cardul unui acord: padding 14, bifa de 24 la stânga și textul la 12 px de ea. Zona de atingere
/// a bifei are 44 și iese 10 px în jurul ei (margin -10 în design), tot în interiorul cardului.
class _ConsentCard extends StatelessWidget {
  const _ConsentCard({required this.color, required this.checkbox, required this.content, this.border});

  final Color color;
  final Color? border;
  final Widget checkbox;
  final Widget content;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: color,
      border: border == null ? null : Border.all(color: border!),
      borderRadius: AppRadii.circular(AppRadii.card),
    ),
    child: Stack(
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(14 + 24 + 12, 14, 14, 14), child: content),
        PositionedDirectional(start: 4, top: 4, child: checkbox),
      ],
    ),
  );
}

/// Rândul unui acord opțional: min 60, padding 6, linie `line` jos, titlu 15/600, text 13/18.
class _OptionalRow extends StatelessWidget {
  const _OptionalRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.line)),
      ),
      child: Row(
        children: [
          Expanded(
            // Titlul îl spune comutatorul.
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.bodyStrong.withColor(p.text)),
                  Text(subtitle, style: AppTypography.inter(size: 13, lineHeight: 18).withColor(p.text3)),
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

/// Un acord cu text nou (AcorduriTextNou): card alb, rază 18, padding 14; titlul 16/600 cu
/// eticheta „TEXT NOU”, descrierea, starea de acum, „Citește textul nou” și două butoane egale.
class _RenewalCard extends StatelessWidget {
  const _RenewalCard({
    super.key,
    required this.title,
    required this.text,
    required this.status,
    required this.answer,
    required this.onAnswer,
    required this.onRead,
  });

  final String title;
  final String text;
  final String status;
  final bool? answer;
  final ValueChanged<bool> onAnswer;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    // Grupul se citește „Datele de sănătate în cont, text nou”; titlul și eticheta nu se mai repetă.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.consentsRenewalCardSemantics(title),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s14),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: AppRadii.circular(AppRadii.cardLarge),
          border: Border.all(color: p.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Row(
                children: [
                  Expanded(child: Text(title, style: AppTypography.inter(size: 16, weight: 600).withColor(p.text))),
                  const SizedBox(width: AppSpacing.s8),
                  Container(
                    height: 22,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: AppColors.volt, borderRadius: AppRadii.circular(AppRadii.pill)),
                    child: Text(
                      l10n.consentsNewTextTag,
                      style: AppTypography.inter(size: 11, weight: 700, letterSpacingEm: 0.04).withColor(AppColors.ink),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s6),
            Text(text, style: AppTypography.inter(size: 14, lineHeight: 20).withColor(p.text2)),
            const SizedBox(height: AppSpacing.s8),
            Semantics(
              liveRegion: true,
              child: Text(status, style: AppTypography.inter(size: 13, lineHeight: 18).withColor(p.text)),
            ),
            const SizedBox(height: AppSpacing.s4),
            Pressable(
              onTap: onRead,
              touchZoneAlignment: AlignmentDirectional.centerStart.resolve(Directionality.of(context)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
                child: Align(
                  widthFactor: 1,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.consentsRenewalRead,
                    style: AppTypography.inter(size: 14, weight: 600).withColor(p.text),
                  ),
                ),
              ),
            ),
            // Linkul are 44 în layout și zona de 48: 4 px până la butoane, ca zonele să nu se atingă.
            const SizedBox(height: AppSpacing.s4),
            Row(
              children: [
                Expanded(
                  child: _AnswerButton(
                    label: l10n.consentRenewalAccept,
                    pressed: answer == true,
                    onTap: () => onAnswer(true),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: _AnswerButton(
                    label: l10n.consentRenewalDecline,
                    pressed: answer == false,
                    onTap: () => onAnswer(false),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// „Accept” / „Nu accept”: 48, rază 12, contur 1,5; ales: plin (`aria-pressed` din design, citit
/// ca selectat).
class _AnswerButton extends StatelessWidget {
  const _AnswerButton({required this.label, required this.pressed, required this.onTap});

  final String label;
  final bool pressed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable.builder(
      onTap: onTap,
      selected: pressed,
      builder: (context, down) => Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: pressed ? p.selectedFill : (down ? p.pressedFill : p.surface),
          borderRadius: AppRadii.circular(AppRadii.control),
          border: Border.all(color: pressed ? p.selectedFill : p.chipLine, width: 1.5),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.inter(size: 15, weight: 700).withColor(pressed ? p.onSelectedFill : p.text),
        ),
      ),
    );
  }
}

/// Termenii sub „Celelalte”: obligatorii, cu bifă, fără comutator.
class _TermsRow extends StatelessWidget {
  const _TermsRow({required this.title, required this.text, required this.accepted});

  final String title;
  final String text;
  final String accepted;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.bodyStrong.withColor(p.text)),
                const SizedBox(height: 3),
                Text(text, style: AppTypography.inter(size: 13, lineHeight: 18).withColor(p.text2)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s2),
            child: Semantics(
              label: accepted,
              child: AppIcon(AppIcons.check, size: 22, strokeWidth: 2.4, color: p.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// Un acord fără text nou sub „Celelalte”: padding 14, titlul 15/600, textul 13/18, comutatorul.
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.title, required this.text, required this.value, required this.onChanged});

  final String title;
  final String text;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s14),
      child: Row(
        children: [
          Expanded(
            // Titlul îl spune comutatorul.
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.bodyStrong.withColor(p.text)),
                  const SizedBox(height: 3),
                  Text(text, style: AppTypography.inter(size: 13, lineHeight: 18).withColor(p.text2)),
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

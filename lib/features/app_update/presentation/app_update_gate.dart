import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/backend/backend.dart';
import '../../../core/device/email_app.dart';
import '../../../core/device/installed_version.dart';
import '../../../core/domain/app_version.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../telemetry/domain/telemetry_event.dart';
import '../../telemetry/presentation/track_when_visible.dart';
import '../data/app_requirements_repository.dart';

/// Cu server, versiunea minimă de pe server; fără server, nicio verificare.
final appRequirementsRepositoryProvider = Provider<AppRequirementsRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : SupabaseAppRequirementsRepository(client);
});

/// `android` / `ios`; pe alte platforme nu se verifică nimic.
final updatePlatformProvider = Provider<String?>(
  (ref) => switch (defaultTargetPlatform) {
    TargetPlatform.android => 'android',
    TargetPlatform.iOS => 'ios',
    _ => null,
  },
);

/// Dacă trebuie actualizată aplicația și, dacă serverul îl are, linkul spre magazin.
class AppUpdateStatus {
  const AppUpdateStatus({this.required = false, this.store});

  static const AppUpdateStatus none = AppUpdateStatus();

  final bool required;
  final Uri? store;
}

/// Versiunea instalată e mai veche decât minimul de pe server. Fără server, fără internet sau cu
/// o versiune necunoscută, nu blochează nimic.
final updateRequiredProvider = FutureProvider<AppUpdateStatus>((ref) async {
  final repository = ref.watch(appRequirementsRepositoryProvider);
  final platform = ref.watch(updatePlatformProvider);
  final installed = ref.watch(installedVersionProvider);
  if (repository == null || platform == null || installed == null) return AppUpdateStatus.none;
  try {
    final requirement = await repository.requirement(platform).timeout(const Duration(seconds: 10));
    return AppUpdateStatus(
      required: AppVersion.mustUpdate(installed: installed, minimum: requirement.minimum),
      store: requirement.store,
    );
  } on Object catch (error) {
    debugPrint('Forma: versiunea minimă nu s-a putut citi ($error)');
    return AppUpdateStatus.none;
  }
});

/// Peste toată aplicația: dacă versiunea e prea veche, „Actualizează aplicația”. Verificarea se
/// face la pornire și la fiecare revenire în aplicație. Aplicația rămâne dedesubt, oprită.
class AppUpdateGate extends ConsumerStatefulWidget {
  const AppUpdateGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppUpdateGate> createState() => _AppUpdateGateState();
}

class _AppUpdateGateState extends ConsumerState<AppUpdateGate> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => ref.invalidate(updateRequiredProvider));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // În timpul unei verificări noi rămâne rezultatul de dinainte.
    final blocked = ref.watch(updateRequiredProvider).value?.required ?? false;
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: blocked,
          child: TickerMode(enabled: !blocked, child: widget.child),
        ),
        if (blocked)
          TrackWhenVisible(
            waitForStart: true,
            event: (ref) =>
                TelemetryEvent.updateRequiredShown(storeLink: ref.read(updateRequiredProvider).value?.store != null),
            child: const AppUpdateScreen(),
          ),
      ],
    );
  }
}

/// „Actualizează aplicația”: fără design propriu, din componentele existente. „Deschide magazinul”
/// apare doar când serverul are un link valid spre magazinul platformei.
class AppUpdateScreen extends ConsumerWidget {
  const AppUpdateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final installed = ref.watch(installedVersionProvider);
    final status = ref.watch(updateRequiredProvider);
    final checking = status.isLoading;
    final store = status.value?.store;
    final version = installed == null ? '' : '${installed.major}.${installed.minor}.${installed.patch}';
    return ScreenLayout(
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (store != null) ...[
            PrimaryButton.centered(
              label: l10n.appUpdateOpenStore,
              onPressed: () => ref.read(linkOpenerProvider).open(store),
            ),
            const SizedBox(height: AppSpacing.s8),
          ],
          SecondaryButton(
            label: l10n.appUpdateRetry,
            onPressed: checking ? null : () => ref.invalidate(updateRequiredProvider),
          ),
        ],
      ),
      children: [
        ScreenTitle(title: l10n.appUpdateTitle, lead: l10n.appUpdateLead(version)),
        const SizedBox(height: AppSpacing.s20),
        InlineNote(icon: AppIcons.lock, style: InlineNoteStyle.body, text: l10n.appUpdateData),
      ],
    );
  }
}

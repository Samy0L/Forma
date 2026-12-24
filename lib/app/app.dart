import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

import '../core/theme/theme.dart';
import '../core/time/clock.dart';
import '../core/widgets/pressable.dart';
import '../features/account/presentation/pending_confirmation.dart';
import '../features/app_update/presentation/app_update_gate.dart';
import '../features/calendar/presentation/calendar_controller.dart';
import '../features/catalog/presentation/catalog_providers.dart';
import '../features/photos/presentation/photo_reminder_sync.dart';
import '../features/sync/presentation/account_binding.dart';
import '../features/sync/presentation/health_sync_controller.dart';
import '../l10n/app_localizations.dart';
import 'account_links.dart';
import 'app_theme.dart';
import 'locale_provider.dart';
import 'notification_navigation.dart';
import '../features/telemetry/presentation/telemetry_providers.dart';
import 'router.dart';

class FormaApp extends ConsumerStatefulWidget {
  const FormaApp({super.key});

  @override
  ConsumerState<FormaApp> createState() => _FormaAppState();
}

class _FormaAppState extends ConsumerState<FormaApp> {
  // La revenirea în aplicație, ziua de azi se citește din nou (telefonul poate fi stat noaptea
  // cu aplicația în fundal, când temporizatorul de la miezul nopții nu rulează).
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => ref.read(currentDayProvider.notifier).refresh());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    // Reminderele pentru poze se refac la pornire, la o sesiune nouă și la fiecare schimbare din plan.
    ref.watch(photoReminderSyncProvider);
    // Antrenamentele din calendarul telefonului (doar dacă sincronizarea e pornită).
    ref.watch(calendarAutoSyncProvider);
    ref.watch(accountBindingWatchProvider);
    ref.watch(pendingConfirmationWatchProvider);
    ref.watch(healthAutoSyncProvider);
    // Catalogul nou de pe server, pentru pornirea următoare.
    ref.watch(catalogRefreshProvider);
    // Linkurile din emailurile contului (parolă uitată, linkuri expirate).
    ref.watch(accountLinkNavigationProvider);
    // Statistici anonime și rapoarte de erori, doar cu acord (pasul 15).
    ref.watch(telemetryRunnerProvider);
    // Atingerea reminderului pentru poze deschide Comparatorul.
    ref.watch(notificationNavigationProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: locale,
      supportedLocales: AppLocales.supported,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
      // Stilul de text implicit și paleta deschisă pentru tot arborele (fără Scaffold/Material).
      // Peste tot, „Actualizează aplicația” când versiunea e sub minimul de pe server.
      // Zonele de atingere de 48 trec peste locul din layout (vezi `TouchZoneScope`).
      builder: (context, child) => TouchZoneScope(
        child: AppPaletteScope.light(
          child: DefaultTextStyle(
            style: AppTypography.body.withColor(AppColors.ink),
            child: AppUpdateGate(child: child ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/theme.dart';
import '../core/widgets/widgets.dart';
import '../features/community/domain/group_request.dart';
import '../features/community/presentation/community_providers.dart';
import '../l10n/app_localizations.dart';

/// Ecranele principale (Azi, Plan, Progres, Comunitate, Profil) cu bara de taburi dedesubt.
/// Fiecare tab își păstrează starea și istoricul de navigare.
///
/// Punctul de pe Comunitate: mesaje noi de la alții, cât timp utilizatorul e pe alt tab. Pe tabul
/// Comunității, mesajele care sosesc sunt văzute pe loc.
///
/// Punctul pentru moderatori (DESIGN-ajustari.md §4): cât timp au raportări deschise în grupurile lor,
/// pe orice tab. Dispare când nu mai e niciuna deschisă, nu la deschiderea tabului. Numărul se cere
/// din nou la revenirea în aplicație, la fiecare atingere a tabului Comunitate și după o decizie.
class TabShell extends ConsumerStatefulWidget {
  const TabShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<TabShell> createState() => _TabShellState();
}

class _TabShellState extends ConsumerState<TabShell> {
  late final AppLifecycleListener _lifecycle;

  StatefulNavigationShell get shell => widget.shell;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => ref.invalidate(moderationSummaryProvider));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = AppTab.values[shell.currentIndex];
    void markSeen() {
      final latest = ref.read(communityLatestProvider).value;
      if (latest != null) unawaited(ref.read(communitySettingsProvider.notifier).markSeen(latest));
    }

    ref.listen(communityLatestProvider, (_, _) {
      if (current == AppTab.community) markSeen();
    });
    final notice = current == AppTab.community ? null : ref.watch(communityNoticeProvider);
    // Și pe tabul Comunitate: raportările rămân de verificat până la o decizie.
    final reports = (ref.watch(moderationSummaryProvider).value?.open ?? 0) > 0;
    final l10n = AppLocalizations.of(context);
    // Cu tastatura deschisă (chatul din Comunitate), bara de taburi se ascunde și ecranul se
    // oprește deasupra tastaturii (nu există Scaffold care să facă asta).
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return ColoredBox(
      color: context.palette.background,
      child: Column(
        children: [
          // Bara de taburi ocupă zona de jos a sistemului; ecranele de deasupra nu o mai rezervă.
          Expanded(
            child: MediaQuery.removeViewInsets(
              context: context,
              removeBottom: true,
              child: Builder(
                builder: (context) => MediaQuery.removePadding(context: context, removeBottom: true, child: shell),
              ),
            ),
          ),
          if (keyboard > 0)
            SizedBox(height: keyboard)
          else
            AppTabBar(
              current: current,
              unread: {
                if (notice != null)
                  AppTab.community: switch (notice) {
                    CommunityNotice.messages => l10n.tabUnread(l10n.tabCommunity),
                    CommunityNotice.groupAnswer => l10n.tabGroupAnswer(l10n.tabCommunity),
                  },
              },
              badges: {if (reports) AppTab.community: l10n.tabModeration(l10n.tabCommunity)},
              // Pe tabul curent, încă o atingere duce la începutul lui.
              onSelected: (tab) {
                if (tab == AppTab.community) {
                  markSeen();
                  ref.invalidate(moderationSummaryProvider);
                  // Răspunsul la o cerere în așteptare vine de la admin: se întreabă serverul la fiecare deschidere.
                  if (ref.read(groupRequestProvider).value?.step == GroupRequestStep.mine) {
                    ref.invalidate(groupRequestProvider);
                  }
                }
                shell.goBranch(tab.index, initialLocation: tab.index == shell.currentIndex);
              },
            ),
        ],
      ),
    );
  }
}

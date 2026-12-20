import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/theme.dart';
import '../core/widgets/widgets.dart';

/// Ecranele principale (Azi, Plan, Progres, Comunitate, Profil) cu bara de taburi dedesubt.
/// Fiecare tab își păstrează starea și istoricul de navigare.
class TabShell extends StatelessWidget {
  const TabShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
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
              current: AppTab.values[shell.currentIndex],
              // Pe tabul curent, încă o atingere duce la începutul lui.
              onSelected: (tab) => shell.goBranch(tab.index, initialLocation: tab.index == shell.currentIndex),
            ),
        ],
      ),
    );
  }
}

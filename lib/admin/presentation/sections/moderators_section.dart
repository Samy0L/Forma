import 'package:flutter/widgets.dart';

import '../../../l10n/app_localizations.dart';
import '../admin_providers.dart';
import '../admin_shell.dart';
import '../admin_widgets.dart';

/// Vine în pasul 13D.
class AdminModeratorsSection extends StatelessWidget {
  const AdminModeratorsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AdminPageHeader(title: adminSectionLabel(l10n, AdminSection.moderators), subtitle: l10n.adminComingSoon);
  }
}

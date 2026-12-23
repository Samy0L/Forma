import 'package:flutter/widgets.dart';

import '../../../l10n/app_localizations.dart';
import '../admin_providers.dart';
import '../admin_shell.dart';
import '../admin_widgets.dart';

/// Vine în pasul 13D.
class AdminUsersSection extends StatelessWidget {
  const AdminUsersSection({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AdminPageHeader(title: adminSectionLabel(l10n, AdminSection.users), subtitle: l10n.adminComingSoon);
  }
}

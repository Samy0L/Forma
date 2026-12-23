import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../domain/admin_models.dart';
import '../admin_picker.dart';
import '../admin_providers.dart';
import '../admin_widgets.dart';
import 'users_section.dart';

/// „Zona, județ”, cu „fără grupuri încă” dacă zona nu are grupuri.
String adminAreaDetail(AppLocalizations l10n, AdminArea area) =>
    area.hasGroups ? area.county : '${area.county} · ${l10n.adminAreaNoGroups}';

/// „Moderator local”: contul (dacă nu vine din tabelul utilizatorilor) și zona. Serverul verifică
/// vârsta, zona de domiciliu și grupurile. `true` dacă rolul s-a dat.
Future<bool> showGrantModeratorDialog(BuildContext context, {AdminUser? user}) async =>
    await showAdminDialog<bool>(context, builder: (context) => _GrantDialog(user: user)) ?? false;

class _GrantDialog extends ConsumerStatefulWidget {
  const _GrantDialog({required this.user});

  final AdminUser? user;

  @override
  ConsumerState<_GrantDialog> createState() => _GrantDialogState();
}

class _GrantDialogState extends ConsumerState<_GrantDialog> {
  late AdminUser? _user = widget.user;
  AdminArea? _area;
  bool _busy = false;
  String? _error;

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    final user = _user;
    final area = _area;
    if (user == null || area == null) {
      setState(() => _error = user == null ? l10n.adminUserRequired : l10n.adminAreaRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await runAdminAction(ref, (r) => r.grantModerator(user.userId, area.id));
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(adminRepositoryProvider);
    final fixed = widget.user;
    return AdminDialog(
      title: fixed == null ? l10n.adminGrantTitle : l10n.adminGrantTitleFor(fixed.displayName),
      subtitle: l10n.adminGrantLead,
      confirmLabel: l10n.adminGrant,
      error: _error,
      onConfirm: _busy ? null : () => unawaited(_confirm()),
      children: [
        if (fixed == null) ...[
          AdminSearchPicker<AdminUser>(
            label: l10n.adminUserSearchLabel,
            search: repository.searchUsers,
            titleOf: (user) => user.displayName,
            detailOf: (user) => adminPlaceText(l10n, user.locality, user.county),
            selected: _user,
            onSelected: (user) => setState(() => _user = user),
          ),
          const SizedBox(height: AppSpacing.s16),
        ],
        AdminSearchPicker<AdminArea>(
          label: l10n.adminAreaSearchLabel,
          search: repository.searchAreas,
          titleOf: (area) => area.name,
          detailOf: (area) => adminAreaDetail(l10n, area),
          selected: _area,
          onSelected: (area) => setState(() => _area = area),
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../domain/admin_models.dart';
import 'admin_providers.dart';
import 'admin_widgets.dart';

/// Alegerea unui cont sau a unei zone într-un dialog: câmpul de căutare cu „Caută”, rezultatele
/// dedesubt; după alegere, rândul ales cu „Schimbă”.
class AdminSearchPicker<T> extends ConsumerStatefulWidget {
  const AdminSearchPicker({
    super.key,
    required this.label,
    required this.search,
    required this.titleOf,
    required this.selected,
    required this.onSelected,
    this.detailOf,
  });

  final String label;

  /// Aruncă [AdminException] (de exemplu prea puține litere).
  final Future<List<T>> Function(String query) search;
  final String Function(T item) titleOf;
  final String? Function(T item)? detailOf;
  final T? selected;
  final ValueChanged<T?> onSelected;

  /// Câte rezultate se văd.
  static const int maxResults = 8;

  @override
  ConsumerState<AdminSearchPicker<T>> createState() => _AdminSearchPickerState<T>();
}

class _AdminSearchPickerState<T> extends ConsumerState<AdminSearchPicker<T>> {
  final _query = TextEditingController();
  List<T>? _results;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final l10n = AppLocalizations.of(context);
    final query = _query.text.trim();
    if (query.runes.length < 2) {
      setState(() => _error = l10n.adminFailureQueryTooShort);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final results = await widget.search(query);
      if (mounted) setState(() => _results = results);
    } on AdminException catch (e) {
      if (e.failure == AdminFailure.notAdmin || e.failure == AdminFailure.mfaRequired) {
        unawaited(ref.read(adminSessionProvider.notifier).recheck());
      }
      if (mounted) setState(() => _error = adminFailureText(l10n, e.failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selected = widget.selected;
    if (selected != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AdminFieldLabel(widget.label),
          Container(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.s14, end: AppSpacing.s6),
            constraints: const BoxConstraints(minHeight: 48),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              border: Border.all(color: AppColors.lineStrong),
              borderRadius: AppRadii.circular(AppRadii.control),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
                    child: AdminCellLines(title: widget.titleOf(selected), detail: widget.detailOf?.call(selected)),
                  ),
                ),
                AdminButton(
                  label: l10n.adminChange,
                  semanticLabel: l10n.adminActionFor(l10n.adminChange, widget.label),
                  onPressed: () => widget.onSelected(null),
                ),
              ],
            ),
          ),
        ],
      );
    }
    final results = _results;
    final error = _error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: AppTextField(
                label: widget.label,
                controller: _query,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => unawaited(_search()),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Padding(
              // Butonul (36) la mijlocul câmpului (48).
              padding: const EdgeInsets.only(bottom: AppSpacing.s6),
              child: AdminButton(
                label: l10n.adminSearchAction,
                semanticLabel: l10n.adminActionFor(l10n.adminSearchAction, widget.label),
                onPressed: _busy ? null : () => unawaited(_search()),
              ),
            ),
          ],
        ),
        if (error != null) ...[const SizedBox(height: AppSpacing.s8), AdminError(error)],
        if (results != null) ...[
          const SizedBox(height: AppSpacing.s8),
          if (results.isEmpty)
            Text(l10n.adminSearchEmpty, style: AdminText.small.withColor(AppColors.ink2))
          else
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.line),
                borderRadius: AppRadii.circular(AppRadii.inner),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, item) in results.take(AdminSearchPicker.maxResults).indexed)
                    _ResultRow(
                      title: widget.titleOf(item),
                      detail: widget.detailOf?.call(item),
                      divider: index > 0,
                      onTap: () => widget.onSelected(item),
                    ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.title, required this.detail, required this.divider, required this.onTap});

  final String title;
  final String? detail;
  final bool divider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable.builder(
    onTap: onTap,
    semanticLabel: detail == null ? title : '$title, $detail',
    excludeChildSemantics: true,
    feedback: PressFeedback.none,
    builder: (context, pressed) => Container(
      constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s8),
      decoration: BoxDecoration(
        color: pressed ? AppColors.pressed : AppColors.surface,
        border: divider ? const Border(top: BorderSide(color: AppColors.lineSoft)) : null,
      ),
      alignment: AlignmentDirectional.centerStart,
      child: AdminCellLines(title: title, detail: detail, strong: false),
    ),
  );
}

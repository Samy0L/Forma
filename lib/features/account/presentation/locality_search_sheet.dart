import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/account_repository.dart';
import '../domain/account_models.dart';

/// „Comuna Florești · Cluj” / „Municipiu · Cluj” (localitatea e chiar orașul).
String localityDetail(AppLocalizations l10n, Locality locality) {
  final area = locality.isSeat
      ? switch (locality.uatKind) {
          UatKind.municipality => l10n.localityKindMunicipality,
          UatKind.town => l10n.localityKindTown,
          UatKind.commune => l10n.localityKindCommune,
        }
      : switch (locality.uatKind) {
          UatKind.municipality => l10n.localityOfMunicipality(locality.uatName),
          UatKind.town => l10n.localityOfTown(locality.uatName),
          UatKind.commune => l10n.localityOfCommune(locality.uatName),
        };
  return l10n.localityDetail(area, locality.countyName);
}

/// Alegerea localității din lista oficială (ContNou › Localitate). Designul arată doar câmpul:
/// căutarea se face într-o foaie, ca rezultatele să aibă loc deasupra tastaturii.
Future<Locality?> showLocalitySearch(BuildContext context, AccountRepository repository) =>
    showAppBottomSheet<Locality>(
      context: context,
      builder: (context) => LocalitySearchSheet(repository: repository),
    );

class LocalitySearchSheet extends StatefulWidget {
  const LocalitySearchSheet({super.key, required this.repository});

  final AccountRepository repository;

  /// Pauza de după ultima literă, înainte de căutare.
  static const Duration debounce = Duration(milliseconds: 300);

  @override
  State<LocalitySearchSheet> createState() => _LocalitySearchSheetState();
}

enum _Status { typing, loading, done, failed }

class _LocalitySearchSheetState extends State<LocalitySearchSheet> {
  final _query = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  _Status _status = _Status.typing;
  List<Locality> _results = const [];
  int _request = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed(String value) {
    _timer?.cancel();
    if (value.trim().length < 2) {
      _request++;
      setState(() {
        _status = _Status.typing;
        _results = const [];
      });
      return;
    }
    _timer = Timer(LocalitySearchSheet.debounce, _search);
  }

  Future<void> _search() async {
    final request = ++_request;
    setState(() => _status = _Status.loading);
    try {
      final results = await widget.repository.searchLocalities(_query.text.trim());
      if (!mounted || request != _request) return;
      setState(() {
        _results = results;
        _status = _Status.done;
      });
    } on Object {
      if (!mounted || request != _request) return;
      setState(() => _status = _Status.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final media = MediaQuery.of(context);
    final note = switch (_status) {
      _Status.typing => l10n.localityTypeMore,
      _Status.failed => l10n.localityError,
      _Status.done when _results.isEmpty => l10n.localityNone,
      _ => null,
    };
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: AppBottomSheet(
        title: l10n.localityTitle,
        subtitle: l10n.localitySubtitle,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.s16),
            AppTextField(
              label: l10n.localitySearchLabel,
              controller: _query,
              focusNode: _focus,
              placeholder: l10n.signUpLocalityPlaceholder,
              leadingIcon: AppIcons.search,
              textInputAction: TextInputAction.search,
              textCapitalization: TextCapitalization.words,
              maxLength: 60,
              onChanged: _changed,
              onSubmitted: (_) {
                _timer?.cancel();
                if (_query.text.trim().length >= 2) unawaited(_search());
              },
            ),
            const SizedBox(height: AppSpacing.s8),
            ConstrainedBox(
              // Cât încape deasupra tastaturii, dar cel puțin câteva rânduri.
              constraints: BoxConstraints(
                maxHeight: (media.size.height - media.viewInsets.bottom - 320).clamp(168, 380),
              ),
              child: note != null
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(note, style: AppTypography.small.withColor(p.text3)),
                      ),
                    )
                  : _status == _Status.loading && _results.isEmpty
                  ? const SizedBox(height: 56)
                  : ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final locality = _results[index];
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: p.line)),
                          ),
                          child: ListRow(
                            title: locality.name,
                            subtitle: localityDetail(l10n, locality),
                            onTap: () => Navigator.of(context).pop(locality),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/device/approximate_location.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/account_repository.dart';
import '../data/locality_atlas_source.dart';
import '../domain/account_models.dart';
import '../domain/locality_atlas.dart';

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

/// Alegerea localității din lista oficială (ContNou › Localitate, Profil › Localitate). Designul
/// arată doar câmpul: căutarea se face într-o foaie, ca rezultatele să aibă loc deasupra tastaturii.
/// Primul rând propune localitățile din apropiere, calculate pe telefon din locația aproximativă.
/// Cu [change] (schimbarea din Profil sau din Comunitate), subtitlul amintește limita de 30 de zile.
Future<Locality?> showLocalitySearch(BuildContext context, AccountRepository repository, {bool change = false}) =>
    showAppBottomSheet<Locality>(
      context: context,
      builder: (context) => LocalitySearchSheet(repository: repository, change: change),
    );

/// Localitatea s-a schimbat în ultimele 30 de zile: data de la care se poate schimba din nou.
Future<void> showLocalityLocked(BuildContext context, DateTime until) => showAppBottomSheet<void>(
  context: context,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    final date = DateFormat.yMMMMd(l10n.localeName).format(until);
    return AppBottomSheet(
      title: l10n.localityTitle,
      subtitle: l10n.localityLockedUntil(date),
      footer: PrimaryButton.centered(label: l10n.actionDone, onPressed: () => Navigator.of(context).pop()),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s16),
        child: InlineNote(icon: AppIcons.info, style: InlineNoteStyle.body, text: l10n.localityChangeRule),
      ),
    );
  },
);

class LocalitySearchSheet extends ConsumerStatefulWidget {
  const LocalitySearchSheet({super.key, required this.repository, this.change = false});

  final AccountRepository repository;

  /// Schimbarea localității din profil (nu alegerea de la ContNou).
  final bool change;

  /// Pauza de după ultima literă, înainte de căutare.
  static const Duration debounce = Duration(milliseconds: 300);

  @override
  ConsumerState<LocalitySearchSheet> createState() => _LocalitySearchSheetState();
}

enum _Status { typing, loading, done, failed }

/// „Folosește locația aproximativă”: rândul, explicația dinaintea permisiunii, căutarea și rezultatul.
enum _Nearby { idle, explaining, locating, done, denied, blocked, serviceOff, failed }

class _LocalitySearchSheetState extends ConsumerState<LocalitySearchSheet> {
  final _query = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  _Status _status = _Status.typing;
  List<Locality> _results = const [];
  int _request = 0;
  _Nearby _nearby = _Nearby.idle;
  List<Locality> _nearbyResults = const [];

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

  void _setNearby(_Nearby state) {
    if (mounted) setState(() => _nearby = state);
  }

  /// Fără permisiune, întâi explicația (ca în Comunitate); după „Continuă”, dialogul sistemului.
  /// Poziția se folosește pe loc, pentru calcul, și nu se păstrează.
  Future<void> _useLocation({bool explained = false}) async {
    _focus.unfocus();
    final location = ref.read(approximateLocationProvider);
    final atlas = ref.read(localityAtlasProvider);
    try {
      var access = await location.check();
      if (access == LocationAccess.askable && !explained) return _setNearby(_Nearby.explaining);
      _setNearby(_Nearby.locating);
      if (access == LocationAccess.askable) access = await location.request();
      switch (access) {
        case LocationAccess.blocked:
          return _setNearby(_Nearby.blocked);
        case LocationAccess.askable:
          return _setNearby(_Nearby.denied);
        case LocationAccess.granted:
          break;
      }
      final position = await location.currentPosition();
      final points = await atlas.points();
      final nearby = NearestLocalities.find(points, position.latitude, position.longitude);
      if (!mounted) return;
      setState(() {
        _nearbyResults = nearby;
        _nearby = nearby.isEmpty ? _Nearby.failed : _Nearby.done;
      });
    } on LocationException catch (e) {
      _setNearby(e.failure == LocationFailure.serviceOff ? _Nearby.serviceOff : _Nearby.failed);
    } on Object {
      _setNearby(_Nearby.failed);
    }
  }

  Widget _localityRow(BuildContext context, Locality locality) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.palette.line)),
      ),
      child: ListRow(
        title: locality.name,
        subtitle: localityDetail(l10n, locality),
        onTap: () => Navigator.of(context).pop(locality),
      ),
    );
  }

  /// Ce apare înainte de căutare: rândul cu locația (sau explicația, sau localitățile din apropiere).
  List<Widget> _nearbySection(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    switch (_nearby) {
      case _Nearby.explaining:
        return [
          const SizedBox(height: AppSpacing.s8),
          InlineNote(icon: AppIcons.mapPin, style: InlineNoteStyle.body, text: l10n.localityLocationWhy),
          const SizedBox(height: AppSpacing.s12),
          InlineNote(icon: AppIcons.lock, style: InlineNoteStyle.body, text: l10n.localityLocationPrivacy),
          const SizedBox(height: AppSpacing.s16),
          PrimaryButton.centered(label: l10n.actionContinue, onPressed: () => unawaited(_useLocation(explained: true))),
          GhostLink(label: l10n.localityLocationNotNow, onPressed: () => _setNearby(_Nearby.idle)),
        ];
      case _Nearby.done:
        return [
          const SizedBox(height: AppSpacing.s8),
          SectionLabel(l10n.localityNearby),
          const SizedBox(height: AppSpacing.s4),
          for (final locality in _nearbyResults) _localityRow(context, locality),
        ];
      case _Nearby.idle ||
          _Nearby.locating ||
          _Nearby.denied ||
          _Nearby.blocked ||
          _Nearby.serviceOff ||
          _Nearby.failed:
        final locating = _nearby == _Nearby.locating;
        final message = switch (_nearby) {
          _Nearby.denied => l10n.localityLocationDenied,
          _Nearby.blocked => l10n.localityLocationBlocked,
          _Nearby.serviceOff => l10n.localityLocationServiceOff,
          _Nearby.failed => l10n.localityLocationFailed,
          _ => null,
        };
        return [
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: p.line)),
            ),
            child: ListRow(
              leading: const ListRowIcon(AppIcons.mapPin),
              title: locating ? l10n.localityLocating : l10n.localityUseLocation,
              subtitle: l10n.localityUseLocationDetail,
              onTap: locating ? null : () => unawaited(_useLocation()),
            ),
          ),
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s12),
              child: Semantics(liveRegion: true, child: Text(message, style: AppTypography.small.withColor(p.text2))),
            ),
          if (_nearby == _Nearby.blocked)
            GhostLink(
              label: l10n.cameraOpenSettings,
              onPressed: () => unawaited(ref.read(approximateLocationProvider).openSettings()),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
            child: Text(l10n.localityTypeMore, style: AppTypography.small.withColor(p.text3)),
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final media = MediaQuery.of(context);
    final note = switch (_status) {
      _Status.failed => l10n.localityError,
      _Status.done when _results.isEmpty => l10n.localityNone,
      _ => null,
    };
    final Widget list;
    if (_status == _Status.typing) {
      // O listă nouă la fiecare stare: explicația sau rezultatele încep de sus, nu de unde rămăsese derulat.
      list = ListView(
        key: ValueKey(_nearby),
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        children: _nearbySection(context),
      );
    } else if (note != null) {
      list = Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
        child: Semantics(liveRegion: true, child: Text(note, style: AppTypography.small.withColor(p.text3))),
      );
    } else if (_status == _Status.loading && _results.isEmpty) {
      list = const SizedBox(height: 56);
    } else {
      list = ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: _results.length,
        itemBuilder: (context, index) => _localityRow(context, _results[index]),
      );
    }
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: AppBottomSheet(
        title: l10n.localityTitle,
        subtitle: widget.change ? l10n.localitySubtitleChange : l10n.localitySubtitle,
        // Flexibil (copil direct al coloanei foii): pe un ecran mic, cu text mărit, lista se derulează
        // în spațiul rămas, iar foaia nu iese din ecran.
        child: Flexible(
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
              Flexible(
                child: ConstrainedBox(
                  // Cât încape deasupra tastaturii, dar cel puțin câteva rânduri.
                  constraints: BoxConstraints(
                    maxHeight: (media.size.height - media.viewInsets.bottom - 320).clamp(168, 380),
                  ),
                  child: list,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

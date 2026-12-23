import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/time/clock.dart';
import '../../core/widgets/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../domain/admin_idle.dart';
import 'admin_providers.dart';
import 'admin_widgets.dart';

/// Ieșirea automată din panou ([AdminIdle]): un clic, o tastă sau o derulare numără ca activitate
/// (simpla mișcare a mouse-ului nu). În ultimul minut, deasupra panoului apare banda cu
/// numărătoarea inversă și „Rămân conectat”; la final, sesiunea se închide.
///
/// Timpul se măsoară cu ceasul (nu cu numărul de bătăi ale cronometrului), pentru că browserul
/// rărește cronometrele unei file din fundal: la revenire, panoul vede pe loc cât a trecut.
class AdminIdleGuard extends ConsumerStatefulWidget {
  const AdminIdleGuard({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AdminIdleGuard> createState() => _AdminIdleGuardState();
}

class _AdminIdleGuardState extends ConsumerState<AdminIdleGuard> {
  late DateTime _lastActivity;
  AdminIdleState _state = const AdminIdleActive();
  Timer? _ticker;
  bool _signingOut = false;

  @override
  void initState() {
    super.initState();
    _lastActivity = ref.read(clockProvider)();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent) _activity();
    return false;
  }

  void _activity() {
    if (_signingOut) return;
    _lastActivity = ref.read(clockProvider)();
    if (_state is! AdminIdleActive) setState(() => _state = const AdminIdleActive());
  }

  void _tick() {
    if (_signingOut) return;
    final next = AdminIdle.stateAfter(ref.read(clockProvider)().difference(_lastActivity));
    if (next is AdminIdleExpired) {
      _signingOut = true;
      _ticker?.cancel();
      unawaited(ref.read(adminSessionProvider.notifier).signOut(idle: true));
      return;
    }
    if (next != _state) setState(() => _state = next);
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _activity(),
      onPointerSignal: (event) {
        if (event is PointerScrollEvent) _activity();
      },
      onPointerPanZoomStart: (_) => _activity(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state is AdminIdleWarning) _IdleBanner(secondsLeft: state.secondsLeft, onStay: _activity),
          Expanded(child: widget.child),
        ],
      ),
    );
  }
}

/// Banda din ultimul minut. Cititorul de ecran aude o singură dată „Te deconectăm într-un minut…”;
/// secundele nu se anunță.
class _IdleBanner extends StatelessWidget {
  const _IdleBanner({required this.secondsLeft, required this.onStay});

  final int secondsLeft;
  final VoidCallback onStay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24, vertical: AppSpacing.s12),
        child: Wrap(
          spacing: AppSpacing.s16,
          runSpacing: AppSpacing.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              liveRegion: true,
              label: l10n.adminIdleAnnounce,
              child: ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppIcon(AppIcons.alert, size: 16, color: AppColors.ink),
                    const SizedBox(width: AppSpacing.s10),
                    Flexible(
                      child: Text(l10n.adminIdleWarning(secondsLeft), style: AdminText.body.withColor(AppColors.ink)),
                    ),
                  ],
                ),
              ),
            ),
            AdminButton(label: l10n.adminIdleStay, variant: AdminButtonVariant.primary, onPressed: onStay),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/telemetry_event.dart';
import 'telemetry_providers.dart';

/// Trimite [event] de fiecare dată când [child] devine vizibil: la prima afișare și când tabul lui
/// revine în față (`TickerMode` pornit). Nu trimite nimic dacă statisticile sunt oprite.
class TrackWhenVisible extends ConsumerStatefulWidget {
  const TrackWhenVisible({super.key, required this.event, required this.child, this.waitForStart = false});

  /// Construit în momentul afișării, ca să prindă starea de atunci.
  final TelemetryEvent Function(WidgetRef ref) event;
  final Widget child;

  /// Pentru ecranele de la pornire: evenimentul așteaptă (în memorie) pornirea statisticilor din
  /// rularea curentă ([Telemetry.trackWhenOn]).
  final bool waitForStart;

  @override
  ConsumerState<TrackWhenVisible> createState() => _TrackWhenVisibleState();
}

class _TrackWhenVisibleState extends ConsumerState<TrackWhenVisible> {
  bool _visible = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && !_visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final telemetry = ref.read(telemetryProvider);
        final event = widget.event(ref);
        widget.waitForStart ? telemetry.trackWhenOn(event) : telemetry.track(event);
      });
    }
    _visible = visible;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

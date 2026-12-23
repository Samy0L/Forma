import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';

import 'exercise_animation.dart';

/// Stratul 1 al playerului cu un clip MP4 de pe telefon: în buclă, fără sunet și fără să oprească
/// muzica pornită din altă aplicație.
///
/// Urmează playerul: pornește și se oprește odată cu el (deci, cu „Reduce Motion”, stă pe primul
/// cadru până la „Play”) și îi raportează poziția, ca indicațiile să rămână sincronizate. Dacă
/// fișierul nu se poate reda, desenează [fallback] (silueta).
class VideoClipAnimation extends ExerciseAnimation {
  const VideoClipAnimation({required this.file, required this.fallback});

  final File file;
  final ExerciseAnimation fallback;

  @override
  Widget build(BuildContext context, ExerciseLoop loop) =>
      _VideoClipView(key: ValueKey(file.path), file: file, loop: loop, fallback: fallback);
}

class _VideoClipView extends StatefulWidget {
  const _VideoClipView({super.key, required this.file, required this.loop, required this.fallback});

  final File file;
  final ExerciseLoop loop;
  final ExerciseAnimation fallback;

  @override
  State<_VideoClipView> createState() => _VideoClipViewState();
}

class _VideoClipViewState extends State<_VideoClipView> {
  late final VideoPlayerController _controller = VideoPlayerController.file(
    widget.file,
    videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
  );
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTick);
    _start();
  }

  Future<void> _start() async {
    try {
      await _controller.initialize();
      await _controller.setLooping(true);
      await _controller.setVolume(0);
      if (!mounted) return;
      setState(() => _ready = true);
      await _apply();
    } on Object catch (error) {
      debugPrint('Forma: clipul ${widget.file.path} nu poate fi redat ($error)');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void didUpdateWidget(_VideoClipView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loop.playing != widget.loop.playing) _apply();
  }

  Future<void> _apply() async {
    if (!_ready) return;
    if (widget.loop.playing) {
      await _controller.play();
    } else {
      await _controller.pause();
    }
  }

  void _onTick() {
    final value = _controller.value;
    if (value.hasError && !_failed) {
      debugPrint('Forma: clipul ${widget.file.path} s-a oprit (${value.errorDescription})');
      setState(() => _failed = true);
      return;
    }
    if (value.isInitialized && value.isPlaying) widget.loop.onClipPosition?.call(value.position);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return widget.fallback.build(context, widget.loop);
    if (!_ready) return const SizedBox.expand();
    final size = _controller.value.size;
    return SizedBox.fromSize(
      size: kPlayerCanvasSize,
      child: FittedBox(
        child: SizedBox(width: size.width, height: size.height, child: VideoPlayer(_controller)),
      ),
    );
  }
}

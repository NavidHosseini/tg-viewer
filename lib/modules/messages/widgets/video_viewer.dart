import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_colors.dart';

class VideoViewer extends StatefulWidget {
  const VideoViewer({super.key, required this.url});

  final String url;

  @override
  State<VideoViewer> createState() => _VideoViewerState();
}

class _VideoViewerState extends State<VideoViewer> {
  VideoPlayerController? _controller;
  var _failed = false;
  var _ready = false;
  var _muted = false;
  var _speed = 1.0;

  static const List<double> _speeds = [1, 1.25, 1.5, 2];

  @override
  void initState() {
    super.initState();
    final uri = Uri.tryParse(widget.url);
    if (uri == null || uri.scheme != 'https') {
      _failed = true;
      return;
    }
    final controller = VideoPlayerController.networkUrl(uri);
    _controller = controller;
    controller.addListener(_onController);
    controller.initialize().then((_) {
      if (!mounted || _failed) return;
      setState(() => _ready = true);
      controller.play();
    }).catchError((Object _) {
      if (!mounted) return;
      setState(() => _failed = true);
    });
  }

  void _onController() {
    final controller = _controller;
    if (controller == null || !mounted) return;
    if (controller.value.hasError) {
      setState(() => _failed = true);
      return;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_onController);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _seekBy(Duration delta) async {
    final controller = _controller;
    if (controller == null) return;
    final next = controller.value.position + delta;
    final duration = controller.value.duration;
    final clamped = next < Duration.zero
        ? Duration.zero
        : (next > duration ? duration : next);
    await controller.seekTo(clamped);
  }

  Future<void> _togglePlay() async {
    final controller = _controller;
    if (controller == null) return;
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
  }

  Future<void> _toggleMute() async {
    final controller = _controller;
    if (controller == null) return;
    _muted = !_muted;
    await controller.setVolume(_muted ? 0 : 1);
    if (mounted) setState(() {});
  }

  Future<void> _cycleSpeed() async {
    final controller = _controller;
    if (controller == null) return;
    final index = _speeds.indexOf(_speed);
    _speed = _speeds[(index + 1) % _speeds.length];
    await controller.setPlaybackSpeed(_speed);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = _controller;
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        foregroundColor: AppColors.white,
        title: Text(l10n.videoLabel),
      ),
      body: _failed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.videoFailed,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.white),
                ),
              ),
            )
          : !(_ready && controller != null)
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.white),
            )
          : Column(
              children: [
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: controller.value.aspectRatio == 0
                          ? 16 / 9
                          : controller.value.aspectRatio,
                      child: VideoPlayer(controller),
                    ),
                  ),
                ),
                _Controls(
                  controller: controller,
                  muted: _muted,
                  speed: _speed,
                  onTogglePlay: _togglePlay,
                  onSeekBy: _seekBy,
                  onToggleMute: _toggleMute,
                  onCycleSpeed: _cycleSpeed,
                ),
              ],
            ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.controller,
    required this.muted,
    required this.speed,
    required this.onTogglePlay,
    required this.onSeekBy,
    required this.onToggleMute,
    required this.onCycleSpeed,
  });

  final VideoPlayerController controller;
  final bool muted;
  final double speed;
  final VoidCallback onTogglePlay;
  final Future<void> Function(Duration delta) onSeekBy;
  final VoidCallback onToggleMute;
  final VoidCallback onCycleSpeed;

  @override
  Widget build(BuildContext context) {
    final value = controller.value;
    final duration = value.duration;
    final position = value.position > duration ? duration : value.position;
    final max = duration.inMilliseconds <= 0
        ? 1.0
        : duration.inMilliseconds.toDouble();
    final slider = position.inMilliseconds.clamp(0, max.round()).toDouble();
    return Material(
      color: AppColors.black,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  _clock(position),
                  style: const TextStyle(color: AppColors.white, fontSize: 12),
                ),
                Expanded(
                  child: Slider(
                    value: slider,
                    max: max,
                    activeColor: AppColors.accent,
                    inactiveColor: AppColors.white.withValues(alpha: 0.3),
                    onChanged: (next) {
                      controller.seekTo(Duration(milliseconds: next.round()));
                    },
                  ),
                ),
                Text(
                  _clock(duration),
                  style: const TextStyle(color: AppColors.white, fontSize: 12),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  onPressed: () => onSeekBy(const Duration(seconds: -10)),
                  icon: const Icon(Icons.replay_10, color: AppColors.white),
                ),
                IconButton(
                  onPressed: onTogglePlay,
                  icon: Icon(
                    value.isPlaying ? Icons.pause_circle : Icons.play_circle,
                    color: AppColors.white,
                    size: 40,
                  ),
                ),
                IconButton(
                  onPressed: () => onSeekBy(const Duration(seconds: 10)),
                  icon: const Icon(Icons.forward_10, color: AppColors.white),
                ),
                IconButton(
                  onPressed: onToggleMute,
                  icon: Icon(
                    muted ? Icons.volume_off : Icons.volume_up,
                    color: AppColors.white,
                  ),
                ),
                TextButton(
                  onPressed: onCycleSpeed,
                  child: Text(
                    '${speed}x',
                    style: const TextStyle(color: AppColors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _clock(Duration value) {
  final total = value.inSeconds < 0 ? 0 : value.inSeconds;
  final hours = total ~/ 3600;
  final minutes = (total ~/ 60) % 60;
  final seconds = (total % 60).toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$seconds';
  }
  return '$minutes:$seconds';
}

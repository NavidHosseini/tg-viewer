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
    if (controller == null || !controller.value.hasError || _failed || !mounted) {
      return;
    }
    setState(() => _failed = true);
  }

  @override
  void dispose() {
    _controller?.removeListener(_onController);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        foregroundColor: AppColors.white,
        title: Text(l10n.videoLabel),
      ),
      body: Center(
        child: _failed
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.videoFailed,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.white),
                ),
              )
            : !_ready
            ? const CircularProgressIndicator(color: AppColors.white)
            : GestureDetector(
                onTap: () {
                  final controller = _controller;
                  if (controller == null) return;
                  setState(() {
                    if (controller.value.isPlaying) {
                      controller.pause();
                    } else {
                      controller.play();
                    }
                  });
                },
                child: AspectRatio(
                  aspectRatio: _controller!.value.aspectRatio == 0
                      ? 16 / 9
                      : _controller!.value.aspectRatio,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      VideoPlayer(_controller!),
                      if (!_controller!.value.isPlaying)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.black.withValues(alpha: 0.55),
                            shape: BoxShape.circle,
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Icon(
                              Icons.play_arrow,
                              color: AppColors.white,
                              size: 36,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

import 'package:chat_app/features/news/domain/entities/news_video.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Hiện poster, chỉ tải video khi người dùng bấm phát: bảng tin dài không mở hàng loạt kết nối video.
class DiaryVideoPlayer extends StatefulWidget {
  const DiaryVideoPlayer({super.key, required this.video});

  final NewsVideo video;

  @override
  State<DiaryVideoPlayer> createState() => _DiaryVideoPlayerState();
}

class _DiaryVideoPlayerState extends State<DiaryVideoPlayer> {
  VideoPlayerController? _controller;
  bool _loading = false;
  bool _failed = false;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.video.url),
    );
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      await controller.initialize();
    } catch (_) {
      await controller.dispose();
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
      return;
    }
    if (!mounted) {
      await controller.dispose();
      return;
    }
    setState(() {
      _controller = controller;
      _loading = false;
    });
    await controller.play();
  }

  void _toggle() {
    final controller = _controller;
    if (controller == null) {
      if (!_loading) _start();
      return;
    }
    controller.value.isPlaying ? controller.pause() : controller.play();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Semantics(
        button: true,
        label: 'Phát hoặc tạm dừng video',
        child: GestureDetector(
          onTap: _toggle,
          child: ColoredBox(
            color: Colors.black,
            child: controller == null
                ? _Poster(
                    url: widget.video.posterUrl,
                    loading: _loading,
                    failed: _failed,
                  )
                : AspectRatio(
                    aspectRatio: controller.value.aspectRatio,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        VideoPlayer(controller),
                        ValueListenableBuilder<VideoPlayerValue>(
                          valueListenable: controller,
                          builder: (context, value, _) => value.isPlaying
                              ? const SizedBox.shrink()
                              : const _PlayIcon(),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: VideoProgressIndicator(
                            controller,
                            allowScrubbing: true,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({
    required this.url,
    required this.loading,
    required this.failed,
  });

  final String url;
  final bool loading;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          if (url.isNotEmpty)
            Image.network(
              url,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          Center(
            child: loading
                ? const CircularProgressIndicator(color: Colors.white)
                : failed
                ? const Text(
                    'Không phát được video. Bấm để thử lại.',
                    style: TextStyle(color: Colors.white),
                  )
                : const _PlayIcon(),
          ),
        ],
      ),
    );
  }
}

class _PlayIcon extends StatelessWidget {
  const _PlayIcon();

  @override
  Widget build(BuildContext context) {
    return const Icon(Icons.play_circle_fill, size: 64, color: Colors.white70);
  }
}

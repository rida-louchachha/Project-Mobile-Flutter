import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../core/theme.dart';

class _MediaItem {
  final String path;
  final MediaType type;

  const _MediaItem({required this.path, required this.type});
}

enum MediaType { image, video, gif }

const _mediaItems = [
  _MediaItem(path: 'assets/media/media1.jpg', type: MediaType.image),
  _MediaItem(path: 'assets/media/media2.mp4', type: MediaType.video),
  _MediaItem(path: 'assets/media/media3.jpg', type: MediaType.image),
  _MediaItem(path: 'assets/media/media4.gif', type: MediaType.gif),
];

enum _MediaAction { playAudio, takePicture }

class MediaPage extends StatefulWidget {
  const MediaPage({super.key});

  @override
  State<MediaPage> createState() => _MediaPageState();
}

class _MediaPageState extends State<MediaPage> {
  late final PageController _pageController;
  double _currentPage = 0;
  File? _capturedImage;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85);
    _pageController.addListener(() {
      setState(() => _currentPage = _pageController.page ?? 0);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _onAction(_MediaAction action) async {
    switch (action) {
      case _MediaAction.playAudio:
        await showDialog<void>(
          context: context,
          builder: (context) => const _AudioPlayerDialog(assetPath: 'media/fatiha.mp3'),
        );
        return;
      case _MediaAction.takePicture:
        final picker = ImagePicker();
        final picked = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
        if (!mounted || picked == null) return;
        setState(() => _capturedImage = File(picked.path));
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: MediaQuery.of(context).padding.top + 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Text('Media', style: Theme.of(context).textTheme.headlineMedium),
              const Spacer(),
              Text(
                '${(_currentPage.round() + 1)}/${_mediaItems.length}',
                style: const TextStyle(fontSize: 14, color: AppColors.white50),
              ),
              const SizedBox(width: 12),
              PopupMenuButton<_MediaAction>(
                icon: const Icon(Icons.more_vert, color: AppColors.white),
                onSelected: _onAction,
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _MediaAction.playAudio,
                    child: Row(
                      children: [
                        Icon(Icons.play_circle_outline),
                        SizedBox(width: 10),
                        Text('Play audio'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: _MediaAction.takePicture,
                    child: Row(
                      children: [
                        Icon(Icons.photo_camera_outlined),
                        SizedBox(width: 10),
                        Text('Take picture'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_capturedImage != null) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.file(_capturedImage!, fit: BoxFit.cover),
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            itemCount: _mediaItems.length,
            itemBuilder: (context, index) {
              final diff = index - _currentPage;
              final scale = (1 - (diff.abs() * 0.12)).clamp(0.8, 1.0);
              final opacity = (1 - (diff.abs() * 0.4)).clamp(0.4, 1.0);
              final rotation = diff * 0.02;

              return Transform.scale(
                scale: scale,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateX(rotation),
                  child: Opacity(
                    opacity: opacity,
                    child: _CarouselCard(item: _mediaItems[index], isActive: diff.abs() < 0.5),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 30, top: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_mediaItems.length, (i) {
              final progress = (_currentPage - i).abs().clamp(0.0, 1.0);
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: progress < 0.5 ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: progress < 0.5 ? AppColors.primaryCyan : AppColors.white30,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _AudioPlayerDialog extends StatefulWidget {
  final String assetPath;

  const _AudioPlayerDialog({required this.assetPath});

  @override
  State<_AudioPlayerDialog> createState() => _AudioPlayerDialogState();
}

class _AudioPlayerDialogState extends State<_AudioPlayerDialog> {
  late final AudioPlayer _player;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  PlayerState _state = PlayerState.stopped;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _state = s);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_state == PlayerState.playing) {
      await _player.pause();
      return;
    }
    await _player.play(AssetSource(widget.assetPath));
  }

  @override
  Widget build(BuildContext context) {
    final maxMs = _duration.inMilliseconds.clamp(1, 1 << 31);
    final posMs = _position.inMilliseconds.clamp(0, maxMs);

    return AlertDialog(
      title: const Text('Play audio'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Slider(
            value: posMs.toDouble(),
            max: maxMs.toDouble(),
            onChanged: (v) => _player.seek(Duration(milliseconds: v.round())),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _toggle,
                iconSize: 40,
                icon: Icon(_state == PlayerState.playing ? Icons.pause_circle_filled : Icons.play_circle_fill),
              ),
              const SizedBox(width: 8),
              Text(
                '${_format(_position)} / ${_format(_duration)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await _player.stop();
            if (context.mounted) Navigator.of(context).pop();
          },
          child: const Text('Close'),
        ),
      ],
    );
  }

  String _format(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final m = two(d.inMinutes.remainder(60));
    final s = two(d.inSeconds.remainder(60));
    return '$m:$s';
  }
}

class _CarouselCard extends StatefulWidget {
  final _MediaItem item;
  final bool isActive;

  const _CarouselCard({required this.item, required this.isActive});

  @override
  State<_CarouselCard> createState() => _CarouselCardState();
}

class _CarouselCardState extends State<_CarouselCard> {
  VideoPlayerController? _videoController;
  bool _videoInitialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.item.type == MediaType.video) {
      _initVideo();
    }
  }

  Future<void> _initVideo() async {
    _videoController = VideoPlayerController.asset(widget.item.path);
    await _videoController!.initialize();
    _videoController!.setLooping(true);
    if (mounted) {
      setState(() => _videoInitialized = true);
      if (widget.isActive) _videoController!.play();
    }
  }

  @override
  void didUpdateWidget(covariant _CarouselCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_videoController != null && _videoInitialized) {
      if (widget.isActive && !oldWidget.isActive) {
        _videoController!.play();
      } else if (!widget.isActive && oldWidget.isActive) {
        _videoController!.pause();
      }
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            _buildMedia(),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 160,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
                  ),
                ),
              ),
            ),
            if (widget.item.type == MediaType.video && _videoInitialized)
              Positioned(
                top: 16,
                right: 16,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _videoController!.value.isPlaying ? _videoController!.pause() : _videoController!.play();
                    });
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), shape: BoxShape.circle),
                    child: Icon(
                      _videoController!.value.isPlaying ? Icons.pause : Icons.play_arrow,
                      color: AppColors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedia() {
    switch (widget.item.type) {
      case MediaType.video:
        if (!_videoInitialized) {
          return Container(
            color: AppColors.card,
            child: const Center(child: CircularProgressIndicator(color: AppColors.primaryCyan)),
          );
        }
        return FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _videoController!.value.size.width,
            height: _videoController!.value.size.height,
            child: VideoPlayer(_videoController!),
          ),
        );
      case MediaType.image:
      case MediaType.gif:
        return Image.asset(widget.item.path, fit: BoxFit.cover, gaplessPlayback: true);
    }
  }
}


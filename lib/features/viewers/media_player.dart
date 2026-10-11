import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../core/format.dart';
import '../../domain/entities/file_category.dart';
import '../../domain/entities/file_entry.dart';
import '../theming/components/app_components.dart';
import '../../l10n/l10n.dart';

class MediaPlayerPage extends StatefulWidget {
  final List<FileEntry> queue;
  final int initialIndex;

  const MediaPlayerPage({super.key, required this.queue, required this.initialIndex});

  @override
  State<MediaPlayerPage> createState() => _MediaPlayerPageState();
}

class _MediaPlayerPageState extends State<MediaPlayerPage> {
  late int _index = widget.initialIndex;
  VideoPlayerController? _player;
  String? _error;

  FileEntry get _current => widget.queue[_index];

  @override
  void initState() {
    super.initState();
    _open();
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    await _player?.dispose();
    final player = VideoPlayerController.file(File(_current.path));
    setState(() {
      _player = player;
      _error = null;
    });
    try {
      await player.initialize();
      player.addListener(_onTick);
      await player.play();
    } on Exception catch (e) {
      if (mounted) setState(() => _error = context.l10n.unsupportedFormat('$e'));
    }
    if (mounted) setState(() {});
  }

  void _onTick() {
    final v = _player!.value;
    if (v.isInitialized && !v.isPlaying && v.position >= v.duration && _index < widget.queue.length - 1) {
      _go(1);
    } else if (mounted) {
      setState(() {});
    }
  }

  void _go(int delta) {
    final next = _index + delta;
    if (next < 0 || next >= widget.queue.length) return;
    _player?.removeListener(_onTick);
    _index = next;
    _open();
  }

  @override
  Widget build(BuildContext context) {
    final player = _player;
    final value = player?.value;
    final ready = value?.isInitialized ?? false;
    final video = isVideo(_current.path);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: Text(_current.name, overflow: TextOverflow.ellipsis)),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: _error != null
                  ? Text(_error!, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center)
                  : !ready
                      ? const AppLoading()
                      : video
                          ? AspectRatio(aspectRatio: value!.aspectRatio, child: VideoPlayer(player!))
                          : const Icon(Icons.music_note_rounded, size: 160, color: Colors.white38),
            ),
          ),
          if (ready)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    Slider(
                      value: value!.position.inMilliseconds.clamp(0, value.duration.inMilliseconds).toDouble(),
                      max: value.duration.inMilliseconds.toDouble().clamp(1, double.infinity),
                      onChanged: (ms) => player!.seekTo(Duration(milliseconds: ms.round())),
                    ),
                    Row(
                      children: [
                        Text(formatDuration(value.position), style: const TextStyle(color: Colors.white70)),
                        const Spacer(),
                        IconButton(
                          iconSize: 36,
                          color: Colors.white,
                          icon: const Icon(Icons.skip_previous_rounded),
                          onPressed: _index > 0 ? () => _go(-1) : null,
                        ),
                        IconButton(
                          iconSize: 56,
                          color: Colors.white,
                          icon: Icon(value.isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded),
                          onPressed: () => value.isPlaying ? player!.pause() : player!.play(),
                        ),
                        IconButton(
                          iconSize: 36,
                          color: Colors.white,
                          icon: const Icon(Icons.skip_next_rounded),
                          onPressed: _index < widget.queue.length - 1 ? () => _go(1) : null,
                        ),
                        const Spacer(),
                        Text(formatDuration(value.duration), style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

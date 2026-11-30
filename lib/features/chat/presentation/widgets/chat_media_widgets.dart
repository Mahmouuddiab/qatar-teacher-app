import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/utils/chat_media.dart';

Future<void> _open(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

// ───────── Image ─────────
class ChatImageContent extends StatelessWidget {
  const ChatImageContent({super.key, required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => _ImageViewer(url: url)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          url,
          width: 220,
          height: 220,
          fit: BoxFit.cover,
          loadingBuilder: (_, child, p) => p == null
              ? child
              : const SizedBox(
            width: 220,
            height: 220,
            child: Center(child: CircularProgressIndicator()),
          ),
          errorBuilder: (_, __, ___) => const SizedBox(
            width: 220,
            height: 120,
            child: Center(child: Icon(Icons.broken_image_outlined)),
          ),
        ),
      ),
    );
  }
}

class _ImageViewer extends StatelessWidget {
  const _ImageViewer({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: InteractiveViewer(child: Image.network(url)),
      ),
    );
  }
}

// ───────── Video ─────────
class ChatVideoContent extends StatelessWidget {
  const ChatVideoContent({super.key, required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => _VideoScreen(url: url)),
      ),
      child: Container(
        width: 220,
        height: 140,
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(
          child: Icon(Icons.play_circle_fill_rounded,
              size: 52, color: Colors.white),
        ),
      ),
    );
  }
}

class _VideoScreen extends StatefulWidget {
  const _VideoScreen({required this.url});
  final String url;

  @override
  State<_VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<_VideoScreen> {
  late final VideoPlayerController _c =
  VideoPlayerController.networkUrl(Uri.parse(widget.url))
    ..initialize().then((_) {
      if (mounted) {
        setState(() {});
        _c.play();
      }
    });

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: _c.value.isInitialized
            ? GestureDetector(
          onTap: () => setState(
                  () => _c.value.isPlaying ? _c.pause() : _c.play()),
          child: AspectRatio(
            aspectRatio: _c.value.aspectRatio,
            child: VideoPlayer(_c),
          ),
        )
            : const CircularProgressIndicator(color: Colors.white),
      ),
    );
  }
}

// ───────── Voice ─────────
class ChatVoiceContent extends StatefulWidget {
  const ChatVoiceContent({
    super.key,
    required this.url,
    required this.seconds,
    required this.mine,
  });
  final String url;
  final int seconds;
  final bool mine;

  @override
  State<ChatVoiceContent> createState() => _ChatVoiceContentState();
}

class _ChatVoiceContentState extends State<ChatVoiceContent> {
  final _player = AudioPlayer();
  bool _playing = false;
  Duration _pos = Duration.zero;
  Duration? _total;

  @override
  void initState() {
    super.initState();
    _player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _playing = s == PlayerState.playing);
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _pos = p);
    });
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _total = d);
    });
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _pos = Duration.zero);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fg = widget.mine ? Colors.white : AppColors.primary;
    final totalMs = (_total?.inMilliseconds ?? widget.seconds * 1000)
        .clamp(1, 1 << 30);
    final progress = (_pos.inMilliseconds / totalMs).clamp(0.0, 1.0);

    return SizedBox(
      width: 200,
      child: Row(
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: Icon(
              _playing ? Icons.pause_circle_filled : Icons.play_circle_fill,
              size: 36,
              color: fg,
            ),
            onPressed: () => _playing
                ? _player.pause()
                : _player.play(UrlSource(widget.url)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: progress,
                  color: fg,
                  backgroundColor: fg.withOpacity(0.25),
                ),
                const SizedBox(height: 4),
                Text(
                  formatDuration(_playing ? _pos.inSeconds : widget.seconds),
                  style: TextStyle(fontSize: 11, color: fg),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────── Location ─────────
class ChatLocationContent extends StatelessWidget {
  const ChatLocationContent({
    super.key,
    required this.lat,
    required this.lng,
    required this.mine,
  });
  final double lat;
  final double lng;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final fg = mine ? Colors.white : AppColors.textPrimary;
    return InkWell(
      onTap: () => _open('https://www.google.com/maps?q=$lat,$lng'),
      child: SizedBox(
        width: 200,
        child: Row(
          children: [
            Icon(Icons.location_on_rounded,
                size: 32, color: mine ? Colors.white : AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Location',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, color: fg)),
                  Text('Tap to open in Maps',
                      style: TextStyle(
                          fontSize: 12, color: fg.withOpacity(0.75))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────── File ─────────
class ChatFileContent extends StatelessWidget {
  const ChatFileContent({super.key, required this.url, required this.mine});
  final String url;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final fg = mine ? Colors.white : AppColors.textPrimary;
    final name = Uri.decodeFull(url.split('/').last.split('?').first);
    return InkWell(
      onTap: () => _open(url),
      child: SizedBox(
        width: 200,
        child: Row(
          children: [
            Icon(Icons.insert_drive_file_rounded,
                size: 32, color: mine ? Colors.white : AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name.isEmpty ? 'File' : name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w600, color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
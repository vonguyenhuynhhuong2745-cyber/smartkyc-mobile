import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class PrivateVideo extends StatefulWidget {
  const PrivateVideo({
    super.key,
    required this.applicationId,
    required this.mediaId,
  });

  final String applicationId;
  final String mediaId;

  @override
  State<PrivateVideo> createState() => _PrivateVideoState();
}

class _PrivateVideoState extends State<PrivateVideo> {
  VideoPlayerController? _player;
  int _epoch = 0;
  bool _failed = false;

  Future<void> _load() async {
    final current = ++_epoch;
    final old = _player;
    _player = null;
    await old?.dispose();

    final path = '/api/v1/admin/kyc/${Uri.encodeComponent(widget.applicationId)}'
        '/media/${Uri.encodeComponent(widget.mediaId)}';
    final next = VideoPlayerController.networkUrl(Uri.base.resolve(path));

    try {
      await next.initialize();
      if (!mounted || current != _epoch) {
        await next.dispose();
        return;
      }
      setState(() {
        _player = next;
        _failed = false;
      });
    } catch (_) {
      await next.dispose();
      if (mounted && current == _epoch) {
        setState(() => _failed = true);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant PrivateVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.applicationId != widget.applicationId ||
        oldWidget.mediaId != widget.mediaId) {
      _load();
    }
  }

  @override
  void dispose() {
    ++_epoch;
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (_failed) {
      return Container(
        height: 240,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.primaryContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.videocam_off_outlined, size: 40, color: colors.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(
              'Không phát được video trực tiếp.\nKiểm tra quyền hoặc codec trình duyệt.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _load,
              child: const Text('Thử tải lại video'),
            ),
          ],
        ),
      );
    }

    final c = _player;
    if (c == null) {
      return Container(
        height: 240,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.primaryContainer.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const CircularProgressIndicator(),
      );
    }

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: c.value.aspectRatio > 0 ? c.value.aspectRatio : 16 / 9,
            child: VideoPlayer(c),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          icon: Icon(c.value.isPlaying ? Icons.pause : Icons.play_arrow),
          label: Text(c.value.isPlaying ? 'Tạm dừng' : 'Phát video xác thực'),
          onPressed: () async {
            if (c.value.isPlaying) {
              await c.pause();
            } else {
              await c.play();
            }
            if (mounted) setState(() {});
          },
        ),
      ],
    );
  }
}


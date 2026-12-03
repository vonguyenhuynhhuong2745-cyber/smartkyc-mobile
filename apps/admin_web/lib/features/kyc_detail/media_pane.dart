import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';
import '../../core/components/status_badge.dart';
import 'private_video.dart';

class PrivateImageViewer extends ConsumerStatefulWidget {
  const PrivateImageViewer({
    super.key,
    required this.applicationId,
    required this.mediaId,
    this.zoomable = false,
  });

  final String applicationId;
  final String? mediaId;
  final bool zoomable;

  @override
  ConsumerState<PrivateImageViewer> createState() => _PrivateImageViewerState();
}

class _PrivateImageViewerState extends ConsumerState<PrivateImageViewer> {
  Uint8List? _bytes;
  bool _loading = false;
  String? _error;
  CancelToken? _cancel;
  int _epoch = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant PrivateImageViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.applicationId != widget.applicationId ||
        oldWidget.mediaId != widget.mediaId) {
      _clearAndReload();
    }
  }

  @override
  void dispose() {
    ++_epoch;
    _cancel?.cancel('media-viewer-disposed');
    _bytes = null;
    super.dispose();
  }

  void _clearAndReload() {
    _cancel?.cancel('media-target-changed');
    setState(() {
      _bytes = null;
      _error = null;
    });
    _load();
  }

  Future<void> _load() async {
    final mediaId = widget.mediaId;
    if (mediaId == null || mediaId.isEmpty) {
      setState(() {
        _bytes = null;
        _loading = false;
        _error = 'Chưa có bằng chứng ảnh cho mục này.';
      });
      return;
    }

    final current = ++_epoch;
    _cancel?.cancel('media-reloaded');
    final token = CancelToken();
    _cancel = token;

    setState(() {
      _loading = true;
      _error = null;
      _bytes = null;
    });

    try {
      final api = ref.read(adminApiProvider);
      final data = await api.getMediaBytes(
        widget.applicationId,
        mediaId,
        cancel: token,
      );
      if (!mounted || current != _epoch) return;
      if (data.isEmpty) {
        setState(() {
          _loading = false;
          _error = 'Tệp ảnh rỗng hoặc không còn khả dụng.';
        });
        return;
      }
      setState(() {
        _bytes = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || current != _epoch) return;
      setState(() {
        _bytes = null;
        _loading = false;
        _error = failureOf(e).message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null || _bytes == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.broken_image_outlined, size: 36, color: colors.error),
              const SizedBox(height: 8),
              Text(
                _error ?? 'Không tải được bằng chứng riêng tư.',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
              ),
              if (widget.mediaId != null && widget.mediaId!.isNotEmpty) ...[
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _load,
                  child: const Text('Thử lại'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final image = Image.memory(
      _bytes!,
      fit: BoxFit.contain,
      gaplessPlayback: false,
      errorBuilder: (_, __, ___) => Center(
        child: Text(
          'Định dạng ảnh không hợp lệ.',
          style: TextStyle(color: colors.error, fontSize: 12),
        ),
      ),
    );

    if (widget.zoomable) {
      return InteractiveViewer(minScale: 0.5, maxScale: 4.0, child: Center(child: image));
    }
    return image;
  }
}

class MediaPane extends StatelessWidget {
  const MediaPane({
    super.key,
    required this.evidence,
  });

  final AdminEvidence evidence;

  void _showImageDialog(BuildContext context, String title, String? mediaId) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800, maxHeight: 620),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'Đóng',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F8FB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFCBD8E3)),
                    ),
                    child: PrivateImageViewer(
                      applicationId: evidence.application.id,
                      mediaId: mediaId,
                      zoomable: true,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tải qua API có quyền (same-origin cookie, no-store). Dữ liệu được dọn khỏi bộ nhớ khi đóng.',
                  style: TextStyle(color: Color(0xFF6B7280), fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;

    Widget buildMediaCard({
      required String title,
      required String subtitle,
      required Widget preview,
      required VoidCallback onOpen,
    }) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 12),
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFCBD8E3)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: preview,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                subtitle,
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onOpen,
                  child: const Text('Mở xem'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final frontCard = buildMediaCard(
      title: 'Mặt trước',
      subtitle: 'Media qua API có quyền · No-store',
      preview: PrivateImageViewer(
        applicationId: evidence.application.id,
        mediaId: evidence.frontMediaId,
      ),
      onOpen: () => _showImageDialog(context, 'Mặt trước giấy tờ', evidence.frontMediaId),
    );

    final backCard = buildMediaCard(
      title: 'Mặt sau',
      subtitle: 'Media qua API có quyền · No-store',
      preview: PrivateImageViewer(
        applicationId: evidence.application.id,
        mediaId: evidence.backMediaId,
      ),
      onOpen: () => _showImageDialog(context, 'Mặt sau giấy tờ', evidence.backMediaId),
    );

    final videoCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Video cùng challenge', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 12),
            if (evidence.videoMediaId == null || evidence.videoMediaId!.isEmpty)
              Container(
                height: 180,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Chưa có bằng chứng video.',
                  style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
                ),
              )
            else
              PrivateVideo(
                applicationId: evidence.application.id,
                mediaId: evidence.videoMediaId!,
              ),
            const SizedBox(height: 8),
            Text(
              'Không URL công khai · Phát qua cùng-origin cookie',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
            ),
          ],
        ),
      ),
    );

    final header = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bằng chứng riêng tư',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Hồ sơ ...${evidence.application.id.length > 8 ? evidence.application.id.substring(evidence.application.id.length - 8) : evidence.application.id} · Phiên bản ${evidence.application.version}',
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
            ),
          ],
        ),
        StatusBadge(status: evidence.application.status),
      ],
    );

    final cards = width < 1000
        ? Column(
            children: [
              frontCard,
              const SizedBox(height: 12),
              backCard,
              const SizedBox(height: 12),
              videoCard,
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: frontCard),
              const SizedBox(width: 16),
              Expanded(child: backCard),
              const SizedBox(height: 16),
              Expanded(child: videoCard),
            ],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        const SizedBox(height: 20),
        cards,
        const SizedBox(height: 20),
        const Text(
          'Bằng chứng riêng tư · Chỉ xem khi phục vụ kiểm duyệt hồ sơ',
          style: TextStyle(color: Color(0xFF6B7280), fontSize: 13, fontStyle: FontStyle.italic),
        ),
      ],
    );
  }
}

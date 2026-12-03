import 'package:flutter/material.dart';
import 'package:api_client/api_client.dart';
import 'private_video.dart';

class MediaPane extends StatelessWidget {
  const MediaPane({
    super.key,
    required this.evidence,
  });

  final AdminEvidence evidence;

  void _showImageDialog(BuildContext context, String title, String mediaType) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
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
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F8FB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFCBD8E3)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.badge_outlined, size: 80, color: Color(0xFF2F5E7E)),
                        const SizedBox(height: 16),
                        Text(
                          'BẰNG CHỨNG RIÊNG TƯ [$mediaType]',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Thẻ thử tổng hợp mẫu · Không phải giấy tờ thật.\nĐược tải qua luồng HTTP an toàn (Same-Origin Cookie).',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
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
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFCBD8E3)),
                ),
                child: preview,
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
      subtitle: 'Thẻ thử tổng hợp · Không phải giấy tờ thật',
      preview: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.credit_card, size: 48, color: colors.primary),
            const SizedBox(height: 8),
            const Text('THẺ THỬ TỔNG HỢP', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          ],
        ),
      ),
      onOpen: () => _showImageDialog(context, 'Mặt trước giấy tờ', 'FRONT'),
    );

    final backCard = buildMediaCard(
      title: 'Mặt sau',
      subtitle: 'Thẻ thử tổng hợp · Không phải giấy tờ thật',
      preview: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.flip_to_back, size: 48, color: colors.primary),
            const SizedBox(height: 8),
            const Text('THẺ THỬ TỔNG HỢP', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          ],
        ),
      ),
      onOpen: () => _showImageDialog(context, 'Mặt sau giấy tờ', 'BACK'),
    );

    final videoCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Video cùng challenge', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 12),
            PrivateVideo(
              applicationId: evidence.application.id,
              mediaId: evidence.videoMediaId ?? 'video',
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
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4DF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFFD591)),
              ),
              child: const Text(
                'Chờ review',
                style: TextStyle(color: Color(0xFFD46B08), fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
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
              const SizedBox(width: 16),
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


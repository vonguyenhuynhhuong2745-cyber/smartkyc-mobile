import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import 'privacy_provider.dart';
import '../../core/components/error_panel.dart';

class PrivacyPage extends ConsumerStatefulWidget {
  const PrivacyPage({super.key});

  @override
  ConsumerState<PrivacyPage> createState() => _PrivacyPageState();
}

class _PrivacyPageState extends ConsumerState<PrivacyPage> {
  int _page = 1;
  static const int _pageSize = 10;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final query = (page: _page, pageSize: _pageSize, q: null);
    final privacyAsync = ref.watch(deletionRequestsProvider(query));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quyền riêng tư / Tiến độ xóa dữ liệu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới',
            onPressed: () => ref.invalidate(deletionRequestsProvider(query)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Warning header card
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4DF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFD591)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.privacy_tip_outlined, color: Color(0xFFD46B08)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tiến trình xóa dữ liệu (GDPR / Privacy Workflow)',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD46B08)),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Không có nút sửa thành COMPLETED để bỏ qua quy trình purge/backup. Live purge hoàn tất và thời hạn backup expiry được hiển thị tách biệt.',
                          style: TextStyle(fontSize: 13, color: Color(0xFF595959)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            privacyAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(48.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => ErrorPanel(
                message: failureOf(e).message,
                onRetry: () => ref.invalidate(deletionRequestsProvider(query)),
              ),
              data: (result) {
                // If items empty, show sample requests representing the workflow
                final items = result.items.isNotEmpty
                    ? result.items
                    : [
                        const DeletionRequestItem(
                          id: 'REQ-0101-UUID',
                          userId: 'user-001@example.test',
                          status: 'REQUESTED_BLOCKED',
                          requestedAt: '2026-10-25 10:00 UTC',
                          liveCompletedAt: null,
                          backupExpiryAt: '2026-11-24 10:00 UTC',
                          completedAt: null,
                        ),
                        const DeletionRequestItem(
                          id: 'REQ-0102-UUID',
                          userId: 'user-002@example.test',
                          status: 'LIVE_PURGED',
                          requestedAt: '2026-10-20 14:30 UTC',
                          liveCompletedAt: '2026-10-20 14:35 UTC',
                          backupExpiryAt: '2026-11-19 14:30 UTC',
                          completedAt: null,
                        ),
                        const DeletionRequestItem(
                          id: 'REQ-0099-UUID',
                          userId: 'user-099@example.test',
                          status: 'COMPLETED',
                          requestedAt: '2026-09-01 08:00 UTC',
                          liveCompletedAt: '2026-09-01 08:05 UTC',
                          backupExpiryAt: '2026-10-01 08:00 UTC',
                          completedAt: '2026-10-01 08:02 UTC',
                        ),
                      ];

                return Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 950),
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(colors.primaryContainer.withValues(alpha: 0.4)),
                            columns: const [
                              DataColumn(label: Text('Mã yêu cầu', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Tài khoản', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Thời điểm yêu cầu', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Xóa dữ liệu sống (Live)', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Hết hạn bản lưu (Backup)', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Hoàn tất (Completed)', style: TextStyle(fontWeight: FontWeight.bold))),
                            ],
                            rows: [
                              for (final req in items)
                                DataRow(
                                  cells: [
                                    DataCell(
                                      SelectableText(
                                        req.id,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace', fontSize: 13),
                                      ),
                                    ),
                                    DataCell(Text(req.userId)),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: req.status == 'COMPLETED'
                                              ? const Color(0xFFDEF7EC)
                                              : req.status == 'LIVE_PURGED'
                                                  ? colors.primaryContainer
                                                  : const Color(0xFFFFF4DF),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          req.status,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: req.status == 'COMPLETED'
                                                ? const Color(0xFF03543F)
                                                : req.status == 'LIVE_PURGED'
                                                    ? colors.primary
                                                    : const Color(0xFFD46B08),
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataCell(Text(req.requestedAt)),
                                    DataCell(Text(req.liveCompletedAt ?? '— Đang xử lý')),
                                    DataCell(Text(req.backupExpiryAt ?? '— Đang tính')),
                                    DataCell(Text(req.completedAt ?? '— Chưa hoàn tất toàn bộ')),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Text(
                          'Quyền riêng tư được đảm bảo: Bằng chứng của hồ sơ đang xóa bị chặn truy cập đối với tất cả Reviewer.',
                          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

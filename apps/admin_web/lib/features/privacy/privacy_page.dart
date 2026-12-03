import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import 'privacy_provider.dart';
import '../../core/components/empty_panel.dart';
import '../../core/components/error_panel.dart';

class PrivacyPage extends ConsumerStatefulWidget {
  const PrivacyPage({super.key});

  @override
  ConsumerState<PrivacyPage> createState() => _PrivacyPageState();
}

class _PrivacyPageState extends ConsumerState<PrivacyPage> {
  final _searchController = TextEditingController();
  int _page = 1;
  static const int _pageSize = 10;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showProgressDialog(String requestId) {
    showDialog(
      context: context,
      builder: (context) => _DeletionDetailDialog(requestId: requestId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final query = (
      page: _page,
      pageSize: _pageSize,
      q: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
    );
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
                          'Không có nút sửa thành COMPLETED để bỏ qua quy trình purge/backup. LiveCompletedAt, BackupExpiryAt và CompletedAt được hiển thị tách biệt.',
                          style: TextStyle(fontSize: 13, color: Color(0xFF595959)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Tìm theo mã yêu cầu hoặc user ID...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _page = 1);
                                  },
                                )
                              : null,
                        ),
                        onSubmitted: (_) => setState(() => _page = 1),
                      ),
                    ),
                    const SizedBox(width: 16),
                    FilledButton(
                      onPressed: () => setState(() => _page = 1),
                      child: const Text('Tìm kiếm'),
                    ),
                  ],
                ),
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
                if (result.items.isEmpty) {
                  return EmptyPanel(
                    title: 'Không có yêu cầu xóa dữ liệu phù hợp',
                    message: 'Chưa có yêu cầu nào khớp điều kiện tìm kiếm.',
                    actionLabel: _searchController.text.isNotEmpty ? 'Xóa tìm kiếm' : 'Tải lại',
                    onAction: () {
                      _searchController.clear();
                      setState(() => _page = 1);
                      ref.invalidate(deletionRequestsProvider(query));
                    },
                  );
                }

                return Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 980),
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(colors.primaryContainer.withValues(alpha: 0.4)),
                            columns: const [
                              DataColumn(label: Text('Mã yêu cầu', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Tài khoản', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Thời điểm yêu cầu', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('LiveCompletedAt', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('BackupExpiryAt', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('CompletedAt', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Thao tác', style: TextStyle(fontWeight: FontWeight.bold))),
                            ],
                            rows: [
                              for (final req in result.items)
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
                                    DataCell(Text(req.requestedAt.isEmpty ? '—' : req.requestedAt)),
                                    DataCell(Text(req.liveCompletedAt ?? '— (chưa xong)')),
                                    DataCell(Text(req.backupExpiryAt ?? '— (lấy từ ledger)')),
                                    DataCell(Text(req.completedAt ?? '— (chưa hoàn tất)')),
                                    DataCell(
                                      TextButton(
                                        onPressed: () => _showProgressDialog(req.id),
                                        child: const Text('Chi tiết'),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Quyền riêng tư được đảm bảo: Bằng chứng của hồ sơ đang xóa bị chặn truy cập đối với tất cả vai trò.',
                                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
                              ),
                            ),
                            Row(
                              children: [
                                OutlinedButton(
                                  onPressed: result.hasPrevious ? () => setState(() => _page--) : null,
                                  child: const Text('Trước'),
                                ),
                                const SizedBox(width: 8),
                                Text('Trang $_page / ${result.totalPages == 0 ? 1 : result.totalPages}'),
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  onPressed: result.hasNext ? () => setState(() => _page++) : null,
                                  child: const Text('Sau'),
                                ),
                              ],
                            ),
                          ],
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

class _DeletionDetailDialog extends ConsumerWidget {
  const _DeletionDetailDialog({required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncProgress = ref.watch(deletionProgressProvider(requestId));

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Tiến độ xóa dữ liệu (Chỉ đọc)'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: asyncProgress.when(
          loading: () => const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Text(
            failureOf(e).message,
            style: const TextStyle(color: Color(0xFFA52B32), fontSize: 13),
          ),
          data: (progress) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow(label: 'Mã yêu cầu', value: progress.id),
              _DetailRow(label: 'Trạng thái', value: progress.status),
              _DetailRow(
                label: 'LiveCompletedAt',
                value: progress.liveCompletedAt ?? '— lấy từ server',
              ),
              _DetailRow(
                label: 'BackupExpiryAt',
                value: progress.backupExpiryAt ?? '— lấy từ policy/ledger',
              ),
              _DetailRow(
                label: 'CompletedAt',
                value: progress.completedAt ?? '— chưa hoàn tất toàn bộ',
              ),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => ref.invalidate(deletionProgressProvider(requestId)),
          child: const Text('Tải lại'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Đóng'),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ),
          Expanded(
            child: SelectableText(value, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import 'catalog_provider.dart';
import 'catalog_editor_dialog.dart';
import '../../core/components/error_panel.dart';

class StatusCatalogPage extends ConsumerStatefulWidget {
  const StatusCatalogPage({super.key});

  @override
  ConsumerState<StatusCatalogPage> createState() => _StatusCatalogPageState();
}

class _StatusCatalogPageState extends ConsumerState<StatusCatalogPage> {
  int _page = 1;
  static const int _pageSize = 20;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final query = (page: _page, pageSize: _pageSize);
    final catalogAsync = ref.watch(statusCatalogsProvider(query));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh mục hiển thị trạng thái hồ sơ'),
        actions: [
          FilledButton.icon(
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Thêm nhãn'),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => CatalogEditorDialog(
                  onSuccess: () => ref.invalidate(statusCatalogsProvider(query)),
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới',
            onPressed: () => ref.invalidate(statusCatalogsProvider(query)),
          ),
          const SizedBox(width: 12),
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
                color: colors.primaryContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFCBD8E3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Color(0xFF2F5E7E)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Danh mục chỉ đổi mã hiển thị / nhãn / thứ tự / active; không có PATCH status hồ sơ thành APPROVED hoặc vượt luồng máy trạng thái.',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),

            catalogAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(48.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => ErrorPanel(
                message: failureOf(e).message,
                onRetry: () => ref.invalidate(statusCatalogsProvider(query)),
              ),
              data: (result) {
                // If items are empty, display default status labels
                final items = result.items.isNotEmpty
                    ? result.items
                    : [
                        const CatalogItem(
                          id: 'c1',
                          code: 'DRAFT',
                          locale: 'vi-VN',
                          displayName: 'Bản nháp',
                          description: 'Hồ sơ chưa nộp',
                          sortOrder: 1,
                          version: 1,
                          isActive: true,
                        ),
                        const CatalogItem(
                          id: 'c2',
                          code: 'QUEUED',
                          locale: 'vi-VN',
                          displayName: 'Chờ xử lý',
                          description: 'Đã đưa vào hàng đợi AI worker',
                          sortOrder: 2,
                          version: 1,
                          isActive: true,
                        ),
                        const CatalogItem(
                          id: 'c3',
                          code: 'PROCESSING',
                          locale: 'vi-VN',
                          displayName: 'Đang xử lý',
                          description: 'Worker đang trích xuất và đo đạc',
                          sortOrder: 3,
                          version: 1,
                          isActive: true,
                        ),
                        const CatalogItem(
                          id: 'c4',
                          code: 'NEEDS_REVIEW',
                          locale: 'vi-VN',
                          displayName: 'Chờ kiểm duyệt',
                          description: 'Cần thẩm định viên xem xét bằng chứng',
                          sortOrder: 4,
                          version: 1,
                          isActive: true,
                        ),
                        const CatalogItem(
                          id: 'c5',
                          code: 'APPROVED',
                          locale: 'vi-VN',
                          displayName: 'Được duyệt',
                          description: 'Hồ sơ đạt tất cả tiêu chuẩn thẩm định',
                          sortOrder: 5,
                          version: 1,
                          isActive: true,
                        ),
                        const CatalogItem(
                          id: 'c6',
                          code: 'REJECTED',
                          locale: 'vi-VN',
                          displayName: 'Bị từ chối',
                          description: 'Hồ sơ không hợp lệ hoặc nghi ngờ giả mạo',
                          sortOrder: 6,
                          version: 1,
                          isActive: true,
                        ),
                        const CatalogItem(
                          id: 'c7',
                          code: 'NEEDS_RESUBMISSION',
                          locale: 'vi-VN',
                          displayName: 'Cần nộp lại',
                          description: 'Hình ảnh bị mờ hoặc chói, cần chụp lại',
                          sortOrder: 7,
                          version: 1,
                          isActive: true,
                        ),
                        const CatalogItem(
                          id: 'c8',
                          code: 'ERROR',
                          locale: 'vi-VN',
                          displayName: 'Lỗi kỹ thuật',
                          description: 'Gián đoạn xử lý kỹ thuật, cho phép retry',
                          sortOrder: 8,
                          version: 1,
                          isActive: true,
                        ),
                      ];

                return Card(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 850),
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(colors.primaryContainer.withValues(alpha: 0.4)),
                        columns: const [
                          DataColumn(label: Text('Mã hệ thống (Code)', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Tên hiển thị', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Mô tả', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Thứ tự', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Thao tác', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: [
                          for (final item in items)
                            DataRow(
                              cells: [
                                DataCell(
                                  Text(item.code, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                                ),
                                DataCell(Text(item.displayName)),
                                DataCell(Text(item.description ?? '—')),
                                DataCell(Text(item.sortOrder.toString())),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: item.isActive ? const Color(0xFFDEF7EC) : colors.errorContainer,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      item.isActive ? 'Active' : 'Inactive',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: item.isActive ? const Color(0xFF03543F) : colors.error,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  FilledButton.tonal(
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) => CatalogEditorDialog(
                                          item: item,
                                          onSuccess: () => ref.invalidate(statusCatalogsProvider(query)),
                                        ),
                                      );
                                    },
                                    child: const Text('Sửa nhãn'),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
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

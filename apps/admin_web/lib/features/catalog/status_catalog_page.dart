import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';
import '../../core/components/confirm_dialog.dart';
import '../../core/components/empty_panel.dart';
import '../../core/components/error_panel.dart';
import 'catalog_provider.dart';
import 'catalog_editor_dialog.dart';

class StatusCatalogPage extends ConsumerStatefulWidget {
  const StatusCatalogPage({super.key});

  @override
  ConsumerState<StatusCatalogPage> createState() => _StatusCatalogPageState();
}

class _StatusCatalogPageState extends ConsumerState<StatusCatalogPage> {
  int _page = 1;
  static const int _pageSize = 20;

  Future<void> _handleDelete(CatalogItem item, CatalogQuery query) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmActionDialog(
        title: 'Xóa nhãn "${item.code}"?',
        content: const Text('Chỉ xóa được nhãn chưa tham chiếu trên hồ sơ. Nếu đang được dùng, server sẽ chặn với mã 409.'),
        confirmLabel: 'Xác nhận xóa',
        isDestructive: true,
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await ref.read(adminApiProvider).deleteStatusCatalog(
            item.id,
            expectedVersion: item.version,
          );
      if (!mounted) return;
      ref.invalidate(statusCatalogsProvider(query));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã xóa nhãn ${item.code}.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failureOf(e).message)),
      );
    }
  }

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
                if (result.items.isEmpty) {
                  return const EmptyPanel(
                    title: 'Chưa có nhãn trạng thái',
                    message: 'Chưa có mục danh mục nào từ máy chủ.',
                  );
                }

                return Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 920),
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(colors.primaryContainer.withValues(alpha: 0.4)),
                            columns: const [
                              DataColumn(label: Text('Mã (Code)', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Engine State', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Tên hiển thị', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Locale', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Thứ tự', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Thao tác', style: TextStyle(fontWeight: FontWeight.bold))),
                            ],
                            rows: [
                              for (final item in result.items)
                                DataRow(
                                  cells: [
                                    DataCell(
                                      Text(item.code, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                                    ),
                                    DataCell(
                                      Text(item.engineStateCode ?? '—', style: const TextStyle(fontSize: 12, fontFamily: 'monospace')),
                                    ),
                                    DataCell(
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(item.displayName),
                                          if (item.description != null && item.description!.isNotEmpty)
                                            Text(item.description!, style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant)),
                                        ],
                                      ),
                                    ),
                                    DataCell(Text(item.locale)),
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
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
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
                                          const SizedBox(width: 8),
                                          IconButton(
                                            icon: Icon(Icons.delete_outline, color: colors.error),
                                            tooltip: 'Xóa nhãn (chỉ nếu chưa tham chiếu)',
                                            onPressed: () => _handleDelete(item, query),
                                          ),
                                        ],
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
                            Text('Tổng cộng: ${result.total} nhãn (Trang $_page / ${result.totalPages == 0 ? 1 : result.totalPages})'),
                            Row(
                              children: [
                                OutlinedButton(
                                  onPressed: result.hasPrevious ? () => setState(() => _page--) : null,
                                  child: const Text('Trước'),
                                ),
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

import 'package:flutter/material.dart';
import 'package:api_client/api_client.dart';
import '../../core/components/status_badge.dart';

class QueueTable extends StatelessWidget {
  const QueueTable({
    super.key,
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
    required this.hasNext,
    required this.hasPrevious,
    required this.onPageChanged,
    required this.onOpenDetail,
  });

  final List<ApplicationSummary> items;
  final int page;
  final int pageSize;
  final int total;
  final bool hasNext;
  final bool hasPrevious;
  final void Function(int) onPageChanged;
  final void Function(String) onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final totalPages = (total / pageSize).ceil();

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 800),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(colors.primaryContainer.withValues(alpha: 0.4)),
                columns: const [
                  DataColumn(label: Text('Mã hồ sơ', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Tài khoản', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Thời điểm gửi', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Thao tác', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: [
                  for (final item in items)
                    DataRow(
                      cells: [
                        DataCell(
                          SelectableText(
                            item.id,
                            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                          ),
                        ),
                        DataCell(
                          Text(item.maskedAccount ?? 'u***@example.test'),
                        ),
                        DataCell(
                          StatusBadge(status: item.status),
                        ),
                        DataCell(
                          Text(item.submittedAt ?? '—'),
                        ),
                        DataCell(
                          FilledButton.tonal(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(64, 36),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            onPressed: () => onOpenDetail(item.id),
                            child: const Text('Xem hồ sơ'),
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
                Text(
                  'Tổng cộng: $total hồ sơ (Trang $page / ${totalPages == 0 ? 1 : totalPages})',
                  style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
                ),
                Row(
                  children: [
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(80, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onPressed: hasPrevious ? () => onPageChanged(page - 1) : null,
                      child: const Text('Trước'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(80, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onPressed: hasNext ? () => onPageChanged(page + 1) : null,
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
  }
}


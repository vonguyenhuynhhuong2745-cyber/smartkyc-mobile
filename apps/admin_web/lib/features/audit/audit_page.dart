import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import 'audit_provider.dart';
import '../../core/components/empty_panel.dart';
import '../../core/components/error_panel.dart';

class AuditPage extends ConsumerStatefulWidget {
  const AuditPage({super.key});

  @override
  ConsumerState<AuditPage> createState() => _AuditPageState();
}

class _AuditPageState extends ConsumerState<AuditPage> {
  final _searchController = TextEditingController();
  DateTimeRange? _dateRange;
  int _page = 1;
  static const int _pageSize = 15;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );
    if (picked != null && mounted) {
      setState(() {
        _dateRange = picked;
        _page = 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final query = (
      page: _page,
      pageSize: _pageSize,
      q: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
      from: _dateRange?.start.toUtc().toIso8601String(),
      to: _dateRange != null
          ? DateTime(
              _dateRange!.end.year,
              _dateRange!.end.month,
              _dateRange!.end.day,
              23,
              59,
              59,
            ).toUtc().toIso8601String()
          : null,
    );

    final auditAsync = ref.watch(auditLogsProvider(query));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nhật ký truy cập và thao tác hệ thống'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới',
            onPressed: () => ref.invalidate(auditLogsProvider(query)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search & filter
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 360,
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Tìm theo Actor (email/ID) hoặc Action...',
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
                    OutlinedButton.icon(
                      icon: const Icon(Icons.date_range, size: 18),
                      label: Text(
                        _dateRange == null
                            ? 'Khoảng ngày'
                            : '${_dateRange!.start.day}/${_dateRange!.start.month} - ${_dateRange!.end.day}/${_dateRange!.end.month}',
                      ),
                      onPressed: _pickDateRange,
                    ),
                    if (_dateRange != null)
                      OutlinedButton(
                        onPressed: () => setState(() {
                          _dateRange = null;
                          _page = 1;
                        }),
                        child: const Text('Xóa ngày'),
                      ),
                    FilledButton(
                      onPressed: () => setState(() => _page = 1),
                      child: const Text('Tìm kiếm'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Content Table
            auditAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(48.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => ErrorPanel(
                message: failureOf(e).message,
                onRetry: () => ref.invalidate(auditLogsProvider(query)),
              ),
              data: (result) {
                if (result.items.isEmpty) {
                  return EmptyPanel(
                    title: 'Không có nhật ký phù hợp',
                    message: 'Thử tìm với từ khóa khác.',
                    actionLabel: 'Xóa tìm kiếm',
                    onAction: () {
                      _searchController.clear();
                      setState(() => _page = 1);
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
                          constraints: const BoxConstraints(minWidth: 900),
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(colors.primaryContainer.withValues(alpha: 0.4)),
                            columns: const [
                              DataColumn(label: Text('Thời điểm UTC', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Tác nhân (Actor)', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Hành động (Action)', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Tài nguyên (Resource)', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Kết quả', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('TraceId', style: TextStyle(fontWeight: FontWeight.bold))),
                            ],
                            rows: [
                              for (final log in result.items)
                                DataRow(
                                  cells: [
                                    DataCell(Text(log.occurredAt, style: const TextStyle(fontSize: 12))),
                                    DataCell(Text(log.actor, style: const TextStyle(fontWeight: FontWeight.w600))),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: colors.primaryContainer,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(log.action, style: const TextStyle(fontSize: 12, fontFamily: 'monospace')),
                                      ),
                                    ),
                                    DataCell(Text(log.resource, style: const TextStyle(fontSize: 12))),
                                    DataCell(
                                      Text(
                                        log.outcome,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: log.outcome == 'SUCCESS' ? const Color(0xFF03543F) : colors.error,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        log.traceId ?? '—',
                                        style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant, fontFamily: 'monospace'),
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
                              'Nhật ký chỉ đọc · Không chứa mật khẩu, OTP hoặc raw OCR',
                              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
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


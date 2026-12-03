import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:api_client/api_client.dart';
import 'queue_provider.dart';
import 'queue_table.dart';
import '../../core/components/empty_panel.dart';
import '../../core/components/error_panel.dart';
import '../../core/components/status_badge.dart';

class QueuePage extends ConsumerStatefulWidget {
  const QueuePage({super.key});

  @override
  ConsumerState<QueuePage> createState() => _QueuePageState();
}

class _QueuePageState extends ConsumerState<QueuePage> {
  final _searchController = TextEditingController();
  String? _selectedStatus = 'NEEDS_REVIEW';
  DateTimeRange? _dateRange;
  String _debouncedSearch = '';
  Timer? _debounce;
  int _page = 1;
  static const int _pageSize = 10;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      final trimmed = value.trim();
      if (trimmed != _debouncedSearch) {
        setState(() {
          _debouncedSearch = trimmed;
          _page = 1;
        });
      }
    });
  }

  void _applyImmediateSearch() {
    _debounce?.cancel();
    setState(() {
      _debouncedSearch = _searchController.text.trim();
      _page = 1;
    });
  }

  void _resetFilter() {
    _debounce?.cancel();
    setState(() {
      _selectedStatus = null;
      _dateRange = null;
      _searchController.clear();
      _debouncedSearch = '';
      _page = 1;
    });
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: now,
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
    final width = MediaQuery.sizeOf(context).width;

    final query = (
      page: _page,
      pageSize: _pageSize,
      q: _debouncedSearch.isEmpty ? null : _debouncedSearch,
      status: _selectedStatus,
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

    final queueAsync = ref.watch(queueProvider(query));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hàng đợi hồ sơ định danh'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới',
            onPressed: () => ref.invalidate(queueProvider(query)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Filter Bar (filters remain preserved on error/empty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 260,
                      child: DropdownButtonFormField<String?>(
                        isExpanded: true,
                        initialValue: _selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Trạng thái',
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                        selectedItemBuilder: (BuildContext context) {
                          return const [
                            Text('Tất cả trạng thái', maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('Chờ xét duyệt (NEEDS_REVIEW)', maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('Chờ xử lý (QUEUED)', maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('Đang xử lý (PROCESSING)', maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('Được duyệt (APPROVED)', maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('Bị từ chối (REJECTED)', maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('Cần nộp lại (NEEDS_RESUBMISSION)', maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('Lỗi kỹ thuật (ERROR)', maxLines: 1, overflow: TextOverflow.ellipsis),
                          ];
                        },
                        items: const [
                          DropdownMenuItem(value: null, child: Text('Tất cả trạng thái', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'NEEDS_REVIEW', child: Text('Chờ xét duyệt (NEEDS_REVIEW)', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'QUEUED', child: Text('Chờ xử lý (QUEUED)', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'PROCESSING', child: Text('Đang xử lý (PROCESSING)', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'APPROVED', child: Text('Được duyệt (APPROVED)', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'REJECTED', child: Text('Bị từ chối (REJECTED)', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'NEEDS_RESUBMISSION', child: Text('Cần nộp lại (NEEDS_RESUBMISSION)', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'ERROR', child: Text('Lỗi kỹ thuật (ERROR)', overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedStatus = val;
                            _page = 1;
                          });
                        },
                      ),
                    ),
                    SizedBox(
                      width: 280,
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        decoration: InputDecoration(
                          labelText: 'Mã hồ sơ UUID hoặc tài khoản',
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    _applyImmediateSearch();
                                  },
                                )
                              : null,
                        ),
                        onSubmitted: (_) => _applyImmediateSearch(),
                      ),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.date_range, size: 18),
                      label: Text(
                        _dateRange == null
                            ? 'Khoảng ngày gửi'
                            : '${_dateRange!.start.day}/${_dateRange!.start.month} - ${_dateRange!.end.day}/${_dateRange!.end.month}',
                      ),
                      onPressed: _pickDateRange,
                    ),
                    FilledButton.icon(
                      icon: const Icon(Icons.filter_list, size: 18),
                      label: const Text('Lọc hồ sơ'),
                      onPressed: _applyImmediateSearch,
                    ),
                    OutlinedButton(
                      onPressed: _resetFilter,
                      child: const Text('Bỏ bộ lọc'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Content Area
            queueAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(48.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => ErrorPanel(
                title: 'Chưa tải được danh sách',
                message: '${failureOf(e).message} Bộ lọc đã nhập được giữ nguyên.',
                onRetry: () => ref.invalidate(queueProvider(query)),
              ),
              data: (result) {
                if (result.items.isEmpty) {
                  return EmptyPanel(
                    title: 'Không có hồ sơ phù hợp',
                    message: 'Thử bỏ bớt bộ lọc hoặc đổi khoảng ngày.',
                    actionLabel: 'Bỏ bộ lọc',
                    onAction: _resetFilter,
                  );
                }

                // Narrow tablet/mobile width (< 768px): card list (A19_responsive)
                if (width < 768) {
                  return Column(
                    children: [
                      for (final item in result.items)
                        Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: SelectableText(
                                        'Hồ sơ ...${item.id.length > 8 ? item.id.substring(item.id.length - 8) : item.id}',
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    StatusBadge(status: item.status),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tài khoản: ${item.maskedAccount ?? "N/A"}',
                                  style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Thời điểm nộp: ${item.submittedAt ?? "—"}',
                                  style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: FilledButton.tonal(
                                    onPressed: () => context.go('/kyc/${item.id}'),
                                    child: const Text('Mở chi tiết'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: result.hasPrevious ? () => setState(() => _page--) : null,
                            icon: const Icon(Icons.arrow_back),
                          ),
                          Text('Trang $_page / ${result.totalPages == 0 ? 1 : result.totalPages}'),
                          IconButton(
                            onPressed: result.hasNext ? () => setState(() => _page++) : null,
                            icon: const Icon(Icons.arrow_forward),
                          ),
                        ],
                      ),
                    ],
                  );
                }

                // Desktop / tablet view: QueueTable with server pagination
                return QueueTable(
                  items: result.items,
                  page: result.page,
                  pageSize: result.pageSize,
                  total: result.total,
                  hasNext: result.hasNext,
                  hasPrevious: result.hasPrevious,
                  onPageChanged: (newPage) => setState(() => _page = newPage),
                  onOpenDetail: (id) => context.go('/kyc/$id'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

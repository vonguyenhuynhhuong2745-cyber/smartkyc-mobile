import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:api_client/api_client.dart';
import 'users_provider.dart';
import 'lock_user_dialog.dart';
import '../../core/components/empty_panel.dart';
import '../../core/components/error_panel.dart';

class UsersPage extends ConsumerStatefulWidget {
  const UsersPage({super.key});

  @override
  ConsumerState<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends ConsumerState<UsersPage> {
  final _searchController = TextEditingController();
  int _page = 1;
  static const int _pageSize = 10;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final query = (
      page: _page,
      pageSize: _pageSize,
      q: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
    );

    final usersAsync = ref.watch(usersProvider(query));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý tài khoản người dùng'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới',
            onPressed: () => ref.invalidate(usersProvider(query)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search Bar
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Tìm kiếm theo email hoặc ID tài khoản...',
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
            const SizedBox(height: 16),

            // Content Table
            usersAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(48.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => ErrorPanel(
                message: failureOf(e).message,
                onRetry: () => ref.invalidate(usersProvider(query)),
              ),
              data: (result) {
                if (result.items.isEmpty) {
                  return EmptyPanel(
                    title: 'Không tìm thấy tài khoản',
                    message: 'Thử tìm kiếm với từ khóa khác.',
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
                              DataColumn(label: Text('Email / ID', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Tên hiển thị', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Số điện thoại', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Quyền (Roles)', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Thao tác', style: TextStyle(fontWeight: FontWeight.bold))),
                            ],
                            rows: [
                              for (final user in result.items)
                                DataRow(
                                  cells: [
                                    DataCell(
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(user.email ?? 'Chưa liên kết email', style: const TextStyle(fontWeight: FontWeight.w600)),
                                          Text(user.id, style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant, fontFamily: 'monospace')),
                                        ],
                                      ),
                                    ),
                                    DataCell(Text(user.displayName ?? '—')),
                                    DataCell(Text(user.phone ?? '—')),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: user.isLocked ? colors.errorContainer : const Color(0xFFDEF7EC),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          user.isLocked ? 'Đã khóa' : 'Đang hoạt động',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: user.isLocked ? colors.error : const Color(0xFF03543F),
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataCell(Text(user.roles.isEmpty ? 'USER' : user.roles.join(', '))),
                                    DataCell(
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          TextButton(
                                            onPressed: () => context.go('/users/${user.id}'),
                                            child: const Text('Chi tiết'),
                                          ),
                                          TextButton.icon(
                                            icon: Icon(
                                              user.isLocked ? Icons.lock_open : Icons.lock_outline,
                                              size: 16,
                                            ),
                                            label: Text(user.isLocked ? 'Mở khóa' : 'Khóa'),
                                            style: TextButton.styleFrom(
                                              foregroundColor: user.isLocked ? const Color(0xFF03543F) : colors.error,
                                              textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                            ),
                                            onPressed: () {
                                              showDialog(
                                                context: context,
                                                builder: (context) => LockUserDialog(
                                                  user: user,
                                                  onSuccess: () => ref.invalidate(usersProvider(query)),
                                                ),
                                              );
                                            },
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
                            Text(
                              'Tổng cộng: ${result.total} tài khoản',
                              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
                            ),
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


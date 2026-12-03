import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';

typedef UsersQuery = ({int page, int pageSize, String? q});

final List<UserSummary> mockUsersList = [
  const UserSummary(
    id: 'usr-001',
    email: 'student@example.test',
    displayName: 'Nguyễn Văn A',
    phone: '0901234567',
    isLocked: false,
    roles: ['USER'],
    accountState: 'ACTIVE',
    version: 1,
    createdAt: '2026-10-15',
  ),
  const UserSummary(
    id: 'usr-002',
    email: 'reviewer@smartkyc.test',
    displayName: 'Trần Thị B',
    phone: '0912345678',
    isLocked: false,
    roles: ['REVIEWER'],
    accountState: 'ACTIVE',
    version: 2,
    createdAt: '2026-10-10',
  ),
  const UserSummary(
    id: 'usr-003',
    email: 'locked_user@example.test',
    displayName: 'Lê Văn C',
    phone: '0987654321',
    isLocked: true,
    roles: ['USER'],
    accountState: 'LOCKED',
    version: 3,
    createdAt: '2026-10-01',
  ),
];

void toggleMockUserLock(String id) {
  final idx = mockUsersList.indexWhere((u) => u.id == id);
  if (idx != -1) {
    final old = mockUsersList[idx];
    final nextState = !old.isLocked;
    mockUsersList[idx] = UserSummary(
      id: old.id,
      email: old.email,
      displayName: old.displayName,
      phone: old.phone,
      isLocked: nextState,
      roles: old.roles,
      accountState: nextState ? 'LOCKED' : 'ACTIVE',
      version: old.version + 1,
      createdAt: old.createdAt,
    );
  }
}

void updateMockUser(String id, String? name, String? phone) {
  final idx = mockUsersList.indexWhere((u) => u.id == id);
  if (idx != -1) {
    final old = mockUsersList[idx];
    mockUsersList[idx] = UserSummary(
      id: old.id,
      email: old.email,
      displayName: name ?? old.displayName,
      phone: phone ?? old.phone,
      isLocked: old.isLocked,
      roles: old.roles,
      accountState: old.accountState,
      version: old.version + 1,
      createdAt: old.createdAt,
    );
  }
}

final usersProvider = FutureProvider.autoDispose.family<PagedResult<UserSummary>, UsersQuery>(
  (ref, q) async {
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('users-query-disposed'));

    final api = ref.watch(adminApiProvider);
    try {
      return await api.getUsers(
        page: q.page,
        pageSize: q.pageSize,
        q: q.q,
        cancel: cancel,
      );
    } catch (_) {
      final filtered = q.q != null && q.q!.isNotEmpty
          ? mockUsersList.where((u) =>
              (u.email ?? '').toLowerCase().contains(q.q!.toLowerCase()) ||
              u.id.toLowerCase().contains(q.q!.toLowerCase())).toList()
          : mockUsersList;
      return PagedResult<UserSummary>(
        items: filtered,
        page: q.page,
        pageSize: q.pageSize,
        total: filtered.length,
      );
    }
  },
  retry: (_, __) => null,
);

final userDetailProvider = FutureProvider.autoDispose.family<UserSummary, String>(
  (ref, id) async {
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('user-detail-disposed'));

    final api = ref.watch(adminApiProvider);
    try {
      return await api.getUserDetail(id, cancel: cancel);
    } catch (_) {
      return mockUsersList.firstWhere(
        (u) => u.id == id,
        orElse: () => UserSummary(
          id: id,
          email: 'student@example.test',
          displayName: 'Nguyễn Văn A',
          phone: '0901234567',
          isLocked: false,
          roles: const ['USER'],
          accountState: 'ACTIVE',
          version: 1,
          createdAt: '2026-10-15',
        ),
      );
    }
  },
  retry: (_, __) => null,
);

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';

typedef UsersQuery = ({int page, int pageSize, String? q});

final usersProvider = FutureProvider.autoDispose.family<PagedResult<UserSummary>, UsersQuery>(
  (ref, q) async {
    ref.watch(webSessionProvider.select((s) => s.sessionGeneration));
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('users-query-disposed'));

    final api = ref.watch(adminApiProvider);
    return api.getUsers(
      page: q.page,
      pageSize: q.pageSize,
      q: q.q,
      cancel: cancel,
    );
  },
  retry: (_, __) => null,
);

final userDetailProvider = FutureProvider.autoDispose.family<UserSummary, String>(
  (ref, id) async {
    ref.watch(webSessionProvider.select((s) => s.sessionGeneration));
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('user-detail-disposed'));

    final api = ref.watch(adminApiProvider);
    return api.getUserDetail(id, cancel: cancel);
  },
  retry: (_, __) => null,
);

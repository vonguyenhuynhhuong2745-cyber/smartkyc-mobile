import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';

typedef QueueQuery = ({
  int page,
  int pageSize,
  String? q,
  String? status,
  String? from,
  String? to,
});

final queueProvider = FutureProvider.autoDispose.family<PagedResult<ApplicationSummary>, QueueQuery>(
  (ref, q) async {
    // Re-evaluate and purge cached data whenever session generation changes (login/MFA/logout).
    ref.watch(webSessionProvider.select((s) => s.sessionGeneration));

    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('queue-query-disposed'));

    final api = ref.watch(adminApiProvider);
    return api.getKycQueue(
      page: q.page,
      pageSize: q.pageSize,
      q: q.q,
      status: q.status,
      from: q.from,
      to: q.to,
      cancel: cancel,
    );
  },
  retry: (_, __) => null,
);

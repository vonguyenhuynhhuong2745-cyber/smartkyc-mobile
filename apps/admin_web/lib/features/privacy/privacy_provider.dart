import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';

typedef PrivacyQuery = ({int page, int pageSize, String? q});

final deletionRequestsProvider = FutureProvider.autoDispose.family<PagedResult<DeletionRequestItem>, PrivacyQuery>(
  (ref, q) async {
    ref.watch(webSessionProvider.select((s) => s.sessionGeneration));
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('privacy-disposed'));

    final api = ref.watch(adminApiProvider);
    return api.getDeletionRequests(
      page: q.page,
      pageSize: q.pageSize,
      q: q.q,
      cancel: cancel,
    );
  },
  retry: (_, __) => null,
);

final deletionProgressProvider = FutureProvider.autoDispose.family<DeletionProgress, String>(
  (ref, id) async {
    ref.watch(webSessionProvider.select((s) => s.sessionGeneration));
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('privacy-detail-disposed'));

    final api = ref.watch(adminApiProvider);
    return api.getDeletionProgress(id, cancel: cancel);
  },
  retry: (_, __) => null,
);

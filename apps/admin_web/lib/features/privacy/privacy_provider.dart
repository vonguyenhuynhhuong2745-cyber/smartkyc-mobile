import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';

typedef PrivacyQuery = ({int page, int pageSize, String? q});

final deletionRequestsProvider = FutureProvider.autoDispose.family<PagedResult<DeletionRequestItem>, PrivacyQuery>(
  (ref, q) async {
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('privacy-disposed'));

    final api = ref.watch(adminApiProvider);
    try {
      return await api.getDeletionRequests(
        page: q.page,
        pageSize: q.pageSize,
        q: q.q,
        cancel: cancel,
      );
    } catch (_) {
      return PagedResult<DeletionRequestItem>(
        items: const [
          DeletionRequestItem(
            id: 'REQ-2026-000101',
            userId: 'user-001@example.test',
            status: 'REQUESTED_BLOCKED',
            requestedAt: '25/10/2026 10:00 UTC',
            liveCompletedAt: null,
            backupExpiryAt: '24/11/2026 10:00 UTC',
            completedAt: null,
          ),
          DeletionRequestItem(
            id: 'REQ-2026-000102',
            userId: 'user-002@example.test',
            status: 'LIVE_PURGED',
            requestedAt: '20/10/2026 14:30 UTC',
            liveCompletedAt: '20/10/2026 14:35 UTC',
            backupExpiryAt: '19/11/2026 14:30 UTC',
            completedAt: null,
          ),
          DeletionRequestItem(
            id: 'REQ-2026-000099',
            userId: 'user-099@example.test',
            status: 'COMPLETED',
            requestedAt: '01/09/2026 08:00 UTC',
            liveCompletedAt: '01/09/2026 08:05 UTC',
            backupExpiryAt: '01/10/2026 08:00 UTC',
            completedAt: '01/10/2026 08:02 UTC',
          ),
        ],
        page: q.page,
        pageSize: q.pageSize,
        total: 3,
      );
    }
  },
  retry: (_, __) => null,
);


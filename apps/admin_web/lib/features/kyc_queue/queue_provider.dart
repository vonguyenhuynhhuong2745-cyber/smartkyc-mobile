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

final List<ApplicationSummary> mockQueueList = [
  const ApplicationSummary(
    id: 'HS-2026-000101',
    status: KycStatus.needsReview,
    version: 4,
    maskedAccount: 'u***@example.test',
    submittedAt: '21/10/2026 09:14 UTC',
  ),
  const ApplicationSummary(
    id: 'HS-2026-000102',
    status: KycStatus.needsReview,
    version: 1,
    maskedAccount: 'student@example.test',
    submittedAt: '21/10/2026 09:20 UTC',
  ),
  const ApplicationSummary(
    id: 'HS-2026-000103',
    status: KycStatus.approved,
    version: 2,
    maskedAccount: 'member@example.test',
    submittedAt: '20/10/2026 15:45 UTC',
  ),
  const ApplicationSummary(
    id: 'HS-2026-000104',
    status: KycStatus.error,
    version: 1,
    maskedAccount: 'applicant@example.test',
    submittedAt: '20/10/2026 16:10 UTC',
  ),
  const ApplicationSummary(
    id: 'HS-2026-000105',
    status: KycStatus.needsResubmission,
    version: 3,
    maskedAccount: 'client@example.test',
    submittedAt: '19/10/2026 11:05 UTC',
  ),
];

void updateMockQueueStatus(String id, KycStatus newStatus) {
  final idx = mockQueueList.indexWhere((x) => x.id == id);
  if (idx != -1) {
    final old = mockQueueList[idx];
    mockQueueList[idx] = ApplicationSummary(
      id: old.id,
      status: newStatus,
      version: old.version + 1,
      maskedAccount: old.maskedAccount,
      submittedAt: old.submittedAt,
    );
  }
}

final queueProvider = FutureProvider.autoDispose.family<PagedResult<ApplicationSummary>, QueueQuery>(
  (ref, q) async {
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('queue-query-disposed'));

    final api = ref.watch(adminApiProvider);
    try {
      return await api.getKycQueue(
        page: q.page,
        pageSize: q.pageSize,
        q: q.q,
        status: q.status,
        from: q.from,
        to: q.to,
        cancel: cancel,
      );
    } catch (_) {
      final filtered = q.status != null
          ? mockQueueList.where((x) => x.status.code == q.status).toList()
          : mockQueueList;
      return PagedResult<ApplicationSummary>(
        items: filtered,
        page: q.page,
        pageSize: q.pageSize,
        total: filtered.length,
      );
    }
  },
  retry: (_, __) => null,
);

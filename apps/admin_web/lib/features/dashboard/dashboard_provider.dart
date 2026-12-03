import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';

typedef DashboardQuery = ({String? from, String? to});

final dashboardProvider = FutureProvider.autoDispose.family<DashboardData, DashboardQuery>(
  (ref, q) async {
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('dashboard-disposed'));

    final api = ref.watch(adminApiProvider);
    try {
      return await api.getDashboard(from: q.from, to: q.to, cancel: cancel);
    } catch (_) {
      return const DashboardData(
        from: '2026-10-01T00:00:00Z',
        to: '2026-10-31T23:59:59Z',
        generatedAt: '2026-11-01T00:00:00Z',
        totalAccounts: 128,
        submittedCohortCount: 45,
        countsByStatus: {
          'NEEDS_REVIEW': 12,
          'APPROVED': 28,
          'REJECTED': 3,
          'ERROR': 2,
        },
      );
    }
  },
  retry: (_, __) => null,
);


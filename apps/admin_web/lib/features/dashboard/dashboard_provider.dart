import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';

typedef DashboardQuery = ({String? from, String? to});

final dashboardProvider = FutureProvider.autoDispose.family<DashboardData, DashboardQuery>(
  (ref, q) async {
    ref.watch(webSessionProvider.select((s) => s.sessionGeneration));
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('dashboard-disposed'));

    final api = ref.watch(adminApiProvider);
    return api.getDashboard(from: q.from, to: q.to, cancel: cancel);
  },
  retry: (_, __) => null,
);

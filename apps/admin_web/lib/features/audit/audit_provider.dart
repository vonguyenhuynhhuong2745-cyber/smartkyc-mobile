import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';

typedef AuditQuery = ({
  int page,
  int pageSize,
  String? q,
  String? from,
  String? to,
});

final auditLogsProvider = FutureProvider.autoDispose.family<PagedResult<AuditLogItem>, AuditQuery>(
  (ref, q) async {
    ref.watch(webSessionProvider.select((s) => s.sessionGeneration));
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('audit-disposed'));

    final api = ref.watch(adminApiProvider);
    return api.getAuditLogs(
      page: q.page,
      pageSize: q.pageSize,
      q: q.q,
      from: q.from,
      to: q.to,
      cancel: cancel,
    );
  },
  retry: (_, __) => null,
);

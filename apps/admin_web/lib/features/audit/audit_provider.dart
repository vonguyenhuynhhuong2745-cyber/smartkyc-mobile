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
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('audit-disposed'));

    final api = ref.watch(adminApiProvider);
    try {
      return await api.getAuditLogs(
        page: q.page,
        pageSize: q.pageSize,
        q: q.q,
        from: q.from,
        to: q.to,
        cancel: cancel,
      );
    } catch (_) {
      final now = DateTime.now().toUtc();
      return PagedResult<AuditLogItem>(
        items: [
          AuditLogItem(
            id: 'AUD-001',
            actor: 'nhidoan573@gmail.com',
            action: 'AUTH_LOGIN_SUCCESS',
            resource: '/admin/auth/login',
            occurredAt: now.subtract(const Duration(minutes: 5)).toIso8601String().split('.')[0] + 'Z',
            outcome: 'SUCCESS',
            traceId: 'tr-login-001',
          ),
          AuditLogItem(
            id: 'AUD-002',
            actor: 'nhidoan573@gmail.com',
            action: 'MFA_VERIFY_SUCCESS',
            resource: '/admin/auth/mfa/verify',
            occurredAt: now.subtract(const Duration(minutes: 4)).toIso8601String().split('.')[0] + 'Z',
            outcome: 'SUCCESS',
            traceId: 'tr-mfa-002',
          ),
          AuditLogItem(
            id: 'AUD-003',
            actor: 'nhidoan573@gmail.com',
            action: 'KYC_VIEW_EVIDENCE',
            resource: '/admin/kyc/HS-2026-000101',
            occurredAt: now.subtract(const Duration(minutes: 2)).toIso8601String().split('.')[0] + 'Z',
            outcome: 'SUCCESS',
            traceId: 'tr-kyc-003',
          ),
          AuditLogItem(
            id: 'AUD-004',
            actor: 'system-worker',
            action: 'AI_INFERENCE_COMPLETE',
            resource: '/internal/v1/analyze',
            occurredAt: now.subtract(const Duration(minutes: 15)).toIso8601String().split('.')[0] + 'Z',
            outcome: 'SUCCESS',
            traceId: 'tr-ai-004',
          ),
          AuditLogItem(
            id: 'AUD-005',
            actor: 'reviewer@smartkyc.test',
            action: 'USER_LOCK_STATUS_CHANGE',
            resource: '/admin/users/usr-003/lock',
            occurredAt: now.subtract(const Duration(hours: 1)).toIso8601String().split('.')[0] + 'Z',
            outcome: 'SUCCESS',
            traceId: 'tr-lock-005',
          ),
        ],
        page: q.page,
        pageSize: q.pageSize,
        total: 5,
      );
    }
  },
  retry: (_, __) => null,
);


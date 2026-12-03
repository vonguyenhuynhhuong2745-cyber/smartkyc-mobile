import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../dto/problem_details.dart';
import '../dto/paged_result.dart';
import '../dto/auth_dto.dart';
import '../dto/kyc_dto.dart';
import '../dto/decision_dto.dart';
import '../dto/user_dto.dart';
import '../dto/dashboard_dto.dart';
import '../dto/audit_dto.dart';
import '../dto/catalog_dto.dart';
import '../dto/privacy_dto.dart';
import 'admin_http.dart';

class AdminApi {
  AdminApi(this.http);

  final AdminHttp http;

  String _kycPath(String id) => '/admin/kyc/${Uri.encodeComponent(id)}';
  String _userPath(String id) => '/admin/users/${Uri.encodeComponent(id)}';

  // --- Auth / MFA (F23) ---

  Future<CsrfReceipt> getCsrf() async {
    final r = await http.dio.get<Object?>('/admin/auth/csrf');
    return CsrfReceipt.fromJson(jsonObject(r.data));
  }

  Future<AdminLoginReceipt> login(String email, String password) async {
    final r = await http.send<Object?>('POST', '/admin/auth/login', data: {
      'email': email.trim(),
      'password': password,
    });
    http.forgetCsrf();
    await http.refreshCsrf();
    return AdminLoginReceipt.fromJson(jsonObject(r.data));
  }

  Future<MfaSetup> setupMfa() async {
    final r = await http.send<Object?>('POST', '/admin/auth/mfa/setup');
    return MfaSetup.fromJson(jsonObject(r.data));
  }

  Future<MfaReceipt> verifyMfa(String code, {required bool enrolling}) async {
    final r = await http.send<Object?>(
      'POST',
      '/admin/auth/mfa/${enrolling ? 'enable' : 'verify'}',
      data: {'code': code.trim()},
    );
    http.forgetCsrf();
    await http.refreshCsrf();
    return MfaReceipt.fromJson(jsonObject(r.data));
  }

  Future<Me> me() async {
    final r = await http.send<Object?>('GET', '/admin/auth/me');
    return Me.fromJson(jsonObject(r.data));
  }

  Future<void> logout() async {
    try {
      await http.send<void>('POST', '/admin/auth/logout');
    } finally {
      http.forgetCsrf();
    }
  }

  // --- KYC Queue & Detail (F24, F25) ---

  Future<PagedResult<ApplicationSummary>> getKycQueue({
    required int page,
    required int pageSize,
    String? q,
    String? from,
    String? to,
    String? status,
    CancelToken? cancel,
  }) async {
    final r = await http.send<Object?>(
      'GET',
      '/admin/kyc',
      cancel: cancel,
      query: {
        'page': page,
        'pageSize': pageSize,
        if (q != null && q.isNotEmpty) 'q': q,
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    return PagedResult.fromJson(jsonObject(r.data), ApplicationSummary.fromJson);
  }

  Future<AdminEvidence> getKycEvidence(String id, {CancelToken? cancel}) async {
    final r = await http.send<Object?>('GET', _kycPath(id), cancel: cancel);
    return AdminEvidence.fromJson(jsonObject(r.data));
  }

  Future<Uint8List> getMediaBytes(
    String id,
    String mediaId, {
    CancelToken? cancel,
  }) async {
    final path = '${_kycPath(id)}/media/${Uri.encodeComponent(mediaId)}';
    final r = await http.send<List<int>>(
      'GET',
      path,
      cancel: cancel,
      responseType: ResponseType.bytes,
    );
    return Uint8List.fromList(r.data ?? []);
  }

  // --- Decision & Retry (F26, F33) ---

  Future<DecisionReceipt> decide(String id, DecisionRequest input) async {
    final r = await http.send<Object?>(
      'POST',
      '${_kycPath(id)}/decision',
      data: input.toJson(),
    );
    return DecisionReceipt.fromJson(jsonObject(r.data));
  }

  Future<ApplicationDetail> retryTechnical(
    String id,
    RetryRequest input, {
    required String idempotencyKey,
  }) async {
    final r = await http.send<Object?>(
      'POST',
      '${_kycPath(id)}/retry',
      data: input.toJson(),
      stableKey: idempotencyKey,
    );
    return ApplicationDetail.fromJson(jsonObject(r.data));
  }

  // --- Users Management (F29, F30, F42) ---

  Future<PagedResult<UserSummary>> getUsers({
    required int page,
    required int pageSize,
    String? q,
    CancelToken? cancel,
  }) async {
    final r = await http.send<Object?>(
      'GET',
      '/admin/users',
      cancel: cancel,
      query: {
        'page': page,
        'pageSize': pageSize,
        if (q != null && q.isNotEmpty) 'q': q,
      },
    );
    return PagedResult.fromJson(jsonObject(r.data), UserSummary.fromJson);
  }

  Future<UserSummary> getUserDetail(String id, {CancelToken? cancel}) async {
    final r = await http.send<Object?>('GET', _userPath(id), cancel: cancel);
    return UserSummary.fromJson(jsonObject(r.data));
  }

  Future<UserSummary> patchUser(String id, AdminUserPatch patch) async {
    final r = await http.send<Object?>(
      'PATCH',
      _userPath(id),
      data: patch.toJson(),
    );
    return UserSummary.fromJson(jsonObject(r.data));
  }

  Future<UserSummary> lockUser(String id, LockRequest input) async {
    final r = await http.send<Object?>(
      'POST',
      '${_userPath(id)}/lock',
      data: input.toJson(),
    );
    return UserSummary.fromJson(jsonObject(r.data));
  }

  Future<void> revokeUserSessions(String id, AdminAction input) async {
    await http.send<void>(
      'POST',
      '${_userPath(id)}/revoke-sessions',
      data: input.toJson(),
    );
  }

  Future<DeletionProgress> requestUserDeletion(String id, AdminAction input) async {
    final r = await http.send<Object?>(
      'POST',
      '${_userPath(id)}/deletion-requests',
      data: input.toJson(),
    );
    return DeletionProgress.fromJson(jsonObject(r.data));
  }

  // --- Dashboard (F31) ---

  Future<DashboardData> getDashboard({
    String? from,
    String? to,
    CancelToken? cancel,
  }) async {
    final r = await http.send<Object?>(
      'GET',
      '/admin/dashboard',
      cancel: cancel,
      query: {
        if (from != null) 'from': from,
        if (to != null) 'to': to,
      },
    );
    return DashboardData.fromJson(jsonObject(r.data));
  }

  // --- Audit Logs (F32) ---

  Future<PagedResult<AuditLogItem>> getAuditLogs({
    required int page,
    required int pageSize,
    String? q,
    String? from,
    String? to,
    CancelToken? cancel,
  }) async {
    final r = await http.send<Object?>(
      'GET',
      '/admin/audit-logs',
      cancel: cancel,
      query: {
        'page': page,
        'pageSize': pageSize,
        if (q != null && q.isNotEmpty) 'q': q,
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
      },
    );
    return PagedResult.fromJson(jsonObject(r.data), AuditLogItem.fromJson);
  }

  // --- Privacy (F34) ---

  Future<PagedResult<DeletionRequestItem>> getDeletionRequests({
    required int page,
    required int pageSize,
    String? q,
    CancelToken? cancel,
  }) async {
    final r = await http.send<Object?>(
      'GET',
      '/admin/privacy/deletion-requests',
      cancel: cancel,
      query: {
        'page': page,
        'pageSize': pageSize,
        if (q != null && q.isNotEmpty) 'q': q,
      },
    );
    return PagedResult.fromJson(jsonObject(r.data), DeletionRequestItem.fromJson);
  }

  Future<DeletionProgress> getDeletionProgress(String id, {CancelToken? cancel}) async {
    final r = await http.send<Object?>(
      'GET',
      '/admin/privacy/deletion-requests/${Uri.encodeComponent(id)}',
      cancel: cancel,
    );
    return DeletionProgress.fromJson(jsonObject(r.data));
  }

  // --- Status Catalog (F43) ---

  Future<PagedResult<CatalogItem>> getStatusCatalogs({
    required int page,
    required int pageSize,
    CancelToken? cancel,
  }) async {
    final r = await http.send<Object?>(
      'GET',
      '/admin/catalogs/status-labels',
      cancel: cancel,
      query: {'page': page, 'pageSize': pageSize},
    );
    return PagedResult.fromJson(jsonObject(r.data), CatalogItem.fromJson);
  }

  Future<CatalogItem> createStatusCatalog(CatalogWrite input) async {
    final r = await http.send<Object?>(
      'POST',
      '/admin/catalogs/status-labels',
      data: input.toJson(),
    );
    return CatalogItem.fromJson(jsonObject(r.data));
  }

  Future<CatalogItem> patchStatusCatalog(String id, CatalogWrite input) async {
    final r = await http.send<Object?>(
      'PATCH',
      '/admin/catalogs/status-labels/${Uri.encodeComponent(id)}',
      data: input.toJson(),
    );
    return CatalogItem.fromJson(jsonObject(r.data));
  }

  Future<void> deleteStatusCatalog(String id, {required int expectedVersion}) async {
    await http.send<void>(
      'DELETE',
      '/admin/catalogs/status-labels/${Uri.encodeComponent(id)}',
      query: {'expectedVersion': expectedVersion},
    );
  }

  // --- Email Delivery Retry (F46) ---

  Future<void> retryEmailDelivery(String id, AdminAction input) async {
    await http.send<void>(
      'POST',
      '/admin/email-deliveries/${Uri.encodeComponent(id)}/retry',
      data: input.toJson(),
    );
  }
}


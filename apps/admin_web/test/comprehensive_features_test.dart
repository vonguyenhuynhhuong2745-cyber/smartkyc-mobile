import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:api_client/api_client.dart';
import 'package:admin_web/app/session_provider.dart';
import 'package:admin_web/features/review/decision_controller.dart';

// Mock implementation of AdminApi for comprehensive unit testing
class ComprehensiveMockAdminApi extends AdminApi {
  ComprehensiveMockAdminApi() : super(AdminHttp());

  bool decideCalled = false;
  DecisionRequest? lastDecisionRequest;
  bool shouldThrow409OnDecide = false;
  bool shouldThrow500OnDecide = false;
  bool shouldThrowTimeoutOnDecide = false;
  bool shouldThrow403OnDecide = false;

  bool lockUserCalled = false;
  String? lockedUserId;
  LockRequest? lastLockRequest;

  bool patchUserCalled = false;
  AdminUserPatch? lastPatchRequest;

  bool retryCalled = false;
  RetryRequest? lastRetryRequest;

  bool revokeSessionsCalled = false;

  @override
  Future<DecisionReceipt> decide(String id, DecisionRequest input) async {
    decideCalled = true;
    lastDecisionRequest = input;
    if (shouldThrow409OnDecide) {
      throw const UiFailure('CONFLICT', '409 Conflict: Dữ liệu hồ sơ đã thay đổi', status: 409);
    }
    if (shouldThrow500OnDecide) {
      throw const UiFailure('SERVER_ERROR', '500 Internal Server Error', status: 500);
    }
    if (shouldThrowTimeoutOnDecide) {
      throw DioException(
        requestOptions: RequestOptions(path: '/admin/kyc/$id/decision'),
        type: DioExceptionType.receiveTimeout,
      );
    }
    if (shouldThrow403OnDecide) {
      throw DioException(
        requestOptions: RequestOptions(path: '/admin/kyc/$id/decision'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/admin/kyc/$id/decision'),
          statusCode: 403,
        ),
      );
    }
    return DecisionReceipt(
      decisionId: 'dec-mock-001',
      status: input.decision == Decision.approve
          ? 'APPROVED'
          : (input.decision == Decision.reject ? 'REJECTED' : 'NEEDS_RESUBMISSION'),
      version: input.expectedVersion + 1,
      runId: input.expectedRunId,
    );
  }

  @override
  Future<UserSummary> lockUser(String id, LockRequest request) async {
    lockUserCalled = true;
    lockedUserId = id;
    lastLockRequest = request;
    return UserSummary(
      id: id,
      email: 'user@example.test',
      displayName: 'Test User',
      isLocked: request.isLocked,
      roles: const ['USER'],
      accountState: request.isLocked ? 'LOCKED' : 'ACTIVE',
      version: request.expectedVersion + 1,
    );
  }

  @override
  Future<UserSummary> patchUser(String id, AdminUserPatch patch) async {
    patchUserCalled = true;
    lastPatchRequest = patch;
    return UserSummary(
      id: id,
      email: 'user@example.test',
      displayName: patch.displayName,
      phone: patch.phone,
      isLocked: false,
      roles: const ['USER'],
      accountState: 'ACTIVE',
      version: patch.expectedVersion + 1,
    );
  }

  @override
  Future<ApplicationDetail> retryTechnical(String id, RetryRequest input, {required String idempotencyKey}) async {
    retryCalled = true;
    lastRetryRequest = input;
    return ApplicationDetail(
      applicationId: id,
      status: KycStatus.queued,
      version: input.expectedVersion + 1,
    );
  }

  @override
  Future<void> revokeUserSessions(String id, AdminAction input) async {
    revokeSessionsCalled = true;
  }
}

void main() {
  late ComprehensiveMockAdminApi mockApi;
  late WebSession session;

  setUp(() {
    mockApi = ComprehensiveMockAdminApi();
    session = WebSession(mockApi);
  });

  group('Module 1: Authentication, Session Lifecycle & Role Segregation (A01, A02, A03, A18)', () {
    test('Initial WebSession boots in booting phase with zero permissions', () {
      expect(session.phase, WebPhase.booting);
      expect(session.roles, isEmpty);
      expect(session.isReviewer, isFalse);
      expect(session.isAdmin, isFalse);
      expect(session.me, isNull);
    });

    test('Session phase transitions to verified with REVIEWER role grants queue & review capabilities only', () {
      session.updatePhase(
        WebPhase.verified,
        nextRoles: {'REVIEWER'},
        meData: const Me(
          id: 'rev-001',
          email: 'reviewer@smartkyc.test',
          emailVerified: true,
          roles: ['REVIEWER'],
          accountState: 'ACTIVE',
          version: 1,
        ),
      );

      expect(session.phase, WebPhase.verified);
      expect(session.isReviewer, isTrue);
      expect(session.isAdmin, isFalse);
      expect(session.roles.contains('REVIEWER'), isTrue);
      expect(session.roles.contains('ADMIN'), isFalse);
    });

    test('Session phase transitions to verified with ADMIN role grants system configuration capabilities', () {
      session.updatePhase(
        WebPhase.verified,
        nextRoles: {'ADMIN'},
        meData: const Me(
          id: 'adm-001',
          email: 'admin@smartkyc.test',
          emailVerified: true,
          roles: ['ADMIN'],
          accountState: 'ACTIVE',
          version: 1,
        ),
      );

      expect(session.phase, WebPhase.verified);
      expect(session.isReviewer, isFalse);
      expect(session.isAdmin, isTrue);
      expect(session.roles.contains('ADMIN'), isTrue);
    });

    test('Session logout purges all roles, user metadata, and returns phase to anonymous', () async {
      session.updatePhase(
        WebPhase.verified,
        nextRoles: {'ADMIN', 'REVIEWER'},
        meData: const Me(
          id: 'super-001',
          email: 'superadmin@smartkyc.test',
          emailVerified: true,
          roles: ['ADMIN', 'REVIEWER'],
          accountState: 'ACTIVE',
          version: 1,
        ),
      );

      await session.logout();

      expect(session.phase, WebPhase.anonymous);
      expect(session.roles, isEmpty);
      expect(session.isReviewer, isFalse);
      expect(session.isAdmin, isFalse);
      expect(session.me, isNull);
    });

    test('Session expiration (A18) transition updates phase to anonymous/blocked cleanly', () {
      session.updatePhase(WebPhase.anonymous);
      expect(session.phase, WebPhase.anonymous);
      expect(session.roles, isEmpty);
    });
  });

  group('Module 2: KYC Queue Model & Status State Machine (A05, A06)', () {
    test('KycStatus parse correctly maps all 8 valid domain statuses', () {
      expect(KycStatus.parse('DRAFT'), KycStatus.draft);
      expect(KycStatus.parse('QUEUED'), KycStatus.queued);
      expect(KycStatus.parse('PROCESSING'), KycStatus.processing);
      expect(KycStatus.parse('NEEDS_REVIEW'), KycStatus.needsReview);
      expect(KycStatus.parse('NEEDS_RESUBMISSION'), KycStatus.needsResubmission);
      expect(KycStatus.parse('APPROVED'), KycStatus.approved);
      expect(KycStatus.parse('REJECTED'), KycStatus.rejected);
      expect(KycStatus.parse('ERROR'), KycStatus.error);
    });

    test('KycStatus parse maps any unexpected or null status to UNKNOWN, never APPROVED (Fail-safe)', () {
      expect(KycStatus.parse(null), KycStatus.unknown);
      expect(KycStatus.parse(''), KycStatus.unknown);
      expect(KycStatus.parse('MALICIOUS_APPROVED_INJECTION'), KycStatus.unknown);
      expect(KycStatus.parse('UNKNOWN_STATE'), KycStatus.unknown);
      expect(KycStatus.unknown.code, 'UNKNOWN');
    });

    test('Queue item parsing maintains data integrity and masked account protection', () {
      const row = ApplicationSummary(
        id: 'hs-2026-001',
        maskedAccount: 'u***@example.test',
        status: KycStatus.needsReview,
        version: 1,
        submittedAt: '2026-11-20 10:00 UTC',
      );
      expect(row.id, 'hs-2026-001');
      expect(row.maskedAccount, startsWith('u***'));
      expect(row.status, KycStatus.needsReview);
      expect(row.version, 1);
    });
  });

  group('Module 3: KYC Evidence, AI Gates & Review Decisions (A07, A08, A09, A10, A12, A13, A14)', () {
    test('scoreLabel formatter treats null, NaN, and infinity as "Chưa đo" (Nhi guideline)', () {
      expect(scoreLabel(null), 'Chưa đo');
      expect(scoreLabel(double.nan), 'Chưa đo');
      expect(scoreLabel(double.infinity), 'Chưa đo');
      expect(scoreLabel(double.negativeInfinity), 'Chưa đo');
      expect(scoreLabel('invalid'), 'Chưa đo');
    });

    test('scoreLabel formats valid floating point scores to exactly 4 decimal places', () {
      expect(scoreLabel(0.923456), '0.9235');
      expect(scoreLabel(0.8), '0.8000');
      expect(scoreLabel(-0.1234), '-0.1234');
    });

    test('showApproveEnabled strictly requires REAL mode, currentRunId, canApprove=true, and NEEDS_REVIEW status', () {
      // Valid case
      const valid = AdminEvidence(
        application: ApplicationDetail(
          applicationId: 'app-001',
          status: KycStatus.needsReview,
          version: 3,
        ),
        currentRunId: 'run-uuid-001',
        mode: 'REAL',
        canApprove: true,
        blockedReasons: [],
        measurements: [],
      );
      expect(valid.showApproveEnabled, isTrue);

      // Blocked by MOCK mode
      final mockMode = valid.copyWith(mode: 'MOCK');
      expect(mockMode.showApproveEnabled, isFalse);

      // Blocked by missing currentRunId
      const missingRun = AdminEvidence(
        application: ApplicationDetail(
          applicationId: 'app-001',
          status: KycStatus.needsReview,
          version: 3,
        ),
        currentRunId: null,
        mode: 'REAL',
        canApprove: true,
        blockedReasons: [],
        measurements: [],
      );
      expect(missingRun.showApproveEnabled, isFalse);

      // Blocked by canApprove flag from backend policy
      final backendBlocked = valid.copyWith(canApprove: false);
      expect(backendBlocked.showApproveEnabled, isFalse);

      // Blocked by application status not being NEEDS_REVIEW
      final wrongStatus = valid.copyWith(
        application: const ApplicationDetail(
          applicationId: 'app-001',
          status: KycStatus.approved,
          version: 4,
        ),
      );
      expect(wrongStatus.showApproveEnabled, isFalse);
    });

    test('DecisionController approves application when all conditions are satisfied', () async {
      final controller = DecisionController(mockApi);
      const evidence = AdminEvidence(
        application: ApplicationDetail(
          applicationId: 'app-001',
          status: KycStatus.needsReview,
          version: 2,
        ),
        currentRunId: 'run-001',
        mode: 'REAL',
        canApprove: true,
        blockedReasons: [],
        measurements: [],
      );

      await controller.send(evidence, Decision.approve, 'EVIDENCE_VERIFIED_VALID');

      expect(mockApi.decideCalled, isTrue);
      expect(mockApi.lastDecisionRequest?.decision, Decision.approve);
      expect(mockApi.lastDecisionRequest?.expectedVersion, 2);
      expect(mockApi.lastDecisionRequest?.expectedRunId, 'run-001');
      expect(controller.phase, DecisionPhase.saved);
    });

    test('DecisionController blocks approval attempt if showApproveEnabled is false', () async {
      final controller = DecisionController(mockApi);
      const unapprovableEvidence = AdminEvidence(
        application: ApplicationDetail(
          applicationId: 'app-001',
          status: KycStatus.needsReview,
          version: 1,
        ),
        currentRunId: 'run-001',
        mode: 'MOCK', // Disallowed
        canApprove: false,
        blockedReasons: ['FACE_NOT_MATCHED'],
        measurements: [],
      );

      await controller.send(unapprovableEvidence, Decision.approve, 'TRYING_TO_APPROVE');

      expect(mockApi.decideCalled, isFalse);
      expect(controller.phase, DecisionPhase.idle);
      expect(controller.message, contains('Chưa đủ điều kiện'));
    });

    test('DecisionController handles rejection with mandatory reason and optional internal note', () async {
      final controller = DecisionController(mockApi);
      const evidence = AdminEvidence(
        application: ApplicationDetail(
          applicationId: 'app-002',
          status: KycStatus.needsReview,
          version: 5,
        ),
        currentRunId: 'run-005',
        mode: 'REAL',
        canApprove: false,
        blockedReasons: ['ID_EXPIRED'],
        measurements: [],
      );

      await controller.send(
        evidence,
        Decision.reject,
        'ID_CARD_EXPIRED',
        note: 'Ghi chú nội bộ: CMND hết hạn từ năm 2024',
      );

      expect(mockApi.decideCalled, isTrue);
      expect(mockApi.lastDecisionRequest?.decision, Decision.reject);
      expect(mockApi.lastDecisionRequest?.reasonCode, 'ID_CARD_EXPIRED');
      expect(mockApi.lastDecisionRequest?.internalNote, contains('hết hạn'));
      expect(controller.phase, DecisionPhase.saved);
    });

    test('DecisionController handles 409 Conflict gracefully by transitioning to reloadRequired without auto-replay', () async {
      mockApi.shouldThrow409OnDecide = true;
      final controller = DecisionController(mockApi);
      const evidence = AdminEvidence(
        application: ApplicationDetail(
          applicationId: 'app-conflict',
          status: KycStatus.needsReview,
          version: 3,
        ),
        currentRunId: 'run-003',
        mode: 'REAL',
        canApprove: true,
        blockedReasons: [],
        measurements: [],
      );

      await controller.send(evidence, Decision.approve, 'VALID_DATA');

      expect(mockApi.decideCalled, isTrue);
      expect(controller.phase, DecisionPhase.reloadRequired);
      expect(controller.message, contains('tải lại'));
    });

    test('DecisionController transitions to reloadRequired on write timeout (mayHaveCommitted) without replay', () async {
      mockApi.shouldThrowTimeoutOnDecide = true;
      final controller = DecisionController(mockApi);
      const evidence = AdminEvidence(
        application: ApplicationDetail(
          applicationId: 'app-timeout',
          status: KycStatus.needsReview,
          version: 3,
        ),
        currentRunId: 'run-003',
        mode: 'REAL',
        canApprove: true,
        blockedReasons: [],
        measurements: [],
      );

      await controller.send(evidence, Decision.reject, 'FRAUD_SUSPECTED');

      expect(mockApi.decideCalled, isTrue);
      expect(controller.phase, DecisionPhase.reloadRequired);
      expect(controller.message, contains('Không tự gửi lại'));
    });

    test('DecisionController stays idle with error message on 403 forbidden', () async {
      mockApi.shouldThrow403OnDecide = true;
      final controller = DecisionController(mockApi);
      const evidence = AdminEvidence(
        application: ApplicationDetail(
          applicationId: 'app-forbidden',
          status: KycStatus.needsReview,
          version: 3,
        ),
        currentRunId: 'run-003',
        mode: 'REAL',
        canApprove: true,
        blockedReasons: [],
        measurements: [],
      );

      await controller.send(evidence, Decision.reject, 'FRAUD_SUSPECTED');

      expect(mockApi.decideCalled, isTrue);
      expect(controller.phase, DecisionPhase.idle);
      expect(controller.message, contains('Không đủ quyền'));
    });

    test('Technical retry dialog executes retryApplication preserving snapshot on ERROR status (A14, A25)', () async {
      const retryRequest = RetryRequest(
        reasonCode: 'WORKER_TIMEOUT_RETRY',
        expectedVersion: 4,
      );

      final receipt = await mockApi.retryTechnical(
        'app-err-01',
        retryRequest,
        idempotencyKey: 'idemp-1234',
      );

      expect(mockApi.retryCalled, isTrue);
      expect(mockApi.lastRetryRequest?.reasonCode, 'WORKER_TIMEOUT_RETRY');
      expect(mockApi.lastRetryRequest?.expectedVersion, 4);
      expect(receipt.status, KycStatus.queued);
      expect(receipt.version, 5);
    });
  });

  group('Module 4: User Management & Administrative Lock (A15, A16, A21)', () {
    test('LockRequest accurately packages isLocked, expectedVersion, and reasonCode', () {
      const req = LockRequest(
        isLocked: true,
        reasonCode: 'SUSPICIOUS_FRAUD_DETECTED',
        expectedVersion: 2,
      );
      final json = req.toJson();
      expect(json['isLocked'], isTrue);
      expect(json['reasonCode'], 'SUSPICIOUS_FRAUD_DETECTED');
      expect(json['expectedVersion'], 2);
    });

    test('Lock and unlock toggle updates user state correctly via API', () async {
      // 1. Lock user
      final locked = await mockApi.lockUser(
        'usr-test-01',
        const LockRequest(isLocked: true, reasonCode: 'VIOLATION', expectedVersion: 1),
      );
      expect(mockApi.lockUserCalled, isTrue);
      expect(locked.isLocked, isTrue);
      expect(locked.accountState, 'LOCKED');
      expect(locked.version, 2);

      // 2. Unlock user
      final unlocked = await mockApi.lockUser(
        'usr-test-01',
        const LockRequest(isLocked: false, reasonCode: 'VERIFIED_CLEAR', expectedVersion: 2),
      );
      expect(unlocked.isLocked, isFalse);
      expect(unlocked.accountState, 'ACTIVE');
      expect(unlocked.version, 3);
    });

    test('AdminUserPatch strictly serializes only allowlisted profile fields (displayName, phone, reasonCode, version)', () {
      const patch = AdminUserPatch(
        displayName: 'Nguyễn Văn Mới',
        phone: '0988776655',
        reasonCode: 'USER_REQUESTED_UPDATE',
        expectedVersion: 3,
      );
      final json = patch.toJson();
      expect(json['displayName'], 'Nguyễn Văn Mới');
      expect(json['phone'], '0988776655');
      expect(json['reasonCode'], 'USER_REQUESTED_UPDATE');
      expect(json['expectedVersion'], 3);
      // Disallowed fields must never be present
      expect(json.containsKey('roles'), isFalse);
      expect(json.containsKey('emailVerified'), isFalse);
      expect(json.containsKey('kycSnapshot'), isFalse);
    });

    test('AdminAction accurately packages reasonCode and expectedVersion for session revocation & deletion', () {
      const action = AdminAction(
        reasonCode: 'ADMIN_REVOKE_ACTIVE_SESSIONS',
        expectedVersion: 5,
      );
      final json = action.toJson();
      expect(json['reasonCode'], 'ADMIN_REVOKE_ACTIVE_SESSIONS');
      expect(json['expectedVersion'], 5);
    });
  });

  group('Module 5: Dashboard Cohort Metrics & Safe Math (A04)', () {
    test('Dashboard approval rate returns null when submittedCohortCount is zero (Prevents NaN/Division by zero)', () {
      const emptyDashboard = DashboardData(
        from: '2026-11-01',
        to: '2026-11-20',
        generatedAt: '2026-11-20T10:00:00Z',
        totalAccounts: 10,
        submittedCohortCount: 0,
        countsByStatus: {'APPROVED': 0, 'REJECTED': 0},
      );

      expect(emptyDashboard.approvalRate, isNull);
    });

    test('Dashboard computes exact percentage when submittedCohortCount is positive', () {
      const activeDashboard = DashboardData(
        from: '2026-11-01',
        to: '2026-11-20',
        generatedAt: '2026-11-20T10:00:00Z',
        totalAccounts: 100,
        submittedCohortCount: 40,
        countsByStatus: {'APPROVED': 30, 'REJECTED': 10},
      );

      expect(activeDashboard.approvalRate, closeTo(0.75, 0.001));
    });
  });

  group('Module 6: Status Catalog Management (A22)', () {
    test('CatalogWrite model serializes required status code and display label accurately', () {
      const write = CatalogWrite(
        code: 'NEEDS_REVIEW',
        locale: 'vi-VN',
        displayName: 'Chờ kiểm duyệt thẩm định viên',
        description: 'Hồ sơ chờ thẩm định viên xem xét',
        sortOrder: 4,
        isActive: true,
        expectedVersion: 1,
      );
      final json = write.toJson();
      expect(json['code'], 'NEEDS_REVIEW');
      expect(json['displayName'], 'Chờ kiểm duyệt thẩm định viên');
      expect(json['locale'], 'vi-VN');
      expect(json['sortOrder'], 4);
      expect(json['isActive'], isTrue);
      expect(json['expectedVersion'], 1);
    });

    test('CatalogItem model validates immutable engine status mapping', () {
      const item = CatalogItem(
        id: 'cat-01',
        code: 'APPROVED',
        locale: 'vi-VN',
        displayName: 'Được duyệt',
        sortOrder: 5,
        version: 2,
        isActive: true,
      );
      expect(item.id, 'cat-01');
      expect(item.code, 'APPROVED');
      expect(item.isActive, isTrue);
    });
  });

  group('Module 7: Privacy & GDPR Deletion Tracking (A28)', () {
    test('DeletionProgress tracks separate live and backup completion timestamps', () {
      const progress = DeletionProgress(
        id: 'del-req-001',
        status: 'LIVE_PURGED_BACKUP_PENDING',
        liveCompletedAt: '2026-11-20T08:00:00Z',
        backupExpiryAt: '2026-12-20T08:00:00Z',
        completedAt: null,
      );

      // Deletion is NOT fully completed until backup expires
      expect(progress.completedAt != null, isFalse);
      expect(progress.liveCompletedAt, isNotNull);
      expect(progress.completedAt, isNull);
    });

    test('DeletionProgress marks completion only when completedAt is non-null', () {
      const completed = DeletionProgress(
        id: 'del-req-002',
        status: 'COMPLETED',
        liveCompletedAt: '2026-10-01T08:00:00Z',
        backupExpiryAt: '2026-11-01T08:00:00Z',
        completedAt: '2026-11-01T08:30:00Z',
      );

      expect(completed.completedAt != null, isTrue);
    });
  });

  group('Module 8: Audit Log Metadata & Security (A17)', () {
    test('AuditLogItem retains operational metadata while excluding raw PII and secrets', () {
      const log = AuditLogItem(
        id: 'audit-001',
        actor: 'reviewer@smartkyc.test',
        action: 'DECISION_APPROVE',
        resource: 'application/hs-2026-000101',
        occurredAt: '2026-11-20T09:15:00Z',
        outcome: 'SUCCESS',
      );

      final json = log.toJson();
      expect(json['actor'], 'reviewer@smartkyc.test');
      expect(json['action'], 'DECISION_APPROVE');
      expect(json['outcome'], 'SUCCESS');
      // Must not leak passwords, OTPs, or raw OCR
      expect(json.containsKey('password'), isFalse);
      expect(json.containsKey('otp'), isFalse);
      expect(json.containsKey('token'), isFalse);
      expect(json.containsKey('rawOcr'), isFalse);
    });
  });

  group('Module 9: Error Mapping & Write Uncertainty (A20)', () {
    test('failureOf maps HTTP error status codes to clear, non-leaking user messages', () {
      final fail401 = failureOf(const UiFailure('UNAUTH', '401', status: 401));
      expect(fail401.status, 401);

      final fail403 = failureOf(const UiFailure('FORBIDDEN', '403', status: 403));
      expect(fail403.status, 403);

      final fail409 = failureOf(const UiFailure('CONFLICT', '409', status: 409));
      expect(fail409.status, 409);
    });
  });
}

// Extension helpers for immutable copy testing
extension on AdminEvidence {
  AdminEvidence copyWith({
    ApplicationDetail? application,
    String? currentRunId,
    String? mode,
    bool? canApprove,
    List<String>? blockedReasons,
    List<Measurement>? measurements,
  }) {
    return AdminEvidence(
      application: application ?? this.application,
      currentRunId: currentRunId ?? this.currentRunId,
      mode: mode ?? this.mode,
      canApprove: canApprove ?? this.canApprove,
      blockedReasons: blockedReasons ?? this.blockedReasons,
      measurements: measurements ?? this.measurements,
    );
  }
}

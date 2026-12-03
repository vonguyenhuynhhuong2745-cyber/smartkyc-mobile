import 'package:flutter_test/flutter_test.dart';
import 'package:api_client/api_client.dart';
import 'package:admin_web/features/review/decision_controller.dart';

// Simple mock for AdminApi
class MockAdminApi extends AdminApi {
  MockAdminApi() : super(AdminHttp());

  bool decideCalled = false;
  DecisionRequest? lastRequest;
  bool shouldThrow409 = false;

  @override
  Future<DecisionReceipt> decide(String id, DecisionRequest input) async {
    decideCalled = true;
    lastRequest = input;
    if (shouldThrow409) {
      throw const UiFailure('CONFLICT', '409 Conflict', status: 409);
    }
    return DecisionReceipt(
      decisionId: 'dec-1',
      status: 'APPROVED',
      version: input.expectedVersion + 1,
      runId: input.expectedRunId,
    );
  }
}

void main() {
  test('DecisionController blocks approval when showApproveEnabled is false', () async {
    final mockApi = MockAdminApi();
    final controller = DecisionController(mockApi);

    const evidence = AdminEvidence(
      application: ApplicationDetail(
        applicationId: 'app-1',
        status: KycStatus.needsReview,
        version: 1,
      ),
      currentRunId: 'run-1',
      mode: 'MOCK', // MOCK prevents approval
      canApprove: false,
      blockedReasons: ['FACE_UNRESOLVED'],
      measurements: [],
    );

    await controller.send(evidence, Decision.approve, 'REASON');
    expect(mockApi.decideCalled, isFalse);
    expect(controller.phase, DecisionPhase.idle);
    expect(controller.message, contains('Chưa đủ điều kiện'));
  });

  test('DecisionController succeeds when valid parameters are passed', () async {
    final mockApi = MockAdminApi();
    final controller = DecisionController(mockApi);

    const evidence = AdminEvidence(
      application: ApplicationDetail(
        applicationId: 'app-1',
        status: KycStatus.needsReview,
        version: 1,
      ),
      currentRunId: 'run-1',
      mode: 'REAL',
      canApprove: true,
      blockedReasons: [],
      measurements: [],
    );

    await controller.send(evidence, Decision.approve, 'ALL_CHECKS_PASSED');
    expect(mockApi.decideCalled, isTrue);
    expect(controller.phase, DecisionPhase.saved);
    expect(mockApi.lastRequest?.expectedVersion, 1);
    expect(mockApi.lastRequest?.expectedRunId, 'run-1');
  });

  test('DecisionController transitions to reloadRequired on conflict', () async {
    final mockApi = MockAdminApi()..shouldThrow409 = true;
    final controller = DecisionController(mockApi);

    const evidence = AdminEvidence(
      application: ApplicationDetail(
        applicationId: 'app-1',
        status: KycStatus.needsReview,
        version: 1,
      ),
      currentRunId: 'run-1',
      mode: 'REAL',
      canApprove: true,
      blockedReasons: [],
      measurements: [],
    );

    await controller.send(evidence, Decision.reject, 'FRAUD_SUSPECTED');
    expect(controller.phase, DecisionPhase.reloadRequired);
  });
}

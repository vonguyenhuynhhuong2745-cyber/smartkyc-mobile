import 'package:flutter_test/flutter_test.dart';
import 'package:api_client/api_client.dart';

void main() {
  test('unknown status never becomes approved', () {
    expect(KycStatus.parse('NEW_STATE'), KycStatus.unknown);
    expect(KycStatus.parse(null), KycStatus.unknown);
  });

  test('missing and non-finite score are not zero or a percentage', () {
    expect(scoreLabel(null), 'Chưa đo');
    expect(scoreLabel(double.nan), 'Chưa đo');
    expect(scoreLabel(double.infinity), 'Chưa đo');
  });

  test('decision preserves opened version and run', () {
    const r = DecisionRequest(
      decision: Decision.reject,
      reasonCode: 'REVIEW_REASON',
      expectedVersion: 7,
      expectedRunId: 'run-a',
    );
    final json = r.toJson();
    expect(json['expectedVersion'], 7);
    expect(json['expectedRunId'], 'run-a');
    expect(json.containsKey('score'), false);
  });

  test('AdminEvidence showApproveEnabled requires REAL mode, currentRunId and needsReview', () {
    const appNeedsReview = ApplicationDetail(
      applicationId: 'app-1',
      status: KycStatus.needsReview,
      version: 2,
    );
    const appApproved = ApplicationDetail(
      applicationId: 'app-2',
      status: KycStatus.approved,
      version: 3,
    );

    const validEvidence = AdminEvidence(
      application: appNeedsReview,
      currentRunId: 'run-1',
      mode: 'REAL',
      canApprove: true,
      blockedReasons: [],
      measurements: [],
    );
    expect(validEvidence.showApproveEnabled, isTrue);

    // If mode is MOCK, approve must be disabled
    const mockEvidence = AdminEvidence(
      application: appNeedsReview,
      currentRunId: 'run-1',
      mode: 'MOCK',
      canApprove: true,
      blockedReasons: [],
      measurements: [],
    );
    expect(mockEvidence.showApproveEnabled, isFalse);

    // If already approved, approve must be disabled
    const alreadyApprovedEvidence = AdminEvidence(
      application: appApproved,
      currentRunId: 'run-1',
      mode: 'REAL',
      canApprove: true,
      blockedReasons: [],
      measurements: [],
    );
    expect(alreadyApprovedEvidence.showApproveEnabled, isFalse);
  });
}

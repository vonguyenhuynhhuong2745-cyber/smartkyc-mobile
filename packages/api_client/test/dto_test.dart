import 'package:test/test.dart';
import 'package:api_client/api_client.dart';

void main() {
  group('KycStatus Enum', () {
    test('unknown status never becomes approved', () {
      expect(KycStatus.parse('NEW_STATE'), KycStatus.unknown);
      expect(KycStatus.parse(null), KycStatus.unknown);
      expect(KycStatus.parse(''), KycStatus.unknown);
    });

    test('valid statuses are parsed accurately', () {
      expect(KycStatus.parse('DRAFT'), KycStatus.draft);
      expect(KycStatus.parse('QUEUED'), KycStatus.queued);
      expect(KycStatus.parse('PROCESSING'), KycStatus.processing);
      expect(KycStatus.parse('NEEDS_REVIEW'), KycStatus.needsReview);
      expect(KycStatus.parse('NEEDS_RESUBMISSION'), KycStatus.needsResubmission);
      expect(KycStatus.parse('APPROVED'), KycStatus.approved);
      expect(KycStatus.parse('REJECTED'), KycStatus.rejected);
      expect(KycStatus.parse('ERROR'), KycStatus.error);
    });
  });

  group('scoreLabel Formatter', () {
    test('missing and non-finite score are not zero or a percentage', () {
      expect(scoreLabel(null), 'Chưa đo');
      expect(scoreLabel(double.nan), 'Chưa đo');
      expect(scoreLabel(double.infinity), 'Chưa đo');
      expect(scoreLabel('string_value'), 'Chưa đo');
    });

    test('valid score formatted with 4 decimal places', () {
      expect(scoreLabel(0.85234), '0.8523');
      expect(scoreLabel(1.0), '1.0000');
      expect(scoreLabel(-0.4), '-0.4000');
    });
  });

  group('Decision Request & Receipts', () {
    test('decision preserves opened version and run', () {
      final req = DecisionRequest(
        decision: Decision.reject,
        reasonCode: 'REVIEW_REASON_DOC_BLURRY',
        expectedVersion: 7,
        expectedRunId: 'run-uuid-1234',
        internalNote: 'Tài liệu bị mờ góc dưới',
      );
      final json = req.toJson();
      expect(json['decision'], 'REJECT');
      expect(json['expectedVersion'], 7);
      expect(json['expectedRunId'], 'run-uuid-1234');
      expect(json['reasonCode'], 'REVIEW_REASON_DOC_BLURRY');
      expect(json['internalNote'], 'Tài liệu bị mờ góc dưới');
      expect(json.containsKey('score'), false);
    });
  });

  group('Dashboard Cohort Metrics', () {
    test('approval rate returns null when cohort count is 0', () {
      const data = DashboardData(
        from: '2026-10-01T00:00:00Z',
        to: '2026-10-31T23:59:59Z',
        generatedAt: '2026-11-01T00:00:00Z',
        submittedCohortCount: 0,
        countsByStatus: {'APPROVED': 0},
      );
      expect(data.approvalRate, isNull);
    });

    test('approval rate computes accurately when cohort count > 0', () {
      const data = DashboardData(
        from: '2026-10-01T00:00:00Z',
        to: '2026-10-31T23:59:59Z',
        generatedAt: '2026-11-01T00:00:00Z',
        submittedCohortCount: 100,
        countsByStatus: {'APPROVED': 85},
      );
      expect(data.approvalRate, equals(0.85));
    });

    test('parses submittedApplicationsByStatus and draftCount from server json', () {
      final parsed = DashboardData.fromJson({
        'from': '2026-10-01T00:00:00Z',
        'to': '2026-10-31T23:59:59Z',
        'generatedAt': '2026-11-01T00:00:00Z',
        'totalAccounts': 42,
        'submittedCohortCount': 10,
        'draftCount': 7,
        'submittedApplicationsByStatus': {'APPROVED': 6, 'NEEDS_REVIEW': 4},
      });
      expect(parsed.totalAccounts, 42);
      expect(parsed.draftCount, 7);
      expect(parsed.countsByStatus['APPROVED'], 6);
      expect(parsed.approvalRate, closeTo(0.6, 0.001));
    });
  });

  group('AdminUserPatch Allowlist', () {
    test('only allowable fields are serialized', () {
      const patch = AdminUserPatch(
        displayName: 'Nguyễn Văn A',
        phone: '0901234567',
        expectedVersion: 3,
        reasonCode: 'ADMIN_UPDATE_REQUEST',
      );
      final json = patch.toJson();
      expect(json['displayName'], 'Nguyễn Văn A');
      expect(json['phone'], '0901234567');
      expect(json['expectedVersion'], 3);
      expect(json['reasonCode'], 'ADMIN_UPDATE_REQUEST');
      expect(json.containsKey('roles'), false);
      expect(json.containsKey('emailVerified'), false);
    });
  });
}


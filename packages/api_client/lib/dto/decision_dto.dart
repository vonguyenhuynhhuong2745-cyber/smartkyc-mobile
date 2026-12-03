import 'problem_details.dart';
import 'kyc_dto.dart';

enum Decision {
  approve('APPROVE', 'Chấp thuận hồ sơ'),
  reject('REJECT', 'Từ chối hồ sơ'),
  resubmit('RESUBMIT', 'Yêu cầu nộp lại');

  const Decision(this.code, this.label);
  final String code;
  final String label;
}

class DecisionRequest {
  const DecisionRequest({
    required this.decision,
    required this.reasonCode,
    required this.expectedVersion,
    required this.expectedRunId,
    this.internalNote,
    this.reviewedFields,
  });

  final Decision decision;
  final String reasonCode;
  final int expectedVersion;
  final String expectedRunId;
  final String? internalNote;
  final DeclaredData? reviewedFields;

  JsonMap toJson() => {
    'decision': decision.code,
    'reasonCode': reasonCode,
    'expectedVersion': expectedVersion,
    'expectedRunId': expectedRunId,
    if (internalNote != null && internalNote!.isNotEmpty)
      'internalNote': internalNote,
    if (reviewedFields != null)
      'reviewedFields': reviewedFields!.toJson(),
  };
}

class DecisionReceipt {
  const DecisionReceipt({
    required this.decisionId,
    required this.status,
    required this.version,
    required this.runId,
  });

  final String decisionId;
  final String status;
  final int version;
  final String runId;

  factory DecisionReceipt.fromJson(JsonMap json) => DecisionReceipt(
    decisionId: requiredText(json, 'decisionId'),
    status: requiredText(json, 'status'),
    version: requiredVersion(json, 'version'),
    runId: requiredText(json, 'runId'),
  );
}

class RetryRequest {
  const RetryRequest({
    required this.reasonCode,
    required this.expectedVersion,
  });

  final String reasonCode;
  final int expectedVersion;

  JsonMap toJson() => {
    'reasonCode': reasonCode,
    'expectedVersion': expectedVersion,
  };
}


import 'problem_details.dart';

enum KycStatus {
  draft('DRAFT', 'Chưa nộp'),
  queued('QUEUED', 'Chờ xử lý'),
  processing('PROCESSING', 'Đang xử lý'),
  needsReview('NEEDS_REVIEW', 'Chờ xét duyệt'),
  needsResubmission('NEEDS_RESUBMISSION', 'Cần nộp lại'),
  approved('APPROVED', 'Được duyệt'),
  rejected('REJECTED', 'Bị từ chối'),
  error('ERROR', 'Lỗi kỹ thuật'),
  unknown('UNKNOWN', 'Trạng thái chưa hỗ trợ');

  const KycStatus(this.code, this.label);
  final String code;
  final String label;

  static KycStatus parse(String? raw) {
    if (raw == null) return unknown;
    return values.firstWhere(
      (x) => x.code == raw,
      orElse: () => unknown,
    );
  }
}

String scoreLabel(Object? value) {
  if (value is! num || !value.isFinite) return 'Chưa đo';
  return value.toStringAsFixed(4);
}

class ApplicationSummary {
  const ApplicationSummary({
    required this.id,
    required this.status,
    required this.version,
    this.maskedAccount,
    this.submittedAt,
  });

  final String id;
  final KycStatus status;
  final int version;
  final String? maskedAccount;
  final String? submittedAt;

  factory ApplicationSummary.fromJson(JsonMap json) => ApplicationSummary(
    id: requiredText(json, 'applicationId'),
    status: KycStatus.parse(json['status'] as String?),
    version: requiredVersion(json, 'version'),
    maskedAccount: json['maskedAccount'] as String? ?? json['userId'] as String?,
    submittedAt: json['submittedAt'] as String? ?? json['createdAt'] as String?,
  );

  JsonMap toJson() => {
    'applicationId': id,
    'status': status.code,
    'version': version,
    if (maskedAccount != null) 'maskedAccount': maskedAccount,
    if (submittedAt != null) 'submittedAt': submittedAt,
  };
}

class DeclaredData {
  const DeclaredData({
    this.fullName,
    this.dateOfBirth,
    this.documentNumber,
    this.extraFields = const {},
  });

  final String? fullName;
  final String? dateOfBirth;
  final String? documentNumber;
  final JsonMap extraFields;

  factory DeclaredData.fromJson(JsonMap json) => DeclaredData(
    fullName: json['fullName'] as String?,
    dateOfBirth: json['dateOfBirth'] as String?,
    documentNumber: json['documentNumber'] as String?,
    extraFields: json,
  );

  JsonMap toJson() => {
    ...extraFields,
    if (fullName != null) 'fullName': fullName,
    if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
    if (documentNumber != null) 'documentNumber': documentNumber,
  };
}

class TimelineEvent {
  const TimelineEvent({
    required this.status,
    required this.occurredAt,
    this.reason,
    this.runId,
    this.actor,
  });

  final String status;
  final String occurredAt;
  final String? reason;
  final String? runId;
  final String? actor;

  factory TimelineEvent.fromJson(JsonMap json) => TimelineEvent(
    status: json['status'] as String? ?? 'EVENT',
    occurredAt: json['occurredAt'] as String? ?? json['time'] as String? ?? '',
    reason: json['reason'] as String? ?? json['publicReasonCode'] as String?,
    runId: json['runId'] as String?,
    actor: json['actor'] as String?,
  );

  JsonMap toJson() => {
    'status': status,
    'occurredAt': occurredAt,
    if (reason != null) 'reason': reason,
    if (runId != null) 'runId': runId,
    if (actor != null) 'actor': actor,
  };
}

class ApplicationDetail {
  const ApplicationDetail({
    required this.applicationId,
    required this.status,
    required this.version,
    this.declared,
    this.publicReasonCode,
    this.nextAction = '',
    this.timeline = const [],
  });

  final String applicationId;
  final KycStatus status;
  final int version;
  final DeclaredData? declared;
  final String? publicReasonCode;
  final String nextAction;
  final List<TimelineEvent> timeline;

  String get id => applicationId;

  factory ApplicationDetail.fromJson(JsonMap json) => ApplicationDetail(
    applicationId: requiredText(json, 'applicationId'),
    status: KycStatus.parse(json['status'] as String?),
    version: requiredVersion(json, 'version'),
    declared: json['declared'] != null
        ? DeclaredData.fromJson(jsonObject(json['declared']))
        : null,
    publicReasonCode: json['publicReasonCode'] as String?,
    nextAction: json['nextAction'] as String? ?? '',
    timeline: (json['timeline'] as List?)
            ?.map((e) => TimelineEvent.fromJson(jsonObject(e)))
            .toList() ??
        const [],
  );

  JsonMap toJson() => {
    'applicationId': applicationId,
    'status': status.code,
    'version': version,
    if (declared != null) 'declared': declared!.toJson(),
    if (publicReasonCode != null) 'publicReasonCode': publicReasonCode,
    'nextAction': nextAction,
    'timeline': timeline.map((e) => e.toJson()).toList(),
  };
}

class Measurement {
  const Measurement({
    required this.checkType,
    required this.measurementStatus,
    required this.outcome,
    this.score,
    this.passed,
    required this.reasonCode,
    required this.durationMs,
    this.metrics = const {},
  });

  final String checkType;
  final String measurementStatus; // VALID / INVALID / ERROR / NOT_RUN
  final String outcome; // PASS / FAIL / INCONCLUSIVE / ERROR / NOT_RUN
  final num? score;
  final bool? passed;
  final String reasonCode;
  final int durationMs;
  final JsonMap metrics;

  factory Measurement.fromJson(JsonMap json) => Measurement(
    checkType: requiredText(json, 'checkType'),
    measurementStatus: requiredText(json, 'measurementStatus'),
    outcome: requiredText(json, 'outcome'),
    score: json['score'] as num?,
    passed: json['passed'] as bool?,
    reasonCode: requiredText(json, 'reasonCode'),
    durationMs: json['durationMs'] as int? ?? 0,
    metrics: json['metrics'] is Map ? jsonObject(json['metrics']) : const {},
  );

  JsonMap toJson() => {
    'checkType': checkType,
    'measurementStatus': measurementStatus,
    'outcome': outcome,
    'score': score,
    'passed': passed,
    'reasonCode': reasonCode,
    'durationMs': durationMs,
    'metrics': metrics,
  };
}

class AdminEvidence {
  const AdminEvidence({
    required this.application,
    this.currentRunId,
    this.mode,
    required this.canApprove,
    required this.blockedReasons,
    required this.measurements,
    this.ocrRaw,
    this.ocrNormalized,
    this.reviewedFields,
    this.policyVersion,
    this.manifestVersion,
    this.frontMediaId,
    this.backMediaId,
    this.videoMediaId,
  });

  final ApplicationDetail application;
  final String? currentRunId;
  final String? mode;
  final bool canApprove;
  final List<String> blockedReasons;
  final List<Measurement> measurements;
  final JsonMap? ocrRaw;
  final JsonMap? ocrNormalized;
  final JsonMap? reviewedFields;
  final String? policyVersion;
  final String? manifestVersion;
  final String? frontMediaId;
  final String? backMediaId;
  final String? videoMediaId;

  /// UI guard only. Backend must validate role, state, evidence and privacy.
  bool get showApproveEnabled =>
      canApprove &&
      mode == 'REAL' &&
      currentRunId != null &&
      application.status == KycStatus.needsReview;

  factory AdminEvidence.fromJson(JsonMap json) => AdminEvidence(
    application: ApplicationDetail.fromJson(jsonObject(json['application'])),
    currentRunId: json['currentRunId'] as String?,
    mode: json['mode'] as String?,
    canApprove: json['canApprove'] == true,
    blockedReasons: (json['blockedReasons'] as List?)?.cast<String>() ?? const [],
    measurements: (json['measurements'] as List?)
            ?.map((e) => Measurement.fromJson(jsonObject(e)))
            .toList() ??
        const [],
    ocrRaw: json['ocrRaw'] is Map ? jsonObject(json['ocrRaw']) : null,
    ocrNormalized: json['ocrNormalized'] is Map ? jsonObject(json['ocrNormalized']) : null,
    reviewedFields: json['reviewedFields'] is Map ? jsonObject(json['reviewedFields']) : null,
    policyVersion: json['policyVersion'] as String?,
    manifestVersion: json['manifestVersion'] as String?,
    frontMediaId: json['frontMediaId'] as String? ?? 'front',
    backMediaId: json['backMediaId'] as String? ?? 'back',
    videoMediaId: json['videoMediaId'] as String? ?? 'video',
  );
}

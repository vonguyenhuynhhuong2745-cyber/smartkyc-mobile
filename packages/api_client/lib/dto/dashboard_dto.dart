import 'problem_details.dart';

class DashboardData {
  const DashboardData({
    required this.from,
    required this.to,
    required this.generatedAt,
    this.totalAccounts,
    required this.submittedCohortCount,
    this.draftCount,
    required this.countsByStatus,
  });

  final String from;
  final String to;
  final String generatedAt;
  final int? totalAccounts;
  final int submittedCohortCount;
  final int? draftCount;
  final Map<String, int> countsByStatus;

  /// Approval rate over submitted cohort.
  /// If cohort is 0, returns null (displayed as "—", never NaN or 0% artificial accuracy).
  double? get approvalRate {
    if (submittedCohortCount <= 0) return null;
    final approved = countsByStatus['APPROVED'] ?? 0;
    return approved / submittedCohortCount;
  }

  factory DashboardData.fromJson(JsonMap json) {
    final statusMap = <String, int>{};
    final rawStatus = json['submittedApplicationsByStatus'] ?? json['countsByStatus'];
    if (rawStatus is Map) {
      for (final entry in rawStatus.entries) {
        if (entry.value is num) {
          statusMap[entry.key.toString()] = (entry.value as num).toInt();
        }
      }
    }

    return DashboardData(
      from: requiredText(json, 'from'),
      to: requiredText(json, 'to'),
      generatedAt: requiredText(json, 'generatedAt'),
      totalAccounts: (json['totalAccounts'] as num?)?.toInt(),
      submittedCohortCount: (json['submittedCohortCount'] as num?)?.toInt() ?? 0,
      draftCount: (json['draftCount'] as num?)?.toInt(),
      countsByStatus: statusMap,
    );
  }

  JsonMap toJson() => {
    'from': from,
    'to': to,
    'generatedAt': generatedAt,
    if (totalAccounts != null) 'totalAccounts': totalAccounts,
    'submittedCohortCount': submittedCohortCount,
    if (draftCount != null) 'draftCount': draftCount,
    'countsByStatus': countsByStatus,
  };
}


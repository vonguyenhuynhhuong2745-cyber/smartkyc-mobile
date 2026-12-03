import 'problem_details.dart';

class DashboardData {
  const DashboardData({
    required this.from,
    required this.to,
    required this.generatedAt,
    this.totalAccounts,
    required this.submittedCohortCount,
    required this.countsByStatus,
  });

  final String from;
  final String to;
  final String generatedAt;
  final int? totalAccounts;
  final int submittedCohortCount;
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
    if (json['countsByStatus'] is Map) {
      final raw = json['countsByStatus'] as Map;
      for (final entry in raw.entries) {
        if (entry.value is num) {
          statusMap[entry.key.toString()] = (entry.value as num).toInt();
        }
      }
    }

    return DashboardData(
      from: requiredText(json, 'from'),
      to: requiredText(json, 'to'),
      generatedAt: requiredText(json, 'generatedAt'),
      totalAccounts: json['totalAccounts'] as int?,
      submittedCohortCount: json['submittedCohortCount'] as int? ?? 0,
      countsByStatus: statusMap,
    );
  }

  JsonMap toJson() => {
    'from': from,
    'to': to,
    'generatedAt': generatedAt,
    if (totalAccounts != null) 'totalAccounts': totalAccounts,
    'submittedCohortCount': submittedCohortCount,
    'countsByStatus': countsByStatus,
  };
}


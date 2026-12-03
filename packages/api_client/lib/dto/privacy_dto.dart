import 'problem_details.dart';

class DeletionProgress {
  const DeletionProgress({
    required this.id,
    required this.status,
    this.liveCompletedAt,
    this.backupExpiryAt,
    this.completedAt,
  });

  final String id;
  final String status;
  final String? liveCompletedAt;
  final String? backupExpiryAt;
  final String? completedAt;

  factory DeletionProgress.fromJson(JsonMap json) => DeletionProgress(
    id: requiredText(json, 'id'),
    status: requiredText(json, 'status'),
    liveCompletedAt: json['liveCompletedAt'] as String?,
    backupExpiryAt: json['backupExpiryAt'] as String?,
    completedAt: json['completedAt'] as String?,
  );

  JsonMap toJson() => {
    'id': id,
    'status': status,
    if (liveCompletedAt != null) 'liveCompletedAt': liveCompletedAt,
    if (backupExpiryAt != null) 'backupExpiryAt': backupExpiryAt,
    if (completedAt != null) 'completedAt': completedAt,
  };
}

class DeletionRequestItem {
  const DeletionRequestItem({
    required this.id,
    required this.userId,
    required this.status,
    required this.requestedAt,
    this.liveCompletedAt,
    this.backupExpiryAt,
    this.completedAt,
  });

  final String id;
  final String userId;
  final String status;
  final String requestedAt;
  final String? liveCompletedAt;
  final String? backupExpiryAt;
  final String? completedAt;

  factory DeletionRequestItem.fromJson(JsonMap json) => DeletionRequestItem(
    id: requiredText(json, 'id'),
    userId: json['userId'] as String? ?? 'N/A',
    status: requiredText(json, 'status'),
    requestedAt: json['requestedAt'] as String? ?? '',
    liveCompletedAt: json['liveCompletedAt'] as String?,
    backupExpiryAt: json['backupExpiryAt'] as String?,
    completedAt: json['completedAt'] as String?,
  );

  JsonMap toJson() => {
    'id': id,
    'userId': userId,
    'status': status,
    'requestedAt': requestedAt,
    if (liveCompletedAt != null) 'liveCompletedAt': liveCompletedAt,
    if (backupExpiryAt != null) 'backupExpiryAt': backupExpiryAt,
    if (completedAt != null) 'completedAt': completedAt,
  };
}


import 'problem_details.dart';

class AuditLogItem {
  const AuditLogItem({
    required this.id,
    required this.actor,
    required this.action,
    required this.resource,
    required this.occurredAt,
    required this.outcome,
    this.traceId,
    this.metadata = const {},
  });

  final String id;
  final String actor;
  final String action;
  final String resource;
  final String occurredAt;
  final String outcome;
  final String? traceId;
  final JsonMap metadata;

  factory AuditLogItem.fromJson(JsonMap json) => AuditLogItem(
    id: requiredText(json, 'id'),
    actor: requiredText(json, 'actor'),
    action: requiredText(json, 'action'),
    resource: requiredText(json, 'resource'),
    occurredAt: requiredText(json, 'occurredAt'),
    outcome: json['outcome'] as String? ?? 'SUCCESS',
    traceId: json['traceId'] as String?,
    metadata: json['metadata'] is Map ? jsonObject(json['metadata']) : const {},
  );

  JsonMap toJson() => {
    'id': id,
    'actor': actor,
    'action': action,
    'resource': resource,
    'occurredAt': occurredAt,
    'outcome': outcome,
    if (traceId != null) 'traceId': traceId,
    'metadata': metadata,
  };
}


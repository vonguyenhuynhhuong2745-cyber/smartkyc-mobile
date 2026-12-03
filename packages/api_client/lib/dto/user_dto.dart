import 'problem_details.dart';

class UserSummary {
  const UserSummary({
    required this.id,
    this.email,
    this.displayName,
    this.phone,
    required this.isLocked,
    required this.roles,
    required this.accountState,
    required this.version,
    this.createdAt,
  });

  final String id;
  final String? email;
  final String? displayName;
  final String? phone;
  final bool isLocked;
  final List<String> roles;
  final String accountState;
  final int version;
  final String? createdAt;

  factory UserSummary.fromJson(JsonMap json) => UserSummary(
    id: requiredText(json, 'id'),
    email: json['email'] as String?,
    displayName: json['displayName'] as String?,
    phone: json['phone'] as String?,
    isLocked: json['isLocked'] == true || json['accountState'] == 'LOCKED',
    roles: (json['roles'] as List?)?.cast<String>() ?? const [],
    accountState: json['accountState'] as String? ?? 'ACTIVE',
    version: json['version'] as int? ?? 1,
    createdAt: json['createdAt'] as String?,
  );

  JsonMap toJson() => {
    'id': id,
    if (email != null) 'email': email,
    if (displayName != null) 'displayName': displayName,
    if (phone != null) 'phone': phone,
    'isLocked': isLocked,
    'roles': roles,
    'accountState': accountState,
    'version': version,
    if (createdAt != null) 'createdAt': createdAt,
  };
}

class AdminUserPatch {
  const AdminUserPatch({
    this.displayName,
    this.phone,
    required this.expectedVersion,
    required this.reasonCode,
  });

  final String? displayName;
  final String? phone;
  final int expectedVersion;
  final String reasonCode;

  JsonMap toJson() => {
    if (displayName != null) 'displayName': displayName!.trim(),
    if (phone != null) 'phone': phone!.trim(),
    'expectedVersion': expectedVersion,
    'reasonCode': reasonCode.trim(),
  };
}

class LockRequest {
  const LockRequest({
    required this.isLocked,
    required this.reasonCode,
    required this.expectedVersion,
  });

  final bool isLocked;
  final String reasonCode;
  final int expectedVersion;

  JsonMap toJson() => {
    'isLocked': isLocked,
    'reasonCode': reasonCode.trim(),
    'expectedVersion': expectedVersion,
  };
}

class AdminAction {
  const AdminAction({
    required this.reasonCode,
    required this.expectedVersion,
  });

  final String reasonCode;
  final int expectedVersion;

  JsonMap toJson() => {
    'reasonCode': reasonCode.trim(),
    'expectedVersion': expectedVersion,
  };
}


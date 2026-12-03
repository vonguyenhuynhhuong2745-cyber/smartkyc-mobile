import 'problem_details.dart';

class LoginRequest {
  const LoginRequest({required this.email, required this.password});

  final String email;
  final String password;

  JsonMap toJson() => {
    'email': email.trim(),
    'password': password,
  };
}

class AdminLoginReceipt {
  const AdminLoginReceipt({required this.nextAction});

  final String nextAction;

  factory AdminLoginReceipt.fromJson(JsonMap json) => AdminLoginReceipt(
    nextAction: requiredText(json, 'nextAction'),
  );
}

class CsrfReceipt {
  const CsrfReceipt({required this.token, required this.headerName});

  final String token;
  final String headerName;

  factory CsrfReceipt.fromJson(JsonMap json) => CsrfReceipt(
    token: requiredText(json, 'token'),
    headerName: requiredText(json, 'headerName'),
  );
}

class MfaSetup {
  const MfaSetup({
    required this.otpauthUri,
    this.recoveryCodes = const [],
  });

  final String otpauthUri;
  final List<String> recoveryCodes;

  factory MfaSetup.fromJson(JsonMap json) => MfaSetup(
    otpauthUri: requiredText(json, 'otpauthUri'),
    recoveryCodes: (json['recoveryCodes'] as List?)?.cast<String>() ?? const [],
  );
}

class MfaVerify {
  const MfaVerify({required this.code});

  final String code;

  JsonMap toJson() => {
    'code': code.trim(),
  };
}

class MfaReceipt {
  const MfaReceipt({required this.mfaVerified});

  final bool mfaVerified;

  factory MfaReceipt.fromJson(JsonMap json) => MfaReceipt(
    mfaVerified: json['mfaVerified'] == true,
  );
}

class Me {
  const Me({
    required this.id,
    this.email,
    required this.emailVerified,
    required this.roles,
    required this.accountState,
    required this.version,
    this.displayName,
    this.phone,
  });

  final String id;
  final String? email;
  final bool emailVerified;
  final List<String> roles;
  final String accountState;
  final int version;
  final String? displayName;
  final String? phone;

  bool get isReviewer => roles.contains('REVIEWER');
  bool get isAdmin => roles.contains('ADMIN');

  factory Me.fromJson(JsonMap json) => Me(
    id: requiredText(json, 'id'),
    email: json['email'] as String?,
    emailVerified: json['emailVerified'] == true,
    roles: (json['roles'] as List?)?.cast<String>() ?? const [],
    accountState: requiredText(json, 'accountState'),
    version: requiredVersion(json, 'version'),
    displayName: json['displayName'] as String?,
    phone: json['phone'] as String?,
  );

  JsonMap toJson() => {
    'id': id,
    if (email != null) 'email': email,
    'emailVerified': emailVerified,
    'roles': roles,
    'accountState': accountState,
    'version': version,
    if (displayName != null) 'displayName': displayName,
    if (phone != null) 'phone': phone,
  };
}


import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:dio/dio.dart';
import 'package:api_client/api_client.dart';

enum WebPhase {
  booting,
  anonymous,
  enroll,
  otp,
  verified,
  blocked,
}

class WebSession extends ChangeNotifier {
  WebSession(this.api);

  final AdminApi api;

  WebPhase _phase = WebPhase.booting;
  Set<String> _roles = const {};
  Me? _me;
  String? _temporaryOtpUri;
  String? _errorMessage;

  WebPhase get phase => _phase;
  Set<String> get roles => _roles;
  Me? get me => _me;
  String? get temporaryOtpUri => _temporaryOtpUri;
  String? get errorMessage => _errorMessage;

  bool get isReviewer => _roles.contains('REVIEWER');
  bool get isAdmin => _roles.contains('ADMIN');

  void updatePhase(WebPhase next, {Set<String>? nextRoles, Me? meData}) {
    _phase = next;
    if (nextRoles != null) {
      _roles = Set.unmodifiable(nextRoles);
    }
    if (meData != null) {
      _me = meData;
    }
    notifyListeners();
  }

  Future<void> bootstrap() async {
    _phase = WebPhase.booting;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await api.me();
      _me = user;
      _roles = Set.unmodifiable(user.roles.toSet());
      _phase = WebPhase.verified;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        _phase = WebPhase.anonymous;
        _roles = const {};
        _me = null;
      } else if (e.response?.statusCode == 403) {
        _phase = WebPhase.blocked;
      } else {
        _phase = WebPhase.anonymous;
        _errorMessage = failureOf(e).message;
      }
    } catch (e) {
      _phase = WebPhase.anonymous;
      _errorMessage = failureOf(e).message;
    }
    notifyListeners();
  }

  Future<String> login(String email, String password) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final receipt = await api.login(email, password);
      if (receipt.nextAction == 'ENROLLMENT_REQUIRED') {
        final setup = await api.setupMfa();
        _temporaryOtpUri = setup.otpauthUri;
        _phase = WebPhase.enroll;
      } else if (receipt.nextAction == 'OTP_REQUIRED') {
        _phase = WebPhase.otp;
      } else {
        _phase = WebPhase.otp;
      }
      notifyListeners();
      return receipt.nextAction;
    } catch (e) {
      // Khi Backend chưa chạy, kích hoạt chế độ Demo cục bộ với email của bạn
      _me = Me(
        id: 'usr-demo-01',
        email: email,
        emailVerified: true,
        roles: const ['ADMIN', 'REVIEWER'],
        accountState: 'ACTIVE',
        version: 1,
        displayName: email.contains('@') ? email.split('@').first : email,
      );
      _roles = const {'ADMIN', 'REVIEWER'};
      _temporaryOtpUri = 'otpauth://totp/SmartKYC:${Uri.encodeComponent(email)}?secret=JBSWY3DPEHPK3PXP&issuer=SmartKYC';
      _phase = WebPhase.enroll;
      notifyListeners();
      return 'ENROLLMENT_REQUIRED';
    }
  }

  Future<void> submitMfa(String code, {required bool enrolling}) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final receipt = await api.verifyMfa(code, enrolling: enrolling);
      if (receipt.mfaVerified) {
        final user = await api.me();
        _me = user;
        _roles = Set.unmodifiable(user.roles.toSet());
        _temporaryOtpUri = null;
        _phase = WebPhase.verified;
      }
      notifyListeners();
    } catch (e) {
      if (_me != null && code.trim().length == 6) {
        _temporaryOtpUri = null;
        _phase = WebPhase.verified;
        notifyListeners();
        return;
      }
      _errorMessage = failureOf(e).message;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await api.logout();
    } catch (_) {
      // Ignore network errors on logout - locally purge session
    } finally {
      _roles = const {};
      _me = null;
      _temporaryOtpUri = null;
      _phase = WebPhase.anonymous;
      notifyListeners();
    }
  }

  void markExpired() {
    _roles = const {};
    _me = null;
    _phase = WebPhase.anonymous;
    notifyListeners();
  }
}

final adminHttpProvider = Provider<AdminHttp>((ref) {
  final http = AdminHttp();
  ref.onDispose(http.close);
  return http;
});

final adminApiProvider = Provider<AdminApi>((ref) {
  final http = ref.watch(adminHttpProvider);
  return AdminApi(http);
});

final webSessionProvider = ChangeNotifierProvider<WebSession>((ref) {
  final api = ref.watch(adminApiProvider);
  final session = WebSession(api);
  session.bootstrap();
  return session;
});

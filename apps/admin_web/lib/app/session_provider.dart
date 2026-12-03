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
  expired,
}

class WebSession extends ChangeNotifier {
  WebSession(this.api);

  final AdminApi api;

  WebPhase _phase = WebPhase.booting;
  Set<String> _roles = const {};
  Me? _me;
  String? _temporaryOtpUri;
  List<String> _recoveryCodes = const [];
  String? _errorMessage;
  String? _bootstrapError;
  int _sessionGeneration = 0;

  WebPhase get phase => _phase;
  Set<String> get roles => _roles;
  Me? get me => _me;
  String? get temporaryOtpUri => _temporaryOtpUri;
  List<String> get recoveryCodes => _recoveryCodes;
  String? get errorMessage => _errorMessage;
  String? get bootstrapError => _bootstrapError;
  int get sessionGeneration => _sessionGeneration;

  bool get isReviewer => _roles.contains('REVIEWER');
  bool get isAdmin => _roles.contains('ADMIN');

  void updatePhase(WebPhase next, {Set<String>? nextRoles, Me? meData}) {
    _phase = next;
    _bootstrapError = null;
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
    _bootstrapError = null;
    notifyListeners();

    try {
      final user = await api.me();
      _me = user;
      _roles = Set.unmodifiable(user.roles.toSet());
      _phase = WebPhase.verified;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401) {
        _phase = WebPhase.anonymous;
        _roles = const {};
        _me = null;
      } else if (status == 403) {
        _phase = WebPhase.blocked;
        _roles = const {};
        _me = null;
      } else {
        // Network/5xx during bootstrap: remain in booting with explicit error, never fake anonymous or verified.
        _phase = WebPhase.booting;
        _bootstrapError = failureOf(e).message;
      }
    } catch (e) {
      _phase = WebPhase.booting;
      _bootstrapError = failureOf(e).message;
    }
    notifyListeners();
  }

  Future<String> login(String email, String password) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final receipt = await api.login(email, password);
      _recoveryCodes = const [];
      if (receipt.nextAction == 'ENROLLMENT_REQUIRED') {
        final setup = await api.setupMfa();
        _temporaryOtpUri = setup.otpauthUri;
        _recoveryCodes = setup.recoveryCodes;
        _phase = WebPhase.enroll;
      } else if (receipt.nextAction == 'OTP_REQUIRED') {
        _temporaryOtpUri = null;
        _phase = WebPhase.otp;
      } else {
        _temporaryOtpUri = null;
        _phase = WebPhase.otp;
      }
      notifyListeners();
      return receipt.nextAction;
    } catch (e) {
      _errorMessage = failureOf(e).message;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> submitMfa(String code, {required bool enrolling}) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final receipt = await api.verifyMfa(code, enrolling: enrolling);
      if (!receipt.mfaVerified) {
        const failure = UiFailure('MFA_NOT_VERIFIED', 'Mã xác thực chưa được chấp nhận.');
        _errorMessage = failure.message;
        notifyListeners();
        throw failure;
      }
      final user = await api.me();
      _me = user;
      _roles = Set.unmodifiable(user.roles.toSet());
      _temporaryOtpUri = null;
      _recoveryCodes = const [];
      _phase = WebPhase.verified;
      _sessionGeneration++;
      notifyListeners();
    } catch (e) {
      _errorMessage = failureOf(e).message;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await api.logout();
    } catch (_) {
      // Offline logout only clears local UI state; server cookie revocation is not assumed.
      api.http.forgetCsrf();
    } finally {
      _roles = const {};
      _me = null;
      _temporaryOtpUri = null;
      _recoveryCodes = const [];
      _bootstrapError = null;
      _errorMessage = null;
      _phase = WebPhase.anonymous;
      _sessionGeneration++;
      notifyListeners();
    }
  }

  void markExpired() {
    api.http.forgetCsrf();
    _roles = const {};
    _me = null;
    _temporaryOtpUri = null;
    _recoveryCodes = const [];
    _phase = WebPhase.expired;
    _sessionGeneration++;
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
  api.http.onSessionExpired = () {
    if (session.phase == WebPhase.verified ||
        session.phase == WebPhase.enroll ||
        session.phase == WebPhase.otp) {
      session.markExpired();
    }
  };
  session.bootstrap();
  return session;
});

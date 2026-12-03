import 'package:dio/dio.dart';
import '../dto/problem_details.dart';
import 'browser_adapter_vm.dart'
    if (dart.library.js_interop) 'browser_adapter_web.dart';

class AdminHttp {
  AdminHttp({String? baseUrl, HttpClientAdapter? adapter})
      : dio = Dio(BaseOptions(
          baseUrl: baseUrl ?? defaultBaseUrl(),
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
        )) {
    dio.httpClientAdapter = adapter ?? createBrowserAdapter();
  }

  final Dio dio;
  void Function()? onSessionExpired;
  ({String name, String token})? _csrf;
  Future<void>? _loadingCsrf;
  int _epoch = 0;

  void forgetCsrf() {
    ++_epoch;
    _csrf = null;
    _loadingCsrf = null;
  }

  Future<void> refreshCsrf() async {
    final inFlight = _loadingCsrf;
    if (inFlight != null) return inFlight;
    final task = _fetchCsrf(_epoch);
    _loadingCsrf = task;
    try {
      await task;
    } finally {
      if (identical(_loadingCsrf, task)) _loadingCsrf = null;
    }
  }

  Future<void> _fetchCsrf(int epoch) async {
    final r = await dio.get<Object?>('/admin/auth/csrf');
    final j = jsonObject(r.data);
    if (epoch != _epoch) throw StateError('AUTH_CONTEXT_CHANGED');
    _csrf = (
      name: requiredText(j, 'headerName'),
      token: requiredText(j, 'token'),
    );
  }

  Future<Response<T>> send<T>(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    String? stableKey,
    CancelToken? cancel,
    ResponseType? responseType,
  }) async {
    if (!path.startsWith('/admin/') || path.startsWith('//') || path.contains('://')) {
      throw ArgumentError('Only same-origin /admin API paths are allowed');
    }

    final isWrite = !['GET', 'HEAD', 'OPTIONS'].contains(method.toUpperCase());
    if (isWrite && _csrf == null) {
      await refreshCsrf();
    }

    try {
      return await dio.request<T>(
        path,
        data: data,
        queryParameters: query,
        cancelToken: cancel,
        options: Options(
          method: method,
          responseType: responseType,
          headers: {
            if (isWrite && _csrf != null) _csrf!.name: _csrf!.token,
            if (stableKey != null) 'Idempotency-Key': stableKey,
          },
        ),
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 403) {
        forgetCsrf();
      } else if (status == 401 &&
          !const [
            '/admin/auth/csrf',
            '/admin/auth/login',
            '/admin/auth/mfa/setup',
            '/admin/auth/mfa/enable',
            '/admin/auth/mfa/verify',
            '/admin/auth/me',
            '/admin/auth/logout',
          ].contains(path)) {
        forgetCsrf();
        onSessionExpired?.call();
      }
      rethrow; // Never auto-replay a decision or a write after 401/403/409.
    }
  }

  void close() {
    forgetCsrf();
    dio.close(force: true);
  }
}

import 'package:dio/dio.dart';

typedef JsonMap = Map<String, dynamic>;

JsonMap jsonObject(Object? value) {
  if (value is! Map) throw const FormatException('EXPECTED_OBJECT');
  return Map<String, dynamic>.from(value);
}

String requiredText(JsonMap json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw FormatException('INVALID_$key');
  }
  return value;
}

int requiredVersion(JsonMap json, String key) {
  final value = json[key];
  if (value is! int || value < 0) {
    throw FormatException('INVALID_$key');
  }
  return value;
}

/// Structured UI failure wrapper ensuring sensitive details and stack traces
/// are never dumped to user UI or console logs.
class UiFailure implements Exception {
  const UiFailure(this.code, this.message, {this.status, this.traceId});

  final String code;
  final String message;
  final int? status;
  final String? traceId;

  @override
  String toString() => 'UiFailure($code)'; // Never dump a response body
}

/// Maps Dio and system exceptions into classified user-facing failures.
UiFailure failureOf(Object error) {
  if (error is UiFailure) return error;
  if (error is! DioException) {
    return const UiFailure('UNEXPECTED', 'Có lỗi. Vui lòng thử lại.');
  }

  final status = error.response?.statusCode;
  final body = error.response?.data;
  final map = body is Map ? body : const {};
  final code = map['code'] is String ? map['code'] as String : 'HTTP_ERROR';
  final trace = map['traceId'] is String ? map['traceId'] as String : null;

  final message = switch (status) {
    400 => 'Yêu cầu không hợp lệ. Vui lòng kiểm tra lại thông tin.',
    401 => 'Phiên không hợp lệ hoặc thông tin xác thực chưa đúng.',
    403 => 'Không đủ quyền hoặc điều kiện thực hiện thao tác.',
    404 => 'Dữ liệu không còn khả dụng.',
    409 => 'Dữ liệu đã thay đổi. Hãy tải lại và kiểm tra.',
    410 => 'Phiên làm việc hoặc mã đã hết hạn.',
    413 => 'Tệp vượt giới hạn cho phép.',
    415 => 'Định dạng tệp chưa được hỗ trợ.',
    422 => 'Dữ liệu hoặc bằng chứng chưa đáp ứng điều kiện.',
    429 => 'Thao tác quá nhanh. Vui lòng chờ rồi thử lại.',
    500 => 'Lỗi hệ thống máy chủ. Vui lòng thử lại sau.',
    503 => 'Dịch vụ xử lý chưa sẵn sàng. Thử lại sau ít phút.',
    _ => 'Chưa nhận được phản hồi. Kiểm tra kết nối của bạn.',
  };

  return UiFailure(code, message, status: status, traceId: trace);
}

/// Determines if an HTTP failure could have committed on the backend,
/// requiring reload and manual inspection rather than automatic retries.
bool mayHaveCommitted(DioException e) =>
    e.type == DioExceptionType.sendTimeout ||
    e.type == DioExceptionType.receiveTimeout ||
    e.type == DioExceptionType.connectionError ||
    e.type == DioExceptionType.cancel ||
    (e.response?.statusCode ?? 0) >= 500;


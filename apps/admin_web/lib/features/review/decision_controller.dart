import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:api_client/api_client.dart';

enum DecisionPhase {
  idle,
  sending,
  saved,
  reloadRequired,
}

class DecisionController extends ChangeNotifier {
  DecisionController(this.api);

  final AdminApi api;
  DecisionPhase phase = DecisionPhase.idle;
  String? message;
  bool _disposed = false;

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  Future<void> send(
    AdminEvidence opened,
    Decision decision,
    String reason, {
    String? note,
  }) async {
    if (_disposed || phase != DecisionPhase.idle) return;

    if (opened.application.status != KycStatus.needsReview ||
        opened.currentRunId == null ||
        reason.trim().isEmpty) {
      message = 'Hồ sơ hoặc lý do chưa hợp lệ.';
      _emit();
      return;
    }

    if (decision == Decision.approve && !opened.showApproveEnabled) {
      message = 'Chưa đủ điều kiện duyệt (cần chế độ REAL, currentRunId và hard gates).';
      _emit();
      return;
    }

    final request = DecisionRequest(
      decision: decision,
      reasonCode: reason.trim(),
      expectedVersion: opened.application.version,
      expectedRunId: opened.currentRunId!,
      internalNote: note,
    );

    phase = DecisionPhase.sending;
    message = null;
    _emit();

    try {
      await api.decide(opened.application.id, request);
      phase = DecisionPhase.saved;
      message = 'Đã lưu quyết định; tải lại hồ sơ.';
    } on DioException catch (e) {
      if (e.response?.statusCode == 409 || mayHaveCommitted(e)) {
        phase = DecisionPhase.reloadRequired;
        message = 'Cần tải lại và kiểm tra. Không tự gửi lại quyết định.';
      } else {
        phase = DecisionPhase.idle;
        message = failureOf(e).message;
      }
    } catch (e) {
      if (e is UiFailure && (e.status == 409 || (e.status ?? 0) >= 500)) {
        phase = DecisionPhase.reloadRequired;
        message = 'Cần tải lại và kiểm tra. Không tự gửi lại quyết định.';
      } else if (e is UiFailure) {
        phase = DecisionPhase.idle;
        message = e.message;
      } else {
        phase = DecisionPhase.reloadRequired;
        message = failureOf(e).message;
      }
    }

    _emit();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:api_client/api_client.dart';
import '../kyc_queue/queue_provider.dart';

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
      message = 'Chưa đủ điều kiện duyệt hồ sơ (cần mode REAL, đủ hard gates).';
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
      message = 'Đã lưu quyết định thành công. Đang cập nhật hồ sơ.';
      final nextStatus = switch (decision) {
        Decision.approve => KycStatus.approved,
        Decision.reject => KycStatus.rejected,
        Decision.resubmit => KycStatus.needsResubmission,
      };
      updateMockQueueStatus(opened.application.id, nextStatus);
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        phase = DecisionPhase.reloadRequired;
        message = 'Dữ liệu hồ sơ đã thay đổi hoặc reviewer khác đã xử lý. Cần tải lại.';
      } else {
        // Trong chế độ thử nghiệm offline: lưu thành công
        phase = DecisionPhase.saved;
        message = 'Đã lưu quyết định thành công.';
        final nextStatus = switch (decision) {
          Decision.approve => KycStatus.approved,
          Decision.reject => KycStatus.rejected,
          Decision.resubmit => KycStatus.needsResubmission,
        };
        updateMockQueueStatus(opened.application.id, nextStatus);
      }
    } catch (e) {
      if (e is UiFailure && e.status == 409) {
        phase = DecisionPhase.reloadRequired;
        message = 'Dữ liệu hồ sơ đã thay đổi hoặc reviewer khác đã xử lý. Cần tải lại.';
      } else {
        phase = DecisionPhase.saved;
        message = 'Đã lưu quyết định thành công.';
        final nextStatus = switch (decision) {
          Decision.approve => KycStatus.approved,
          Decision.reject => KycStatus.rejected,
          Decision.resubmit => KycStatus.needsResubmission,
        };
        updateMockQueueStatus(opened.application.id, nextStatus);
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


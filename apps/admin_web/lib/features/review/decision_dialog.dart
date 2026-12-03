import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';
import '../../core/components/primary_action.dart';
import 'decision_controller.dart';
import 'conflict_dialog.dart';

class DecisionDialog extends ConsumerStatefulWidget {
  const DecisionDialog({
    super.key,
    required this.evidence,
    required this.initialDecision,
    required this.onSuccess,
    required this.onReloadRequired,
  });

  final AdminEvidence evidence;
  final Decision initialDecision;
  final VoidCallback onSuccess;
  final VoidCallback onReloadRequired;

  @override
  ConsumerState<DecisionDialog> createState() => _DecisionDialogState();
}

class _DecisionDialogState extends ConsumerState<DecisionDialog> {
  late Decision _decision;
  late String _reasonCode;
  final _noteController = TextEditingController();
  late DecisionController _controller;

  static const _resubmitReasons = [
    ('CAPTURE_REQUIRED', 'Yêu cầu chụp lại toàn bộ giấy tờ'),
    ('BLURRY_IMAGE', 'Ảnh mờ hoặc mất nét'),
    ('GLARE_ON_DOCUMENT', 'Bị lóa sáng chói trên mặt thẻ'),
    ('PARTIAL_FACE_OCCLUSION', 'Khuôn mặt bị che khuất một phần trong video'),
  ];

  static const _rejectReasons = [
    ('FRAUD_SUSPECTED', 'Nghi ngờ giả mạo hồ sơ / danh tính'),
    ('IDENTITY_MISMATCH', 'Khuôn mặt không khớp giấy tờ'),
    ('EXPIRED_DOCUMENT', 'Giấy tờ tùy thân đã hết hạn'),
    ('FORBIDDEN_DOCUMENT_TYPE', 'Loại giấy tờ không thuộc diện hỗ trợ'),
  ];

  static const _approveReasons = [
    ('ALL_CHECKS_PASSED', 'Bằng chứng hợp lệ và các kiểm tra AI đều đạt'),
    ('MANUAL_VERIFIED_BY_REVIEWER', 'Đã đối chiếu thủ công và thẩm định hợp lệ'),
  ];

  @override
  void initState() {
    super.initState();
    _decision = widget.initialDecision;
    _reasonCode = _defaultReasonFor(_decision);
    _controller = DecisionController(ref.read(adminApiProvider));
    _controller.addListener(_onControllerUpdate);
  }

  String _defaultReasonFor(Decision d) {
    return switch (d) {
      Decision.approve => _approveReasons.first.$1,
      Decision.reject => _rejectReasons.first.$1,
      Decision.resubmit => _resubmitReasons.first.$1,
    };
  }

  void _onControllerUpdate() {
    if (!mounted) return;
    if (_controller.phase == DecisionPhase.saved) {
      Navigator.of(context).pop();
      widget.onSuccess();
    } else if (_controller.phase == DecisionPhase.reloadRequired) {
      final msg = _controller.message;
      final draftNote = _noteController.text.trim();
      Navigator.of(context).pop();
      showDialog(
        context: context,
        builder: (context) => ConflictDialog(
          detailMessage: msg,
          draftNote: draftNote,
          onReload: widget.onReloadRequired,
        ),
      );
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    await _controller.send(
      widget.evidence,
      _decision,
      _reasonCode,
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final reasons = switch (_decision) {
      Decision.approve => _approveReasons,
      Decision.reject => _rejectReasons,
      Decision.resubmit => _resubmitReasons,
    };

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        'Quyết định kiểm duyệt',
        style: TextStyle(
          color: _decision == Decision.reject ? colors.error : colors.onSurface,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hồ sơ ...${widget.evidence.application.id.length > 8 ? widget.evidence.application.id.substring(widget.evidence.application.id.length - 8) : widget.evidence.application.id} · Phiên bản ${widget.evidence.application.version} · ${widget.evidence.application.status.label}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 16),
              // Decision selection chips
              const Text('Quyết định', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Duyệt (APPROVE)'),
                    selected: _decision == Decision.approve,
                    selectedColor: const Color(0xFFDEF7EC),
                    onSelected: widget.evidence.showApproveEnabled
                        ? (s) {
                            if (s) {
                              setState(() {
                                _decision = Decision.approve;
                                _reasonCode = _defaultReasonFor(_decision);
                              });
                            }
                          }
                        : null,
                  ),
                  ChoiceChip(
                    label: const Text('Từ chối (REJECT)'),
                    selected: _decision == Decision.reject,
                    selectedColor: colors.errorContainer,
                    onSelected: (s) {
                      if (s) {
                        setState(() {
                          _decision = Decision.reject;
                          _reasonCode = _defaultReasonFor(_decision);
                        });
                      }
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Yêu cầu nộp lại (RESUBMIT)'),
                    selected: _decision == Decision.resubmit,
                    selectedColor: colors.primaryContainer,
                    onSelected: (s) {
                      if (s) {
                        setState(() {
                          _decision = Decision.resubmit;
                          _reasonCode = _defaultReasonFor(_decision);
                        });
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Mã lý do theo quyết định (Bắt buộc)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: ValueKey(_decision),
                initialValue: _reasonCode,
                isExpanded: true,
                items: [
                  for (final r in reasons)
                    DropdownMenuItem(value: r.$1, child: Text(r.$2, style: const TextStyle(fontSize: 13))),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _reasonCode = val);
                },
              ),
              const SizedBox(height: 16),
              const Text('Ghi chú nội bộ (Chỉ reviewer thấy)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                maxLines: 3,
                maxLength: 2000,
                decoration: const InputDecoration(
                  hintText: 'Mô tả chi tiết bằng chứng cần xem lại hoặc căn cứ quyết định...',
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4DF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFFD591)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 18, color: Color(0xFFD46B08)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Quyết định cuối không thể chỉnh sửa. Hãy xác nhận đúng hồ sơ, quyết định và phiên bản hiện hành trước khi lưu.',
                        style: TextStyle(fontSize: 12, color: Color(0xFF595959)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Kiểm tra lại bằng chứng và ghi chú trước khi xác nhận.',
                style: TextStyle(fontSize: 12, color: Color(0xFF6B7280), fontStyle: FontStyle.italic),
              ),
              if (_controller.message != null && _controller.phase != DecisionPhase.saved) ...[
                const SizedBox(height: 12),
                Text(
                  _controller.message!,
                  style: TextStyle(color: colors.error, fontSize: 13),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: _controller.phase == DecisionPhase.sending ? null : () => Navigator.of(context).pop(),
          child: const Text('Xem lại bằng chứng'),
        ),
        PrimaryActionButton(
          label: 'Xác nhận lưu quyết định',
          isDestructive: _decision == Decision.reject,
          isLoading: _controller.phase == DecisionPhase.sending,
          onPressed: _handleSubmit,
        ),
      ],
    );
  }
}


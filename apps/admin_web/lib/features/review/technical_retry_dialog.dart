import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';
import '../../core/components/primary_action.dart';

class TechnicalRetryDialog extends ConsumerStatefulWidget {
  const TechnicalRetryDialog({
    super.key,
    required this.evidence,
    required this.onSuccess,
  });

  final AdminEvidence evidence;
  final VoidCallback onSuccess;

  @override
  ConsumerState<TechnicalRetryDialog> createState() => _TechnicalRetryDialogState();
}

class _TechnicalRetryDialogState extends ConsumerState<TechnicalRetryDialog> {
  String _selectedReason = 'RETRY_AI_WORKER_TIMEOUT';
  bool _isLoading = false;
  bool _reloadRequired = false;
  String? _error;
  late final String _stableIdempotencyKey;

  final _reasons = const [
    ('RETRY_AI_WORKER_TIMEOUT', 'AI Worker hết thời gian phản hồi (Timeout)'),
    ('RETRY_SERVICE_UNAVAILABLE', 'Dịch vụ phân tích AI tạm thời gián đoạn (503)'),
    ('RETRY_EXTRACTION_FAILURE', 'Lỗi trích xuất khung hình tạm thời'),
  ];

  @override
  void initState() {
    super.initState();
    _stableIdempotencyKey =
        'retry-${widget.evidence.application.id}-v${widget.evidence.application.version}-${DateTime.now().microsecondsSinceEpoch}';
  }

  Future<void> _handleRetry() async {
    if (_isLoading || _reloadRequired) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final api = ref.read(adminApiProvider);
      await api.retryTechnical(
        widget.evidence.application.id,
        RetryRequest(
          reasonCode: _selectedReason,
          expectedVersion: widget.evidence.application.version,
        ),
        idempotencyKey: _stableIdempotencyKey,
      );

      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onSuccess();
    } on DioException catch (e) {
      if (!mounted) return;
      if (e.response?.statusCode == 409 || mayHaveCommitted(e)) {
        setState(() {
          _reloadRequired = true;
          _error = 'Phiên bản thay đổi hoặc chưa rõ kết quả chạy lại. Hãy tải lại hồ sơ trước khi tiếp tục.';
        });
      } else {
        setState(() => _error = failureOf(e).message);
      }
    } catch (e) {
      if (!mounted) return;
      final failure = failureOf(e);
      if (failure.status == 409 || (failure.status ?? 0) >= 500) {
        setState(() {
          _reloadRequired = true;
          _error = failure.message;
        });
      } else {
        setState(() => _error = failure.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Expanded(child: Text('Thử lại lỗi xử lý kỹ thuật')),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFFDE8E8),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFF98080)),
            ),
            child: Text(
              widget.evidence.application.status.code,
              style: const TextStyle(color: Color(0xFFE02424), fontWeight: FontWeight.bold, fontSize: 11),
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hồ sơ ...${widget.evidence.application.id.length > 8 ? widget.evidence.application.id.substring(widget.evidence.application.id.length - 8) : widget.evidence.application.id} · Version ${widget.evidence.application.version} · Snapshot không thay đổi',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  const Text('Retry tạo run mới trên cùng hồ sơ.', style: TextStyle(fontSize: 13)),
                  const SizedBox(height: 4),
                  const Text('Không kết luận người dùng gian lận.', style: TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('Lý do thử lại (Bắt buộc)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedReason,
              isExpanded: true,
              items: [
                for (final r in _reasons)
                  DropdownMenuItem(value: r.$1, child: Text(r.$2, style: const TextStyle(fontSize: 13))),
              ],
              onChanged: _reloadRequired
                  ? null
                  : (val) {
                      if (val != null) setState(() => _selectedReason = val);
                    },
            ),
            const SizedBox(height: 12),
            const Text(
              'Lỗi kỹ thuật chưa cho biết hồ sơ hợp lệ hay không.',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 12, fontStyle: FontStyle.italic),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: colors.error, fontSize: 13)),
            ],
          ],
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        if (_reloadRequired)
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onSuccess();
            },
            child: const Text('Tải lại hồ sơ'),
          )
        else
          PrimaryActionButton(
            label: 'Thử xử lý lại',
            isLoading: _isLoading,
            onPressed: _handleRetry,
          ),
      ],
    );
  }
}

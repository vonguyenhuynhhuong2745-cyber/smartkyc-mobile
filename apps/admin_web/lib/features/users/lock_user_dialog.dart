import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';
import '../../core/components/primary_action.dart';

class LockUserDialog extends ConsumerStatefulWidget {
  const LockUserDialog({
    super.key,
    required this.user,
    required this.onSuccess,
  });

  final UserSummary user;
  final VoidCallback onSuccess;

  @override
  ConsumerState<LockUserDialog> createState() => _LockUserDialogState();
}

class _LockUserDialogState extends ConsumerState<LockUserDialog> {
  final _reasonController = TextEditingController();
  bool _isLoading = false;
  bool _reloadRequired = false;
  String? _error;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _handleToggleLock() async {
    if (_isLoading || _reloadRequired) return;

    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      setState(() => _error = 'Vui lòng nhập lý do thực hiện thao tác.');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final api = ref.read(adminApiProvider);
      final newLockState = !widget.user.isLocked;

      await api.lockUser(
        widget.user.id,
        LockRequest(
          isLocked: newLockState,
          reasonCode: reason,
          expectedVersion: widget.user.version,
        ),
      );

      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onSuccess();
    } on DioException catch (e) {
      if (!mounted) return;
      if (e.response?.statusCode == 409 || mayHaveCommitted(e)) {
        setState(() {
          _reloadRequired = true;
          _error = 'Phiên bản tài khoản đã thay đổi hoặc chưa rõ kết quả trên server. Hãy tải lại dữ liệu trước khi tiếp tục.';
        });
      } else {
        setState(() => _error = failureOf(e).message);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = failureOf(e).message);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isLocking = !widget.user.isLocked;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        isLocking ? 'Xác nhận khóa tài khoản' : 'Xác nhận mở khóa tài khoản',
        style: TextStyle(
          color: isLocking ? colors.error : colors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${isLocking ? "Khóa" : "Mở khóa"} ${widget.user.email ?? widget.user.id} (Version ${widget.user.version})',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Text(
              isLocking
                  ? 'Phiên đang dùng sẽ bị thu hồi. Tài khoản không thể tiếp tục gửi hoặc truy cập dịch vụ.'
                  : 'Tài khoản sẽ được phục hồi quyền đăng nhập. Các phiên cũ không tự động phục hồi.',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 16),
            const Text('Lý do thao tác (Bắt buộc)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: _reasonController,
              enabled: !_reloadRequired,
              decoration: InputDecoration(
                hintText: isLocking ? 'Nhập lý do khóa tài khoản...' : 'Nhập lý do mở khóa tài khoản...',
              ),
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
            child: const Text('Tải lại dữ liệu'),
          )
        else
          PrimaryActionButton(
            label: isLocking ? 'Xác nhận khóa' : 'Xác nhận mở khóa',
            isDestructive: isLocking,
            isLoading: _isLoading,
            onPressed: _handleToggleLock,
          ),
      ],
    );
  }
}

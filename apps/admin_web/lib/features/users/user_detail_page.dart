import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';
import '../../core/components/error_panel.dart';
import '../../core/components/primary_action.dart';
import '../../core/components/confirm_dialog.dart';
import 'users_provider.dart';
import 'lock_user_dialog.dart';

class UserDetailPage extends ConsumerStatefulWidget {
  const UserDetailPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<UserDetailPage> createState() => _UserDetailPageState();
}

class _UserDetailPageState extends ConsumerState<UserDetailPage> {
  final _displayNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _reasonController = TextEditingController();
  bool _isSaving = false;
  String? _saveMessage;
  bool _saveIsError = false;
  int? _populatedVersion;

  @override
  void dispose() {
    _displayNameController.dispose();
    _phoneController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _populateFields(UserSummary user) {
    if (_populatedVersion != user.version) {
      _displayNameController.text = user.displayName ?? '';
      _phoneController.text = user.phone ?? '';
      _populatedVersion = user.version;
    }
  }

  Future<void> _handleSavePatch(UserSummary user) async {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      setState(() {
        _saveMessage = 'Vui lòng nhập lý do thay đổi.';
        _saveIsError = true;
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _saveMessage = null;
      _saveIsError = false;
    });

    try {
      final api = ref.read(adminApiProvider);
      await api.patchUser(
        user.id,
        AdminUserPatch(
          displayName: _displayNameController.text.trim().isEmpty ? null : _displayNameController.text.trim(),
          phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
          reasonCode: reason,
          expectedVersion: user.version,
        ),
      );

      if (!mounted) return;
      _populatedVersion = null;
      ref.invalidate(userDetailProvider(widget.id));
      ref.invalidate(usersProvider);
      _reasonController.clear();
      setState(() {
        _saveMessage = 'Đã lưu thay đổi thông tin thành công.';
        _saveIsError = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final isConflictOrUncertain = e.response?.statusCode == 409 || mayHaveCommitted(e);
      setState(() {
        _saveIsError = true;
        _saveMessage = isConflictOrUncertain
            ? 'Phiên bản tài khoản đã thay đổi hoặc chưa rõ kết quả. Hãy tải lại trước khi lưu lại.'
            : failureOf(e).message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saveIsError = true;
        _saveMessage = failureOf(e).message;
      });
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _handleRevokeSessions(UserSummary user) async {
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmActionDialog(
        title: 'Thu hồi toàn bộ phiên đăng nhập?',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Người dùng sẽ bị buộc đăng xuất trên tất cả thiết bị và phiên trình duyệt đang mở.'),
            const SizedBox(height: 12),
            const Text('Lý do thao tác (Bắt buộc)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(hintText: 'VD: ADMIN_REVOKE_ACTIVE_SESSIONS'),
            ),
          ],
        ),
        confirmLabel: 'Xác nhận thu hồi',
        isDestructive: true,
      ),
    );

    final reason = reasonCtrl.text.trim();
    reasonCtrl.dispose();
    if (confirmed != true) return;
    if (reason.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập lý do trước khi thu hồi phiên.')),
      );
      return;
    }

    try {
      final api = ref.read(adminApiProvider);
      await api.revokeUserSessions(
        user.id,
        AdminAction(
          reasonCode: reason,
          expectedVersion: user.version,
        ),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã thu hồi tất cả phiên đăng nhập của người dùng.')),
      );
      _populatedVersion = null;
      ref.invalidate(userDetailProvider(widget.id));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failureOf(e).message)),
      );
    }
  }

  Future<void> _handleRequestDeletion(UserSummary user) async {
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmActionDialog(
        title: 'Tạo yêu cầu xóa dữ liệu người dùng?',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Yêu cầu xóa dữ liệu sẽ đưa tài khoản vào quy trình barrier và purge theo F34/F42.'),
            const SizedBox(height: 12),
            const Text('Lý do thao tác (Bắt buộc)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(hintText: 'VD: ADMIN_PRIVACY_DELETION_REQUEST'),
            ),
          ],
        ),
        confirmLabel: 'Xác nhận tạo yêu cầu',
        isDestructive: true,
      ),
    );

    final reason = reasonCtrl.text.trim();
    reasonCtrl.dispose();
    if (confirmed != true) return;
    if (reason.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập lý do trước khi tạo yêu cầu xóa dữ liệu.')),
      );
      return;
    }

    try {
      final api = ref.read(adminApiProvider);
      final receipt = await api.requestUserDeletion(
        user.id,
        AdminAction(
          reasonCode: reason,
          expectedVersion: user.version,
        ),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã tạo yêu cầu xóa ${receipt.id} (${receipt.status}).')),
      );
      _populatedVersion = null;
      ref.invalidate(userDetailProvider(widget.id));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failureOf(e).message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final userAsync = ref.watch(userDetailProvider(widget.id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết tài khoản người dùng'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Quay lại danh sách',
          onPressed: () => context.go('/users'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại',
            onPressed: () {
              _populatedVersion = null;
              ref.invalidate(userDetailProvider(widget.id));
            },
          ),
        ],
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorPanel(
          message: failureOf(e).message,
          onRetry: () => ref.invalidate(userDetailProvider(widget.id)),
        ),
        data: (user) {
          _populateFields(user);

          final formCard = Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Thông tin được phép sửa',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Tên hiển thị', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _displayNameController,
                    decoration: const InputDecoration(hintText: 'Nhập tên hiển thị...'),
                  ),
                  const SizedBox(height: 16),
                  const Text('Số điện thoại', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _phoneController,
                    decoration: const InputDecoration(hintText: 'Nhập số điện thoại...'),
                  ),
                  const SizedBox(height: 16),
                  const Text('Email — chỉ đọc', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: ValueKey('email-${user.id}-${user.version}'),
                    initialValue: user.email ?? 'Chưa liên kết email',
                    readOnly: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: colors.primaryContainer.withValues(alpha: 0.3),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Lý do thay đổi (Bắt buộc)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _reasonController,
                    decoration: const InputDecoration(hintText: 'Nhập mã lý do hợp lệ...'),
                  ),
                  if (_saveMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _saveMessage!,
                      style: TextStyle(
                        color: _saveIsError ? colors.error : const Color(0xFF03543F),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  PrimaryActionButton(
                    label: 'Lưu thay đổi',
                    isLoading: _isSaving,
                    onPressed: () => _handleSavePatch(user),
                  ),
                ],
              ),
            ),
          );

          final statusCard = Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Trạng thái & phiên',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: user.isLocked ? colors.errorContainer : const Color(0xFFDEF7EC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          user.isLocked ? 'Đã khóa' : 'Đang hoạt động',
                          style: TextStyle(
                            color: user.isLocked ? colors.error : const Color(0xFF03543F),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Text(
                        'Phiên bản: ${user.version}',
                        style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                    icon: const Icon(Icons.phonelink_erase, size: 18),
                    label: const Text('Thu hồi các phiên'),
                    onPressed: () => _handleRevokeSessions(user),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      foregroundColor: user.isLocked ? colors.primary : colors.error,
                    ),
                    icon: Icon(user.isLocked ? Icons.lock_open : Icons.lock_outline, size: 18),
                    label: Text(user.isLocked ? 'Mở khóa tài khoản' : 'Khóa tài khoản'),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => LockUserDialog(
                          user: user,
                          onSuccess: () {
                            _populatedVersion = null;
                            ref.invalidate(userDetailProvider(widget.id));
                            ref.invalidate(usersProvider);
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      foregroundColor: colors.error,
                    ),
                    icon: const Icon(Icons.delete_forever_outlined, size: 18),
                    label: const Text('Yêu cầu xóa dữ liệu'),
                    onPressed: () => _handleRequestDeletion(user),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4DF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFD591)),
                    ),
                    child: const Text(
                      'ADMIN không mặc nhiên có quyền xem ảnh giấy tờ. Không sửa role, EmailConfirmed hoặc snapshot KYC qua form này.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF595959), height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: width >= 1000
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: formCard),
                      const SizedBox(width: 24),
                      Expanded(flex: 2, child: statusCard),
                    ],
                  )
                : Column(
                    children: [
                      formCard,
                      const SizedBox(height: 24),
                      statusCard,
                    ],
                  ),
          );
        },
      ),
    );
  }
}

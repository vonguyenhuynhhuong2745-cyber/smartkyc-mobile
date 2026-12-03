import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/session_provider.dart';
import '../../core/components/primary_action.dart';

class VerifyPage extends ConsumerStatefulWidget {
  const VerifyPage({super.key});

  @override
  ConsumerState<VerifyPage> createState() => _VerifyPageState();
}

class _VerifyPageState extends ConsumerState<VerifyPage> {
  final _otpController = TextEditingController();
  bool _isLoading = false;
  String? _localError;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleVerify() async {
    final code = _otpController.text.trim();
    if (code.length != 6) {
      setState(() => _localError = 'Vui lòng nhập đủ 6 chữ số mã xác thực.');
      return;
    }

    setState(() {
      _isLoading = true;
      _localError = null;
    });

    try {
      final session = ref.read(webSessionProvider);
      await session.submitMfa(code, enrolling: false);

      if (!mounted) return;
      if (session.roles.contains('REVIEWER')) {
        context.go('/kyc');
      } else if (session.roles.contains('ADMIN')) {
        context.go('/dashboard');
      } else {
        context.go('/forbidden');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _localError = ref.read(webSessionProvider).errorMessage ?? 'Mã xác thực không đúng hoặc đã hết hạn.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(webSessionProvider);
    final colors = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;

    Widget buildBrandingCard() {
      return Container(
        width: 380,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: colors.primaryContainer.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quản trị hồ sơ\nđịnh danh',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                        height: 1.2,
                      ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Xem bằng chứng rõ ràng.\nQuyết định theo đúng vai trò.',
                  style: TextStyle(
                    fontSize: 16,
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Đồ án học thuật',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Môi trường mẫu',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    Widget buildVerifyForm() {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFCBD8E3)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Xác thực phiên',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Dùng ứng dụng xác thực của bạn.',
                  style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
                ),
                const SizedBox(height: 28),
                Text(
                  'Mã OTP gồm 6 số',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _otpController,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    letterSpacing: 6,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: const InputDecoration(
                    counterText: '',
                    hintText: 'Nhập 6 số (VD: 123456)',
                    hintStyle: TextStyle(fontSize: 14, letterSpacing: 0, fontWeight: FontWeight.normal),
                  ),
                  onFieldSubmitted: (_) => _handleVerify(),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    icon: const Icon(Icons.bolt, size: 16),
                    label: const Text('Điền nhanh mã test (123456)'),
                    onPressed: () {
                      _otpController.text = '123456';
                      setState(() => _localError = null);
                      _handleVerify();
                    },
                  ),
                ),
                if (_localError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _localError!,
                    style: TextStyle(color: colors.error, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 24),
                PrimaryActionButton(
                  label: 'Xác thực',
                  isLoading: _isLoading,
                  minWidth: double.infinity,
                  onPressed: _handleVerify,
                ),
                const SizedBox(height: 16),
                Text(
                  'Mã sai hoặc hết hạn? Nhập mã mới.\nKhông thử lại liên tục.',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () {
                      session.logout();
                      context.go('/login');
                    },
                    child: const Text('Quay lại đăng nhập'),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'Cookie bảo mật · CSRF · Phân quyền',
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 24, left: 8),
                child: Text(
                  'SmartKYC',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              if (width >= 900)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    IntrinsicHeight(child: buildBrandingCard()),
                    const SizedBox(width: 32),
                    buildVerifyForm(),
                  ],
                )
              else
                Center(child: buildVerifyForm()),
            ],
          ),
        ),
      ),
    );
  }
}


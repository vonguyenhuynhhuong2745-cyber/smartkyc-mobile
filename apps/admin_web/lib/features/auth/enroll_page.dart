import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../app/session_provider.dart';
import '../../core/components/primary_action.dart';

class EnrollPage extends ConsumerStatefulWidget {
  const EnrollPage({super.key});

  @override
  ConsumerState<EnrollPage> createState() => _EnrollPageState();
}

class _EnrollPageState extends ConsumerState<EnrollPage> {
  final _otpController = TextEditingController();
  bool _isLoading = false;
  String? _localError;
  bool _showManualKey = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleEnroll() async {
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
      await session.submitMfa(code, enrolling: true);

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
    final otpauthUri = session.temporaryOtpUri ?? 'otpauth://totp/SmartKYC:Admin?secret=JBSWY3DPEHPK3PXP&issuer=SmartKYC';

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

    Widget buildEnrollForm() {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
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
                  'Thiết lập xác thực hai bước',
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
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFCBD8E3)),
                    ),
                    child: Column(
                      children: [
                        QrImageView(
                          data: otpauthUri,
                          version: QrVersions.auto,
                          size: 160.0,
                          backgroundColor: Colors.white,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tạo khóa xác thực',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Khóa chỉ hiện trong phiên thiết lập. Hình minh họa đã che khóa.',
                    style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () => setState(() => _showManualKey = !_showManualKey),
                    child: Text(_showManualKey ? 'Ẩn khóa thủ công' : 'Nhập khóa thủ công'),
                  ),
                ),
                if (_showManualKey)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SelectableText(
                      otpauthUri,
                      style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                    ),
                  ),
                if (session.recoveryCodes.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4DF),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFFD591)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Mã khôi phục (chỉ hiện trong phiên thiết lập này):',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFD46B08)),
                        ),
                        const SizedBox(height: 4),
                        SelectableText(
                          session.recoveryCodes.join('  ·  '),
                          style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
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
                    fontSize: 22,
                    letterSpacing: 6,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: const InputDecoration(
                    counterText: '',
                    hintText: 'Nhập 6 chữ số',
                    hintStyle: TextStyle(fontSize: 14, letterSpacing: 0, fontWeight: FontWeight.normal),
                  ),
                  onFieldSubmitted: (_) => _handleEnroll(),
                ),
                if (_localError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _localError!,
                    style: TextStyle(color: colors.error, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 20),
                PrimaryActionButton(
                  label: 'Xác thực và bật MFA',
                  isLoading: _isLoading,
                  minWidth: double.infinity,
                  onPressed: _handleEnroll,
                ),
                const SizedBox(height: 12),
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
                    buildEnrollForm(),
                  ],
                )
              else
                Center(child: buildEnrollForm()),
            ],
          ),
        ),
      ),
    );
  }
}


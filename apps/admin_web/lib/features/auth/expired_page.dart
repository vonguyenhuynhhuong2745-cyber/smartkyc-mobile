import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/session_provider.dart';

class ExpiredPage extends ConsumerWidget {
  const ExpiredPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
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
                    'Phiên truy cập cần xác thực lại',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4DF), // warning yellow tint
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFD591)),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Phiên đã hết hạn hoặc bị thu hồi',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD46B08),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Vui lòng đăng nhập lại để tiếp tục làm việc.',
                          style: TextStyle(color: Color(0xFF595959), fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Đăng nhập lại để tiếp tục theo quyền hiện hành.',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      ref.read(webSessionProvider).updatePhase(WebPhase.anonymous);
                      context.go('/login');
                    },
                    child: const Text('Về đăng nhập'),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Sau khi đăng nhập, hãy mở lại hồ sơ cần kiểm duyệt.',
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/session_provider.dart';

class ForbiddenPage extends ConsumerWidget {
  const ForbiddenPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(webSessionProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.gpp_bad_outlined, size: 64, color: colors.error),
                  const SizedBox(height: 16),
                  Text(
                    'Truy cập bị từ chối (403)',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.error,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tài khoản của bạn (${session.me?.email ?? "Người dùng"}) không có đủ quyền để truy cập phân hệ này.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Các quyền hiện hành: ${session.roles.isEmpty ? "Chưa có" : session.roles.join(", ")}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: () => session.logout(),
                        child: const Text('Đăng xuất'),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: () => session.bootstrap(),
                        child: const Text('Tải lại quyền'),
                      ),
                    ],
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


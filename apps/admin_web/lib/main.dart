import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'app/session_provider.dart';
import 'app/router.dart';
import 'core/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: SmartKycAdminApp(),
    ),
  );
}

class SmartKycAdminApp extends ConsumerStatefulWidget {
  const SmartKycAdminApp({super.key});

  @override
  ConsumerState<SmartKycAdminApp> createState() => _SmartKycAdminAppState();
}

class _SmartKycAdminAppState extends ConsumerState<SmartKycAdminApp> {
  GoRouter? _router;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(webSessionProvider);

    _router ??= makeAdminRouter(session);

    return MaterialApp.router(
      title: 'SmartKYC Admin Console',
      debugShowCheckedModeBanner: false,
      theme: smartKycTheme(),
      routerConfig: _router,
    );
  }
}


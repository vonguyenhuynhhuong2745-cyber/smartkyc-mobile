import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'session_provider.dart';
import '../features/shell/admin_shell.dart';
import '../features/shell/forbidden_page.dart';
import '../features/auth/login_page.dart';
import '../features/auth/enroll_page.dart';
import '../features/auth/verify_page.dart';
import '../features/auth/expired_page.dart';
import '../features/kyc_queue/queue_page.dart';
import '../features/kyc_detail/evidence_page.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/users/users_page.dart';
import '../features/users/user_detail_page.dart';
import '../features/audit/audit_page.dart';
import '../features/catalog/status_catalog_page.dart';
import '../features/privacy/privacy_page.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

GoRouter makeAdminRouter(WebSession session) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/boot',
    refreshListenable: session,
    redirect: (BuildContext context, GoRouterState state) {
      final path = state.uri.path;

      final phaseTarget = switch (session.phase) {
        WebPhase.booting => '/boot',
        WebPhase.anonymous => '/login',
        WebPhase.enroll => '/mfa/enroll',
        WebPhase.otp => '/mfa/verify',
        WebPhase.blocked => '/forbidden',
        WebPhase.verified => null,
      };

      if (phaseTarget != null) {
        return path == phaseTarget ? null : phaseTarget;
      }

      // Verified phase: Role guards
      if (path.startsWith('/kyc') && !session.roles.contains('REVIEWER')) {
        return '/forbidden';
      }

      if (['/users', '/dashboard', '/audit', '/catalog', '/privacy'].any(path.startsWith) &&
          !session.roles.contains('ADMIN')) {
        return '/forbidden';
      }

      // If user tries to visit auth pages while already verified
      if (['/boot', '/login', '/mfa/enroll', '/mfa/verify'].contains(path)) {
        if (session.roles.contains('REVIEWER')) return '/kyc';
        if (session.roles.contains('ADMIN')) return '/dashboard';
        return '/forbidden';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/boot',
        builder: (context, state) => const Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Đang kiểm tra phiên làm việc...', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/mfa/enroll',
        builder: (context, state) => const EnrollPage(),
      ),
      GoRoute(
        path: '/mfa/verify',
        builder: (context, state) => const VerifyPage(),
      ),
      GoRoute(
        path: '/session-expired',
        builder: (context, state) => const ExpiredPage(),
      ),
      GoRoute(
        path: '/forbidden',
        builder: (context, state) => const ForbiddenPage(),
      ),

      // Admin & Reviewer Shell
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return AdminShell(
            location: state.uri.path,
            go: (target) => context.go(target),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/kyc',
            builder: (context, state) => const QueuePage(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  final tab = state.uri.queryParameters['tab'] ?? 'media';
                  return EvidencePage(id: id, initialTab: tab);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: '/users',
            builder: (context, state) => const UsersPage(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return UserDetailPage(id: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/audit',
            builder: (context, state) => const AuditPage(),
          ),
          GoRoute(
            path: '/catalog/status-labels',
            builder: (context, state) => const StatusCatalogPage(),
          ),
          GoRoute(
            path: '/privacy',
            builder: (context, state) => const PrivacyPage(),
          ),
        ],
      ),
    ],
  );
}


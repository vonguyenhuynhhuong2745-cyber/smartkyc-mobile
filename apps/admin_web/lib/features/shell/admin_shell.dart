import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/session_provider.dart';

class AdminDestination {
  const AdminDestination({
    required this.label,
    required this.icon,
    required this.path,
    required this.requiredRole,
  });

  final String label;
  final IconData icon;
  final String path;
  final String requiredRole;
}

const allDestinations = [
  AdminDestination(
    label: 'Hàng đợi hồ sơ',
    icon: Icons.fact_check_outlined,
    path: '/kyc',
    requiredRole: 'REVIEWER',
  ),
  AdminDestination(
    label: 'Tổng quan',
    icon: Icons.dashboard_outlined,
    path: '/dashboard',
    requiredRole: 'ADMIN',
  ),
  AdminDestination(
    label: 'Quản lý tài khoản',
    icon: Icons.people_outline,
    path: '/users',
    requiredRole: 'ADMIN',
  ),
  AdminDestination(
    label: 'Nhật ký truy cập',
    icon: Icons.history,
    path: '/audit',
    requiredRole: 'ADMIN',
  ),
  AdminDestination(
    label: 'Danh mục trạng thái',
    icon: Icons.list_alt,
    path: '/catalog/status-labels',
    requiredRole: 'ADMIN',
  ),
  AdminDestination(
    label: 'Quyền riêng tư',
    icon: Icons.privacy_tip_outlined,
    path: '/privacy',
    requiredRole: 'ADMIN',
  ),
];

class AdminShell extends ConsumerWidget {
  const AdminShell({
    super.key,
    required this.location,
    required this.go,
    required this.child,
  });

  final String location;
  final void Function(String) go;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(webSessionProvider);
    final colors = Theme.of(context).colorScheme;

    // Filter menu items by verified roles
    final items = allDestinations
        .where((d) => session.roles.contains(d.requiredRole))
        .toList();

    final selected = items.indexWhere((x) => location.startsWith(x.path));
    final index = selected < 0 ? 0 : selected;
    final width = MediaQuery.sizeOf(context).width;

    Widget buildUserProfile() {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.primaryContainer.withValues(alpha: 0.3))),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              session.me?.email ?? 'Quản trị viên',
              style: TextStyle(
                color: colors.onPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              children: [
                for (final r in session.roles)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: colors.secondary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      r,
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: colors.onPrimary,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32),
              ),
              icon: const Icon(Icons.logout, size: 16),
              label: const Text('Đăng xuất', style: TextStyle(fontSize: 12)),
              onPressed: () => session.logout(),
            ),
          ],
        ),
      );
    }

    if (items.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('Tài khoản của bạn chưa được cấp quyền quản trị.'),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => session.logout(),
                child: const Text('Đăng xuất'),
              ),
            ],
          ),
        ),
      );
    }

    // Narrow layout (< 900px): Drawer
    if (width < 900) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('SMARTKYC CONSOLE'),
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
        ),
        drawer: Drawer(
          backgroundColor: colors.primary,
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SMARTKYC',
                        style: TextStyle(
                          color: colors.onPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        'ADMIN CONSOLE',
                        style: TextStyle(
                          color: colors.primaryContainer,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    children: [
                      for (final item in items)
                        ListTile(
                          selected: location.startsWith(item.path),
                          selectedTileColor: colors.primaryContainer.withValues(alpha: 0.2),
                          textColor: colors.onPrimary,
                          iconColor: colors.onPrimary,
                          leading: Icon(item.icon),
                          title: Text(item.label),
                          onTap: () {
                            Navigator.pop(context);
                            go(item.path);
                          },
                        ),
                    ],
                  ),
                ),
                buildUserProfile(),
              ],
            ),
          ),
        ),
        body: child,
      );
    }

    // Tablet (900-1199px): collapsed NavigationRail; Desktop (>= 1200px): extended sidebar
    final extended = width >= 1200;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            Container(
              width: extended ? 260 : 84,
              color: colors.primary,
              child: Column(
                children: [
                  Container(
                    height: 72,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.centerLeft,
                    child: extended
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'SMARTKYC',
                                style: TextStyle(
                                  color: colors.onPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              Text(
                                'ADMIN CONSOLE',
                                style: TextStyle(
                                  color: colors.primaryContainer,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          )
                        : Icon(Icons.shield_outlined, color: colors.onPrimary, size: 28),
                  ),
                  const Divider(color: Color(0x33FFFFFF), height: 1),
                  Expanded(
                    child: NavigationRail(
                      extended: extended,
                      labelType: extended ? null : NavigationRailLabelType.all,
                      selectedIndex: index,
                      backgroundColor: colors.primary,
                      indicatorColor: colors.primaryContainer,
                      selectedIconTheme: IconThemeData(color: colors.primary),
                      unselectedIconTheme: IconThemeData(color: colors.onPrimary),
                      selectedLabelTextStyle: TextStyle(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      unselectedLabelTextStyle: TextStyle(
                        color: colors.onPrimary.withValues(alpha: 0.8),
                        fontSize: 14,
                      ),
                      onDestinationSelected: (i) => go(items[i].path),
                      destinations: [
                        for (final item in items)
                          NavigationRailDestination(
                            icon: Icon(item.icon),
                            label: Text(item.label),
                          ),
                      ],
                    ),
                  ),
                  if (extended) buildUserProfile(),
                ],
              ),
            ),
            const VerticalDivider(width: 1, thickness: 1, color: Color(0xFFCBD8E3)),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}


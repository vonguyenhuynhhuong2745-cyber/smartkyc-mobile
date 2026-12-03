import 'package:flutter_test/flutter_test.dart';
import 'package:api_client/api_client.dart';
import 'package:admin_web/app/session_provider.dart';

// Test session state transition
void main() {
  test('WebSession initialization starts in booting phase', () {
    final http = AdminHttp();
    final api = AdminApi(http);
    final session = WebSession(api);
    expect(session.phase, WebPhase.booting);
    expect(session.roles, isEmpty);
    expect(session.isReviewer, isFalse);
    expect(session.isAdmin, isFalse);
  });

  test('WebSession verified phase updates roles correctly', () {
    final http = AdminHttp();
    final api = AdminApi(http);
    final session = WebSession(api);

    session.updatePhase(
      WebPhase.verified,
      nextRoles: {'REVIEWER'},
      meData: const Me(
        id: 'usr-1',
        email: 'reviewer@smartkyc.test',
        emailVerified: true,
        roles: ['REVIEWER'],
        accountState: 'ACTIVE',
        version: 1,
      ),
    );

    expect(session.phase, WebPhase.verified);
    expect(session.isReviewer, isTrue);
    expect(session.isAdmin, isFalse);
  });

  test('WebSession logout clears roles and sets phase to anonymous', () async {
    final http = AdminHttp();
    final api = AdminApi(http);
    final session = WebSession(api);

    session.updatePhase(
      WebPhase.verified,
      nextRoles: {'ADMIN'},
      meData: const Me(
        id: 'adm-1',
        email: 'admin@smartkyc.test',
        emailVerified: true,
        roles: ['ADMIN'],
        accountState: 'ACTIVE',
        version: 1,
      ),
    );

    await session.logout();
    expect(session.phase, WebPhase.anonymous);
    expect(session.roles, isEmpty);
    expect(session.me, isNull);
  });
}

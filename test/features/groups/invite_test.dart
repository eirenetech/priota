import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/groups/group_invite_screen.dart';
import 'package:priota/features/groups/invite_api.dart';

import 'helpers.dart';

Map<String, dynamic> linkJson(int id) => {
  'id': id,
  'groupId': 7,
  'createdBy': null,
  'createdAt': '2026-12-01T10:00:00.000Z',
  'joinCount': 0,
  'alsoJoins': [],
};

void main() {
  setUp(setUpTestEnv);

  test('invite link calls', () async {
    final log = <http.Request>[];
    final api = ApiClient(
      httpClient: fakeApi(log, (req, path) {
        if (path == '/groups/naboer/invite-link' && req.method == 'GET') {
          return ok(null);
        }
        if (path == '/groups/naboer/invite-link') return ok(linkJson(3));
        if (path == '/invite-links/3/link') {
          return ok({'url': 'https://app.theta.dk/i/abc'});
        }
        return null;
      }),
    );
    expect(await api.fetchInviteLink('naboer'), isNull);
    final link = await api.createInviteLink('naboer');
    expect(link.id, 3);
    expect(await api.inviteLinkUrl(3), 'https://app.theta.dk/i/abc');
    expect(log.map((r) => '${r.method} ${apiPath(r)}'), [
      'GET /groups/naboer/invite-link',
      'POST /groups/naboer/invite-link',
      'POST /invite-links/3/link',
    ]);
  });

  testWidgets('not an admin: only the notice, no link calls', (tester) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer') return ok(groupJson(status: 'active'));
      return null;
    });
    await pumpScreen(
      tester,
      const GroupInviteScreen(slug: 'naboer'),
      client: client,
    );
    await settle(tester);
    expect(find.textContaining('kun gruppens administratorer'), findsOneWidget);
    expect(log.any((r) => apiPath(r).contains('invite-link')), isFalse);
  });

  testWidgets('admin: no link, make one, then the link and the text', (
    tester,
  ) async {
    final log = <http.Request>[];
    var made = false;
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer') {
        return ok(
          groupJson(
            status: 'active',
            role: 'admin',
            can: groupCan(administer: true),
          ),
        );
      }
      if (path == '/groups/naboer/invite-link' && req.method == 'GET') {
        return ok(made ? linkJson(3) : null);
      }
      if (path == '/groups/naboer/invite-link' && req.method == 'POST') {
        made = true;
        return ok(linkJson(3));
      }
      if (path == '/invite-links/3/link') {
        return ok({'url': 'https://app.theta.dk/i/abc'});
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupInviteScreen(slug: 'naboer'),
      client: client,
    );
    await settle(tester);
    expect(
      find.text('Gruppen har ikke noget invitationslink lige nu.'),
      findsOneWidget,
    );
    expect(log.any((r) => r.method == 'POST'), isFalse);

    await tester.tap(find.text('Lav et link'));
    await settle(tester);
    expect(
      log.any(
        (r) => r.method == 'POST' && apiPath(r) == '/invite-links/3/link',
      ),
      isTrue,
    );
    expect(find.text('https://app.theta.dk/i/abc'), findsOneWidget);
    expect(find.text('Sådan får du dem med'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Kopiér').first);
    await settle(tester);
    expect(copied, ['https://app.theta.dk/i/abc']);
  });

  testWidgets('a failed link read offers a retry', (tester) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer') {
        return ok(groupJson(status: 'active', can: groupCan(administer: true)));
      }
      if (path == '/groups/naboer/invite-link') {
        return apiError('internal', 500);
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupInviteScreen(slug: 'naboer'),
      client: client,
    );
    await settle(tester);
    expect(find.text('Linket kunne ikke hentes.'), findsOneWidget);
    await tester.tap(find.text('Prøv igen'));
    await settle(tester);
    expect(
      log.where((r) => apiPath(r) == '/groups/naboer/invite-link').length,
      2,
    );
  });
}

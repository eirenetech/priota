import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/groups/group_members_screen.dart';
import 'package:priota/features/groups/members_api.dart';

import 'helpers.dart';

Map<String, dynamic> memberJson(
  int id,
  String name, {
  String role = 'member',
  String status = 'active',
  Map<String, dynamic>? answers,
  Map<String, dynamic>? viaEvent,
  bool canAnswer = false,
  Map<String, dynamic>? inheritedFrom,
}) => {
  'id': id,
  'groupId': 7,
  'user': userJson(id, name),
  'role': role,
  'status': status,
  'isInherited': inheritedFrom != null,
  'inheritedFrom': inheritedFrom,
  'joinedAt': null,
  'createdAt': '2026-12-01T10:00:00.000Z',
  'applicationAnswers': answers,
  'suspendedUntil': null,
  'viaEvent': viaEvent,
  'can': {'approve': canAnswer, 'reject': canAnswer, 'ban': canAnswer},
};

Map<String, dynamic> moderatedGroup(int requests) => {
  ...groupJson(
    status: 'active',
    role: 'moderator',
    can: groupCan(moderate: true),
  ),
  'pendingCounts': {'requests': requests, 'flags': 0},
};

void main() {
  setUp(setUpTestEnv);

  test('approve and reject: paths and bodies', () async {
    final log = <http.Request>[];
    final api = ApiClient(httpClient: fakeApi(log, (_, _) => null));
    await api.approveMember('naboer', 5);
    await api.rejectMember('naboer', 6);
    expect(log[0].method, 'POST');
    expect(apiPath(log[0]), '/groups/naboer/members/5/approve');
    expect(apiPath(log[1]), '/groups/naboer/members/6/reject');
    expect(jsonDecode(log[1].body), {'reason': null});
  });

  testWidgets('member list: search, own row first, roles, inherited, total', (
    tester,
  ) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer' && req.method == 'GET') {
        return ok(groupJson(status: 'active'));
      }
      if (path == '/groups/naboer/members') {
        final q = req.url.queryParameters;
        if (q['bots'] == 'only') return apiError('badRequest', 400);
        if (q['q'] == 'Test Testesen') {
          return list([memberJson(1, 'Test Testesen')]);
        }
        if (q['q'] == 'anna') return list([memberJson(2, 'Anna Andersen')]);
        return list([
          memberJson(2, 'Anna Andersen', role: 'admin'),
          memberJson(1, 'Test Testesen'),
          memberJson(
            3,
            'Bo Berg',
            inheritedFrom: {'id': 1, 'slug': 'by', 'name': 'Hele byen'},
          ),
        ]);
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupMembersScreen(slug: 'naboer'),
      client: client,
    );
    await settle(tester);

    final main = log.firstWhere(
      (r) =>
          apiPath(r) == '/groups/naboer/members' &&
          r.url.queryParameters['includeInherited'] == 'true' &&
          !r.url.queryParameters.containsKey('q'),
    );
    expect(main.method, 'GET');
    expect(find.text('Anna Andersen'), findsOneWidget);
    expect(find.text('Hele byen'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
    // Own row once, pinned above the others.
    expect(find.text('Test Testesen'), findsOneWidget);
    final ownY = tester.getTopLeft(find.text('Test Testesen')).dy;
    final annaY = tester.getTopLeft(find.text('Anna Andersen')).dy;
    expect(ownY, lessThan(annaY));
    // No pending requests read for an ordinary member.
    expect(
      log.any((r) => r.url.queryParameters['status'] == 'pending'),
      isFalse,
    );

    await tester.enterText(find.byType(TextField), ' anna ');
    await tester.pump(const Duration(milliseconds: 300));
    await settle(tester);
    expect(
      log.any(
        (r) =>
            apiPath(r) == '/groups/naboer/members' &&
            r.url.queryParameters['q'] == 'anna',
      ),
      isTrue,
    );
    expect(find.text('Bo Berg'), findsNothing);
  });

  testWidgets('moderator with no requests reads no queue', (tester) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer' && req.method == 'GET') {
        return ok(moderatedGroup(0));
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupMembersScreen(slug: 'naboer'),
      client: client,
    );
    await settle(tester);
    expect(
      log.any((r) => r.url.queryParameters['status'] == 'pending'),
      isFalse,
    );
  });

  testWidgets('five requests: three rows, a link, and approve', (tester) async {
    final log = <http.Request>[];
    final pushed = <String>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer' && req.method == 'GET') {
        return ok(moderatedGroup(5));
      }
      if (path == '/groups/naboer/members' &&
          req.url.queryParameters['status'] == 'pending') {
        return list([
          for (var i = 0; i < 5; i++)
            memberJson(
              20 + i,
              'Ansøger $i',
              status: 'pending',
              canAnswer: true,
              answers: i == 0 ? {'Hvor bor du?': 'Vesterbro'} : null,
            ),
        ]);
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupMembersScreen(slug: 'naboer'),
      client: client,
      pushed: pushed,
    );
    await settle(tester);

    expect(find.text('Ansøger 0'), findsOneWidget);
    expect(find.text('Ansøger 2'), findsOneWidget);
    expect(find.text('Ansøger 3'), findsNothing);
    expect(find.text('Hvor bor du?'), findsOneWidget);
    expect(find.text('Vesterbro'), findsOneWidget);
    expect(find.text('Se alle anmodninger'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Godkend').first);
    await settle(tester);
    final approve = log.firstWhere(
      (r) => r.method == 'POST' && apiPath(r).endsWith('/approve'),
    );
    expect(apiPath(approve), '/groups/naboer/members/20/approve');
    expect(find.text('Ansøger 0'), findsNothing);
  });

  testWidgets('an answered request says so', (tester) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer' && req.method == 'GET') {
        return ok(moderatedGroup(1));
      }
      if (path == '/groups/naboer/members' &&
          req.url.queryParameters['status'] == 'pending') {
        return list([
          memberJson(20, 'Ansøger', status: 'pending', canAnswer: true),
        ]);
      }
      if (path.endsWith('/reject')) return apiError('conflict', 409);
      return null;
    });
    await pumpScreen(
      tester,
      const GroupMembersScreen(slug: 'naboer'),
      client: client,
    );
    await settle(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Afvis'));
    await settle(tester);
    final reject = log.firstWhere((r) => apiPath(r).endsWith('/reject'));
    expect(jsonDecode(reject.body), {'reason': null});
    expect(find.textContaining('allerede'), findsOneWidget);
  });
}

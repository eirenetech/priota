import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/features/groups/group_about_screen.dart';
import 'package:priota/features/groups/group_frame.dart';
import 'package:priota/features/groups/group_screen.dart';
import 'package:priota/core/api/models.dart';

import 'helpers.dart';

void main() {
  setUp(setUpTestEnv);

  group('groupTabs', () {
    test('without readContent only Om', () {
      final g = Group.fromJson(groupJson(can: groupCan(read: false)));
      expect(groupTabs(g), [GroupTab.about]);
    });

    test('hiddenTabs removes tabs but never Opslag', () {
      final g = Group.fromJson(
        groupJson(hiddenTabs: ['medier', 'begivenheder', '']),
      );
      expect(groupTabs(g), [
        GroupTab.discussion,
        GroupTab.about,
        GroupTab.members,
      ]);
    });

    test('documents, subgroups, emojis by counts and rights', () {
      final g = Group.fromJson(
        groupJson(documentCount: 2, subGroupCount: 1, customEmojiCount: 3),
      );
      expect(
        groupTabs(g),
        containsAll([GroupTab.documents, GroupTab.subgroups, GroupTab.emojis]),
      );
    });
  });

  testWidgets('group page: header, posts, sort, visited mark', (tester) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer' && req.method == 'GET') {
        return ok(
          groupJson(
            status: 'active',
            unread: 3,
            can: groupCan(post: true, leave: true),
          ),
        );
      }
      if (path == '/groups/naboer/posts') {
        return list([postJson(1, title: 'Første opslag')]);
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupScreen(groupRef: 'naboer'),
      client: client,
    );
    await settle(tester);

    expect(find.text('Naboerne'), findsWidgets);
    expect(find.text('Første opslag'), findsOneWidget);
    // Writing a post goes to the posts area's page.
    expect(find.text('Opret opslag'), findsOneWidget);

    final posts = log.firstWhere((r) => apiPath(r) == '/groups/naboer/posts');
    expect(posts.url.queryParameters['sort'], 'newest');

    // Unread and a direct member: marked visited, once.
    final visits = log.where(
      (r) => r.method == 'PATCH' && apiPath(r) == '/groups/naboer/membership',
    );
    expect(visits.length, 1);
    expect(jsonDecode(visits.first.body), {'hasVisited': true});
  });

  testWidgets('a 404 says the group does not exist, with no retry', (
    tester,
  ) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/hemmelig') return apiError('notFound', 404);
      return null;
    });
    await pumpScreen(
      tester,
      const GroupScreen(groupRef: 'hemmelig'),
      client: client,
    );
    await settle(tester);
    expect(find.textContaining('Gruppen findes ikke'), findsOneWidget);
    expect(find.text('Prøv igen'), findsNothing);
  });

  testWidgets('private group: lock card, request button, no posts', (
    tester,
  ) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer' && req.method == 'GET') {
        return ok(
          groupJson(
            privacy: 'private_group',
            requiresApproval: true,
            can: groupCan(read: false, join: true),
          ),
        );
      }
      if (path == '/groups/naboer/membership' && req.method == 'PUT') {
        return ok({'status': 'pending'});
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupScreen(groupRef: 'naboer'),
      client: client,
    );
    await settle(tester);
    expect(find.text('Privat gruppe'), findsOneWidget);
    expect(log.any((r) => apiPath(r) == '/groups/naboer/posts'), isFalse);

    await tester.tap(find.text('Anmod om adgang'));
    await settle(tester);
    final put = log.firstWhere(
      (r) => r.method == 'PUT' && apiPath(r) == '/groups/naboer/membership',
    );
    expect(jsonDecode(put.body), <String, dynamic>{});
  });

  testWidgets('application questions are answered before applying', (
    tester,
  ) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer' && req.method == 'GET') {
        return ok(
          groupJson(
            privacy: 'private_group',
            requiresApproval: true,
            questions: ['Hvor bor du?'],
            can: groupCan(read: false, join: true),
          ),
        );
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupScreen(groupRef: 'naboer'),
      client: client,
    );
    await settle(tester);
    await tester.tap(find.text('Anmod om adgang'));
    await settle(tester);
    expect(find.text('Hvor bor du?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Vesterbro');
    await tester.pump();
    await tester.tap(find.text('Send ansøgning'));
    await settle(tester);
    final put = log.firstWhere(
      (r) => r.method == 'PUT' && apiPath(r) == '/groups/naboer/membership',
    );
    expect(jsonDecode(put.body), {
      'applicationAnswers': {'Hvor bor du?': 'Vesterbro'},
    });
  });

  testWidgets('leave: preview, then DELETE', (tester) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer' && req.method == 'GET') {
        return ok(groupJson(status: 'active', can: groupCan(leave: true)));
      }
      if (path == '/groups/naboer/membership/leave-preview') {
        return ok({
          'alsoLeaves': [
            {'id': 9, 'slug': 'boern', 'name': 'Børnegruppen'},
          ],
        });
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupScreen(groupRef: 'naboer'),
      client: client,
    );
    await settle(tester);
    await tester.tap(find.byIcon(Icons.more_horiz));
    await settle(tester);
    await tester.tap(find.text('Forlad gruppen').last);
    await settle(tester);
    expect(
      log.any((r) => apiPath(r) == '/groups/naboer/membership/leave-preview'),
      isTrue,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Forlad gruppen'));
    await settle(tester);
    expect(
      log.any(
        (r) =>
            r.method == 'DELETE' && apiPath(r) == '/groups/naboer/membership',
      ),
      isTrue,
    );
  });

  testWidgets('about page: staff lists with and without includeInherited', (
    tester,
  ) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer' && req.method == 'GET') {
        return ok(groupJson(status: 'active'));
      }
      if (path == '/groups/naboer/members') {
        final role = req.url.queryParameters['role'];
        return list([
          {
            'id': 1,
            'groupId': 7,
            'user': userJson(role == 'admin' ? 5 : 6, 'Person $role'),
            'role': role,
            'status': 'active',
            'isInherited': false,
            'inheritedFrom': null,
            'createdAt': '2025-01-01T00:00:00.000Z',
            'can': {},
          },
        ]);
      }
      if (path == '/groups/naboer/rules') {
        return list([
          {'id': 1, 'position': 1, 'title': 'Vær flink', 'body': null},
        ]);
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupAboutScreen(slug: 'naboer'),
      client: client,
    );
    await settle(tester);
    expect(find.text('Person admin'), findsOneWidget);
    expect(find.text('Person moderator'), findsOneWidget);
    expect(find.text('1. Vær flink'), findsOneWidget);
    final admin = log.firstWhere(
      (r) =>
          apiPath(r) == '/groups/naboer/members' &&
          r.url.queryParameters['role'] == 'admin',
    );
    expect(admin.url.queryParameters['includeInherited'], 'true');
    final mod = log.firstWhere(
      (r) =>
          apiPath(r) == '/groups/naboer/members' &&
          r.url.queryParameters['role'] == 'moderator',
    );
    expect(mod.url.queryParameters.containsKey('includeInherited'), isFalse);
  });
}

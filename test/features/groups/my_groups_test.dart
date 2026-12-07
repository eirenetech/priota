import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/my_groups_screen.dart';

import 'helpers.dart';

void main() {
  setUp(setUpTestEnv);

  test('fetchMyGroups walks every page of member=me&sort=personal', () async {
    final log = <http.Request>[];
    final api = ApiClient(
      httpClient: fakeApi(log, (req, path) {
        if (path == '/groups') {
          return req.url.queryParameters['cursor'] == null
              ? list([groupJson(id: 1, name: 'A')], next: 'x')
              : list([groupJson(id: 2, name: 'B')]);
        }
        return null;
      }),
    );
    final groups = await api.fetchMyGroups();
    expect(groups.map((g) => g.name), ['A', 'B']);
    final q = log.first.url.queryParameters;
    expect(q['member'], 'me');
    expect(q['sort'], 'personal');
    expect(q['limit'], '100');
    expect(log.last.url.queryParameters['cursor'], 'x');
  });

  http.Response? handler(http.Request req, String path) {
    if (path == '/groups' && req.method == 'GET') {
      return list([
        {
          ...groupJson(
            id: 1,
            slug: 'have',
            name: 'Haveklubben',
            status: 'active',
          ),
          'unreadCount': 4,
        },
        groupJson(id: 2, slug: 'loeb', name: 'Løbeholdet', status: 'active'),
        groupJson(id: 3, slug: 'kor', name: 'Koret', status: 'active'),
      ]);
    }
    return null;
  }

  testWidgets('lists my groups, filters locally, unread badge', (tester) async {
    final log = <http.Request>[];
    await pumpScreen(
      tester,
      const MyGroupsScreen(),
      client: fakeApi(log, handler),
    );
    await settle(tester);
    expect(find.text('Mine grupper'), findsOneWidget);
    expect(find.text('Haveklubben'), findsOneWidget);
    expect(find.text('Løbeholdet'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'LØB');
    await tester.pump();
    expect(find.text('Haveklubben'), findsNothing);
    expect(find.text('Løbeholdet'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pump();
    expect(find.textContaining('xyz'), findsWidgets);
    expect(find.text('Løbeholdet'), findsNothing);
  });

  testWidgets('no groups: explore button', (tester) async {
    final log = <http.Request>[];
    await pumpScreen(
      tester,
      const MyGroupsScreen(),
      client: fakeApi(log, (req, path) => null),
    );
    await settle(tester);
    expect(
      find.text('Du er ikke medlem af nogen grupper endnu.'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(FilledButton, 'Udforsk grupper'),
      findsOneWidget,
    );
  });

  testWidgets('favourite star PATCHes the flipped value', (tester) async {
    final log = <http.Request>[];
    await pumpScreen(
      tester,
      const MyGroupsScreen(),
      client: fakeApi(log, handler),
    );
    await settle(tester);
    await tester.tap(find.byIcon(Icons.star_border).first);
    await settle(tester);
    final patch = log.firstWhere((r) => r.method == 'PATCH');
    expect(apiPath(patch), '/groups/have/membership');
    expect(jsonDecode(patch.body), {'isFavourite': true});
    // The list is read again (favourites move up on the server).
    expect(log.where((r) => apiPath(r) == '/groups').length, 2);
  });

  testWidgets('reorder PUTs the whole new order', (tester) async {
    final log = <http.Request>[];
    await pumpScreen(
      tester,
      const MyGroupsScreen(),
      client: fakeApi(log, handler),
    );
    await settle(tester);
    await tester.tap(find.text('Ændr rækkefølgen'));
    await settle(tester);
    expect(find.text('Færdig'), findsOneWidget);

    final handle = find.byIcon(Icons.drag_handle).first;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveBy(const Offset(0, 200));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await settle(tester);

    final put = log.firstWhere((r) => r.method == 'PUT');
    expect(apiPath(put), '/me/group-order');
    final ids = (jsonDecode(put.body) as Map)['groupIds'] as List;
    expect(ids.toSet(), {1, 2, 3});
    expect(ids.first, isNot(1));
  });
}

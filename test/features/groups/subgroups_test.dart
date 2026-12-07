import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/groups/group_subgroups_screen.dart';
import 'package:priota/features/groups/subgroups_api.dart';

import 'helpers.dart';

void main() {
  setUp(setUpTestEnv);

  test('createSubGroup: POST /groups with audience and privacy', () async {
    final log = <http.Request>[];
    final api = ApiClient(
      httpClient: fakeApi(
        log,
        (req, path) => path == '/groups' && req.method == 'POST'
            ? ok(groupJson(id: 40, slug: 'unge', name: 'Unge'))
            : null,
      ),
    );
    final g = await api.createSubGroup(
      parentGroupId: 7,
      name: ' Unge ',
      description: '  ',
      who: SubGroupWho.everyoneApproval,
    );
    expect(g.slug, 'unge');
    expect(jsonDecode(log.single.body), {
      'name': 'Unge',
      'description': null,
      'parentGroupId': 7,
      'audience': 'open',
      'privacyLevel': 'private_group',
    });
  });

  testWidgets('simple list: children, members-only marker, grandchildren', (
    tester,
  ) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer') {
        return ok(groupJson(status: 'active', subGroupCount: 2));
      }
      if (path == '/groups') {
        final parent = req.url.queryParameters['parent'];
        if (parent == 'naboer') {
          return list([
            {
              ...groupJson(id: 8, slug: 'boern', name: 'Børnegruppen'),
              'audience': 'members_only',
              'subGroupCount': 1,
            },
            groupJson(id: 9, slug: 'have', name: 'Havegruppen'),
          ]);
        }
        if (parent == 'boern') {
          return list([groupJson(id: 10, slug: 'smaa', name: 'De små')]);
        }
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupSubgroupsScreen(slug: 'naboer'),
      client: client,
    );
    await settle(tester);

    final listReq = log.firstWhere(
      (r) =>
          apiPath(r) == '/groups' &&
          r.url.queryParameters['parent'] == 'naboer',
    );
    expect(listReq.url.queryParameters['sort'], 'newest');
    expect(listReq.url.queryParameters.containsKey('limit'), isFalse);
    expect(find.text('Børnegruppen'), findsOneWidget);
    expect(find.text('Havegruppen'), findsOneWidget);
    expect(find.textContaining('De små'), findsOneWidget);
    final grand = log.firstWhere(
      (r) => r.url.queryParameters['parent'] == 'boern',
    );
    expect(grand.url.queryParameters['limit'], '10');
    // No create button without the right.
    expect(find.text('+ Opret undergruppe'), findsNothing);
  });

  testWidgets('empty: the text depends on the right to create', (tester) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer') {
        return ok(
          groupJson(status: 'active', can: groupCan(createSubGroup: true)),
        );
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupSubgroupsScreen(slug: 'naboer'),
      client: client,
    );
    await settle(tester);
    expect(find.textContaining('Ingen undergrupper endnu'), findsOneWidget);
    expect(find.text('+ Opret undergruppe'), findsOneWidget);
  });

  testWidgets('more than four: search with limit 24', (tester) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer') {
        return ok(groupJson(status: 'active', subGroupCount: 9));
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupSubgroupsScreen(slug: 'naboer'),
      client: client,
    );
    await settle(tester);
    expect(log.any((r) => r.url.queryParameters['limit'] == '24'), isTrue);
    await tester.enterText(find.byType(TextField), 'have');
    await tester.pump(const Duration(milliseconds: 300));
    await settle(tester);
    expect(
      log.any(
        (r) => apiPath(r) == '/groups' && r.url.queryParameters['q'] == 'have',
      ),
      isTrue,
    );
  });

  testWidgets('create form sends the chosen who', (tester) async {
    final log = <http.Request>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer') {
        return ok(
          groupJson(status: 'active', can: groupCan(createSubGroup: true)),
        );
      }
      if (path == '/groups' && req.method == 'POST') {
        return ok(groupJson(id: 40, slug: 'unge', name: 'Unge'));
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupSubgroupsScreen(slug: 'naboer'),
      client: client,
    );
    await settle(tester);
    await tester.tap(find.text('+ Opret undergruppe'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Unge');
    await tester.pump();
    await tester.tap(find.byType(RadioListTile<SubGroupWho>).at(3));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Opret'));
    await settle(tester);
    final post = log.firstWhere(
      (r) => r.method == 'POST' && apiPath(r) == '/groups',
    );
    expect(jsonDecode(post.body), {
      'name': 'Unge',
      'description': null,
      'parentGroupId': 7,
      'audience': 'open',
      'privacyLevel': 'private_group',
    });
  });
}

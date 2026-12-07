import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/groups/events_list_api.dart';
import 'package:priota/features/groups/group_events_screen.dart';

import 'helpers.dart';

Map<String, dynamic> eventJson(int id, String title) => {
  'id': id,
  'title': title,
  'location': 'Fælleshuset',
  'address': null,
  'startsAt': '2026-12-12T17:00:00.000Z',
  'endsAt': null,
  'coverSquareUrl': null,
  'rsvpSummary': {'going': 4, 'interested': 1},
  'series': null,
  'can': {},
};

void main() {
  setUp(setUpTestEnv);

  test('fetchGroupEvents: group, past, cursor', () async {
    final log = <http.Request>[];
    final api = ApiClient(
      httpClient: fakeApi(
        log,
        (req, path) => path == '/events'
            ? list([eventJson(3, 'Julefrokost')], next: 'c2')
            : null,
      ),
    );
    final page = await api.fetchGroupEvents('naboer');
    expect(page.items.single.title, 'Julefrokost');
    expect(page.items.single.location, 'Fælleshuset');
    expect(page.nextCursor, 'c2');
    expect(log.last.url.queryParameters, {'group': 'naboer'});
    await api.fetchGroupEvents('naboer', past: true, cursor: 'c2');
    expect(log.last.url.queryParameters, {
      'group': 'naboer',
      'past': 'true',
      'cursor': 'c2',
    });
  });

  testWidgets('events tab: list, open, past toggle, create', (tester) async {
    final log = <http.Request>[];
    final pushed = <String>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer') {
        return ok(groupJson(status: 'active', can: groupCan(post: true)));
      }
      if (path == '/events') {
        return req.url.queryParameters['past'] == 'true'
            ? list(const [])
            : list([eventJson(3, 'Julefrokost')]);
      }
      return null;
    });
    await pumpScreen(
      tester,
      const GroupEventsScreen(slug: 'naboer'),
      client: client,
      pushed: pushed,
    );
    await settle(tester);
    expect(find.text('Julefrokost'), findsOneWidget);

    await tester.tap(find.text('Tidligere'));
    await settle(tester);
    expect(
      log.any(
        (r) =>
            apiPath(r) == '/events' && r.url.queryParameters['past'] == 'true',
      ),
      isTrue,
    );
    expect(find.text('Julefrokost'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await settle(tester);
    expect(pushed.last, '/begivenheder/opret?gruppe=7');
  });

  testWidgets('no upcoming events, and no create button for non-members', (
    tester,
  ) async {
    final log = <http.Request>[];
    final pushed = <String>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer') return ok(groupJson());
      return null;
    });
    await pumpScreen(
      tester,
      const GroupEventsScreen(slug: 'naboer'),
      client: client,
      pushed: pushed,
    );
    await settle(tester);
    expect(find.byIcon(Icons.add), findsNothing);
    expect(find.byType(GroupEventTile), findsNothing);
  });

  testWidgets('an event opens its page', (tester) async {
    final log = <http.Request>[];
    final pushed = <String>[];
    final client = fakeApi(log, (req, path) {
      if (path == '/groups/naboer') return ok(groupJson());
      if (path == '/events') return list([eventJson(3, 'Julefrokost')]);
      return null;
    });
    await pumpScreen(
      tester,
      const GroupEventsScreen(slug: 'naboer'),
      client: client,
      pushed: pushed,
    );
    await settle(tester);
    await tester.tap(find.text('Julefrokost'));
    await settle(tester);
    expect(pushed.last, '/begivenheder/3');
  });
}

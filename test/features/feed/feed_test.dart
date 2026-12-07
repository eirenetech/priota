import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/feed/feed_api.dart';
import 'package:priota/features/feed/feed_aside.dart';
import 'package:priota/features/feed/feed_screen.dart';
import 'package:priota/features/feed/profile_nudge.dart';

import '../groups/helpers.dart';

Map<String, dynamic> entry(int id, {String title = 'Opslag', String? at}) => {
  'sortedAt': at ?? '2026-12-01T10:00:00.000Z',
  'post': {...postJson(id, title: title), 'createdAt': ?at, 'publishedAt': ?at},
};

/// A feed page with `meta.state` and `meta.pollAfterMs`.
http.Response feedPage(
  List<Object?> entries, {
  String state = 's1',
  int poll = 10000,
  bool unchanged = false,
  String? next,
}) => jsonResponse({
  'data': unchanged ? null : entries,
  'page': pageOf(next: next, hasMore: next != null),
  'meta': {'state': state, 'pollAfterMs': poll, 'unchanged': unchanged},
});

Map<String, dynamic> newsPrefs({
  List<String> kommuner = const ['kommune:0101'],
}) => {
  'kommuner': kommuner,
  'mutedSourceIds': ['tv2'],
  'chips': [
    {
      'kind': 'local',
      'kommuner': kommuner,
      'sourceIds': ['politi-kbh', 'dr-kbh'],
    },
    {
      'kind': 'national',
      'kommuner': [],
      'sourceIds': ['dr'],
    },
    {
      'kind': 'all',
      'kommuner': [],
      'sourceIds': ['dr', 'politi-kbh', 'dr-kbh'],
    },
  ],
  'categories': [],
};

final newsSources = [
  {
    'id': 'dr-kbh',
    'name': 'DR København',
    'kind': 'press',
    'coverage': 'local',
    'iconUrl': '',
  },
  {
    'id': 'politi-kbh',
    'name': 'Københavns Politi',
    'kind': 'police',
    'coverage': 'local',
    'iconUrl': '',
  },
];

Map<String, dynamic> newsItem(int id, String source, String title) => {
  'id': id,
  'sourceId': source,
  'url': 'https://example.org/$id',
  'title': title,
  'summary': 'Kort resumé',
  'imageUrl': null,
  'publishedAt': '2026-12-07T08:00:00.000Z',
  'updatedAt': null,
};

void main() {
  setUp(setUpTestEnv);

  group('FeedApi', () {
    test(
      'GET /feed: sort, cursor, limit, ifChanged; entries and meta',
      () async {
        final log = <http.Request>[];
        final api = ApiClient(
          httpClient: MockClient((req) async {
            log.add(req);
            return feedPage(
              [entry(1), entry(2)],
              state: 'abc',
              poll: 5000,
              next: 'c2',
            );
          }),
        );
        final page = await api.fetchFeed(
          sort: 'recent_comments',
          cursor: 'c1',
          ifChanged: 'old',
        );
        final q = log.single.url.queryParameters;
        expect(apiPath(log.single), '/feed');
        expect(q['sort'], 'recent_comments');
        expect(q['cursor'], 'c1');
        expect(q['ifChanged'], 'old');
        expect(q['limit'], '20');
        expect(page.entries.map((e) => e.post.id), [1, 2]);
        expect(page.state, 'abc');
        expect(page.pollAfterMs, 5000);
        expect(page.hasMore, isTrue);
        expect(page.nextCursor, 'c2');
        expect(page.unchanged, isFalse);
      },
    );

    test('GET /feed unchanged: no entries', () async {
      final api = ApiClient(
        httpClient: MockClient((_) async => feedPage([], unchanged: true)),
      );
      final page = await api.fetchFeed();
      expect(page.unchanged, isTrue);
      expect(page.entries, isEmpty);
    });

    test('news: prefs, sources, list, save', () async {
      final log = <http.Request>[];
      final api = ApiClient(
        httpClient: MockClient((req) async {
          log.add(req);
          final path = apiPath(req);
          if (path == '/news/prefs') return ok(newsPrefs());
          if (path == '/news/sources') return list(newsSources);
          if (path == '/news') {
            return list([newsItem(1, 'dr-kbh', 'Nyhed')], next: 'n2');
          }
          return ok(null);
        }),
      );
      final prefs = await api.fetchNewsPrefs();
      expect(prefs.kommuner, ['kommune:0101']);
      expect(prefs.chips.first.kind, 'local');
      expect(prefs.chips.first.key, 'local:kommune:0101');
      expect(prefs.chips.first.sourceIds, ['politi-kbh', 'dr-kbh']);

      final sources = await api.fetchNewsSources();
      expect(log.last.url.queryParameters['limit'], '100');
      expect(sources.last.kind, 'police');

      final news = await api.fetchNews(['a', 'b'], cursor: 'n1');
      expect(log.last.url.queryParameters['sources'], 'a,b');
      expect(log.last.url.queryParameters['cursor'], 'n1');
      expect(log.last.url.queryParameters['limit'], '20');
      expect(news.items.single.title, 'Nyhed');
      expect(news.nextCursor, 'n2');

      await api.saveNewsPrefs(
        kommuner: ['kommune:0101'],
        mutedSourceIds: ['x'],
      );
      expect(log.last.method, 'PUT');
      expect(apiPath(log.last), '/news/prefs');
      expect(jsonDecode(log.last.body), {
        'kommuner': ['kommune:0101'],
        'mutedSourceIds': ['x'],
      });
    });

    test('GET /users/{id} for the nudge; gaps', () async {
      final log = <http.Request>[];
      final api = ApiClient(
        httpClient: MockClient((req) async {
          log.add(req);
          return ok({
            'id': 1,
            'firstName': 'Test',
            'lastName': '',
            'avatar': {'large': '/media/letter-avatar/T.png'},
            'bioText': 'Hej',
          });
        }),
      );
      final p = await api.fetchUserProfile(1);
      expect(apiPath(log.single), '/users/1');
      expect(profileGaps(p), ['name', 'avatar']);
    });
  });

  test('tipOfTheDay is the day number modulo the count', () {
    final d = DateTime.utc(2026, 12, 7, 12);
    final days = DateTime.utc(2026, 12, 7).millisecondsSinceEpoch ~/ 86400000;
    expect(tipOfTheDay(7, d), days % 7);
    expect(tipOfTheDay(0, d), 0);
  });

  group('FeedScreen', () {
    testWidgets('renders the posts; no welcome card for a member', (
      tester,
    ) async {
      final log = <http.Request>[];
      final client = fakeApi(log, (req, path) {
        if (path == '/feed') return feedPage([entry(1, title: 'Første')]);
        if (path == '/groups') return list([groupJson(status: 'active')]);
        return null;
      });
      await pumpScreen(tester, const FeedScreen(), client: client);
      await settle(tester);
      expect(find.text('Første'), findsOneWidget);
      expect(find.text('Du er ikke med i nogen grupper'), findsNothing);
      final feed = log.firstWhere((r) => apiPath(r) == '/feed');
      expect(feed.url.queryParameters['sort'], 'newest');
      // My groups for the welcome slot: personal order, every page.
      final groups = log.firstWhere((r) => apiPath(r) == '/groups');
      expect(groups.url.queryParameters['member'], 'me');
      // No news experiment: no tabs.
      expect(find.text('Nyheder'), findsNothing);
    });

    testWidgets('switching the sort asks for recent_comments', (tester) async {
      final log = <http.Request>[];
      final client = fakeApi(log, (req, path) {
        if (path == '/feed') {
          final s = req.url.queryParameters['sort'];
          return feedPage([entry(1, title: 'Sorteret $s')]);
        }
        return null;
      });
      await pumpScreen(tester, const FeedScreen(), client: client);
      await settle(tester);
      expect(find.text('Sorteret newest'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.sort));
      await settle(tester);
      await tester.tap(find.text('Seneste kommentarer').last);
      await settle(tester);
      expect(
        log.any(
          (r) =>
              apiPath(r) == '/feed' &&
              r.url.queryParameters['sort'] == 'recent_comments',
        ),
        isTrue,
      );
      expect(find.text('Sorteret recent_comments'), findsOneWidget);
    });

    testWidgets('a reader with no groups gets the welcome card', (
      tester,
    ) async {
      final log = <http.Request>[];
      final client = fakeApi(log, (req, path) {
        if (path == '/feed') return feedPage([]);
        return null; // GET /groups: an empty list.
      });
      await pumpScreen(tester, const FeedScreen(), client: client);
      await settle(tester);
      expect(find.text('Du er ikke med i nogen grupper'), findsOneWidget);
      expect(find.text('Opret en gruppe'), findsOneWidget);
      // One card in the slot: not the empty-feed one too.
      expect(find.text('Der er ingen opslag at vise endnu'), findsNothing);

      await tester.tap(find.byTooltip('Skjul velkomsten'));
      await settle(tester);
      expect(find.text('Du er ikke med i nogen grupper'), findsNothing);
    });

    testWidgets('an empty feed for a member says so', (tester) async {
      final log = <http.Request>[];
      final client = fakeApi(log, (req, path) {
        if (path == '/feed') return feedPage([]);
        if (path == '/groups') return list([groupJson(status: 'active')]);
        return null;
      });
      await pumpScreen(tester, const FeedScreen(), client: client);
      await settle(tester);
      expect(find.text('Der er ingen opslag at vise endnu'), findsOneWidget);
    });

    testWidgets('a failed read shows the error card', (tester) async {
      final log = <http.Request>[];
      final client = fakeApi(log, (req, path) {
        if (path == '/feed') return apiError('internal', 500);
        if (path == '/groups') return list([groupJson(status: 'active')]);
        return null;
      });
      await pumpScreen(tester, const FeedScreen(), client: client);
      await settle(tester);
      expect(find.text('Dit feed kunne ikke hentes'), findsOneWidget);
    });

    testWidgets('a poll with a newer post shows the pill; tapping reveals', (
      tester,
    ) async {
      final log = <http.Request>[];
      var polls = 0;
      final client = fakeApi(log, (req, path) {
        if (path == '/feed') {
          if (req.url.queryParameters['ifChanged'] == null) {
            return feedPage([entry(1, title: 'Gammel')], poll: 100);
          }
          polls++;
          expect(req.url.queryParameters['ifChanged'], 's1');
          return feedPage(
            [
              entry(2, title: 'Ny', at: '2099-01-01T00:00:00.000Z'),
              entry(1, title: 'Gammel'),
            ],
            state: 's2',
            poll: 100,
          );
        }
        if (path == '/groups') return list([groupJson(status: 'active')]);
        return null;
      });
      await pumpScreen(tester, const FeedScreen(), client: client);
      await settle(tester, 10);
      expect(polls, greaterThan(0));
      // The order stands still: the new post waits behind the pill.
      expect(find.text('Ny'), findsNothing);
      expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_upward));
      await settle(tester);
      expect(find.text('Ny'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_upward), findsNothing);
    });

    testWidgets('the aside shows in a wide window', (tester) async {
      final log = <http.Request>[];
      final client = fakeApi(log, (req, path) {
        if (path == '/feed') return feedPage([entry(1)]);
        return null;
      });
      await pumpScreen(
        tester,
        const FeedScreen(),
        client: client,
        size: const Size(1400, 1000),
      );
      await settle(tester);
      expect(find.byType(FeedAside), findsOneWidget);
    });
  });

  group('Nyheder', () {
    Handler newsHandler() => (req, path) {
      if (path == '/feed') return feedPage([entry(1, title: 'Gruppeopslag')]);
      if (path == '/groups') return list([groupJson(status: 'active')]);
      if (path == '/news/prefs') {
        return req.method == 'PUT' ? ok(jsonDecode(req.body)) : ok(newsPrefs());
      }
      if (path == '/news/sources') return list(newsSources);
      if (path == '/news') {
        return list([
          newsItem(1, 'dr-kbh', 'Ny cykelsti'),
          newsItem(2, 'politi-kbh', 'Færdselsuheld'),
          newsItem(1, 'dr-kbh', 'Ny cykelsti'), // a duplicate id
        ]);
      }
      return null;
    };

    testWidgets('tabs only with the experiment', (tester) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const FeedScreen(),
        client: fakeApi(log, newsHandler()),
        me: meJson(experiments: ['news']),
      );
      await settle(tester);
      expect(find.text('Nyheder'), findsOneWidget);
      expect(find.text('Gruppeopslag'), findsOneWidget);
      // Nothing of the experiment is read until its tab is chosen.
      expect(log.any((r) => apiPath(r).startsWith('/news')), isFalse);
    });

    testWidgets('the list renders and "Færre fra" mutes the outlet', (
      tester,
    ) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const FeedScreen(news: true),
        client: fakeApi(log, newsHandler()),
        me: meJson(experiments: ['news']),
      );
      await settle(tester);
      expect(find.text('Ny cykelsti'), findsOneWidget);
      expect(find.text('Færdselsuheld'), findsOneWidget);
      // The local chip is chosen: its sources are asked for.
      final news = log.firstWhere((r) => apiPath(r) == '/news');
      expect(news.url.queryParameters['sources'], 'politi-kbh,dr-kbh');
      // The chip is named after the kommune.
      expect(find.text('København'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.more_horiz).first);
      await settle(tester);
      await tester.tap(find.text('Færre fra DR København'));
      await settle(tester);
      final put = log.lastWhere(
        (r) => r.method == 'PUT' && apiPath(r) == '/news/prefs',
      );
      expect(jsonDecode(put.body), {
        'kommuner': ['kommune:0101'],
        'mutedSourceIds': ['tv2', 'dr-kbh'],
      });
    });

    testWidgets('choosing a chip asks for its sources', (tester) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const FeedScreen(news: true),
        client: fakeApi(log, newsHandler()),
        me: meJson(experiments: ['news']),
      );
      await settle(tester);
      await tester.tap(find.text('Danmark'));
      await settle(tester);
      expect(
        log.any(
          (r) =>
              apiPath(r) == '/news' && r.url.queryParameters['sources'] == 'dr',
        ),
        isTrue,
      );
    });
  });
}

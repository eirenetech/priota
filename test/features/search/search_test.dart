import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/features/search/models.dart';
import 'package:priota/features/search/routes.dart';
import 'package:priota/features/search/search_api.dart';

import '../settings/harness.dart';

const _created = '2026-12-01T10:00:00.000Z';

final postHit = {
  'resultType': 'post',
  'id': 42,
  'title': 'Fællesspisning fredag',
  'postTitle': 'Fællesspisning fredag',
  'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
  'groupCoverImageUrl': null,
  'author': userJson(2, 'Anna Andersen'),
  'snippet': {
    'text': 'Vi spiser sammen i gården',
    'highlights': [
      {'start': 3, 'end': 9},
    ],
  },
  'permalink': '/grupper/naboer/opslag/42',
  'createdAt': _created,
};

final groupHit = {
  'resultType': 'group',
  'id': 7,
  'title': 'Naboerne',
  'slug': 'naboer',
  'privacyLevel': 'private_group',
  'coverImageUrl': null,
  'memberCount': 12,
  'permalink': '/grupper/naboer',
  'createdAt': _created,
};

final eventHit = {
  'resultType': 'event',
  'id': 5,
  'title': 'Sankthans',
  'startsAt': '2027-06-23T18:00:00.000Z',
  'isPrivate': false,
  'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
  'permalink': '/begivenheder/5',
  'createdAt': _created,
};

final userHit = {
  'resultType': 'user',
  'id': 2,
  'title': 'Anna Andersen',
  'user': userJson(2, 'Anna Andersen'),
  'sharedGroups': {
    'groups': [
      {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
    ],
    'total': 1,
  },
  'permalink': '/profil/2',
};

final commentHit = {
  'resultType': 'comment',
  'id': 43,
  'title': 'Jeg tager kage med',
  'post': {'id': 42, 'excerpt': 'Fællesspisning fredag'},
  'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
  'groupCoverImageUrl': null,
  'author': null,
  'snippet': null,
  'permalink': '/grupper/naboer/opslag/42#kommentar-43',
  'createdAt': _created,
};

void main() {
  setUpHarness();

  group('SearchApi', () {
    test('sends q, types, inGroup and parses every kind', () async {
      final theta = FakeTheta(
        (req, path) => path == '/search'
            ? ok([
                postHit,
                groupHit,
                eventHit,
                userHit,
                commentHit,
                {'resultType': 'future', 'id': 1},
              ], page: pageInfo(next: 'n2', hasMore: true))
            : null,
      );
      final page = await theta.api().search(
        'mad',
        types: 'posts,comments',
        inGroup: 7,
      );
      final q = theta.last('/search').url.queryParameters;
      expect(q['q'], 'mad');
      expect(q['types'], 'posts,comments');
      expect(q['inGroup'], '7');
      expect(q['limit'], '20');
      expect(q.containsKey('cursor'), isFalse);
      expect(page.items.map((h) => h.kind), [
        'post',
        'group',
        'event',
        'user',
        'comment',
      ]);
      expect(page.hasMore, isTrue);
      expect(page.nextCursor, 'n2');
      final post = page.items.first as SearchPostHit;
      expect(post.hasAuthorField, isTrue);
      expect(post.snippet!.runs().map((r) => r.text), [
        'Vi ',
        'spiser',
        ' sammen i gården',
      ]);
      expect((page.items[3] as SearchUserHit).sharedGroups!.total, 1);
      expect((page.items[4] as SearchCommentHit).postExcerpt, isNotNull);
    });

    test('types per chip', () {
      expect(
        searchTypesParam(SearchType.all, people: true),
        'posts,groups,events,comments,users',
      );
      expect(
        searchTypesParam(SearchType.posts, people: false),
        'posts,comments',
      );
      expect(searchTypesParam(SearchType.users, people: false), 'users');
    });
  });

  group('SearchScreen', () {
    Future<FakeTheta> pump(
      WidgetTester tester,
      String location, {
      List<Map<String, dynamic>>? hits,
      bool signedIn = true,
    }) async {
      final theta = FakeTheta((req, path) {
        if (path == '/search') {
          final types = req.url.queryParameters['types'] ?? '';
          final all =
              hits ?? [postHit, groupHit, eventHit, userHit, commentHit];
          return ok(
            all
                .where(
                  (h) =>
                      types.split(',').contains('${h['resultType']}s') ||
                      (h['resultType'] == 'comment' &&
                          types.contains('comments')),
                )
                .toList(),
            page: pageInfo(),
          );
        }
        if (path == '/groups/7') {
          return ok({'id': 7, 'slug': 'naboer', 'name': 'Naboerne'});
        }
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: [
          ...searchRoutes,
          GoRoute(
            path: '/profil/:id',
            builder: (c, s) => Text('profile:${s.pathParameters['id']}'),
          ),
        ],
        location: location,
        signedIn: signedIn,
      );
      return theta;
    }

    testWidgets('?q= searches at once and shows every kind', (tester) async {
      final theta = await pump(tester, '/soeg?q=mad');
      expect(
        theta.last('/search').url.queryParameters['types'],
        'posts,groups,events,comments,users',
      );
      expect(find.text('Anna Andersen'), findsNWidgets(2)); // post + person
      expect(find.text('Naboerne'), findsOneWidget); // the group's name
      expect(find.text('Sankthans'), findsOneWidget);
      expect(find.text('Anonym'), findsOneWidget); // the comment
      expect(
        find.textContaining('Gruppe · ', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Begivenhed · ', findRichText: true),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);

      await tester.tap(find.text('Anna Andersen').last);
      await tester.pumpAndSettle();
      expect(find.text('profile:2'), findsOneWidget);
    });

    testWidgets('typing searches after a pause; chips filter', (tester) async {
      final theta = await pump(tester, '/soeg');
      expect(theta.calls('/search'), isEmpty);
      await tester.enterText(find.byType(TextField), 'sank');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(theta.last('/search').url.queryParameters['q'], 'sank');

      await tester.tap(find.text('Begivenheder'));
      await tester.pumpAndSettle();
      expect(theta.last('/search').url.queryParameters['types'], 'events');
      expect(find.text('Sankthans'), findsOneWidget);
      expect(
        find.textContaining('Gruppe · ', findRichText: true),
        findsNothing,
      );
    });

    testWidgets('a 400 px window lays out', (tester) async {
      final theta = FakeTheta(
        (req, path) => path == '/search'
            ? ok([postHit, groupHit, eventHit, userHit, commentHit])
            : null,
      );
      await pumpRoutes(
        tester,
        theta,
        routes: searchRoutes,
        location: '/soeg?q=mad',
        size: const Size(400, 800),
      );
      expect(find.text('Sankthans'), findsOneWidget);
    });

    testWidgets('no results says so', (tester) async {
      await pump(tester, '/soeg?q=xyz', hits: []);
      expect(
        find.byWidgetPredicate(
          (w) => w is Text && (w.data ?? '').contains('xyz'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('?gruppe= scopes: no Grupper or Personer chips', (
      tester,
    ) async {
      final theta = await pump(tester, '/soeg?q=mad&gruppe=7&type=groups');
      expect(find.text('Grupper'), findsNothing);
      expect(find.text('Personer'), findsNothing);
      final q = theta.last('/search').url.queryParameters;
      expect(q['inGroup'], '7');
      expect(q['types'], 'posts,groups,events,comments,users');
      expect(find.widgetWithText(InputChip, 'Naboerne'), findsOneWidget);
    });

    testWidgets('signed out: no Personer chip', (tester) async {
      await pump(tester, '/soeg', signedIn: false);
      expect(find.text('Personer'), findsNothing);
      expect(find.text('Grupper'), findsOneWidget);
    });

    testWidgets('a failure offers a retry', (tester) async {
      final theta = FakeTheta(
        (req, path) =>
            path == '/search' ? apiError('internal', 'Fejl', 500) : null,
      );
      await pumpRoutes(
        tester,
        theta,
        routes: searchRoutes,
        location: '/soeg?q=mad',
      );
      expect(
        find.text('Noget gik galt, og vi ved ikke hvorfor. Vi beklager.'),
        findsOneWidget,
      );
      expect(find.text('Prøv igen'), findsOneWidget);
    });
  });
}

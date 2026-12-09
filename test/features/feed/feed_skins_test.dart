// The feed in the studio skins (Futuristisk, Tegneserie) and Klassisk, at a
// phone's and a desktop's width: heading, featured event, "Fra dine
// grupper", posts on panels, and the right column from 1180 px.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/feed/feed_api.dart';
import 'package:priota/features/feed/feed_screen.dart';
import 'package:priota/features/feed/feed_studio.dart';
import 'package:priota/theme/skin_widgets.dart';
import 'package:priota/ui/post_card.dart';

import '../../ui/skin_harness.dart';
import '../groups/helpers.dart';
import 'feed_test.dart' show entry, feedPage;

Map<String, dynamic> eventJson(int id, String title, String at) => {
  'id': id,
  'title': title,
  'startsAt': at,
  'endsAt': null,
  'location': 'Folkestedet',
  'rsvpSummary': {'going': 4},
};

final upcoming = [
  eventJson(31, 'Åbent værksted', '2026-12-10T16:00:00.000Z'),
  eventJson(32, 'Søndagstur i skoven', '2026-12-13T09:00:00.000Z'),
  eventJson(33, 'Fællesspisning', '2026-12-15T17:00:00.000Z'),
];

/// A Theta with posts, events, my groups and recommended groups.
http.Client feedApi(List<http.Request> log, {bool events = true}) =>
    fakeApi(log, (req, path) {
      final q = req.url.queryParameters;
      if (path == '/feed') {
        return feedPage([
          entry(1, title: 'Søndagstur i Marselisborgskoven'),
          entry(2, title: 'Reparationscafé'),
          entry(3),
        ]);
      }
      if (path == '/events') return list(events ? upcoming : const []);
      if (path == '/groups' && q['member'] == 'me') {
        return list([groupJson(status: 'active')]);
      }
      if (path == '/groups' && q['sort'] == 'recommended') {
        return list([
          groupJson(id: 8, slug: 'bog', name: 'Bogklubben', members: 64),
          groupJson(id: 9, slug: 'gaarde', name: 'Grønne gårde', members: 118),
          groupJson(id: 7, status: 'active'),
        ]);
      }
      return null;
    });

void main() {
  setUp(setUpTestEnv);

  test('the studio calls: upcoming events and groups to suggest', () async {
    final log = <http.Request>[];
    final api = ApiClient(httpClient: feedApi(log));
    final events = await api.fetchUpcomingEvents();
    expect(apiPath(log.single), '/events');
    expect(log.single.url.queryParameters['limit'], '4');
    expect(log.single.url.queryParameters.containsKey('past'), isFalse);
    expect(events.map((e) => e.title).first, 'Åbent værksted');
    final groups = await api.fetchSuggestedGroups();
    expect(log.last.url.queryParameters['sort'], 'recommended');
    // A group the reader is in is not suggested.
    expect(groups.map((g) => g.name), ['Bogklubben', 'Grønne gårde']);
  });

  for (final skin in testedSkins) {
    for (final size in testedSizes) {
      testWidgets('feed renders in ${skinCase(skin, size)}', (tester) async {
        final log = <http.Request>[];
        await pumpSkinned(
          tester,
          const FeedScreen(),
          skin: skin,
          size: size,
          client: feedApi(log),
        );
        await settle(tester);
        expect(tester.takeException(), isNull);
        final paths = log.map(apiPath).toList();
        if (!skin.isClassic) {
          // The heading and the featured event come first.
          expect(find.text('Feed'), findsWidgets);
          expect(find.text('Nyt opslag'), findsOneWidget);
          expect(find.text('Fremhævet begivenhed'), findsOneWidget);
          expect(find.text('Åbent værksted'), findsOneWidget);
          expect(find.text('Se begivenhed'), findsOneWidget);
          await tester.drag(find.byType(ListView).first, const Offset(0, -250));
          await settle(tester);
          expect(find.text('Fra dine grupper'), findsOneWidget);
          expect(find.text('Seneste opslag'), findsOneWidget);
          await tester.drag(find.byType(ListView).first, const Offset(0, -250));
          await settle(tester);
          expect(tester.takeException(), isNull);
        }
        expect(find.byType(PostCardView), findsWidgets);
        if (skin.isClassic) {
          // Klassisk has no featured event or section heading; a phone asks
          // for nothing new, a wide window shows the right column as cards.
          final wide = size.width >= kFeedAsideBreakpoint;
          expect(find.byType(FeedFeaturedEvent), findsNothing);
          expect(find.text('Fra dine grupper'), findsNothing);
          expect(find.byTooltip('Nyt opslag'), findsOneWidget);
          expect(paths.contains('/events'), wide);
          expect(
            find.text('På kalenderen'),
            wide ? findsOneWidget : findsNothing,
          );
          expect(
            find.text('Fællesskaber at udforske'),
            wide ? findsOneWidget : findsNothing,
          );
          if (wide) {
            // The first event too: there is no featured card above.
            expect(find.text('Åbent værksted'), findsOneWidget);
            expect(find.byType(SkinDateChip), findsNWidgets(3));
            expect(find.text('Bogklubben'), findsOneWidget);
            expect(
              find.ancestor(
                of: find.text('På kalenderen'),
                matching: find.byType(Card),
              ),
              findsOneWidget,
            );
          } else {
            expect(find.byType(SkinPanel), findsNothing);
          }
        } else {
          expect(paths, contains('/events'));
          // Every post on its own panel, no dividers between them.
          expect(
            find.ancestor(
              of: find.byType(PostCardView).first,
              matching: find.byType(SkinPanel),
            ),
            findsOneWidget,
          );
          final wide = size.width >= kFeedStudioColumnBreakpoint;
          expect(
            find.text('På kalenderen'),
            wide ? findsOneWidget : findsNothing,
          );
          expect(
            find.text('Fællesskaber at udforske'),
            wide ? findsOneWidget : findsNothing,
          );
          if (wide) {
            expect(find.text('Søndagstur i skoven'), findsOneWidget);
            expect(find.byType(SkinDateChip), findsNWidgets(2));
            expect(find.text('Bogklubben'), findsOneWidget);
            expect(find.text('64 medlemmer'), findsOneWidget);
            expect(find.text('Alle begivenheder'), findsOneWidget);
            expect(find.text('Find grupper'), findsOneWidget);
          }
        }
      });
    }
  }

  testWidgets('the featured event is near the reader, not across Denmark', (
    tester,
  ) async {
    final log = <http.Request>[];
    await pumpSkinned(
      tester,
      const FeedScreen(),
      skin: Skins.futuristic,
      size: const Size(1280, 900),
      client: fakeApi(log, (req, path) {
        if (path == '/feed') return feedPage([entry(1)]);
        if (path == '/users/1') {
          return ok({...userJson(1, 'Test'), 'baseLocation': 'kommune:0630'});
        }
        if (path == '/events') {
          return list([
            {
              ...eventJson(41, 'Foredrag i København', '2026-12-10T16:00:00Z'),
              'point': {'lat': 55.676, 'lng': 12.568},
            },
            {
              ...eventJson(42, 'Loppemarked i Vejle', '2026-12-12T09:00:00Z'),
              'point': {'lat': 55.71, 'lng': 9.53},
            },
          ]);
        }
        return null;
      }),
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(
      find.descendant(
        of: find.byType(FeedFeaturedEvent),
        matching: find.text('Loppemarked i Vejle'),
      ),
      findsOneWidget,
    );
    expect(find.text('Foredrag i København'), findsNothing);
    expect(log.map(apiPath), contains('/users/1'));
  });

  testWidgets('without upcoming events there is no featured card', (
    tester,
  ) async {
    await pumpSkinned(
      tester,
      const FeedScreen(),
      skin: Skins.futuristic,
      client: feedApi([], events: false),
    );
    await settle(tester);
    expect(find.byType(FeedFeaturedEvent), findsNothing);
    expect(find.text('På kalenderen'), findsOneWidget);
    expect(find.text('Ingen kommende begivenheder'), findsOneWidget);
  });

  testWidgets('"Se begivenhed" opens the event; the sort control sorts', (
    tester,
  ) async {
    final log = <http.Request>[];
    final pushed = <String>[];
    await pumpSkinned(
      tester,
      const FeedScreen(),
      skin: Skins.cartoon,
      client: feedApi(log),
      pushed: pushed,
    );
    await settle(tester);
    await tester.tap(find.text('Seneste opslag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seneste kommentarer').last);
    await settle(tester);
    expect(
      log.where((r) => apiPath(r) == '/feed').last.url.queryParameters['sort'],
      'recent_comments',
    );
    await tester.tap(find.text('Se begivenhed'));
    await settle(tester);
    expect(pushed, contains('/begivenheder/31'));
  });

  testWidgets('"Nyt opslag" asks for a group and opens its composer', (
    tester,
  ) async {
    final pushed = <String>[];
    final log = <http.Request>[];
    await pumpSkinned(
      tester,
      const FeedScreen(),
      skin: Skins.futuristic,
      client: fakeApi(log, (req, path) {
        if (path == '/feed') return feedPage([entry(1)]);
        if (path == '/groups' && req.url.queryParameters['member'] == 'me') {
          return list([
            groupJson(status: 'active', can: groupCan(post: true)),
            groupJson(id: 8, slug: 'laes', name: 'Kun læsning'),
          ]);
        }
        return null;
      }),
      pushed: pushed,
    );
    await settle(tester);
    await tester.tap(find.text('Nyt opslag'));
    await settle(tester);
    expect(find.text('Hvilken gruppe vil du skrive i?'), findsOneWidget);
    expect(find.text('Kun læsning'), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Naboerne'),
      ),
    );
    await settle(tester);
    expect(pushed, contains('/grupper/naboer/skriv'));
  });

  testWidgets('Klassisk\'s "Nyt opslag" is in the app bar', (tester) async {
    final pushed = <String>[];
    await pumpSkinned(
      tester,
      const FeedScreen(),
      skin: Skins.classic,
      client: fakeApi([], (req, path) {
        if (path == '/feed') return feedPage([entry(1)]);
        if (path == '/groups' && req.url.queryParameters['member'] == 'me') {
          return list([groupJson(status: 'active', can: groupCan(post: true))]);
        }
        return null;
      }),
      pushed: pushed,
    );
    await settle(tester);
    await tester.tap(find.byTooltip('Nyt opslag'));
    await settle(tester);
    expect(find.text('Hvilken gruppe vil du skrive i?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Naboerne'),
      ),
    );
    await settle(tester);
    expect(pushed, contains('/grupper/naboer/skriv'));
  });
}

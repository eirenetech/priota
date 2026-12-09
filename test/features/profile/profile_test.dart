import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:priota/features/profile/connect_screen.dart';
import 'package:priota/features/profile/models.dart';
import 'package:priota/features/profile/profile_api.dart';
import 'package:priota/features/profile/profile_links.dart';
import 'package:priota/features/profile/routes.dart';

import '../settings/harness.dart';

Map<String, dynamic> profileJson(
  int id, {
  String name = 'Anna Andersen',
  bool own = false,
  bool message = true,
  bool block = true,
  bool unblock = false,
}) => {
  'id': id,
  'name': name,
  'firstName': name.split(' ').first,
  'lastName': name.split(' ').last,
  'avatar': avatarJson,
  'coverUrl': null,
  'bioText': 'Jeg bor på hjørnet.',
  'baseLocation': null,
  'links': [
    {'url': 'https://www.example.org/blog/', 'label': null},
    {'url': 'https://mastodon.social/@anna', 'label': 'Mastodon'},
  ],
  'createdAt': '2025-01-01T00:00:00.000Z',
  'mitIdVerifiedAt': '2025-02-01T00:00:00.000Z',
  'thetaVerifiedAt': null,
  'verificationBadges': [
    {
      'text': 'Medlem af Foreningen',
      'provider': {'slug': 'forening', 'shortName': 'Foreningen'},
    },
  ],
  'postCount': 3,
  'commentCount': 4,
  'groups': [
    {
      'id': 7,
      'slug': 'naboer',
      'name': 'Naboerne',
      'role': 'admin',
      'coverImageUrl': null,
    },
  ],
  'hasMoreGroups': true,
  'groupCount': 3,
  'membershipInGroup': null,
  'affiliation': null,
  'can': {'edit': own, 'message': message, 'block': block, 'unblock': unblock},
  'isBot': false,
};

Map<String, dynamic> messagingJson({
  bool canMessage = true,
  String? reason,
  int? conversationId,
  bool isRequest = false,
}) => {
  'canMessage': canMessage,
  'reason': reason,
  'conversationId': conversationId,
  'isRequest': isRequest,
  'leftConversationId': null,
  'firstMessageIsRequest': false,
  'recipientReadOnly': false,
};

void main() {
  setUpHarness();

  group('ProfileApi', () {
    test('userProfile parses the profile', () async {
      final theta = FakeTheta(
        (req, path) => path == '/users/2' ? ok(profileJson(2)) : null,
      );
      final p = await theta.api().userProfile(2);
      expect(p.name, 'Anna Andersen');
      expect(p.links, hasLength(2));
      expect(p.groups.single.role, 'admin');
      expect(p.groupCount, 3);
      expect(p.verificationBadges.single.providerShortName, 'Foreningen');
      expect(p.mitIdVerifiedAt, isNotNull);
      expect(p.isOwn, isFalse);
      expect(p.canMessage, isTrue);
      expect(p.canBlock, isTrue);
    });

    test('userMessaging, block, unblock, updateProfile', () async {
      final theta = FakeTheta((req, path) {
        if (path == '/users/2/messaging') {
          return ok(messagingJson(conversationId: 5, isRequest: true));
        }
        if (path == '/me/blocks/2') {
          return req.method == 'PUT'
              ? ok({
                  'user': userJson(2, 'Anna'),
                  'createdAt': '2026-01-01T00:00:00Z',
                })
              : jsonResponse(null, 204);
        }
        if (path == '/me' && req.method == 'PATCH') return ok(meJson());
        return null;
      });
      final api = theta.api();
      final m = await api.userMessaging(2);
      expect(m.conversationId, 5);
      expect(m.isRequest, isTrue);

      await api.blockUser(2);
      expect(theta.last('/me/blocks/2').method, 'PUT');
      await api.unblockUser(2);
      expect(theta.last('/me/blocks/2').method, 'DELETE');

      await api.updateProfile({'firstName': null, 'bioText': 'Hej'});
      expect(FakeTheta.body(theta.last('/me', 'PATCH')), {
        'firstName': null,
        'bioText': 'Hej',
      });
    });
  });

  group('profile links', () {
    test('locationHref and problems', () {
      expect(locationHref('eksempel.dk'), 'https://eksempel.dk');
      expect(locationHref('ftp://x.dk'), isNull);
      expect(locationHref('https://a:b@x.dk'), isNull);
      expect(linkProblem(ProfileLinkDraft(url: 'eksempel.dk')), isNull);
      expect(linkProblem(ProfileLinkDraft(label: 'Blog')), LinkProblem.missing);
      expect(
        linkProblem(ProfileLinkDraft(url: 'ftp://x')),
        LinkProblem.invalid,
      );
      expect(linkProblem(ProfileLinkDraft()), isNull);
      expect(
        profileLinkText('https://www.example.org/blog/'),
        'example.org/blog',
      );
      expect(
        linksBody([
          ProfileLinkDraft(url: ' a.dk ', label: ''),
          ProfileLinkDraft(),
        ]).map((l) => l.toJson()),
        [
          {'url': 'a.dk', 'label': null},
        ],
      );
      expect(
        linksDiffer(
          [const ProfileLink(url: 'a.dk')],
          [const ProfileLink(url: 'a.dk')],
        ),
        isFalse,
      );
    });
  });

  group('ProfileScreen', () {
    testWidgets('someone else: card, shared groups, send message', (
      tester,
    ) async {
      final theta = FakeTheta((req, path) {
        if (path == '/users/2') return ok(profileJson(2));
        if (path == '/users/2/messaging') {
          return ok(messagingJson(conversationId: 9));
        }
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: profileRoutes,
        location: '/profil/2',
      );
      expect(find.text('Anna Andersen'), findsWidgets);
      expect(find.text('Verificeret med MitID'), findsOneWidget);
      expect(find.text('Medlem af Foreningen'), findsOneWidget);
      expect(find.text('Jeg bor på hjørnet.'), findsOneWidget);
      expect(find.text('example.org/blog'), findsOneWidget);
      expect(find.text('Mastodon'), findsOneWidget);
      expect(find.text('Fælles grupper (3)'), findsOneWidget);
      expect(find.text('Naboerne'), findsOneWidget);
      expect(find.text('Admin'), findsOneWidget);
      expect(find.text('Redigér profil'), findsNothing);

      await tester.tap(find.text('Send besked'));
      await tester.pumpAndSettle();
      expect(find.text('pushed:/beskeder/9'), findsOneWidget);
    });

    testWidgets('no thread yet: the composer, prefilled by id', (tester) async {
      final theta = FakeTheta((req, path) {
        if (path == '/users/2') return ok(profileJson(2));
        if (path == '/users/2/messaging') return ok(messagingJson());
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: profileRoutes,
        location: '/profil/2',
      );
      await tester.tap(find.text('Send besked'));
      await tester.pumpAndSettle();
      expect(find.text('pushed:/beskeder/ny?til-id=2'), findsOneWidget);
    });

    testWidgets('block asks first, then PUT /me/blocks', (tester) async {
      var blocked = false;
      final theta = FakeTheta((req, path) {
        if (path == '/users/2') {
          return ok(profileJson(2, block: !blocked, unblock: blocked));
        }
        if (path == '/users/2/messaging') return ok(messagingJson());
        if (path == '/me/blocks/2') {
          blocked = req.method == 'PUT';
          return ok({
            'user': userJson(2, 'Anna'),
            'createdAt': '2026-01-01T00:00:00Z',
          });
        }
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: profileRoutes,
        location: '/profil/2',
      );
      await tester.tap(find.byTooltip('Flere handlinger'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bloker bruger'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Bloker'));
      await tester.pumpAndSettle();
      expect(theta.last('/me/blocks/2').method, 'PUT');

      await tester.tap(find.byTooltip('Flere handlinger'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fjern blokering'));
      await tester.pumpAndSettle();
      expect(theta.last('/me/blocks/2').method, 'DELETE');
    });

    testWidgets('refused by their setting: disabled button with the reason', (
      tester,
    ) async {
      final theta = FakeTheta((req, path) {
        if (path == '/users/2') return ok(profileJson(2, message: false));
        if (path == '/users/2/messaging') {
          return ok(
            messagingJson(canMessage: false, reason: 'recipient_setting'),
          );
        }
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: profileRoutes,
        location: '/profil/2',
      );
      final button = tester.widget<ButtonStyleButton>(
        find.ancestor(
          of: find.text('Send besked'),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        ),
      );
      expect(button.onPressed, isNull);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              (w.data ?? '').contains('Anna Andersen') &&
              w.data != 'Anna Andersen',
        ),
        findsOneWidget,
      );
    });

    testWidgets('own profile: ?rediger=1 opens the editor, save patches /me', (
      tester,
    ) async {
      final theta = FakeTheta((req, path) {
        if (path == '/users/1') {
          return ok(profileJson(1, name: 'Test Testesen', own: true));
        }
        if (path == '/me' && req.method == 'PATCH') return ok(meJson());
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: profileRoutes,
        location: '/profil/1?rediger=1',
      );
      expect(find.text('Fornavn(e)'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Fornavn(e)'),
        'Testine',
      );
      await tester.ensureVisible(find.text('Gem'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gem'));
      await tester.pumpAndSettle();
      final body = FakeTheta.body(theta.last('/me', 'PATCH'));
      expect(body['firstName'], 'Testine');
      expect(body['lastName'], 'Testesen');
      expect(body.containsKey('links'), isFalse);
      // The area is sent only when it was changed.
      expect(body.containsKey('baseLocation'), isFalse);
      expect(find.text('Profilen er gemt.'), findsOneWidget);
      // Own profile: Indstillinger and Log ud under the card.
      expect(find.text('Indstillinger'), findsOneWidget);
      expect(find.text('Log ud'), findsOneWidget);
    });

    testWidgets('the area is chosen, saved and shown', (tester) async {
      var area = 'kommune:0101';
      final theta = FakeTheta((req, path) {
        if (path == '/users/1') {
          return ok({
            ...profileJson(1, name: 'Test Testesen', own: true),
            'baseLocation': area,
          });
        }
        if (path == '/me' && req.method == 'PATCH') {
          area = FakeTheta.body(req)['baseLocation'] as String;
          return ok(meJson());
        }
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: profileRoutes,
        location: '/profil/1?rediger=1',
      );
      expect(find.text('Placering'), findsOneWidget);
      expect(find.text('Københavns Kommune'), findsOneWidget);
      // Clear it, search, and choose another.
      await tester.tap(find.byTooltip('Ryd'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Søg region, kommune eller postnummer…'),
        'Vejle',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vejle Kommune'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Gem'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gem'));
      await tester.pumpAndSettle();
      expect(
        FakeTheta.body(theta.last('/me', 'PATCH'))['baseLocation'],
        'kommune:0630',
      );
      // The profile shows its area.
      expect(find.text('Vejle Kommune'), findsOneWidget);
    });

    testWidgets('a 400 px window lays out, editor too', (tester) async {
      final theta = FakeTheta((req, path) {
        if (path == '/users/1') {
          return ok(profileJson(1, name: 'Test Testesen', own: true));
        }
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: profileRoutes,
        location: '/profil/1?rediger=1',
        size: const Size(400, 800),
      );
      expect(find.text('Fornavn(e)'), findsOneWidget);
    });

    testWidgets('a bad link is shown, not sent', (tester) async {
      final theta = FakeTheta((req, path) {
        if (path == '/users/1') {
          return ok(profileJson(1, name: 'Test Testesen', own: true));
        }
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: profileRoutes,
        location: '/profil/1?rediger=1',
      );
      await tester.ensureVisible(find.text('+ Tilføj link'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+ Tilføj link'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Adresse').last,
        'ftp://nej',
      );
      await tester.ensureVisible(find.text('Gem'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gem'));
      await tester.pumpAndSettle();
      expect(find.text('Skriv en webadresse, fx eksempel.dk.'), findsOneWidget);
      expect(theta.calls('/me', 'PATCH'), isEmpty);
    });

    testWidgets('not found and a bad id say "Profilen findes ikke"', (
      tester,
    ) async {
      final theta = FakeTheta((req, path) => null);
      await pumpRoutes(
        tester,
        theta,
        routes: profileRoutes,
        location: '/profil/abc',
      );
      expect(find.text('Profilen findes ikke'), findsOneWidget);
      expect(theta.log.where((r) => r.url.path.contains('/users')), isEmpty);
    });

    testWidgets('a failed load offers a retry', (tester) async {
      var fail = true;
      final theta = FakeTheta((req, path) {
        if (path == '/users/2') {
          return fail ? apiError('internal', 'Fejl', 500) : ok(profileJson(2));
        }
        if (path == '/users/2/messaging') return ok(messagingJson());
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: profileRoutes,
        location: '/profil/2',
      );
      expect(find.text('Profilen kunne ikke indlæses'), findsOneWidget);
      fail = false;
      await tester.tap(find.text('Prøv igen'));
      await tester.pumpAndSettle();
      expect(find.text('Jeg bor på hjørnet.'), findsOneWidget);
    });
  });

  testWidgets('/forbind/:uid hands the consent to the browser', (tester) async {
    await pumpScreen(
      tester,
      FakeTheta((req, path) => null),
      const ConnectScreen(uid: 'abc'),
    );
    expect(find.text('Forbind app'), findsOneWidget);
    expect(find.text('Åbn i browseren'), findsOneWidget);
  });

  test('UserProfile tolerates missing fields', () {
    final p = UserProfile.fromJson({'id': 3});
    expect(p.links, isEmpty);
    expect(p.isOwn, isFalse);
  });
}

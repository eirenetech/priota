import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/invitations/invitations_api.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/l10n/theta/dm_invite.dart';
import 'package:priota/l10n/theta/invitations.dart';
import 'package:priota/l10n/theta/inviter.dart';
import 'package:priota/l10n/theta/verification_gate.dart';

import '../auth/harness.dart';

const t = InvitationsMessages.da;
const a = AuthMessages.da;

Map<String, dynamic> linkJson() => {
  'groupName': 'Naboerne',
  'groupSlug': 'naboer',
  'groupId': 7,
  'groupPrivacyLevel': 'private_group',
  'groupCoverImageUrl': null,
  'groupDescriptionHtml': null,
  'inviter': {'name': 'Bo', 'avatar': avatar},
  'alsoJoins': [],
  'parentRequired': null,
};

Map<String, dynamic> personalLinkJson() => {
  'id': 3,
  'label': 'Opgangen',
  'groups': [
    {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
  ],
  'signupCount': 2,
  'notifySignups': true,
  'createdAt': '2026-12-01T10:00:00.000Z',
};

Map<String, dynamic> unverified() => {
  'isVerified': false,
  'method': null,
  'requiredFrom': '2026-11-01',
  'enforced': true,
};

void main() {
  setUpAccountTests();

  group('the API', () {
    ApiClient apiOn(FakeTheta theta) => ApiClient(httpClient: theta.client);

    test('a personal invitation: read, accept, decline', () async {
      final theta = FakeTheta({
        'GET /invites/token/inv': (_) => ok(inviteJson()),
        'POST /invites/token/inv/accept': (_) => ok({
          'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
          'alsoJoined': [
            {'id': 1, 'slug': 'by', 'name': 'Byen'},
          ],
        }),
        'POST /invites/token/inv/decline': (_) => ok(inviteJson()),
      });
      final api = apiOn(theta);
      final invite = await api.publicInvite('inv');
      expect(invite.groupName, 'Naboerne');
      expect(invite.email, 'ane@example.org');
      expect(invite.inviter?.name, 'Bo');
      final accepted = await api.acceptInvite('inv');
      expect(accepted.group.slug, 'naboer');
      expect(accepted.alsoJoined.single.name, 'Byen');
      await api.declineInvite('inv');
      expect(theta.called('POST', '/invites/token/inv/decline'), true);
    });

    test('open link, personal link, chat link, Messenger claim', () async {
      final theta = FakeTheta({
        'GET /invite-links/token/l': (_) => ok(linkJson()),
        'POST /invite-links/token/l/join': (_) => ok({
          'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
          'alsoJoined': [],
        }),
        'GET /personal-invite-links/token/p': (_) => ok({
          'inviter': {'name': 'Bo', 'avatar': avatar},
          'groups': [
            {
              'id': 7,
              'slug': 'naboer',
              'name': 'Naboerne',
              'privacyLevel': 'public_group',
              'coverImageUrl': null,
            },
          ],
        }),
        'POST /personal-invite-links/token/p/registrations': (_) =>
            ok(null, 202),
        'GET /conversation-invite-links/token/c': (_) => ok({
          'conversationName': 'Haven',
          'inviter': null,
          'participantCount': 4,
          'alreadyParticipant': false,
          'conversationId': null,
        }),
        'POST /conversation-invite-links/token/c/join': (_) =>
            ok({'conversationId': 12}),
        'GET /messenger-claims/m': (_) => ok({
          'groupId': 7,
          'groupName': 'Naboerne',
          'authorName': 'Ane Marie Berg',
          'messageCount': 3,
        }),
        'POST /messenger-claims/m': (_) =>
            ok({'groupId': 7, 'conversationId': 12}),
        'POST /messenger-claims/m/registrations': (_) => ok(null, 202),
      });
      final api = apiOn(theta);
      expect((await api.publicInviteLink('l')).groupId, 7);
      expect((await api.joinViaInviteLink('l')).group.slug, 'naboer');
      final personal = await api.publicPersonalInviteLink('p');
      expect(personal.groups.single.privacyLevel, 'public_group');
      await api.registerViaPersonalInviteLink(
        'p',
        firstName: 'Ane',
        lastName: 'Berg',
        email: 'ane@example.org',
      );
      expect(
        theta.bodyOf('POST', '/personal-invite-links/token/p/registrations'),
        {'firstName': 'Ane', 'lastName': 'Berg', 'email': 'ane@example.org'},
      );
      expect((await api.publicConversationInviteLink('c')).participantCount, 4);
      expect(await api.joinViaConversationInviteLink('c'), 12);
      expect((await api.messengerClaim('m')).messageCount, 3);
      expect((await api.claimMessengerName('m'))['conversationId'], 12);
      await api.registerThroughClaim(
        'm',
        firstName: 'Ane Marie',
        lastName: 'Berg',
        email: 'ane@example.org',
      );
      expect(theta.called('POST', '/messenger-claims/m/registrations'), true);
    });

    test(
      'my invitation links: list, create, URL, notify, deactivate',
      () async {
        final theta = FakeTheta({
          'GET /me/invite-links': (_) => ok([personalLinkJson()]),
          'POST /me/invite-links': (_) => ok(personalLinkJson(), 201),
          'POST /me/invite-links/3/link': (_) =>
              ok({'url': 'https://app.theta.dk/invitationer/personlig/x'}),
          'PATCH /me/invite-links/3': (_) =>
              ok({...personalLinkJson(), 'notifySignups': false}),
          'DELETE /me/invite-links/3': (_) => (null, 204),
        });
        final api = apiOn(theta);
        final links = await api.myInviteLinks();
        expect(links.single.label, 'Opgangen');
        expect(links.single.groups.single.name, 'Naboerne');
        await api.createMyInviteLink(
          groupIds: [7],
          label: 'Opgangen',
          notifySignups: false,
        );
        expect(theta.bodyOf('POST', '/me/invite-links'), {
          'groupIds': [7],
          'label': 'Opgangen',
          'notifySignups': false,
        });
        expect(await api.myInviteLinkUrl(3), contains('/personlig/'));
        expect((await api.setInviteLinkNotify(3, false)).notifySignups, false);
        expect(theta.bodyOf('PATCH', '/me/invite-links/3'), {
          'notifySignups': false,
        });
        await api.deactivateMyInviteLink(3);
        expect(theta.called('DELETE', '/me/invite-links/3'), true);
      },
    );
  });

  group('/invitationer/:token', () {
    testWidgets('a guest sees the group and the two ways in', (tester) async {
      final theta = FakeTheta({
        'GET /invites/token/inv': (_) => ok(inviteJson()),
      });
      final auth = await makeAuth(theta);
      await pumpAt(tester, auth, '/invitationer/inv');
      expect(find.textContaining('Naboerne'), findsWidgets);
      expect(find.text('Vi bor her.'), findsOneWidget);
      expect(find.text(t.signInToTheta), findsOneWidget);
      await tester.tap(find.text(t.newToTheta));
      await tester.pumpAndSettle();
      // The invitation's own sign-up, the address filled in.
      expect(
        find.widgetWithText(FilledButton, a.createAccount),
        findsOneWidget,
      );
      final email = tester.widget<TextField>(
        find.widgetWithText(TextField, a.email),
      );
      expect(email.controller!.text, 'ane@example.org');
    });

    testWidgets('signed in: accept, then the way into the group', (
      tester,
    ) async {
      final theta = FakeTheta({
        'GET /invites/token/inv': (_) => ok(inviteJson()),
        'POST /invites/token/inv/accept': (_) => ok({
          'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
          'alsoJoined': [],
        }),
      });
      final auth = await makeAuth(theta, signedIn: true);
      final router = await pumpAt(tester, auth, '/invitationer/inv');
      await tester.tap(find.widgetWithText(FilledButton, t.acceptInvitation));
      await tester.pumpAndSettle();
      expect(find.text(t.welcome), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(locationOf(router), '/grupper/naboer');
    });

    testWidgets('a join kept until verified says so', (tester) async {
      final theta = FakeTheta({
        'GET /me': (_) => ok(meJson(verification: unverified())),
        'GET /me/verification': (_) => ok({
          'isVerified': false,
          'heldJoins': [],
          'heldConversationJoins': [],
          'heldGroupCreations': [],
          'request': null,
        }),
        'GET /invites/token/inv': (_) => ok(inviteJson()),
        'POST /invites/token/inv/accept': (_) => refuse('joinHeld', 403),
      });
      final auth = await makeAuth(theta, signedIn: true);
      await pumpAt(tester, auth, '/invitationer/inv');
      expect(find.text(t.mitidRequiredTitle), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, t.acceptInvitation));
      await tester.pumpAndSettle();
      expect(find.text(VerificationGateMessages.da.heldTitle), findsOneWidget);
    });

    testWidgets('a used invitation says only that', (tester) async {
      final theta = FakeTheta({
        'GET /invites/token/inv': (_) => refuse('gone', 410),
      });
      final auth = await makeAuth(theta);
      await pumpAt(tester, auth, '/invitationer/inv');
      expect(find.text(t.inviteUsedHeading), findsOneWidget);
    });
  });

  group('other invitations', () {
    testWidgets('/invitationer/link: a member joins with one press', (
      tester,
    ) async {
      final theta = FakeTheta({
        'GET /invite-links/token/l': (_) => ok(linkJson()),
        'GET /groups/naboer': (_) => ok({'viewerMembership': null}),
        'POST /invite-links/token/l/join': (_) => ok({
          'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
          'alsoJoined': [],
        }),
      });
      final auth = await makeAuth(theta, signedIn: true);
      await pumpAt(tester, auth, '/invitationer/link/l');
      await tester.tap(find.widgetWithText(FilledButton, a.join));
      await tester.pumpAndSettle();
      expect(theta.called('POST', '/invite-links/token/l/join'), true);
      expect(find.text(t.welcome), findsOneWidget);
    });

    testWidgets('/invitationer/link: already a member', (tester) async {
      final theta = FakeTheta({
        'GET /invite-links/token/l': (_) => ok(linkJson()),
        'GET /groups/naboer': (_) => ok({
          'viewerMembership': {'status': 'active'},
        }),
      });
      final auth = await makeAuth(theta, signedIn: true);
      await pumpAt(tester, auth, '/invitationer/link/l');
      expect(find.text(t.goToGroup), findsOneWidget);
    });

    testWidgets('/invitationer/samtale: a full chat is said', (tester) async {
      final theta = FakeTheta({
        'GET /conversation-invite-links/token/c': (_) => ok({
          'conversationName': null,
          'inviter': null,
          'participantCount': 4,
          'alreadyParticipant': false,
          'conversationId': null,
        }),
        'POST /conversation-invite-links/token/c/join': (_) =>
            refuse('validationFailed', 422),
      });
      final auth = await makeAuth(theta, signedIn: true);
      await pumpAt(tester, auth, '/invitationer/samtale/c');
      await tester.tap(
        find.widgetWithText(FilledButton, DmInviteMessages.da.join),
      );
      await tester.pumpAndSettle();
      expect(find.text(DmInviteMessages.da.fullHeading), findsOneWidget);
    });

    testWidgets('/invitationer/personlig: sign up inline, then check mail', (
      tester,
    ) async {
      final theta = FakeTheta({
        'GET /personal-invite-links/token/p': (_) => ok({
          'inviter': {'name': 'Bo', 'avatar': avatar},
          'groups': [],
        }),
        'POST /personal-invite-links/token/p/registrations': (_) =>
            ok(null, 202),
      });
      final auth = await makeAuth(theta);
      await pumpAt(tester, auth, '/invitationer/personlig/p');
      await tester.enterText(
        find.widgetWithText(TextField, a.firstNames),
        'Ane',
      );
      await tester.enterText(
        find.widgetWithText(TextField, a.lastNames),
        'Berg',
      );
      await tester.enterText(
        find.widgetWithText(TextField, a.email),
        'ane@example.org',
      );
      await tester.tap(find.widgetWithText(FilledButton, a.continue_));
      await tester.pumpAndSettle();
      expect(find.text(a.checkEmail), findsOneWidget);
    });

    testWidgets('/invitationer/messenger guesses the name', (tester) async {
      final theta = FakeTheta({
        'GET /messenger-claims/m': (_) => ok({
          'groupId': 7,
          'groupName': 'Naboerne',
          'authorName': 'Ane Marie Berg',
          'messageCount': 3,
        }),
      });
      final auth = await makeAuth(theta);
      await pumpAt(tester, auth, '/invitationer/messenger/m');
      final first = tester.widget<TextField>(
        find.widgetWithText(TextField, a.firstNames),
      );
      expect(first.controller!.text, 'Ane Marie');
    });

    testWidgets('/inviter lists my links and copies one', (tester) async {
      final theta = FakeTheta({
        'GET /me/invite-links': (_) => ok([personalLinkJson()]),
        'POST /me/invite-links/3/link': (_) =>
            ok({'url': 'https://app.theta.dk/invitationer/personlig/x'}),
      });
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
      final auth = await makeAuth(theta, signedIn: true);
      await pumpAt(tester, auth, '/inviter');
      final tm = InviterMessages.da;
      expect(find.text(tm.heroTitle), findsOneWidget);
      expect(find.text('Opgangen'), findsOneWidget);
      await tester.tap(find.widgetWithText(OutlinedButton, tm.copyLink));
      await tester.pumpAndSettle();
      expect(theta.called('POST', '/me/invite-links/3/link'), true);
      expect(copied, ['https://app.theta.dk/invitationer/personlig/x']);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is SelectableText &&
              w.data == 'https://app.theta.dk/invitationer/personlig/x',
        ),
        findsOneWidget,
      );
    });
  });
}

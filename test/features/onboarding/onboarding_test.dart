import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/onboarding/onboarding_api.dart';
import 'package:priota/l10n/app/account.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/l10n/theta/launch_create.dart';
import 'package:priota/l10n/theta/verification_gate.dart';
import 'package:priota/l10n/theta/verify.dart';
import 'package:priota/l10n/theta/welcome.dart';

import '../auth/harness.dart';

const lc = LaunchCreateMessages.da;
const a = AuthMessages.da;

Map<String, dynamic> myVerificationJson({
  bool verified = false,
  List<String> heldCreations = const [],
}) => {
  'isVerified': verified,
  'method': verified ? 'mitid' : null,
  'requiredFrom': '2026-11-01',
  'enforced': true,
  'mitIdVerifiedAt': null,
  'thetaVerifiedAt': null,
  'request': null,
  'heldJoins': [
    {
      'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
    },
  ],
  'heldConversationJoins': [],
  'heldGroupCreations': [
    for (final (i, n) in heldCreations.indexed) {'id': i, 'groupName': n},
  ],
};

Map<String, dynamic> groupSession() => {
  ...sessionJson(token: 'tok-group'),
  'group': {'id': 9, 'slug': 'spejderne', 'name': 'Spejderne'},
  'redirect': '/grupper/spejderne/inviter',
};

void main() {
  setUpAccountTests();

  group('the API', () {
    ApiClient apiOn(FakeTheta theta) => ApiClient(httpClient: theta.client);

    test('welcome, seen, verification and the meeting request', () async {
      final theta = FakeTheta({
        'GET /me/welcome': (_) => ok({
          'inviter': {'name': 'Bo', 'avatar': avatar},
          'groups': [
            {
              'id': 7,
              'slug': 'naboer',
              'name': 'Naboerne',
              'privacyLevel': 'private_group',
              'coverImageUrl': null,
            },
          ],
        }),
        'POST /me/welcome/seen': (_) => (null, 204),
        'GET /me/verification': (_) => ok(myVerificationJson()),
        'POST /me/verification-request': (_) => ok({
          'id': 1,
          'reason': 'Intet MitID',
          'createdAt': '2026-12-01T10:00:00.000Z',
        }, 201),
        'POST /me/verification/complete-held': (_) => ok({
          'joins': [
            {
              'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
              'status': 'active',
            },
          ],
          'createdGroups': [],
          'conversationJoins': [],
        }),
        'GET /meta': (_) => ok({
          'verification': {'requiredFrom': '2026-11-01', 'enforced': true},
        }),
      });
      final api = apiOn(theta);
      final w = await api.welcome();
      expect(w.inviter?.name, 'Bo');
      expect(w.groups.single.slug, 'naboer');
      await api.markWelcomeSeen();
      expect(theta.called('POST', '/me/welcome/seen'), true);
      final mine = await api.myVerification();
      expect(mine.keeps('naboer'), true);
      expect(mine.keeps('7'), true);
      await api.requestVerificationMeeting('Intet MitID');
      expect(theta.bodyOf('POST', '/me/verification-request'), {
        'reason': 'Intet MitID',
        'consent': true,
      });
      expect((await api.completeHeld()).joined.single.name, 'Naboerne');
      final rule = await api.verificationPolicy();
      expect(rule.enforced, true);
      expect(rule.readOnly, true);
    });

    test('group creation: request (with an idempotency key), preview, '
        'redeem, redeem by code', () async {
      final theta = FakeTheta({
        'POST /group-creation-requests': (_) => ok(null, 202),
        'POST /group-creation-requests/preview': (_) => ok({
          'groupName': 'Spejderne',
          'groupDescription': null,
          'privacyLevel': 'private_group',
        }),
        'POST /group-creation-requests/redeem': (_) => ok(groupSession()),
        'POST /group-creation-requests/redeem-code': (_) => ok(groupSession()),
      });
      final api = apiOn(theta);
      final created = await api.requestGroupCreation(
        idempotencyKey: 'k-1',
        firstName: 'Ane',
        lastName: 'Berg',
        email: 'ane@example.org',
        groupName: 'Spejderne',
        privacyLevel: 'secret_group',
      );
      expect(created, isNull);
      final req = theta.log.last;
      expect(req.headers['Idempotency-Key'], 'k-1');
      expect(theta.bodyOf('POST', '/group-creation-requests'), {
        'firstName': 'Ane',
        'lastName': 'Berg',
        'email': 'ane@example.org',
        'groupName': 'Spejderne',
        'groupDescription': null,
        'privacyLevel': 'secret_group',
      });
      final preview = await api.previewGroupCreation('t');
      expect(preview.privacyLevel, 'private_group');
      expect((await api.redeemGroupCreation('t'))['redirect'], isNotNull);
      await api.redeemGroupCreationCode('ane@example.org', '123456');
      expect(theta.bodyOf('POST', '/group-creation-requests/redeem-code'), {
        'email': 'ane@example.org',
        'code': '123456',
      });
    });
  });

  group('pages', () {
    testWidgets('/velkommen shows the inviter\'s groups and marks it seen', (
      tester,
    ) async {
      final theta = FakeTheta({
        'GET /me/welcome': (_) => ok({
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
        'POST /me/welcome/seen': (_) => (null, 204),
      });
      final auth = await makeAuth(theta, signedIn: true);
      await pumpAt(tester, auth, '/velkommen');
      expect(find.text(WelcomeMessages.da.title), findsOneWidget);
      expect(find.text('Naboerne'), findsOneWidget);
      expect(theta.called('POST', '/me/welcome/seen'), true);
    });

    testWidgets('/velkommen asks for MitID first once the rule has a date', (
      tester,
    ) async {
      final theta = FakeTheta({
        'GET /me': (_) => ok(
          meJson(
            verification: {
              'isVerified': false,
              'method': null,
              'requiredFrom': '2026-11-01',
              'enforced': true,
            },
          ),
        ),
        'GET /me/welcome': (_) => ok({'inviter': null, 'groups': []}),
        'POST /me/welcome/seen': (_) => (null, 204),
        'GET /me/verification': (_) => ok(myVerificationJson()),
      });
      final auth = await makeAuth(theta, signedIn: true);
      await pumpAt(tester, auth, '/velkommen');
      final tg = VerificationGateMessages.da;
      expect(find.text(tg.signupTitle), findsOneWidget);
      await tester.tap(find.text(tg.lookAroundFirst));
      await tester.pumpAndSettle();
      expect(find.text(WelcomeMessages.da.title), findsOneWidget);
    });

    testWidgets('/verificer: back from the browser, verified', (tester) async {
      var verified = false;
      final theta = FakeTheta({
        'GET /me/verification': (_) =>
            ok(myVerificationJson(verified: verified)),
        'POST /me/verification/complete-held': (_) =>
            ok({'joins': [], 'createdGroups': [], 'conversationJoins': []}),
      });
      final auth = await makeAuth(theta, signedIn: true);
      final router = await pumpAt(tester, auth, '/verificer?return=/grupper/x');
      final app = AccountTexts.da;
      expect(find.text(app.mitidInBrowser), findsOneWidget);
      await tester.tap(find.text(app.mitidCheckAgain));
      await tester.pumpAndSettle();
      expect(find.text(app.mitidNotYet), findsOneWidget);

      verified = true;
      await tester.tap(find.text(app.mitidCheckAgain));
      await tester.pumpAndSettle();
      expect(find.text(VerifyMessages.da.verified), findsOneWidget);
      await tester.tap(find.text(VerifyMessages.da.continue_));
      await tester.pumpAndSettle();
      expect(locationOf(router), '/grupper/x?mitid=verified');
    });

    testWidgets(
      '/opret-faellesskab signed out: the form, the code, signed in',
      (tester) async {
        final theta = FakeTheta({
          'GET /meta': (_) => ok({
            'verification': {'requiredFrom': null, 'enforced': false},
          }),
          'POST /group-creation-requests': (_) => ok(null, 202),
          'POST /group-creation-requests/redeem-code': (req) =>
              fieldOf(req, 'code') == '123456'
              ? ok(groupSession())
              : refuse('invalidCredentials', 401),
        });
        final auth = await makeAuth(theta);
        final router = await pumpAt(tester, auth, '/opret-faellesskab');

        await tester.tap(find.widgetWithText(FilledButton, lc.submit));
        await tester.pumpAndSettle();
        expect(find.text(lc.firstNameMissing), findsOneWidget);
        expect(find.text(lc.groupNameMissing), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextField, lc.firstName),
          'Ane',
        );
        await tester.enterText(
          find.widgetWithText(TextField, lc.lastName),
          'Berg',
        );
        await tester.enterText(
          find.widgetWithText(TextField, lc.yourEmail),
          'ane@example.org',
        );
        await tester.enterText(
          find.widgetWithText(TextField, lc.groupName),
          'Spejderne',
        );
        await tester.tap(find.widgetWithText(FilledButton, lc.submit));
        await tester.pumpAndSettle();
        expect(
          theta.log
              .lastWhere((r) => r.url.path.endsWith('/group-creation-requests'))
              .headers['Idempotency-Key'],
          isNotEmpty,
        );
        expect(find.text(a.checkEmail), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextField, lc.code),
          '999999',
        );
        await tester.tap(find.widgetWithText(FilledButton, lc.codeSubmit));
        await tester.pumpAndSettle();
        expect(find.text(lc.codeInvalid), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextField, lc.code),
          '123456',
        );
        await tester.tap(find.widgetWithText(FilledButton, lc.codeSubmit));
        await tester.pumpAndSettle();
        expect(auth.status, AuthStatus.loggedIn);
        expect(auth.api.token, 'tok-group');
        expect(locationOf(router), '/grupper/spejderne/inviter');
      },
    );

    testWidgets('/opret-faellesskab signed in, not verified: kept', (
      tester,
    ) async {
      final theta = FakeTheta({
        'GET /me': (_) => ok(
          meJson(
            verification: {
              'isVerified': false,
              'method': null,
              'requiredFrom': '2026-11-01',
              'enforced': true,
            },
          ),
        ),
        'GET /me/verification': (_) => ok(myVerificationJson()),
        'POST /group-creation-requests': (_) =>
            refuse('groupCreationHeld', 403),
      });
      final auth = await makeAuth(theta, signedIn: true);
      await pumpAt(tester, auth, '/opret-faellesskab');
      expect(find.text(lc.creatingAs), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, lc.groupName),
        'Spejderne',
      );
      await tester.tap(find.widgetWithText(FilledButton, lc.submit));
      await tester.pumpAndSettle();
      expect(
        find.text(VerificationGateMessages.da.launchTitle),
        findsOneWidget,
      );
    });

    testWidgets('/opret-faellesskab/bekraeft: preview, confirm, signed in', (
      tester,
    ) async {
      final theta = FakeTheta({
        'POST /group-creation-requests/preview': (_) => ok({
          'groupName': 'Spejderne',
          'groupDescription': 'Lørdage i skoven',
          'privacyLevel': 'private_group',
        }),
        'POST /group-creation-requests/redeem': (_) => ok(groupSession()),
      });
      final auth = await makeAuth(theta);
      final router = await pumpAt(
        tester,
        auth,
        '/opret-faellesskab/bekraeft/t1',
      );
      expect(find.text('Spejderne'), findsOneWidget);
      expect(find.text(lc.private), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, lc.confirm));
      await tester.pumpAndSettle();
      expect(theta.bodyOf('POST', '/group-creation-requests/redeem'), {
        'token': 't1',
      });
      expect(auth.status, AuthStatus.loggedIn);
      expect(locationOf(router), '/grupper/spejderne/inviter');
    });

    testWidgets('/opret-faellesskab/bekraeft: a spent link starts over', (
      tester,
    ) async {
      final theta = FakeTheta({
        'POST /group-creation-requests/preview': (_) => refuse('gone', 410),
      });
      final auth = await makeAuth(theta);
      await pumpAt(tester, auth, '/opret-faellesskab/bekraeft/t1');
      expect(find.text(lc.linkGone), findsOneWidget);
      expect(find.text(lc.startOver), findsOneWidget);
    });
  });
}

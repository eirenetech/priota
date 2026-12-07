import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/features/settings/privacy_api.dart';
import 'package:priota/features/settings/verification_screen.dart';

import 'harness.dart';

Map<String, dynamic> identityJson({
  String? mitIdVerifiedAt,
  String? thetaVerifiedAt,
  String? requiredFrom,
  bool enforced = false,
  List<Map<String, dynamic>> heldJoins = const [],
  List<Map<String, dynamic>> heldGroupCreations = const [],
}) => {
  'isVerified': mitIdVerifiedAt != null || thetaVerifiedAt != null,
  'method': mitIdVerifiedAt != null
      ? 'mitid'
      : thetaVerifiedAt != null
      ? 'theta'
      : null,
  'requiredFrom': requiredFrom,
  'enforced': enforced,
  'mitIdVerifiedAt': mitIdVerifiedAt,
  'thetaVerifiedAt': thetaVerifiedAt,
  'request': null,
  'heldJoins': heldJoins,
  'heldConversationJoins': [],
  'heldGroupCreations': heldGroupCreations,
};

const providerJson = {
  'slug': 'dn',
  'name': 'Danmarks Naturfredningsforening',
  'shortName': 'DN',
  'verifyLabel': 'Bekræft DN-medlemskab',
  'signupLabel': null,
};

Map<String, dynamic> membershipJson() => {
  'provider': {
    'slug': 'dn',
    'name': 'Danmarks Naturfredningsforening',
    'shortName': 'DN',
  },
  'verifiedAt': '2026-11-02T10:00:00.000Z',
  'badge': 'DN-medlem',
  'claims': {},
  'groups': [
    {'id': 4, 'slug': 'dn-hjoerring', 'name': 'DN Hjørring'},
  ],
};

void main() {
  setUpHarness();

  group('verification API', () {
    test('identityVerification: GET /me/verification, parsed', () async {
      final theta = FakeTheta(
        (req, path) => path == '/me/verification'
            ? ok(
                identityJson(
                  requiredFrom: '2027-02-01',
                  heldJoins: [
                    {
                      'group': {'id': 3, 'slug': 'naboer', 'name': 'Naboerne'},
                      'createdAt': '2026-12-01T10:00:00.000Z',
                    },
                  ],
                  heldGroupCreations: [
                    {'id': 11, 'groupName': 'Haveklubben'},
                  ],
                ),
              )
            : null,
      );
      final v = await theta.api().identityVerification();
      expect(v.isVerified, isFalse);
      expect(v.requiredFrom, '2027-02-01');
      expect(v.heldJoins.single.slug, 'naboer');
      expect(v.heldGroupCreations.single.groupName, 'Haveklubben');
      expect(v.hasHeld, isTrue);
    });

    test('removal, withdrawals and complete-held hit their paths', () async {
      final theta = FakeTheta((req, path) => http.Response('', 204));
      final api = theta.api();
      await api.removeIdentityVerification();
      await api.withdrawHeldJoin('naboer');
      await api.withdrawHeldGroupCreation(11);
      await api.withdrawHeldConversationJoin(12);
      await api.completeHeld();
      await api.removeMembershipVerification('dn');
      expect(theta.calls('/me/identity-verification', 'DELETE'), hasLength(1));
      expect(theta.calls('/groups/naboer/membership', 'DELETE'), hasLength(1));
      expect(
        theta.calls('/me/held-group-creations/11', 'DELETE'),
        hasLength(1),
      );
      expect(
        theta.calls('/me/verification/held-conversation-joins/12', 'DELETE'),
        hasLength(1),
      );
      expect(
        theta.calls('/me/verification/complete-held', 'POST'),
        hasLength(1),
      );
      expect(theta.calls('/me/verifications/dn', 'DELETE'), hasLength(1));
    });

    test('providers (404 is none) and my verifications', () async {
      final none = FakeTheta((req, path) => null);
      expect(await none.api().verificationProviders(), isEmpty);

      final theta = FakeTheta((req, path) {
        if (path == '/verification-providers') return ok([providerJson]);
        if (path == '/me/verifications') return ok([membershipJson()]);
        return null;
      });
      final providers = await theta.api().verificationProviders();
      expect(providers.single.verifyLabel, 'Bekræft DN-medlemskab');
      final mine = await theta.api().myVerifications();
      expect(mine.single.provider.shortName, 'DN');
      expect(mine.single.badge, 'DN-medlem');
      expect(mine.single.groups.single.name, 'DN Hjørring');
    });

    test('start and MitID hrefs', () {
      expect(
        verificationStartHref('dn', '/indstillinger/verificering'),
        '/api/v1/me/verifications/dn/start?returnTo=%2Findstillinger%2Fverificering',
      );
      expect(
        mitidHref('/profil/1?mitid=verified'),
        '/verificer?return=%2Fprofil%2F1%3Fmitid%3Dverified',
      );
    });
  });

  group('VerificationSettingsScreen', () {
    testWidgets('not verified: status, MitID button, why', (tester) async {
      final theta = FakeTheta(
        (req, path) => path == '/me/verification' ? ok(identityJson()) : null,
      );
      await pumpScreen(tester, theta, const VerificationSettingsScreen());
      expect(find.text('Ikke verificeret endnu'), findsOneWidget);
      expect(find.textContaining('Verificér'), findsOneWidget);
      expect(
        find.text('Hvorfor skal man overhovedet verificere sig?'),
        findsOneWidget,
      );
      // No providers on this instance: no memberships card.
      expect(find.text('Medlemskaber'), findsNothing);
    });

    testWidgets('verified with MitID: removing asks, then deletes', (
      tester,
    ) async {
      var verified = true;
      final theta = FakeTheta((req, path) {
        if (path == '/me/verification') {
          return ok(
            identityJson(
              mitIdVerifiedAt: verified ? '2026-06-01T10:00:00.000Z' : null,
            ),
          );
        }
        if (path == '/me/identity-verification') {
          verified = false;
          return http.Response('', 204);
        }
        return null;
      });
      await pumpScreen(tester, theta, const VerificationSettingsScreen());
      expect(find.text('Din identitet er verificeret'), findsOneWidget);

      await tester.ensureVisible(
        find.widgetWithText(OutlinedButton, 'Fjern verificering'),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(OutlinedButton, 'Fjern verificering'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Fjern verificering'));
      await tester.pumpAndSettle();

      expect(theta.calls('/me/identity-verification', 'DELETE'), hasLength(1));
      expect(find.text('Ikke verificeret endnu'), findsOneWidget);
    });

    testWidgets('kept until verified: withdraw a group creation', (
      tester,
    ) async {
      var held = true;
      final theta = FakeTheta((req, path) {
        if (path == '/me/verification') {
          return ok(
            identityJson(
              requiredFrom: '2027-02-01',
              heldGroupCreations: held
                  ? [
                      {'id': 11, 'groupName': 'Haveklubben'},
                    ]
                  : [],
            ),
          );
        }
        if (path == '/me/held-group-creations/11') {
          held = false;
          return http.Response('', 204);
        }
        return null;
      });
      await pumpScreen(tester, theta, const VerificationSettingsScreen());
      expect(find.text('Haveklubben'), findsOneWidget);
      // Verification has a date: the meeting card points to the web.
      expect(find.text('Verificering uden MitID'), findsOneWidget);

      await tester.tap(find.text('Fortryd'));
      await tester.pumpAndSettle();
      expect(
        theta.calls('/me/held-group-creations/11', 'DELETE'),
        hasLength(1),
      );
      expect(find.text('Haveklubben'), findsNothing);
    });

    testWidgets('memberships: confirmed ones, other providers, arrival', (
      tester,
    ) async {
      final theta = FakeTheta((req, path) {
        if (path == '/me/verification') return ok(identityJson());
        if (path == '/verification-providers') {
          return ok([
            providerJson,
            {...providerJson, 'slug': 'ff', 'verifyLabel': 'Bekræft FF'},
          ]);
        }
        if (path == '/me/verifications') return ok([membershipJson()]);
        return null;
      });
      await pumpScreen(
        tester,
        theta,
        const VerificationSettingsScreen(
          query: {'verificeret': 'dn', 'meldtInd': '4'},
        ),
      );
      expect(find.text('Medlemskaber'), findsOneWidget);
      expect(find.text('DN-medlem'), findsOneWidget);
      expect(find.text('Bekræft FF'), findsOneWidget);
      expect(find.text('Bekræft DN-medlemskab'), findsNothing);
      // The arrival notice names the provider (a function message).
      expect(find.textContaining('Du er nu verificeret som'), findsOneWidget);

      await tester.tap(find.byTooltip('Luk besked'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Du er nu verificeret som'), findsNothing);
    });

    testWidgets('a cancelled provider sign-in says so', (tester) async {
      final theta = FakeTheta(
        (req, path) => path == '/me/verification' ? ok(identityJson()) : null,
      );
      await pumpScreen(
        tester,
        theta,
        const VerificationSettingsScreen(
          query: {'verificeringsfejl': 'afbrudt'},
        ),
      );
      expect(
        find.text('Du afbrød bekræftelsen. Du kan prøve igen, når du vil.'),
        findsOneWidget,
      );
    });
  });
}

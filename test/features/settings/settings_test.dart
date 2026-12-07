import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/settings/routes.dart';
import 'package:priota/features/settings/settings_api.dart';

import 'harness.dart';

Map<String, dynamic> sessionJson(
  int id, {
  bool current = false,
  String? agent,
}) => {
  'id': id,
  'createdAt': '2026-11-01T10:00:00.000Z',
  'lastSeenAt': '2026-12-01T10:00:00.000Z',
  'expiresAt': '2027-01-01T10:00:00.000Z',
  'userAgent': agent,
  'ipAddress': '10.0.0.$id',
  'isCurrent': current,
  'can': {'revoke': !current},
};

final previewJson = {
  'posts': 4,
  'messages': 9,
  'documents': 1,
  'events': 2,
  'soleAdminGroups': <Object>[],
  'lastSiteAdmin': false,
};

/// A fake Theta for the account pages.
FakeTheta accountTheta({
  Map<String, dynamic>? me,
  Map<String, dynamic>? preview,
  bool patchFails = false,
}) => FakeTheta((req, path) {
  switch ((req.method, path)) {
    case ('GET', '/sessions'):
      return ok([
        sessionJson(1, current: true, agent: 'Priota/0.1'),
        sessionJson(2, agent: 'Firefox på Linux'),
      ], page: pageInfo());
    case ('DELETE', '/sessions/2'):
      return jsonResponse(null, 204);
    case ('GET', '/me/connected-apps'):
      return apiError('notFound', 'Ikke fundet', 404);
    case ('PATCH', '/me'):
      if (patchFails) return apiError('internal', 'Fejl', 500);
      return ok({...meJson(), ...FakeTheta.body(req)});
    case ('POST', '/me/password'):
      final body = FakeTheta.body(req);
      if (body['currentPassword'] != 'gammel-kode') {
        return apiError('validationFailed', 'Forkert adgangskode');
      }
      return jsonResponse(null, 204);
    case ('GET', '/me/deletion-preview'):
      return ok(preview ?? previewJson);
    case ('DELETE', '/me'):
      return jsonResponse(null, 204);
    case ('DELETE', '/sessions/current'):
      return jsonResponse(null, 204);
    case ('PUT', '/me/experiments/news'):
      return jsonResponse(null, 204);
  }
  return null;
}, me: me);

void main() {
  setUpHarness();

  group('SettingsApi', () {
    test('updateMe patches only the given fields', () async {
      final theta = accountTheta();
      final me = await theta.api().updateMe({'theme': 'dark'});
      final req = theta.last('/me', 'PATCH');
      expect(FakeTheta.body(req), {'theme': 'dark'});
      expect(me.theme, 'dark');
    });

    test('sessions and revokeSession', () async {
      final theta = accountTheta();
      final api = theta.api();
      final page = await api.sessions();
      expect(page.items, hasLength(2));
      expect(page.items.first.isCurrent, isTrue);
      expect(page.items.first.canRevoke, isFalse);
      expect(page.items.last.userAgent, 'Firefox på Linux');
      expect(page.items.last.canRevoke, isTrue);
      expect(theta.last('/sessions').url.queryParameters['limit'], '50');
      await api.revokeSession(2);
      expect(theta.calls('/sessions/2', 'DELETE'), hasLength(1));
    });

    test('password, e-mail, code, deletion and experiment calls', () async {
      final log = <String>[];
      final theta = FakeTheta((req, path) {
        log.add('${req.method} $path ${req.body}');
        if (path == '/me/email-change/confirm') return ok(meJson());
        if (path == '/me/deletion-preview') return ok(previewJson);
        return jsonResponse(null, req.method == 'POST' ? 202 : 204);
      });
      final api = theta.api();
      await api.changePassword(emailCode: '123456', newPassword: 'abcdefghij');
      await api.requestAccountCode();
      await api.requestEmailChange('ny@example.org', currentPassword: 'pw');
      final me = await api.confirmEmailChange('999');
      final preview = await api.deletionPreview();
      await api.deleteAccount(currentPassword: 'pw');
      await api.setExperiment('news', true);
      expect(log, [
        'POST /me/password {"emailCode":"123456","newPassword":"abcdefghij"}',
        'POST /me/account-code {}',
        'POST /me/email-change {"email":"ny@example.org","currentPassword":"pw"}',
        'POST /me/email-change/confirm {"code":"999"}',
        'GET /me/deletion-preview ',
        'DELETE /me {"currentPassword":"pw"}',
        'PUT /me/experiments/news {"enabled":true}',
      ]);
      expect(me.email, 'test@example.org');
      expect(preview.posts, 4);
      expect(preview.blocked, isFalse);
    });
  });

  group('settings index', () {
    testWidgets('narrow: the menu, without the hidden pages', (tester) async {
      await pumpRoutes(
        tester,
        accountTheta(),
        routes: settingsRoutes,
        location: '/indstillinger',
        size: const Size(400, 800),
      );
      expect(find.text('Indstillinger'), findsOneWidget);
      expect(find.text('Konto'), findsOneWidget);
      expect(find.text('Udseende'), findsOneWidget);
      expect(find.text('Privatliv'), findsOneWidget);
      // No experiment granted; connected apps answer 404.
      expect(find.text('Eksperimentelt'), findsNothing);
      expect(find.text('Forbundne apps'), findsNothing);

      await tester.tap(find.text('Udseende'));
      await tester.pumpAndSettle();
      expect(find.text('Tema'), findsOneWidget);
    });

    testWidgets('wide: Konto with the menu beside it', (tester) async {
      await pumpRoutes(
        tester,
        accountTheta(
          me: meJson(
            extra: {
              'experiments': ['news'],
            },
          ),
        ),
        routes: settingsRoutes,
        location: '/indstillinger',
        size: const Size(1200, 900),
      );
      expect(find.text('Indstillinger · Konto'), findsOneWidget);
      expect(find.text('Profiloplysninger'), findsOneWidget);
      expect(find.text('Eksperimentelt'), findsOneWidget);
    });
  });

  group('account page', () {
    testWidgets('shows the account and the signed-in devices', (tester) async {
      final theta = accountTheta();
      await pumpRoutes(
        tester,
        theta,
        routes: settingsRoutes,
        location: '/indstillinger/konto',
        size: const Size(500, 1400),
      );
      expect(find.text('1'), findsOneWidget); // user id
      expect(find.text('Test Testesen'), findsOneWidget);
      expect(find.text('test@example.org'), findsOneWidget);
      expect(find.text('Priota/0.1'), findsOneWidget);
      expect(find.text('Firefox på Linux'), findsOneWidget);
      expect(find.textContaining('Denne enhed'), findsOneWidget);

      // Only the other device can be signed out from here.
      final signOut = find.widgetWithText(TextButton, 'Log ud');
      expect(signOut, findsOneWidget);
      await tester.tap(signOut);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Log ud'));
      await tester.pumpAndSettle();
      expect(theta.calls('/sessions/2', 'DELETE'), hasLength(1));
      expect(find.text('Firefox på Linux'), findsNothing);
    });

    testWidgets('change password: wrong current password, then right', (
      tester,
    ) async {
      final theta = accountTheta();
      await pumpRoutes(
        tester,
        theta,
        routes: settingsRoutes,
        location: '/indstillinger/konto',
        size: const Size(500, 1400),
      );
      await tester.tap(find.widgetWithText(OutlinedButton, 'Skift').last);
      await tester.pumpAndSettle();
      expect(find.text('Nuværende adgangskode'), findsOneWidget);

      final fields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.at(0), 'forkert');
      await tester.enterText(fields.at(1), 'helt-ny-kode');
      await tester.enterText(fields.at(2), 'helt-ny-kode');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Skift adgangskode'));
      await tester.pumpAndSettle();
      expect(
        find.text('Tjek din nuværende adgangskode og prøv igen.'),
        findsOneWidget,
      );

      await tester.enterText(fields.at(0), 'gammel-kode');
      await tester.enterText(fields.at(1), 'helt-ny-kode');
      await tester.enterText(fields.at(2), 'helt-ny-kode');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Skift adgangskode'));
      await tester.pumpAndSettle();
      expect(FakeTheta.body(theta.last('/me/password', 'POST')), {
        'currentPassword': 'gammel-kode',
        'newPassword': 'helt-ny-kode',
      });
      expect(
        find.text(
          'Adgangskoden er ændret. Du er logget ud på alle andre enheder.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('delete account: preview, password, signed out', (
      tester,
    ) async {
      final theta = accountTheta();
      final auth = await pumpRoutes(
        tester,
        theta,
        routes: settingsRoutes,
        location: '/indstillinger/konto',
        size: const Size(500, 1400),
      );
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Slet konto'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Slet konto'));
      await tester.pumpAndSettle();
      expect(
        find.text('Din konto slettes med det samme. Det kan ikke fortrydes.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'pw',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Slet min konto'));
      // Signed out, the page waits for the app's router to leave (a spinner).
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(FakeTheta.body(theta.last('/me', 'DELETE')), {
        'currentPassword': 'pw',
      });
      expect(auth.status, AuthStatus.loggedOut);
    });

    testWidgets('delete account is refused for a sole admin', (tester) async {
      final theta = accountTheta(
        preview: {
          ...previewJson,
          'soleAdminGroups': [
            {'id': 7, 'name': 'Naboerne', 'slug': 'naboer'},
          ],
        },
      );
      await pumpRoutes(
        tester,
        theta,
        routes: settingsRoutes,
        location: '/indstillinger/konto',
        size: const Size(500, 1400),
      );
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Slet konto'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Slet konto'));
      await tester.pumpAndSettle();
      expect(find.text('Du kan ikke slette din konto endnu.'), findsOneWidget);
      expect(find.text('Naboerne'), findsOneWidget);
      expect(find.text('Slet min konto'), findsNothing);
    });
  });

  group('appearance page', () {
    testWidgets('a choice is written to the account', (tester) async {
      final theta = accountTheta();
      await pumpRoutes(
        tester,
        theta,
        routes: settingsRoutes,
        location: '/indstillinger/udseende',
        size: const Size(500, 1600),
      );
      await tester.tap(find.text('Mørk'));
      await tester.pumpAndSettle();
      expect(FakeTheta.body(theta.last('/me', 'PATCH')), {'theme': 'dark'});
      final dark = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Mørk'),
      );
      expect(dark.selected, isTrue);

      await tester.tap(find.text('Større'));
      await tester.pumpAndSettle();
      expect(FakeTheta.body(theta.last('/me', 'PATCH')), {
        'textSize': 'larger',
      });

      await tester.tap(find.text('Ekstra tydelig tekst'));
      await tester.pumpAndSettle();
      expect(FakeTheta.body(theta.last('/me', 'PATCH')), {'boldText': true});
    });

    testWidgets('a failed write is put back and said', (tester) async {
      final theta = accountTheta(patchFails: true);
      await pumpRoutes(
        tester,
        theta,
        routes: settingsRoutes,
        location: '/indstillinger/udseende',
        size: const Size(500, 1600),
      );
      await tester.tap(find.text('Høj kontrast'));
      await tester.pumpAndSettle();
      expect(find.text('Noget gik galt. Prøv igen.'), findsOneWidget);
      final tile = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, 'Høj kontrast'),
      );
      expect(tile.value, isFalse);
    });

    testWidgets('language: switches the app and writes the account', (
      tester,
    ) async {
      final theta = accountTheta();
      await pumpRoutes(
        tester,
        theta,
        routes: settingsRoutes,
        location: '/indstillinger/udseende',
        size: const Size(500, 1600),
      );
      await tester.ensureVisible(find.text('English'));
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(FakeTheta.body(theta.last('/me', 'PATCH')), {'locale': 'en'});
      expect(find.text('Theme'), findsOneWidget);
    });
  });

  group('experimental page', () {
    testWidgets('a granted experiment is switched on', (tester) async {
      final theta = accountTheta(
        me: meJson(
          extra: {
            'experiments': ['news'],
            'enabledExperiments': <String>[],
          },
        ),
      );
      await pumpRoutes(
        tester,
        theta,
        routes: settingsRoutes,
        location: '/indstillinger/eksperimentelt',
        size: const Size(500, 1000),
      );
      expect(find.text('Nyheder'), findsOneWidget);
      expect(find.text('Opkald'), findsNothing);
      await tester.tap(find.text('Slå Nyheder til'));
      await tester.pumpAndSettle();
      expect(FakeTheta.body(theta.last('/me/experiments/news', 'PUT')), {
        'enabled': true,
      });
    });

    testWidgets('nothing granted says so', (tester) async {
      await pumpRoutes(
        tester,
        accountTheta(),
        routes: settingsRoutes,
        location: '/indstillinger/eksperimentelt',
        size: const Size(500, 1000),
      );
      expect(
        find.text('Der er ingen eksperimentelle funktioner lige nu.'),
        findsOneWidget,
      );
    });
  });
}

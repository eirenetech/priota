import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/features/settings/email_preferences_screen.dart';
import 'package:priota/features/settings/notification_settings_api.dart';

import 'harness.dart';

Map<String, dynamic> emailPrefsJson() => {
  'emailActivity': true,
  'emailReactions': false,
  'emailMentions': true,
  'emailGroups': true,
  'emailEvents': true,
  'emailModeration': true,
  'emailMessages': true,
  'emailPosts': false,
  'emailInvites': true,
  'emailNews': false,
  'dailyDigest': true,
};

FakeTheta emailTheta({bool badLink = false, bool failPatch = false}) {
  var current = emailPrefsJson();
  return FakeTheta((req, path) {
    if (!path.startsWith('/email-preferences/')) return null;
    if (badLink) return apiError('notFound', 'Ikke fundet', 404);
    if (path.endsWith('/unsubscribe')) {
      current = {for (final k in current.keys) k: false};
      return ok(current);
    }
    if (req.method == 'PATCH') {
      if (failPatch) return apiError('internal', 'Fejl', 500);
      current = {...current, ...FakeTheta.body(req)};
      return ok(current);
    }
    return ok(current);
  });
}

Future<void> pumpEmail(WidgetTester tester, FakeTheta theta) => pumpRoutes(
  tester,
  theta,
  routes: [
    GoRoute(
      path: '/email-indstillinger/:token',
      builder: (c, s) =>
          EmailPreferencesScreen(token: s.pathParameters['token']!),
    ),
  ],
  location: '/email-indstillinger/tok-abc',
  signedIn: false,
  size: const Size(800, 2000),
);

void main() {
  setUpHarness();

  group('API', () {
    test('GET, PATCH and unsubscribe with the token in the path', () async {
      final theta = emailTheta();
      final api = theta.api()..token = null;
      final prefs = await api.emailPreferences('tok-abc');
      expect(prefs.flag('emailActivity'), isTrue);
      expect(prefs.flag('emailNews'), isFalse);

      final next = await api.updateEmailPreferences('tok-abc', {
        'emailActivity': false,
      });
      final req = theta.last('/email-preferences/tok-abc', 'PATCH');
      expect(FakeTheta.body(req), {'emailActivity': false});
      expect(req.headers['Authorization'], isNull);
      expect(next.flag('emailActivity'), isFalse);

      final off = await api.unsubscribeAllEmails('tok-abc');
      expect(
        theta.calls('/email-preferences/tok-abc/unsubscribe', 'POST'),
        hasLength(1),
      );
      expect(off.flag('dailyDigest'), isFalse);
    });
  });

  group('page, signed out', () {
    testWidgets('shows the e-mail switches and writes one', (tester) async {
      final theta = emailTheta();
      await pumpEmail(tester, theta);

      expect(find.text('Email-notifikationer'), findsOneWidget);
      expect(find.text('Aktivitet på dine opslag'), findsOneWidget);
      expect(find.text('Daglig opsummering'), findsOneWidget);
      expect(
        find.text('Login-koder og andre mails om din konto sender vi stadig.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Reaktioner'));
      await tester.pumpAndSettle();
      final req = theta.last('/email-preferences/tok-abc', 'PATCH');
      expect(FakeTheta.body(req), {'emailReactions': true});
      expect(req.headers['Authorization'], isNull);
    });

    testWidgets('news can be turned off here, not on', (tester) async {
      await pumpEmail(tester, emailTheta());
      final news = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, 'Nyheder om Theta på email'),
      );
      expect(news.value, isFalse);
      expect(news.onChanged, isNull);
    });

    testWidgets('turn off all e-mails', (tester) async {
      await pumpEmail(tester, emailTheta());
      await tester.tap(find.text('Slå alle emails fra'));
      await tester.pumpAndSettle();
      expect(find.text('Alle emails er slået fra.'), findsOneWidget);
    });

    testWidgets('a failed write is put back and said', (tester) async {
      await pumpEmail(tester, emailTheta(failPatch: true));
      await tester.tap(find.text('Reaktioner'));
      await tester.pumpAndSettle();
      expect(find.text('Noget gik galt. Prøv igen.'), findsOneWidget);
      final row = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, 'Reaktioner'),
      );
      expect(row.value, isFalse);
    });

    testWidgets('a dead link says so and offers sign-in', (tester) async {
      await pumpEmail(tester, emailTheta(badLink: true));
      expect(
        find.text(
          'Linket virker ikke længere. Log ind for at ændre dine indstillinger.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Log ind'));
      await tester.pumpAndSettle();
      expect(
        find.text('pushed:/login?next=/indstillinger/notifikationer'),
        findsOneWidget,
      );
    });
  });
}

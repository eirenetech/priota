import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/locale_controller.dart';
import 'package:priota/features/auth/widgets.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'harness.dart';

const t = AuthMessages.da;

Finder field(String label) => find.widgetWithText(TextField, label);
Finder button(String label) => find.widgetWithText(FilledButton, label);

void main() {
  setUpAccountTests();

  group('/login', () {
    testWidgets('a wrong password is said; the right one goes to ?next=', (
      tester,
    ) async {
      final theta = FakeTheta({
        'POST /sessions': (req) => fieldOf(req, 'password') == 'rigtig-kode'
            ? ok(sessionJson(token: 'tok-pw'), 201)
            : refuse('invalidCredentials', 401),
      });
      final auth = await makeAuth(theta);
      final router = await pumpAt(tester, auth, '/login?next=/grupper/naboer');

      expect(find.text(t.signInHeading), findsOneWidget);
      await tester.enterText(field(t.email), 'test@example.org');
      await tester.enterText(field(t.password), 'forkert');
      await tester.tap(button(t.signIn));
      await tester.pumpAndSettle();
      expect(find.text(t.invalidCredentials), findsOneWidget);
      expect(auth.status, AuthStatus.loggedOut);

      await tester.enterText(field(t.password), 'rigtig-kode');
      await tester.tap(button(t.signIn));
      await tester.pumpAndSettle();
      expect(auth.status, AuthStatus.loggedIn);
      expect(auth.api.token, 'tok-pw');
      expect(locationOf(router), '/grupper/naboer');
    });

    testWidgets('a one-time code: mailed, typed, signed in', (tester) async {
      final theta = FakeTheta({
        'POST /login-codes': (_) => ok(null, 202),
        'POST /login-codes/redeem': (req) => fieldOf(req, 'code') == '123456'
            ? ok(sessionJson(token: 'tok-code'))
            : refuse('invalidCredentials', 401),
      });
      final auth = await makeAuth(theta);
      final router = await pumpAt(tester, auth, '/login');

      // No address yet: the step that asks for it.
      await tester.tap(find.widgetWithText(TextButton, t.sendCode));
      await tester.pumpAndSettle();
      expect(find.text(t.askCodeIntro), findsOneWidget);
      await tester.enterText(field(t.email), 'test@example.org');
      await tester.tap(button(t.sendCodeButton));
      await tester.pumpAndSettle();
      expect(theta.bodyOf('POST', '/login-codes'), {
        'email': 'test@example.org',
      });
      expect(find.text(t.checkEmail), findsOneWidget);

      await tester.enterText(field(t.enterCode), '000000');
      await tester.tap(button(t.continueWithCode));
      await tester.pumpAndSettle();
      expect(find.text(t.codeInvalid), findsOneWidget);

      // Letters are dropped: only the digits are the code.
      await tester.enterText(field(t.enterCode), '12 34 56');
      await tester.tap(button(t.continueWithCode));
      await tester.pumpAndSettle();
      expect(theta.bodyOf('POST', '/login-codes/redeem'), {
        'email': 'test@example.org',
        'code': '123456',
      });
      expect(auth.status, AuthStatus.loggedIn);
      expect(auth.api.token, 'tok-code');
      expect(locationOf(router), '/feed');
    });

    testWidgets('a rate limit is named', (tester) async {
      final theta = FakeTheta({
        'POST /login-codes': (_) => refuse('rateLimited', 429),
      });
      final auth = await makeAuth(theta);
      await pumpAt(tester, auth, '/login');
      await tester.enterText(field(t.email), 'test@example.org');
      await tester.tap(find.widgetWithText(TextButton, t.sendCode));
      await tester.pumpAndSettle();
      expect(find.text(t.rateLimited), findsOneWidget);
    });

    testWidgets('the language question on first start sets the language', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final auth = await makeAuth(FakeTheta({}));
      final locale = LocaleController(auth);
      await locale.load();
      expect(locale.answered, false);
      await tester.pumpWidget(
        AppScope(
          auth: auth,
          child: LocaleScope(
            controller: locale,
            child: ListenableBuilder(
              listenable: locale,
              builder: (context, _) => MaterialApp(
                locale: locale.locale.locale,
                supportedLocales: supportedLocales,
                localizationsDelegates: localizationsDelegates,
                home: const AuthPage(
                  askLanguage: true,
                  children: [Text('side')],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kalaallisut'), findsOneWidget);
      await tester.tap(find.widgetWithText(OutlinedButton, 'English'));
      await tester.pumpAndSettle();
      expect(locale.locale, AppLocale.en);
      expect(locale.answered, true);
      expect(find.text('Kalaallisut'), findsNothing);
    });
  });

  group('/login/opret-konto', () {
    testWidgets('open sign-up: the form, the code, signed in', (tester) async {
      final theta = FakeTheta({
        'POST /signup-requests': (_) => ok({'request': 'key-1'}, 202),
        'POST /signup-requests/redeem-code': (_) =>
            ok(sessionJson(token: 'tok-signup')),
      });
      final auth = await makeAuth(theta);
      final router = await pumpAt(tester, auth, '/login/opret-konto');

      await tester.enterText(field(t.firstNames), 'Ane');
      await tester.enterText(field(t.lastNames), 'Berg');
      await tester.enterText(field(t.email), 'ane@example.org');
      await tester.enterText(field(t.newPasswordLabel), 'kort');
      await tester.tap(button(t.continueWithCode));
      await tester.pumpAndSettle();
      expect(find.text(t.passwordTooShort), findsOneWidget);
      expect(theta.called('POST', '/signup-requests'), false);

      await tester.enterText(field(t.newPasswordLabel), 'lang-nok-kode');
      await tester.tap(button(t.continueWithCode));
      await tester.pumpAndSettle();
      expect(theta.bodyOf('POST', '/signup-requests')['firstName'], 'Ane');
      expect(find.text(t.checkEmail), findsOneWidget);

      await tester.enterText(field(t.enterCode), '654321');
      await tester.tap(button(t.continueWithCode));
      await tester.pumpAndSettle();
      expect(theta.bodyOf('POST', '/signup-requests/redeem-code'), {
        'email': 'ane@example.org',
        'code': '654321',
        'request': 'key-1',
      });
      expect(auth.status, AuthStatus.loggedIn);
      expect(locationOf(router), '/feed');
    });

    testWidgets('from an open link, the group is joined after', (tester) async {
      final theta = FakeTheta({
        'POST /signup-requests': (_) => ok({'request': 'k'}, 202),
        'POST /signup-requests/redeem-code': (_) => ok(sessionJson()),
        'POST /invite-links/token/lnk/join': (_) => ok({
          'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
          'alsoJoined': [],
        }),
      });
      final auth = await makeAuth(theta);
      final router = await pumpAt(tester, auth, '/login/opret-konto?link=lnk');
      await tester.enterText(field(t.firstNames), 'Ane');
      await tester.enterText(field(t.lastNames), 'Berg');
      await tester.enterText(field(t.email), 'ane@example.org');
      await tester.enterText(field(t.newPasswordLabel), 'lang-nok-kode');
      await tester.tap(button(t.continueWithCode));
      await tester.pumpAndSettle();
      await tester.enterText(field(t.enterCode), '654321');
      await tester.tap(button(t.continueWithCode));
      await tester.pumpAndSettle();
      expect(theta.called('POST', '/invite-links/token/lnk/join'), true);
      expect(locationOf(router), '/grupper/naboer');
    });

    testWidgets('with an invitation: the address is the invitation\'s', (
      tester,
    ) async {
      final theta = FakeTheta({
        'GET /invites/token/inv': (_) => ok(inviteJson()),
        'POST /registrations': (_) => ok({
          'user': {'id': 5, 'name': 'Ane Berg', 'avatar': avatar},
          'session': null,
          'requiresActivation': true,
        }, 201),
        'GET /meta': (_) => ok({
          'verification': {'requiredFrom': null, 'enforced': false},
        }),
      });
      final auth = await makeAuth(theta);
      await pumpAt(tester, auth, '/login/opret-konto?invite=inv');
      final email = tester.widget<TextField>(field(t.email));
      expect(email.controller!.text, 'ane@example.org');
      expect(email.readOnly, true);

      await tester.enterText(field(t.firstNames), 'Ane');
      await tester.enterText(field(t.lastNames), 'Berg');
      await tester.enterText(field(t.newPasswordLabel), 'lang-nok-kode');
      await tester.tap(button(t.createAccount));
      await tester.pumpAndSettle();
      expect(theta.bodyOf('POST', '/registrations'), {
        'firstName': 'Ane',
        'lastName': 'Berg',
        'email': 'ane@example.org',
        'password': 'lang-nok-kode',
        'inviteToken': 'inv',
      });
      expect(find.text(t.checkEmail), findsOneWidget);
      expect(find.text(t.verifyIdentity), findsOneWidget);
    });

    testWidgets('an invalid invitation says so', (tester) async {
      final theta = FakeTheta({
        'GET /invites/token/bad': (_) => refuse('gone', 410),
      });
      final auth = await makeAuth(theta);
      await pumpAt(tester, auth, '/login/opret-konto?invite=bad');
      expect(find.text(t.invalidInviteHeading), findsOneWidget);
    });
  });

  group('links from mails', () {
    testWidgets('/u/activate-account activates and signs in', (tester) async {
      final theta = FakeTheta({
        'POST /registrations/activate': (_) => ok(sessionJson()),
      });
      final auth = await makeAuth(theta);
      final router = await pumpAt(tester, auth, '/u/activate-account/act-1');
      expect(theta.bodyOf('POST', '/registrations/activate'), {
        'token': 'act-1',
      });
      expect(auth.status, AuthStatus.loggedIn);
      expect(locationOf(router), '/feed');
    });

    testWidgets('/u/activate-account: a spent link is one sentence', (
      tester,
    ) async {
      final theta = FakeTheta({
        'POST /registrations/activate': (_) => refuse('gone', 410),
      });
      final auth = await makeAuth(theta);
      await pumpAt(tester, auth, '/u/activate-account/act-1');
      expect(find.text(t.activationFailed), findsOneWidget);
      expect(find.text(t.linkGone), findsOneWidget);
    });

    testWidgets('/u/password-reset checks, redeems and signs in', (
      tester,
    ) async {
      final theta = FakeTheta({
        'POST /password-resets/redeem': (_) => ok(sessionJson()),
      });
      final auth = await makeAuth(theta);
      await pumpAt(tester, auth, '/u/password-reset/rst');
      await tester.enterText(field(t.newPassword), 'lang-nok-kode');
      await tester.enterText(field(t.confirmPassword), 'en-anden-kode');
      await tester.tap(button(t.resetPasswordHeading));
      await tester.pumpAndSettle();
      expect(find.text(t.passwordsDiffer), findsOneWidget);
      await tester.enterText(field(t.confirmPassword), 'lang-nok-kode');
      await tester.tap(button(t.resetPasswordHeading));
      await tester.pumpAndSettle();
      expect(auth.status, AuthStatus.loggedIn);
      expect(find.text(t.passwordChanged), findsOneWidget);
    });

    testWidgets('/login/opret-konto/:token: an expired link offers a new one', (
      tester,
    ) async {
      final theta = FakeTheta({
        'POST /registrations/activation-status': (_) =>
            ok({'status': 'expired'}),
        'POST /registrations/activation-resend': (_) => ok(null, 202),
      });
      final auth = await makeAuth(theta);
      await pumpAt(tester, auth, '/login/opret-konto/act?next=/invitationer/x');
      expect(find.text(t.linkExpiredTitle), findsOneWidget);
      await tester.tap(button(t.sendNewLink));
      await tester.pumpAndSettle();
      expect(theta.bodyOf('POST', '/registrations/activation-resend'), {
        'token': 'act',
        'next': '/invitationer/x',
      });
      expect(find.text(t.newLinkSent), findsOneWidget);
    });

    testWidgets('/login/forgot-password always says "if there is an account"', (
      tester,
    ) async {
      final theta = FakeTheta({'POST /password-resets': (_) => ok(null, 202)});
      final auth = await makeAuth(theta);
      await pumpAt(tester, auth, '/login/forgot-password');
      await tester.enterText(field(t.email), 'x@example.org');
      await tester.tap(button(t.sendResetLink));
      await tester.pumpAndSettle();
      expect(find.text(t.resetSent), findsOneWidget);
    });

    testWidgets('/login/link/:token is retired', (tester) async {
      final auth = await makeAuth(FakeTheta({}));
      await pumpAt(tester, auth, '/login/link/old');
      expect(find.text(t.linkRetiredTitle), findsOneWidget);
    });
  });
}

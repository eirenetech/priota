import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/auth/auth_api.dart';
import 'package:priota/features/auth/session.dart';

import 'harness.dart';

void main() {
  setUpAccountTests();

  ApiClient apiOn(FakeTheta theta) => ApiClient(httpClient: theta.client);

  test('login codes: request and redeem', () async {
    final theta = FakeTheta({
      'POST /login-codes': (_) => ok(null, 202),
      'POST /login-codes/redeem': (_) => ok(sessionJson()),
    });
    final api = apiOn(theta);
    await api.requestLoginCode('a@b.dk');
    expect(theta.bodyOf('POST', '/login-codes'), {'email': 'a@b.dk'});
    final session = await api.redeemLoginCode('a@b.dk', '123456');
    expect(theta.bodyOf('POST', '/login-codes/redeem'), {
      'email': 'a@b.dk',
      'code': '123456',
    });
    expect(session['token'], 'tok-new');
  });

  test('a wrong code is invalidCredentials', () async {
    final theta = FakeTheta({
      'POST /login-codes/redeem': (_) => refuse('invalidCredentials', 401),
    });
    expect(
      () => apiOn(theta).redeemLoginCode('a@b.dk', '000000'),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', 'invalidCredentials'),
      ),
    );
  });

  test('password reset: request and redeem', () async {
    final theta = FakeTheta({
      'POST /password-resets': (_) => ok(null, 202),
      'POST /password-resets/redeem': (_) => ok(sessionJson()),
    });
    final api = apiOn(theta);
    await api.requestPasswordReset('a@b.dk');
    expect(theta.bodyOf('POST', '/password-resets'), {'login': 'a@b.dk'});
    await api.redeemPasswordReset('tok', 'hemmeligtord');
    expect(theta.bodyOf('POST', '/password-resets/redeem'), {
      'token': 'tok',
      'password': 'hemmeligtord',
    });
  });

  test('open sign-up: request answers the key, the code redeems', () async {
    final theta = FakeTheta({
      'POST /signup-requests': (_) => ok({'request': 'key-1'}, 202),
      'POST /signup-requests/redeem-code': (_) => ok(sessionJson()),
    });
    final api = apiOn(theta);
    final key = await api.requestSignup(
      firstName: 'Ane',
      lastName: 'Berg',
      email: 'ane@b.dk',
      password: 'hemmeligtord',
    );
    expect(key, 'key-1');
    expect(theta.bodyOf('POST', '/signup-requests'), {
      'firstName': 'Ane',
      'lastName': 'Berg',
      'email': 'ane@b.dk',
      'password': 'hemmeligtord',
    });
    await api.redeemSignupCode('ane@b.dk', '111111', 'key-1');
    expect(theta.bodyOf('POST', '/signup-requests/redeem-code'), {
      'email': 'ane@b.dk',
      'code': '111111',
      'request': 'key-1',
    });
  });

  test(
    'registrations: with an invitation, activation and its status',
    () async {
      final theta = FakeTheta({
        'POST /registrations': (_) => ok({
          'user': {'id': 5, 'name': 'Ane', 'avatar': avatar},
          'session': null,
          'requiresActivation': true,
        }, 201),
        'POST /registrations/activate': (_) => ok(sessionJson()),
        'POST /registrations/activation-status': (_) =>
            ok({'status': 'expired'}),
        'POST /registrations/activation-resend': (_) => ok(null, 202),
      });
      final api = apiOn(theta);
      final r = await api.register(
        firstName: 'Ane',
        lastName: 'Berg',
        email: 'ane@b.dk',
        password: 'hemmeligtord',
        inviteToken: 'inv',
      );
      expect(r['requiresActivation'], true);
      expect(theta.bodyOf('POST', '/registrations')['inviteToken'], 'inv');

      await api.activateAccount('act');
      expect(theta.bodyOf('POST', '/registrations/activate'), {'token': 'act'});
      await api.activateAccount('act', password: 'hemmeligtord');
      expect(theta.bodyOf('POST', '/registrations/activate'), {
        'token': 'act',
        'password': 'hemmeligtord',
      });

      expect(await api.activationStatus('act'), ActivationLinkStatus.expired);
      await api.resendActivation('act', next: '/invitationer/x');
      expect(theta.bodyOf('POST', '/registrations/activation-resend'), {
        'token': 'act',
        'next': '/invitationer/x',
      });
    },
  );

  test('event sign-up redeem parses the outcome', () async {
    final theta = FakeTheta({
      'POST /event-signups/redeem': (_) => ok({
        ...sessionJson(),
        'outcome': 'closed',
        'requestPending': false,
        'redirect': '/begivenheder/4',
      }),
    });
    final r = await apiOn(theta).redeemEventSignup('t');
    expect(r.outcome, 'closed');
    expect(r.redirect, '/begivenheder/4');
    expect(r.requestPending, false);
    expect(theta.bodyOf('POST', '/event-signups/redeem'), {'token': 't'});
  });

  test('adoptSession signs in, stores the token and re-reads /me', () async {
    final theta = FakeTheta({});
    final auth = await makeAuth(theta);
    expect(auth.status, AuthStatus.loggedOut);
    await adoptSession(auth, sessionJson(token: 'tok-code'));
    expect(auth.status, AuthStatus.loggedIn);
    expect(auth.api.token, 'tok-code');
    expect(auth.me?.email, 'test@example.org');
    expect(theta.log.last.headers['Authorization'], 'Bearer tok-code');

    // The same storage the controller reads at the next start.
    final again = AuthController(api: ApiClient(httpClient: theta.client));
    await again.bootstrap();
    expect(again.status, AuthStatus.loggedIn);
    expect(again.api.token, 'tok-code');
  });

  test('adoptSession refuses a session without a token', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final auth = await makeAuth(FakeTheta({}));
    expect(
      () => adoptSession(auth, {'user': meJson()}),
      throwsA(isA<ApiException>()),
    );
    expect(auth.status, AuthStatus.loggedOut);
  });

  test('safeRedirect keeps only a path on this site', () {
    expect(safeRedirect('/grupper/x?y=1'), '/grupper/x?y=1');
    expect(safeRedirect(null), '/feed');
    expect(safeRedirect('https://evil.example'), '/feed');
    expect(safeRedirect('//evil.example'), '/feed');
    expect(safeRedirect('/\\evil.example'), '/feed');
    expect(safeRedirect('/\t/evil.example'), '/feed');
  });

  test('signUpHref follows the invitation it came from', () {
    expect(signUpHref('/invitationer/link/abc'), '/login/opret-konto?link=abc');
    expect(
      signUpHref('/invitationer/samtale/abc'),
      '/login/opret-konto?samtale=abc',
    );
    expect(signUpHref('/invitationer/abc'), '/login/opret-konto?invite=abc');
    expect(signUpHref('/invitationer/personlig/abc'), '/login/opret-konto');
    expect(signUpHref('/feed'), '/login/opret-konto');
    expect(
      loginHref('/invitationer/x'),
      '/login/log-ind?next=%2Finvitationer%2Fx',
    );
  });
}

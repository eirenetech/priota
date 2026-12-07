import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';

/// `ActivationStatus.status`: what an activation link is before anybody
/// types a password. Spends nothing.
enum ActivationLinkStatus { usable, expired, spent }

/// `EventSignupSession`, less the session itself (adopted separately).
class EventSignupResult {
  EventSignupResult({
    required this.session,
    required this.outcome,
    required this.redirect,
    required this.requestPending,
  });

  factory EventSignupResult.fromJson(Json j) => EventSignupResult(
    session: j,
    outcome: j['outcome'] is String ? j['outcome'] as String : 'failed',
    redirect: j['redirect'] is String ? j['redirect'] as String : '/feed',
    requestPending: j['requestPending'] == true,
  );

  /// The whole `data`, for `adoptSession`.
  final Json session;

  /// `going`, `interested`, `closed` or `failed`.
  final String outcome;
  final String redirect;
  final bool requestPending;
}

Json _data(ApiResponse res) =>
    res.data is Json ? res.data as Json : const <String, dynamic>{};

/// Sign-in and sign-up calls (upstream `next-app/lib/api/session.ts`). The
/// ones that answer a session return its `data` (`AuthenticatedSession`),
/// for `adoptSession` in session.dart.
extension AccountAuthApi on ApiClient {
  /// `POST /login-codes`: always 202, whether or not the address has an
  /// account.
  Future<void> requestLoginCode(String email) =>
      post('/login-codes', body: {'email': email});

  /// `POST /login-codes/redeem`. A wrong, spent or expired code and an
  /// unknown address are one `401 invalidCredentials`.
  Future<Json> redeemLoginCode(String email, String code) async => _data(
    await post('/login-codes/redeem', body: {'email': email, 'code': code}),
  );

  /// `POST /password-resets`: always 202.
  Future<void> requestPasswordReset(String login) =>
      post('/password-resets', body: {'login': login});

  /// `POST /password-resets/redeem`: answers a signed-in session and revokes
  /// every other one. Unknown, spent and expired are one `410 gone`.
  Future<Json> redeemPasswordReset(String token, String password) async =>
      _data(
        await post(
          '/password-resets/redeem',
          body: {'token': token, 'password': password},
        ),
      );

  /// Open sign-up, step one (`POST /signup-requests`): mails a code; answers
  /// this client's key (`request`), which the code is spent with.
  Future<String> requestSignup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final res = await post(
      '/signup-requests',
      body: {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
      },
    );
    final request = _data(res)['request'];
    return request is String ? request : '';
  }

  /// Open sign-up, step two (`POST /signup-requests/redeem-code`).
  Future<Json> redeemSignupCode(
    String email,
    String code,
    String request,
  ) async => _data(
    await post(
      '/signup-requests/redeem-code',
      body: {'email': email, 'code': code, 'request': request},
    ),
  );

  /// Sign-up WITH an invitation (`POST /registrations`): `{user, session,
  /// requiresActivation}`.
  Future<Json> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? inviteToken,
  }) async => _data(
    await post(
      '/registrations',
      body: {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
        'inviteToken': ?inviteToken,
      },
    ),
  );

  /// `POST /registrations/activate`: activates and signs in. [password] is
  /// for an account made without one (an open-link sign-up).
  Future<Json> activateAccount(String token, {String? password}) async => _data(
    await post(
      '/registrations/activate',
      body: {'token': token, 'password': ?password},
    ),
  );

  /// `POST /registrations/activation-status`; `410 gone` for an unknown link.
  Future<ActivationLinkStatus> activationStatus(String token) async {
    final res = await post(
      '/registrations/activation-status',
      body: {'token': token},
    );
    return switch (_data(res)['status']) {
      'expired' => ActivationLinkStatus.expired,
      'spent' => ActivationLinkStatus.spent,
      _ => ActivationLinkStatus.usable,
    };
  }

  /// `POST /registrations/activation-resend`: a new link to where the old
  /// one went.
  Future<void> resendActivation(String token, {String? next}) => post(
    '/registrations/activation-resend',
    body: {'token': token, 'next': ?next},
  );

  /// `POST /event-signups/redeem`: activates or signs in, and answers the
  /// event. Sent only on a press (a mail scanner opens every link first).
  Future<EventSignupResult> redeemEventSignup(String token) async =>
      EventSignupResult.fromJson(
        _data(await post('/event-signups/redeem', body: {'token': token})),
      );
}

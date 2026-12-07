import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';

enum AuthStatus { loading, offline, loggedOut, loggedIn }

/// Owns the session: the bearer token in secure storage, the signed-in user,
/// and their unread badges.
class AuthController extends ChangeNotifier {
  AuthController({ApiClient? api, FlutterSecureStorage? storage})
    : api = api ?? ApiClient(),
      // The legacy macOS keychain needs no keychain-access-groups
      // entitlement, so the app runs unsigned and on other Macs.
      _storage =
          storage ??
          const FlutterSecureStorage(
            mOptions: MacOsOptions(usesDataProtectionKeychain: false),
          ) {
    this.api.onUnauthorized = _sessionEnded;
  }

  static const _tokenKey = 'theta_session_token';

  final ApiClient api;
  final FlutterSecureStorage _storage;

  AuthStatus status = AuthStatus.loading;
  Me? me;

  /// Set when the session ended on its own (expired or revoked elsewhere).
  String? notice;

  /// True when the token could not be saved (e.g. no keyring on Linux): the
  /// user is signed in now but will have to sign in again next launch.
  bool tokenNotSaved = false;

  Future<void> bootstrap() async {
    status = AuthStatus.loading;
    notifyListeners();
    String? token;
    try {
      token = await _storage.read(key: _tokenKey);
    } catch (_) {
      token = null;
    }
    if (token == null) {
      status = AuthStatus.loggedOut;
      notifyListeners();
      return;
    }
    api.token = token;
    try {
      final res = await api.get('/me');
      if (res.data is Json) {
        me = Me.fromJson(res.data as Json);
        status = AuthStatus.loggedIn;
      } else {
        await _clear();
      }
    } on ApiException catch (e) {
      if (e.isNetwork) {
        status = AuthStatus.offline;
      } else {
        await _clear();
      }
    }
    notifyListeners();
  }

  /// `POST /sessions` with e-mail (or username) and password.
  Future<void> login(String login, String password) async {
    final res = await api.post(
      '/sessions',
      body: {'login': login, 'password': password},
    );
    await adoptSession(res.data as Json);
  }

  /// Signs in with a session that another flow already started: a one-time
  /// code, a login link, an activation, a redeemed password reset or an
  /// invitation accepted by a new account. [data] is the `data` of the
  /// response: `{token, user, …}` as `POST /sessions` returns it.
  Future<void> adoptSession(Json data) async {
    final token = data['token'] as String?;
    final user = data['user'];
    if (token == null || user is! Json) {
      throw ApiException(
        0,
        'noToken',
        'Serveren sendte ikke et login-token tilbage.',
      );
    }
    try {
      await _storage.write(key: _tokenKey, value: token);
      tokenNotSaved = false;
    } catch (_) {
      tokenNotSaved = true;
    }
    api.token = token;
    me = Me.fromJson(user);
    notice = null;
    status = AuthStatus.loggedIn;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await api.delete('/sessions/current');
    } catch (_) {
      // Signing out locally matters more than telling the server.
    }
    await _clear();
    notifyListeners();
  }

  /// Re-reads `GET /me`, mainly for the unread badges.
  Future<void> refreshMe() async {
    if (status != AuthStatus.loggedIn) return;
    try {
      final res = await api.get('/me');
      if (res.data is Json) {
        me = Me.fromJson(res.data as Json);
        notifyListeners();
      }
    } on ApiException {
      // A 401 is handled by onUnauthorized; anything else can wait.
    }
  }

  void _sessionEnded() {
    if (status != AuthStatus.loggedIn) return;
    notice = 'Du er blevet logget ud. Log ind igen.';
    _clear().then((_) => notifyListeners());
  }

  Future<void> _clear() async {
    api.token = null;
    me = null;
    status = AuthStatus.loggedOut;
    try {
      await _storage.delete(key: _tokenKey);
    } catch (_) {}
  }
}

/// Makes the [AuthController] (and through it the [ApiClient]) available to
/// the widget tree, rebuilding dependents when it notifies.
class AppScope extends InheritedNotifier<AuthController> {
  const AppScope({
    super.key,
    required AuthController auth,
    required super.child,
  }) : super(notifier: auth);

  static AuthController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Without subscribing to changes; for use in callbacks and initState.
  static AuthController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static ApiClient api(BuildContext context) => read(context).api;
}

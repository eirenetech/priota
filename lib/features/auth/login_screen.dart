import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/config.dart';
import 'package:priota/features/auth/auth_api.dart';
import 'package:priota/features/auth/session.dart';
import 'package:priota/features/auth/widgets.dart';
import 'package:priota/l10n/app/account.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/l10n/theta/c_account_code.dart';
import 'package:priota/theme/skin.dart';

/// A code mailed less than this long ago is shown again, not sent again
/// (upstream `lib/codeStillGood.ts`: under the server's 15 minutes).
const codeReuse = Duration(minutes: 14);

/// What a code was mailed for and when.
class SentCode {
  SentCode(this.key, this.at);
  final String key;
  final DateTime at;

  bool stillGood(String forKey, [DateTime? now]) =>
      key == forKey && (now ?? DateTime.now()).difference(at) < codeReuse;
}

/// The key for a login code: the address as the server reads it.
String loginCodeKey(String email) => email.trim().toLowerCase();

/// `/login` and `/login/log-ind`: e-mail and password, or a one-time code
/// by mail (upstream `app/login/page.tsx`, `log-ind/page.tsx` and
/// `components/LoginCard.tsx`).
///
/// `/login` is where a signed-out app opens; `/login/log-ind?next=` is "Log
/// ind" from a page, with a way back to it. Both land on `?next=` (or the
/// web's `?redirect=`) once signed in.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.next, this.fromPage = false});

  /// Where to land: a safe same-site path, or null for the feed.
  final String? next;

  /// `/login/log-ind`: a back button to [next], and "Opret konto" is the
  /// page's own sign-up (an invitation's, when it was one).
  final bool fromPage;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

enum LoginStep { start, askCode, sent }

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  LoginStep _step = LoginStep.start;
  final List<LoginStep> _history = [];
  String? _error;
  bool _loading = false;
  bool _sendingCode = false;
  bool _sentAgain = false;
  SentCode? _lastCode;

  String get _to => widget.next ?? '/feed';

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  void _goTo(LoginStep next) {
    if (next != _step) _history.add(_step);
    setState(() {
      _step = next;
      _error = null;
      _sentAgain = false;
    });
  }

  void _back() {
    if (_history.isEmpty) return;
    setState(() {
      _step = _history.removeLast();
      _error = null;
      _sentAgain = false;
    });
  }

  Future<void> _submitPassword() async {
    if (_loading) return;
    final t = AuthMessages.of(context);
    final auth = AppScope.read(context);
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      await auth.login(_email.text.trim(), _password.text);
      if (mounted) goAfterSignIn(context, _to);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        // One answer for a wrong password and an unknown address, on purpose.
        _error = switch (e.code) {
          'invalidCredentials' => t.invalidCredentials,
          'rateLimited' => t.rateLimited,
          _ => t.somethingWentWrong,
        };
      });
    }
  }

  /// Mail the code. Always 202: nothing says whether the address has an
  /// account.
  Future<void> _sendCode({bool again = false}) async {
    final t = AuthMessages.of(context);
    final email = _email.text.trim();
    if (_step == LoginStep.start && email.isEmpty) {
      _goTo(LoginStep.askCode);
      return;
    }
    if (email.isEmpty) return;
    final key = loginCodeKey(email);
    if (!again && (_lastCode?.stillGood(key) ?? false)) {
      _code.clear();
      _goTo(LoginStep.sent);
      return;
    }
    final api = AppScope.api(context);
    setState(() {
      _error = null;
      _loading = true;
      _sendingCode = true;
    });
    try {
      await api.requestLoginCode(email);
      _lastCode = SentCode(key, DateTime.now());
      if (!mounted) return;
      _code.clear();
      if (_step != LoginStep.sent) _goTo(LoginStep.sent);
      setState(() => _sentAgain = again);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = e.code == 'rateLimited'
            ? t.rateLimited
            : t.somethingWentWrong,
      );
    }
    if (mounted) {
      setState(() {
        _sendingCode = false;
        _loading = false;
      });
    }
  }

  Future<void> _submitCode() async {
    if (_loading) return;
    final t = AuthMessages.of(context);
    final auth = AppScope.read(context);
    setState(() {
      _error = null;
      _sentAgain = false;
      _loading = true;
    });
    try {
      final session = await auth.api.redeemLoginCode(
        _email.text.trim(),
        _code.text,
      );
      await adoptSession(auth, session);
      if (mounted) goAfterSignIn(context, _to);
    } on ApiException catch (e) {
      if (!mounted) return;
      // The code may be spent, so Back and on mails a new one.
      if (e.code == 'invalidCredentials') _lastCode = null;
      setState(() {
        _loading = false;
        _error = switch (e.code) {
          'invalidCredentials' => t.codeInvalid,
          'rateLimited' => t.rateLimited,
          _ => t.somethingWentWrong,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AuthMessages.of(context);
    final back = _step != LoginStep.start
        ? null
        : widget.fromPage
        ? (widget.next ?? '/login')
        : null;
    return PopScope(
      canPop: _history.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AuthPage(
        back: back,
        onBack: _history.isEmpty ? null : _back,
        actions: const [LanguageMenuButton()],
        askLanguage: !widget.fromPage,
        children: [
          ...switch (_step) {
            LoginStep.start => _start(context, t),
            LoginStep.askCode => _askCode(t),
            LoginStep.sent => _sent(context, t),
          },
          gap24,
          Center(
            child: TextButton(
              onPressed: () => context.push('/privatlivspolitik'),
              child: Text(t.privacyPolicy),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _start(BuildContext context, AuthMessages t) {
    final theme = Theme.of(context);
    final notice = AppScope.of(context).notice;
    final app = AccountTexts.of(context);
    return [
      if (!widget.fromPage) ...[
        // The studio skins show Priota's brand over the card instead.
        if (context.skin.isClassic) ...[
          Text(
            app.productName,
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          gap4,
        ],
        Text(
          '${app.useAccountFrom(Uri.parse(kThetaUrl).host)} ${app.unofficialClient}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        gap16,
      ],
      AuthHeading(t.signInHeading),
      if (notice != null) ...[
        gap12,
        Text(notice, style: TextStyle(color: theme.colorScheme.primary)),
      ],
      gap24,
      AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledField(
              controller: _email,
              label: t.email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [
                AutofillHints.email,
                AutofillHints.username,
              ],
            ),
            gap16,
            PasswordField(
              controller: _password,
              label: t.password,
              onSubmitted: (_) => _submitPassword(),
            ),
          ],
        ),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: () => context.push('/login/forgot-password'),
          child: Text(t.forgotPassword),
        ),
      ),
      if (_error != null) ...[ErrorLine(_error!), gap12],
      PrimaryButton(
        label: t.signIn,
        busyLabel: _sendingCode ? t.signIn : t.signingIn,
        busy: _loading,
        onPressed: _submitPassword,
      ),
      gap8,
      TextButton(
        onPressed: _loading ? null : () => _sendCode(),
        child: Text(t.sendCode),
      ),
      gap24,
      OutlinedButton(
        onPressed: () => context.push(
          widget.fromPage && widget.next != null
              ? signUpHref(Uri.parse(widget.next!).path)
              : '/login/opret-konto',
        ),
        child: Text(t.newHere),
      ),
    ];
  }

  List<Widget> _askCode(AuthMessages t) => [
    AuthHeading(t.askCodeHeading),
    AuthIntro(t.askCodeIntro),
    gap24,
    LabeledField(
      controller: _email,
      label: t.email,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      onSubmitted: (_) => _sendCode(),
    ),
    gap16,
    if (_error != null) ...[ErrorLine(_error!), gap12],
    PrimaryButton(
      label: t.sendCodeButton,
      busyLabel: t.sending,
      busy: _loading,
      onPressed: () => _sendCode(),
    ),
  ];

  List<Widget> _sent(BuildContext context, AuthMessages t) => [
    AuthHeading(t.checkEmail),
    AuthIntro(t.codeSent(RichSpan.bold(_email.text.trim()))),
    gap24,
    CodeField(
      controller: _code,
      label: t.enterCode,
      enabled: !_loading,
      autofocus: true,
      onSubmitted: (_) => _submitCode(),
    ),
    gap16,
    if (_error != null) ...[ErrorLine(_error!), gap12],
    PrimaryButton(
      label: t.continueWithCode,
      busyLabel: _sendingCode ? t.continueWithCode : t.signingIn,
      busy: _loading,
      onPressed: _submitCode,
    ),
    gap24,
    SendAgainLine(
      onPressed: _loading ? null : () => _sendCode(again: true),
      sentAgain: _sentAgain,
    ),
  ];
}

/// "Har du ikke modtaget en mail? Send igen", and "Vi har sendt en ny mail."
/// once it has (upstream `auth.noMail`, a sentence with a button in it).
class SendAgainLine extends StatelessWidget {
  const SendAgainLine({
    super.key,
    required this.onPressed,
    required this.sentAgain,
  });

  final VoidCallback? onPressed;
  final bool sentAgain;

  @override
  Widget build(BuildContext context) {
    final t = AuthMessages.of(context);
    // The message hands its button's word to the callback; the rest of the
    // sentence is shown before the button.
    String? word;
    final sentence = t.noMail((String text) {
      word = text;
      return const RichSpan.text('');
    });
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            msgText(sentence, textAlign: TextAlign.center),
            TextButton(
              onPressed: onPressed,
              child: Text(word ?? CAccountCodeMessages.of(context).sendAgain),
            ),
          ],
        ),
        if (sentAgain)
          Semantics(
            liveRegion: true,
            child: Text(
              t.sentAgain,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/auth/auth_api.dart';
import 'package:priota/features/auth/session.dart';
import 'package:priota/features/auth/widgets.dart';
import 'package:priota/l10n/theta/auth.dart';

/// `/login/forgot-password` (upstream `app/login/forgot-password/page.tsx`).
///
/// `POST /password-resets` answers 202 whatever happened, so the screen
/// after it says "if there is an account…". Only a rate limit is named.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _login = TextEditingController();
  String? _error;
  bool _loading = false;
  bool _success = false;

  @override
  void dispose() {
    _login.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || _login.text.trim().isEmpty) return;
    final t = AuthMessages.of(context);
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      await AppScope.api(context).requestPasswordReset(_login.text.trim());
      if (mounted) setState(() => _success = true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.code == 'rateLimited' ? t.rateLimited : t.somethingWentWrong;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AuthMessages.of(context);
    if (_success) {
      return AuthPage(
        back: '/login',
        children: [AuthHeading(t.checkEmail), AuthIntro(t.resetSent)],
      );
    }
    return AuthPage(
      back: '/login',
      actions: const [LanguageMenuButton()],
      children: [
        const LanguageQuestionCard(),
        AuthHeading(t.resetPasswordHeading),
        AuthIntro(t.resetIntro),
        gap24,
        LabeledField(
          controller: _login,
          label: t.email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          onSubmitted: (_) => _submit(),
        ),
        gap16,
        if (_error != null) ...[ErrorLine(_error!), gap12],
        PrimaryButton(
          label: t.sendResetLink,
          busyLabel: t.sending,
          busy: _loading,
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// `/u/password-reset/:token` (upstream `app/u/password-reset/[token]`).
/// Redeeming answers a signed-in session and revokes every other one.
class PasswordResetScreen extends StatefulWidget {
  const PasswordResetScreen({super.key, required this.token});

  final String token;

  @override
  State<PasswordResetScreen> createState() => _PasswordResetScreenState();
}

class _PasswordResetScreenState extends State<PasswordResetScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;
  bool _loading = false;
  bool _success = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    final t = AuthMessages.of(context);
    setState(() => _error = null);
    if (_password.text != _confirm.text) {
      setState(() => _error = t.passwordsDiffer);
      return;
    }
    if (_password.text.length < 10) {
      setState(() => _error = t.passwordTooShort);
      return;
    }
    if (widget.token.isEmpty) {
      setState(() => _error = t.invalidResetLink);
      return;
    }
    final auth = AppScope.read(context);
    setState(() => _loading = true);
    try {
      final session = await auth.api.redeemPasswordReset(
        widget.token,
        _password.text,
      );
      await adoptSession(auth, session);
      if (mounted) setState(() => _success = true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = switch (e.code) {
          'gone' => t.resetLinkGone,
          // The server's own reason for the password, else the general one.
          'validationFailed' =>
            e.message.isNotEmpty ? e.message : t.passwordRejected,
          _ => t.couldNotReset,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AuthMessages.of(context);
    if (_success) {
      return AuthPage(
        children: [
          AuthHeading(t.passwordChanged),
          AuthIntro(t.passwordChangedIntro),
          gap24,
          PrimaryButton(
            label: t.continueToTheta,
            onPressed: () => goAfterSignIn(context, '/feed'),
          ),
        ],
      );
    }
    return AuthPage(
      back: '/login',
      children: [
        AuthHeading(t.newPasswordHeading),
        AuthIntro(t.newPasswordIntro),
        gap24,
        PasswordField(
          controller: _password,
          label: t.newPassword,
          newPassword: true,
          revealLabel: t.showNewPassword,
          textInputAction: TextInputAction.next,
        ),
        gap16,
        PasswordField(
          controller: _confirm,
          label: t.confirmPassword,
          newPassword: true,
          revealLabel: t.showRepeatedPassword,
          onSubmitted: (_) => _submit(),
        ),
        gap16,
        if (_error != null) ...[ErrorLine(_error!), gap12],
        PrimaryButton(
          label: t.resetPasswordHeading,
          busyLabel: t.resetting,
          busy: _loading,
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// `/u/activate-account/:token` (upstream `app/u/activate-account/[token]`):
/// activates on arrival and signs in, then on to the feed. Unknown, spent
/// and expired are one `410 gone`, said with one sentence.
class ActivateAccountScreen extends StatefulWidget {
  const ActivateAccountScreen({super.key, required this.token});

  final String token;

  @override
  State<ActivateAccountScreen> createState() => _ActivateAccountScreenState();
}

enum _ActivationError { invalidActivationLink, linkGone, couldNotActivate }

class _ActivateAccountScreenState extends State<ActivateAccountScreen> {
  _ActivationError? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _activate());
  }

  Future<void> _activate() async {
    if (widget.token.isEmpty) {
      setState(() => _error = _ActivationError.invalidActivationLink);
      return;
    }
    final auth = AppScope.read(context);
    try {
      final session = await auth.api.activateAccount(widget.token);
      await adoptSession(auth, session);
      if (mounted) goAfterSignIn(context, '/feed');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = e.code == 'gone'
            ? _ActivationError.linkGone
            : _ActivationError.couldNotActivate,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AuthMessages.of(context);
    final error = _error;
    if (error == null) {
      return AuthPage(
        children: [
          AuthHeading(t.activating),
          AuthIntro(t.pleaseWait),
          gap24,
          const Center(child: CircularProgressIndicator()),
        ],
      );
    }
    return AuthPage(
      children: [
        AuthHeading(t.activationFailed),
        gap12,
        ErrorLine(switch (error) {
          _ActivationError.invalidActivationLink => t.invalidActivationLink,
          _ActivationError.linkGone => t.linkGone,
          _ActivationError.couldNotActivate => t.couldNotActivate,
        }),
        gap24,
        TextButton(
          onPressed: () => goAfterSignIn(context, '/login'),
          child: Text(t.goToLogin),
        ),
      ],
    );
  }
}

/// `/adgang/:token` (and `/login/link/:token`, which redirects here): a
/// login link from an old mail. Retired: nothing is looked up or sent.
class OldLoginLinkScreen extends StatelessWidget {
  const OldLoginLinkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AuthMessages.of(context);
    return AuthPage(
      children: [
        AuthHeading(t.linkRetiredTitle),
        AuthIntro(t.linkRetiredIntro),
        gap24,
        PrimaryButton(
          label: t.signIn,
          onPressed: () => goAfterSignIn(context, '/login'),
        ),
      ],
    );
  }
}

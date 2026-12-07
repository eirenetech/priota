import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/auth/auth_api.dart';
import 'package:priota/features/auth/login_screen.dart';
import 'package:priota/features/auth/session.dart';
import 'package:priota/features/auth/widgets.dart';
import 'package:priota/features/invitations/invitations_api.dart';
import 'package:priota/features/invitations/models.dart';
import 'package:priota/features/onboarding/onboarding_api.dart';
import 'package:priota/features/onboarding/verification_widgets.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/l10n/theta/c_sub_group_tree.dart';
import 'package:priota/l10n/theta/verification_gate.dart';

/// `/login/opret-konto` (upstream `app/login/opret-konto/page.tsx`).
///
/// Without an invitation: the open sign-up (name, address, password, then
/// the code from the mail, which makes the account and signs it in). From an
/// open link (`?link=`) or a group conversation's link (`?samtale=`), the
/// same, and then the group or the chat is joined. With a personal
/// invitation (`?invite=`): `POST /registrations`, the address filled in
/// from the invitation.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key, this.invite, this.link, this.samtale});

  final String? invite;
  final String? link;
  final String? samtale;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

const _fields = ['firstName', 'lastName', 'email', 'password'];

class _SignupScreenState extends State<SignupScreen> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();

  String? _error;
  String? _errorPath;
  bool _loading = false;
  bool _resending = false;
  bool _success = false;
  bool _codeStep = false;
  bool _sentAgain = false;
  String _requestKey = '';
  SentCode? _lastCode;

  Future<PublicInvite>? _invite;
  PublicInvite? _inviteData;
  Future<VerificationRule>? _rule;

  String? get _linkToken => widget.invite != null ? null : widget.link;
  String? get _chatToken =>
      widget.invite != null || widget.link != null ? null : widget.samtale;

  /// Back to the invitation the sign-up came from, or to the login.
  String get _back => widget.invite != null
      ? '/invitationer/${Uri.encodeComponent(widget.invite!)}'
      : _linkToken != null
      ? '/invitationer/link/${Uri.encodeComponent(_linkToken!)}'
      : _chatToken != null
      ? '/invitationer/samtale/${Uri.encodeComponent(_chatToken!)}'
      : '/login';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.invite != null && _invite == null) {
      _invite = AppScope.api(context).publicInvite(widget.invite!)
        ..then((i) {
          if (!mounted) return;
          _email.text = i.email ?? '';
          setState(() => _inviteData = i);
        }, onError: (_) {});
    }
  }

  @override
  void dispose() {
    for (final c in [_first, _last, _email, _password, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  void _edited(String field) {
    if (_errorPath != field) return;
    setState(() {
      _error = null;
      _errorPath = null;
    });
  }

  String? _fieldError(String field) => _errorPath == field ? _error : null;

  /// Open sign-up, step one: the form to the server, which mails a code.
  Future<void> _sendSignup({bool again = false}) async {
    final t = AuthMessages.of(context);
    setState(() {
      _error = null;
      _errorPath = null;
    });
    final key = [
      loginCodeKey(_email.text),
      _first.text.trim(),
      _last.text.trim(),
      _password.text,
    ].join('\u0000');
    if (!again && (_lastCode?.stillGood(key) ?? false)) {
      setState(() {
        _codeStep = true;
        _code.clear();
        _sentAgain = false;
        _loading = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _resending = again;
    });
    try {
      final request = await AppScope.api(context).requestSignup(
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      );
      _lastCode = SentCode(key, DateTime.now());
      if (!mounted) return;
      setState(() {
        _requestKey = request;
        _code.clear();
        _sentAgain = again;
        _codeStep = true;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.code == 'validationFailed') {
          _error = e.message.isNotEmpty ? e.message : t.checkDetails;
        } else if (e.code == 'rateLimited') {
          _error = t.rateLimited;
        } else {
          _error = t.somethingWentWrong;
        }
      });
    }
    if (mounted) {
      setState(() {
        _resending = false;
        _loading = false;
      });
    }
  }

  /// Open sign-up, step two: the code makes the account and signs it in.
  Future<void> _sendCode() async {
    if (_loading) return;
    final t = AuthMessages.of(context);
    final auth = AppScope.read(context);
    setState(() {
      _error = null;
      _sentAgain = false;
      _loading = true;
    });
    try {
      final session = await auth.api.redeemSignupCode(
        _email.text.trim(),
        _code.text,
        _requestKey,
      );
      await adoptSession(auth, session);
      final next = _linkToken != null
          ? await _joinThroughLink(auth.api, _linkToken!)
          : _chatToken != null
          ? await _joinThroughChatLink(auth.api, _chatToken!)
          : '/feed';
      if (mounted) goAfterSignIn(context, next);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'invalidCredentials') _lastCode = null;
      setState(() {
        _loading = false;
        _error = switch (e.code) {
          'invalidCredentials' => t.signupCodeInvalid,
          'rateLimited' => t.rateLimited,
          _ => t.somethingWentWrong,
        };
      });
    }
  }

  Future<void> _submit() async {
    if (_loading) return;
    final t = AuthMessages.of(context);
    setState(() {
      _error = null;
      _errorPath = null;
    });
    if (_first.text.trim().isEmpty ||
        _last.text.trim().isEmpty ||
        (widget.invite == null && _email.text.trim().isEmpty)) {
      setState(() => _error = t.checkDetails);
      return;
    }
    if (_password.text.length < 10) {
      setState(() {
        _error = t.passwordTooShort;
        _errorPath = 'password';
      });
      return;
    }
    if (widget.invite == null) {
      await _sendSignup();
      return;
    }
    final auth = AppScope.read(context);
    final email = _inviteData?.email ?? '';
    setState(() => _loading = true);
    try {
      final registration = await auth.api.register(
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        email: email,
        password: _password.text,
        inviteToken: widget.invite,
      );
      if (registration['requiresActivation'] == true) {
        if (mounted) setState(() => _success = true);
        return;
      }
      final session = registration['session'];
      final token = session is Json ? session['token'] : null;
      if (token is String) await adoptToken(auth, token);
      final user = registration['user'];
      final id = user is Json ? user['id'] : null;
      if (mounted) {
        goAfterSignIn(context, id == null ? '/feed' : '/profil/$id?welcome=1');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (e.code == 'validationFailed') {
          _error = e.message.isNotEmpty ? e.message : t.checkDetails;
        } else if (e.code == 'conflict') {
          _error = t.emailTaken;
          _errorPath = 'email';
        } else if (e.code != 'network' && e.message.isNotEmpty) {
          // Every invitation refusal is one 403 with one sentence: the
          // server's own, said as it is.
          _error = e.message;
        } else {
          _error = e.code == 'network'
              ? t.somethingWentWrong
              : t.couldNotCreate;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AuthMessages.of(context);
    if (widget.invite == null && _codeStep) return _codeStepView(t);
    if (widget.invite != null) {
      return FutureBuilder<PublicInvite>(
        future: _invite,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return AuthPage(
              back: _back,
              children: [AuthIntro(t.validatingInvite)],
            );
          }
          if (snap.hasError) {
            return AuthPage(
              back: _back,
              children: [
                AuthHeading(t.invalidInviteHeading),
                AuthIntro(t.invalidInvite),
                gap24,
                PrimaryButton(
                  label: t.createAccount,
                  onPressed: () => context.go('/login/opret-konto'),
                ),
              ],
            );
          }
          return _inviteView(context, t, snap.data!);
        },
      );
    }
    return _form(context, t, null);
  }

  Widget _inviteView(
    BuildContext context,
    AuthMessages t,
    PublicInvite invite,
  ) {
    final me = AppScope.of(context).me;
    final invited = invite.email;
    if (me != null && invited != null && !_success && !_loading) {
      final own = me.email.trim().toLowerCase() == invited.trim().toLowerCase();
      return AuthPage(
        back: _back,
        children: [
          AuthHeading(own ? t.ownInviteHeading : t.signedInAsOtherHeading),
          if (own)
            AuthIntro(t.ownInvite)
          else
            AuthIntro(
              t.signedInAsOther(
                RichSpan.bold(invited),
                RichSpan.bold(
                  (me.name?.isNotEmpty ?? false) ? me.name! : me.email,
                ),
              ),
            ),
          gap24,
          if (own)
            PrimaryButton(
              label: t.seeInvite,
              onPressed: () => context.go(
                '/invitationer/${Uri.encodeComponent(widget.invite!)}',
              ),
            )
          else ...[
            PrimaryButton(
              label: t.logOutAndSignUp,
              onPressed: () => AppScope.read(context).logout(),
            ),
            gap8,
            TextButton(
              onPressed: () => context.go('/feed'),
              child: Text(t.staySignedIn),
            ),
          ],
        ],
      );
    }
    if (_success) return _successView(context, t, invited ?? '');
    return _form(context, t, invite);
  }

  Widget _successView(BuildContext context, AuthMessages t, String email) {
    _rule ??= AppScope.api(context).verificationPolicy();
    final tg = VerificationGateMessages.of(context);
    return AuthPage(
      back: _back,
      children: [
        AuthHeading(t.checkEmail),
        AuthIntro(t.confirmationSent(RichSpan.bold(email))),
        const Divider(height: 48),
        FutureBuilder<VerificationRule>(
          future: _rule,
          builder: (context, snap) {
            final rule = snap.data;
            final dated = rule?.requiredFrom != null;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  dated ? tg.signupTitle : t.verifyIdentity,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                gap4,
                if (dated)
                  msgText(
                    rule!.enforced
                        ? tg.enforcedBody
                        : tg.announcedBody(
                            formatRuleDate(context, rule.requiredFrom!),
                          ),
                  )
                else
                  Text(t.verifyIdentityIntro),
                gap16,
                const MitidButton(returnTo: '/feed'),
                if (dated) ...[
                  gap8,
                  TextButton(
                    onPressed: () => context.go('/feed'),
                    child: Text(tg.lookAroundFirst),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _form(BuildContext context, AuthMessages t, PublicInvite? invite) {
    final tt = CSubGroupTreeMessages.of(context);
    final onAField = _fields.contains(_errorPath);
    return AuthPage(
      back: _back,
      actions: const [LanguageMenuButton()],
      children: [
        if (invite == null) const LanguageQuestionCard(),
        AuthHeading(t.createAccount),
        AuthIntro(
          invite != null
              ? t.invitedTo(RichSpan.bold(invite.groupName))
              : t.openSignupIntro,
        ),
        if (invite != null && invite.alsoJoins.isNotEmpty)
          AuthIntro(tt.alsoJoins(invite.alsoJoins.map((g) => g.name).toList())),
        gap24,
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabeledField(
                controller: _first,
                label: t.firstNames,
                errorText: _fieldError('firstName'),
                autofillHints: const [AutofillHints.givenName],
                onChanged: (_) => _edited('firstName'),
              ),
              gap16,
              LabeledField(
                controller: _last,
                label: t.lastNames,
                errorText: _fieldError('lastName'),
                autofillHints: const [AutofillHints.familyName],
                onChanged: (_) => _edited('lastName'),
              ),
              gap4,
              Text(
                t.realNameHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              gap16,
              LabeledField(
                controller: _email,
                label: t.email,
                readOnly: invite != null,
                errorText: _fieldError('email'),
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                onChanged: (_) => _edited('email'),
              ),
              gap16,
              PasswordField(
                controller: _password,
                label: t.newPasswordLabel,
                newPassword: true,
                errorText: _fieldError('password'),
                onChanged: (_) => _edited('password'),
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        gap16,
        if (_error != null && !onAField) ...[ErrorLine(_error!), gap12],
        PrimaryButton(
          label: invite != null ? t.createAccount : t.continueWithCode,
          busyLabel: t.creatingAccount,
          busy: _loading,
          onPressed: _submit,
        ),
        gap12,
        const SignupPrivacyNote(textAlign: TextAlign.center),
        gap16,
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(t.haveAccount),
            TextButton(
              onPressed: () =>
                  context.push(_back == '/login' ? '/login' : loginHref(_back)),
              child: Text(t.signIn),
            ),
          ],
        ),
      ],
    );
  }

  Widget _codeStepView(AuthMessages t) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) setState(() => _codeStep = false);
    },
    child: AuthPage(
      onBack: () => setState(() {
        _codeStep = false;
        _error = null;
        _errorPath = null;
      }),
      children: [
        AuthHeading(t.checkEmail),
        AuthIntro(t.signupCodeSent(RichSpan.bold(_email.text.trim()))),
        gap24,
        CodeField(
          controller: _code,
          label: t.enterCode,
          enabled: !_loading,
          autofocus: true,
          onSubmitted: (_) => _sendCode(),
        ),
        gap16,
        if (_error != null) ...[ErrorLine(_error!), gap12],
        PrimaryButton(
          label: t.continueWithCode,
          busyLabel: _resending ? t.continueWithCode : t.creatingAccount,
          busy: _loading,
          onPressed: _sendCode,
        ),
        gap24,
        SendAgainLine(
          onPressed: _loading ? null : () => _sendSignup(again: true),
          sentAgain: _sentAgain,
        ),
      ],
    ),
  );
}

/// Join the group behind an open link as the account just made, and say
/// where to go: into the group, or back to the link's page (which tells a
/// kept join or a dead link apart by itself). Never throws.
Future<String> _joinThroughLink(ApiClient api, String token) async {
  try {
    final joined = await api.joinViaInviteLink(token);
    return '/grupper/${joined.group.slug}';
  } on ApiException {
    return '/invitationer/link/${Uri.encodeComponent(token)}';
  }
}

/// The same for a group conversation's link: into the chat, or back to the
/// link's page. Never throws.
Future<String> _joinThroughChatLink(ApiClient api, String token) async {
  try {
    final id = await api.joinViaConversationInviteLink(token);
    return '/beskeder/$id';
  } on ApiException {
    return '/invitationer/samtale/${Uri.encodeComponent(token)}';
  }
}

/// `/login/opret-konto/:token` (upstream `opret-konto/[token]/page.tsx`):
/// the last step of an open-link sign-up, choose a password. The link is
/// asked about first (`activation-status`, spends nothing): expired offers
/// a new link, spent says "you already have an account".
class FinishSignupScreen extends StatefulWidget {
  const FinishSignupScreen({super.key, required this.token, this.next});

  final String token;

  /// The mail link's `?next=`, a safe path; null when it had none.
  final String? next;

  @override
  State<FinishSignupScreen> createState() => _FinishSignupScreenState();
}

enum _FinishView { loading, form, expired, sent, spent, gone }

class _FinishSignupScreenState extends State<FinishSignupScreen> {
  final _password = TextEditingController();
  _FinishView _view = _FinishView.loading;
  String? _error;
  bool _gone = false;
  bool _pending = false;
  String? _resendError;

  String get _to => widget.next ?? '/feed';
  String get _loginHref => widget.next != null
      ? Uri(path: '/login', queryParameters: {'next': _to}).toString()
      : '/login';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<_FinishView> _status() async {
    try {
      return switch (await AppScope.api(
        context,
      ).activationStatus(widget.token)) {
        ActivationLinkStatus.expired => _FinishView.expired,
        ActivationLinkStatus.spent => _FinishView.spent,
        ActivationLinkStatus.usable => _FinishView.form,
      };
    } on ApiException catch (e) {
      // Any other failure falls back to the form, whose submit still says
      // what is wrong.
      return e.code == 'gone' ? _FinishView.gone : _FinishView.form;
    }
  }

  Future<void> _check() async {
    final view = await _status();
    if (mounted) setState(() => _view = view);
  }

  Future<void> _submit() async {
    if (_pending) return;
    final t = AuthMessages.of(context);
    final auth = AppScope.read(context);
    setState(() {
      _error = null;
      _gone = false;
      _pending = true;
    });
    try {
      final session = await auth.api.activateAccount(
        widget.token,
        password: _password.text,
      );
      await adoptSession(auth, session);
      if (mounted) goAfterSignIn(context, _to);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'gone') {
        // Ask again which it is; say the refusal only if the form stays.
        final view = await _status();
        if (!mounted) return;
        setState(() {
          _pending = false;
          _view = view;
          if (view == _FinishView.form) {
            _gone = true;
            _error = t.linkGone;
          }
        });
        return;
      }
      setState(() {
        _pending = false;
        _error = e.message.isNotEmpty && e.code != 'network'
            ? e.message
            : t.somethingWentWrong;
      });
    }
  }

  Future<void> _resend() async {
    final t = AuthMessages.of(context);
    setState(() {
      _resendError = null;
      _pending = true;
    });
    try {
      await AppScope.api(
        context,
      ).resendActivation(widget.token, next: widget.next);
      if (mounted) setState(() => _view = _FinishView.sent);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'gone') {
        await _check();
      } else {
        setState(
          () => _resendError = e.code == 'rateLimited'
              ? t.rateLimited
              : (e.message.isNotEmpty && e.code != 'network'
                    ? e.message
                    : t.somethingWentWrong),
        );
      }
    }
    if (mounted) setState(() => _pending = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AuthMessages.of(context);
    final signedIn = AppScope.of(context).status == AuthStatus.loggedIn;
    final title = switch (_view) {
      _FinishView.loading || _FinishView.form => t.choosePassword,
      _FinishView.expired => t.linkExpiredTitle,
      _FinishView.sent => t.checkEmail,
      _FinishView.spent => t.alreadyHaveAccount,
      _FinishView.gone => t.linkGoneTitle,
    };
    final heading = AuthHeading(title);
    switch (_view) {
      case _FinishView.loading:
        return AuthPage(
          children: [
            heading,
            gap24,
            const Center(child: CircularProgressIndicator()),
          ],
        );
      case _FinishView.sent:
        return AuthPage(children: [heading, AuthIntro(t.newLinkSent)]);
      case _FinishView.expired:
        return AuthPage(
          children: [
            heading,
            AuthIntro(t.linkExpiredIntro),
            gap24,
            if (_resendError != null) ...[ErrorLine(_resendError!), gap12],
            PrimaryButton(
              label: t.sendNewLink,
              busyLabel: t.oneMoment,
              busy: _pending,
              onPressed: _resend,
            ),
          ],
        );
      case _FinishView.spent when signedIn:
        return AuthPage(
          children: [
            heading,
            gap24,
            PrimaryButton(
              label: t.continue_,
              onPressed: () => goAfterSignIn(context, _to),
            ),
          ],
        );
      case _FinishView.spent:
      case _FinishView.gone:
        return AuthPage(
          children: [
            heading,
            AuthIntro(
              _view == _FinishView.spent
                  ? t.alreadyHaveAccountIntro
                  : t.createAccountAgain,
            ),
            gap24,
            PrimaryButton(
              label: t.signIn,
              onPressed: () => goAfterSignIn(context, _loginHref),
            ),
          ],
        );
      case _FinishView.form:
        return AuthPage(
          children: [
            heading,
            AuthIntro(t.choosePasswordIntro),
            gap24,
            if (_error != null) ...[
              ErrorLine(_error!),
              if (_gone)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => goAfterSignIn(context, _loginHref),
                    child: Text(t.signIn),
                  ),
                ),
              gap12,
            ],
            PasswordField(
              controller: _password,
              label: t.newPasswordLabel,
              newPassword: true,
              onSubmitted: (_) => _submit(),
            ),
            gap16,
            PrimaryButton(
              label: t.join,
              busyLabel: t.oneMoment,
              busy: _pending,
              onPressed: _submit,
            ),
          ],
        );
    }
  }
}

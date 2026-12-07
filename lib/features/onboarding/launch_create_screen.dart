import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/auth/session.dart';
import 'package:priota/features/auth/widgets.dart';
import 'package:priota/features/onboarding/onboarding_api.dart';
import 'package:priota/features/onboarding/verification_widgets.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/l10n/theta/launch_create.dart';
import 'package:priota/l10n/theta/verification_gate.dart';

/// A group's "inviter" view, where a new community goes on to.
String shareViewPath(String slug) => '/grupper/$slug/inviter';

/// One address, and only one (upstream `singleEmail`): the trimmed address,
/// or null.
String? singleEmail(String text) {
  final t = text.trim();
  return RegExp(r'^[^\s@,;<>]+@[^\s@,;<>]+\.[^\s@,;<>]+$').hasMatch(t)
      ? t
      : null;
}

const _privacyLevels = ['secret_group', 'private_group', 'public_group'];

/// `/opret-faellesskab`: the launch page, "Opret jeres fællesskab" (upstream
/// `app/opret-faellesskab/LaunchCreatePage.tsx`). Signed out: name and
/// address with the group; a code by mail makes the account and the group.
/// Signed in: the group at once, or kept until verified (OSO-1577).
class LaunchCreateScreen extends StatefulWidget {
  const LaunchCreateScreen({super.key});

  @override
  State<LaunchCreateScreen> createState() => _LaunchCreateScreenState();
}

class _LaunchCreateScreenState extends State<LaunchCreateScreen> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _groupName = TextEditingController();
  final _about = TextEditingController();
  final _code = TextEditingController();
  String _privacy = 'secret_group';
  Map<String, String> _errors = {};
  String? _failure;
  String? _codeError;
  Json? _sent;
  bool _resent = false;
  bool _posting = false;
  bool _redeeming = false;
  ({String key, String body})? _idempotency;

  /// The community kept until verified, for the rest of this visit.
  String? _keptName;
  bool _finishing = false;
  bool _createdElsewhere = false;
  Future<VerificationRule>? _rule;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = AppScope.of(context);
    final signedIn = auth.status == AuthStatus.loggedIn;
    final ruleOfMe = VerificationRule.ofMe(auth.me);
    if (_rule == null) {
      _rule = ruleOfMe != null
          ? Future.value(ruleOfMe)
          : auth.api.verificationPolicy().catchError((_) => VerificationRule());
      // One kept on an earlier visit: the step again, not a second form.
      if (signedIn && ruleOfMe?.requiredFrom != null) {
        auth.api.myVerification().then((v) {
          if (mounted && v.heldGroupCreations.isNotEmpty) {
            setState(() => _keptName ??= v.heldGroupCreations.first);
          }
        }, onError: (_) {});
      }
    }
    // Verified with one kept: whatever is still kept is created now.
    if (ruleOfMe?.isVerified == true && _keptName != null && !_finishing) {
      _finishing = true;
      auth.api.completeHeld().then(
        (done) {
          if (!mounted) return;
          if (done.created.isNotEmpty) {
            context.go(shareViewPath(done.created.first.slug));
          } else {
            setState(() => _createdElsewhere = true);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _createdElsewhere = true);
        },
      );
    }
  }

  @override
  void dispose() {
    for (final c in [_first, _last, _email, _groupName, _about, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _anonymous => AppScope.read(context).status != AuthStatus.loggedIn;

  Map<String, String> _validate() {
    final t = LaunchCreateMessages.of(context);
    final found = <String, String>{};
    if (_anonymous) {
      if (_first.text.trim().isEmpty) found['firstName'] = t.firstNameMissing;
      if (_last.text.trim().isEmpty) found['lastName'] = t.lastNameMissing;
      if (_email.text.trim().isEmpty) {
        found['email'] = t.emailMissing;
      } else if (singleEmail(_email.text) == null) {
        found['email'] = t.emailInvalid;
      }
    }
    if (_groupName.text.trim().isEmpty) found['groupName'] = t.groupNameMissing;
    return found;
  }

  Future<void> _post(Json body, {required bool again}) async {
    final t = LaunchCreateMessages.of(context);
    final a = AuthMessages.of(context);
    final api = AppScope.api(context);
    final json = jsonEncode(body);
    if (_idempotency?.body != json) {
      _idempotency = (key: const Uuid().v4(), body: json);
    }
    setState(() {
      _failure = null;
      _resent = false;
      _posting = true;
    });
    try {
      final created = await api.requestGroupCreation(
        idempotencyKey: _idempotency!.key,
        firstName: body['firstName'] as String?,
        lastName: body['lastName'] as String?,
        email: body['email'] as String?,
        groupName: body['groupName'] as String,
        groupDescription: body['groupDescription'] as String?,
        privacyLevel: body['privacyLevel'] as String,
      );
      _idempotency = null;
      if (!mounted) return;
      final group = created?['group'];
      if (group is Json) {
        context.go(shareViewPath('${group['slug'] ?? group['id']}'));
        return;
      }
      setState(() {
        _sent = body;
        _code.clear();
        _codeError = null;
        _resent = again;
        _posting = false;
      });
    } on ApiException catch (e) {
      if (e.status > 0 && e.status < 500) _idempotency = null;
      if (!mounted) return;
      setState(() {
        _posting = false;
        if (e.code == 'groupCreationHeld') {
          _keptName = body['groupName'] as String;
        } else {
          _failure = switch (e.code) {
            'rateLimited' => t.rateLimited,
            'validationFailed' =>
              e.message.isNotEmpty ? e.message : a.somethingWentWrong,
            _ => a.somethingWentWrong,
          };
        }
      });
    }
  }

  void _submit() {
    final found = _validate();
    setState(() => _errors = found);
    if (found.isNotEmpty) return;
    _post({
      if (_anonymous) ...{
        'firstName': _first.text.trim(),
        'lastName': _last.text.trim(),
        'email': singleEmail(_email.text),
      },
      'groupName': _groupName.text.trim(),
      'groupDescription': _about.text.trim().isEmpty
          ? null
          : _about.text.trim(),
      'privacyLevel': _privacy,
    }, again: false);
  }

  Future<void> _redeem(String to) async {
    final t = LaunchCreateMessages.of(context);
    final a = AuthMessages.of(context);
    if (_code.text.trim().isEmpty) {
      setState(() => _codeError = t.codeMissing);
      return;
    }
    if (_redeeming) return;
    final auth = AppScope.read(context);
    setState(() {
      _codeError = null;
      _failure = null;
      _redeeming = true;
    });
    try {
      final session = await auth.api.redeemGroupCreationCode(
        to,
        _code.text.trim(),
      );
      await adoptSession(auth, session);
      if (mounted)
        goAfterSignIn(context, safeRedirect(session['redirect'] as String?));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _redeeming = false;
        switch (e.code) {
          case 'groupCreationHeld':
            _keptName = (_sent?['groupName'] as String?) ?? '';
          case 'invalidCredentials':
            _codeError = t.codeInvalid;
          default:
            _failure = e.code == 'rateLimited'
                ? a.rateLimited
                : a.somethingWentWrong;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = LaunchCreateMessages.of(context);
    final a = AuthMessages.of(context);
    final tg = VerificationGateMessages.of(context);
    final auth = AppScope.of(context);
    final signedIn = auth.status == AuthStatus.loggedIn;
    final verified = VerificationRule.ofMe(auth.me)?.isVerified ?? false;

    if (_keptName != null) {
      final name = _keptName!;
      return AuthPage(
        back: '/feed',
        maxWidth: 520,
        children: verified
            ? [
                Semantics(
                  liveRegion: true,
                  child: msgText(
                    _createdElsewhere
                        ? tg.launchCreated(name)
                        : tg.launchCreating(name),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                if (_createdElsewhere) ...[
                  gap12,
                  OutlinedButton(
                    onPressed: () => context.go('/grupper'),
                    child: Text(tg.launchSeeGroups),
                  ),
                ],
              ]
            : [HeldGroupCreation(groupName: name)],
      );
    }

    final sent = _sent;
    if (sent != null) {
      final to = (sent['email'] as String?) ?? '';
      final busy = _redeeming;
      return AuthPage(
        onBack: busy ? null : () => setState(() => _sent = null),
        maxWidth: 520,
        children: [
          const Icon(Icons.mark_email_unread_outlined, size: 48),
          gap12,
          AuthHeading(a.checkEmail),
          AuthIntro(t.codeSentTo(RichSpan.bold(to))),
          gap24,
          CodeField(
            controller: _code,
            label: t.code,
            maxLength: 32,
            errorText: _codeError,
            onSubmitted: (_) => _redeem(to),
          ),
          gap4,
          Text(t.codeHelp, style: Theme.of(context).textTheme.bodySmall),
          gap16,
          if (_failure != null) ...[ErrorLine(_failure!), gap12],
          PrimaryButton(
            label: t.codeSubmit,
            busyLabel: t.submitting,
            busy: busy,
            onPressed: () => _redeem(to),
          ),
          gap8,
          Text(t.otherDevice, textAlign: TextAlign.center),
          const Divider(height: 40),
          Text(t.noMail, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(t.spamHint),
          if (_resent) Text(t.resent),
          gap12,
          OutlinedButton(
            onPressed: _posting || busy ? null : () => _post(sent, again: true),
            child: Text(_posting ? a.sending : t.resend),
          ),
          TextButton(
            onPressed: busy
                ? null
                : () => setState(() {
                    _sent = null;
                    _resent = false;
                    _failure = null;
                  }),
            child: Text(t.fixDetails),
          ),
        ],
      );
    }

    final me = auth.me;
    return AuthPage(
      back: signedIn ? '/feed' : '/login',
      maxWidth: 520,
      actions: signedIn ? null : const [LanguageMenuButton()],
      children: [
        if (!signedIn) const LanguageQuestionCard(),
        Text(
          t.title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        gap8,
        Text(t.lead, textAlign: TextAlign.center),
        gap24,
        if (signedIn)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.creatingAs),
            subtitle: Text(me?.name ?? me?.email ?? ''),
          )
        else
          _Section(
            title: t.aboutYou,
            children: [
              LabeledField(
                controller: _first,
                label: t.firstName,
                errorText: _errors['firstName'],
                maxLength: 255,
                autofillHints: const [AutofillHints.givenName],
              ),
              gap12,
              LabeledField(
                controller: _last,
                label: t.lastName,
                errorText: _errors['lastName'],
                maxLength: 255,
                autofillHints: const [AutofillHints.familyName],
              ),
              gap12,
              LabeledField(
                controller: _email,
                label: t.yourEmail,
                helperText: t.emailHelp,
                errorText: _errors['email'],
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
              ),
              gap8,
              Text(t.sameEmail, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        gap16,
        _Section(
          title: t.groupSection,
          children: [
            LabeledField(
              controller: _groupName,
              label: t.groupName,
              errorText: _errors['groupName'],
              maxLength: 255,
            ),
            gap12,
            LabeledField(controller: _about, label: t.aboutGroup, maxLines: 3),
            gap12,
            Text(t.visibility, style: Theme.of(context).textTheme.labelLarge),
            gap8,
            SegmentedButton<String>(
              segments: [
                for (final level in _privacyLevels)
                  ButtonSegment(
                    value: level,
                    label: Text(_levelLabel(t, level)),
                  ),
              ],
              selected: {_privacy},
              onSelectionChanged: (s) => setState(() => _privacy = s.first),
            ),
            gap8,
            Text(_levelHelp(t, _privacy)),
          ],
        ),
        gap16,
        if (_failure != null) ...[ErrorLine(_failure!), gap12],
        FutureBuilder<VerificationRule>(
          future: _rule,
          builder: (context, snap) => PrimaryButton(
            label: t.submit,
            busyLabel: t.submitting,
            busy: _posting,
            onPressed: snap.connectionState == ConnectionState.done
                ? _submit
                : null,
          ),
        ),
        FutureBuilder<VerificationRule>(
          future: _rule,
          builder: (context, snap) =>
              (snap.data?.enforced ?? false) && !verified
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(tg.launchHint, textAlign: TextAlign.center),
                )
              : const SizedBox.shrink(),
        ),
        if (!signedIn) ...[gap12, const SignupPrivacyNote()],
      ],
    );
  }
}

String _levelLabel(LaunchCreateMessages t, String level) => switch (level) {
  'private_group' => t.private,
  'public_group' => t.public,
  _ => t.secret,
};

String _levelHelp(LaunchCreateMessages t, String level) => switch (level) {
  'private_group' => t.privateHelp,
  'public_group' => t.publicHelp,
  _ => t.secretHelp,
};

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          gap12,
          ...children,
        ],
      ),
    ),
  );
}

/// "Ét skridt mangler: bekræft, at du er dig" (upstream
/// `HeldGroupCreation`): the community is kept until verified.
class HeldGroupCreation extends StatelessWidget {
  const HeldGroupCreation({super.key, required this.groupName});

  final String groupName;

  @override
  Widget build(BuildContext context) {
    final t = VerificationGateMessages.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeading(t.launchTitle),
        AuthIntro(t.launchBody(groupName)),
        gap16,
        const MitidButton(returnTo: '/feed'),
        const Divider(height: 32),
        Text(t.launchMeeting),
        gap8,
        OutlinedButton(
          onPressed: () => showVerificationRequestDialog(context),
          child: Text(t.noMitid),
        ),
        TextButton(
          onPressed: () => showVerificationWhyDialog(context),
          child: Text(t.whyLink),
        ),
      ],
    );
  }
}

/// `/opret-faellesskab/bekraeft/:token`: the confirm link from the launch
/// page's mail (upstream `GroupCreationConfirm.tsx`). The preview spends
/// nothing; the press activates or signs in, creates the group and goes on
/// to its share view. Spent, expired and unknown are one `410`.
class GroupCreationConfirmScreen extends StatefulWidget {
  const GroupCreationConfirmScreen({super.key, required this.token});

  final String token;

  @override
  State<GroupCreationConfirmScreen> createState() =>
      _GroupCreationConfirmScreenState();
}

class _GroupCreationConfirmScreenState
    extends State<GroupCreationConfirmScreen> {
  late final Future<GroupCreationPreview> _preview = AppScope.api(
    context,
  ).previewGroupCreation(widget.token);
  String? _error;
  bool _spent = false;
  bool _loading = false;
  bool _held = false;

  Future<void> _confirm() async {
    if (_loading) return;
    final t = LaunchCreateMessages.of(context);
    final a = AuthMessages.of(context);
    final auth = AppScope.read(context);
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      final session = await auth.api.redeemGroupCreation(widget.token);
      await adoptSession(auth, session);
      if (mounted) {
        goAfterSignIn(context, safeRedirect(session['redirect'] as String?));
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (e.code == 'groupCreationHeld') {
          _held = true;
          return;
        }
        if (e.code == 'gone') _spent = true;
        _error = switch (e.code) {
          'gone' => t.linkGone,
          'rateLimited' => a.rateLimited,
          _ => a.somethingWentWrong,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = LaunchCreateMessages.of(context);
    return FutureBuilder<GroupCreationPreview>(
      future: _preview,
      builder: (context, snap) {
        final request = snap.data;
        if (_held) {
          return AuthPage(
            maxWidth: 520,
            children: [HeldGroupCreation(groupName: request?.groupName ?? '')],
          );
        }
        final previewGone =
            snap.error is ApiException &&
            (snap.error as ApiException).code == 'gone';
        final gone = _spent || previewGone;
        final pending = snap.connectionState != ConnectionState.done;
        return AuthPage(
          children: [
            AuthHeading(request != null ? t.confirmHeading : t.title),
            gap16,
            if (_error != null || (gone && !_spent)) ...[
              ErrorLine(_error ?? t.linkGone),
              gap16,
            ],
            if (gone)
              OutlinedButton(
                onPressed: () => context.go('/opret-faellesskab'),
                child: Text(t.startOver),
              )
            else ...[
              if (request != null)
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    title: Text(request.groupName),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_levelLabel(t, request.privacyLevel)),
                        if (request.groupDescription != null)
                          Text(
                            request.groupDescription!,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                )
              else if (pending)
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                Text(t.confirmIntro),
                gap16,
              ],
              PrimaryButton(
                label: t.confirm,
                busyLabel: t.confirming,
                busy: _loading,
                onPressed: pending ? null : _confirm,
              ),
            ],
          ],
        );
      },
    );
  }
}

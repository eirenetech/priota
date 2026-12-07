import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/auth/session.dart';
import 'package:priota/features/auth/widgets.dart';
import 'package:priota/features/invitations/invitations_api.dart';
import 'package:priota/features/invitations/models.dart';
import 'package:priota/features/invitations/widgets.dart';
import 'package:priota/l10n/app/account.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/l10n/theta/invitations.dart';
import 'package:priota/ui/net_image.dart';

/// The sign-up form these two pages share (upstream: inline on each): name
/// and address, no password (the mail is the proof of the address, and the
/// place the password is chosen), and "check your inbox" whatever the
/// address was.
class _InlineSignup extends StatefulWidget {
  const _InlineSignup({
    required this.here,
    required this.intro,
    required this.submit,
    required this.sent,
    this.firstName = '',
    this.lastName = '',
  });

  final String here;
  final String intro;
  final Future<void> Function(String first, String last, String email) submit;

  /// What "Tjek din mail" says, given the address.
  final List<Widget> Function(BuildContext context, String email) sent;
  final String firstName;
  final String lastName;

  @override
  State<_InlineSignup> createState() => _InlineSignupState();
}

class _InlineSignupState extends State<_InlineSignup> {
  late final _first = TextEditingController(text: widget.firstName);
  late final _last = TextEditingController(text: widget.lastName);
  final _email = TextEditingController();
  bool _pending = false;
  String? _error;
  bool _sent = false;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_pending) return;
    final t = InvitationsMessages.of(context);
    final a = AuthMessages.of(context);
    if (_first.text.trim().isEmpty ||
        _last.text.trim().isEmpty ||
        _email.text.trim().isEmpty) {
      setState(() => _error = t.checkFields);
      return;
    }
    setState(() {
      _pending = true;
      _error = null;
    });
    try {
      await widget.submit(
        _first.text.trim(),
        _last.text.trim(),
        _email.text.trim(),
      );
      if (mounted) setState(() => _sent = true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _pending = false;
        _error = switch (e.code) {
          'notFound' => t.linkGone,
          'validationFailed' => t.checkFields,
          _ => a.somethingWentWrong,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = InvitationsMessages.of(context);
    final a = AuthMessages.of(context);
    if (_sent) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: widget.sent(context, _email.text.trim()),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HaveAccount(here: widget.here),
        gap16,
        Text(widget.intro),
        gap16,
        if (_error != null) ...[ErrorLine(_error!), gap12],
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabeledField(
                controller: _first,
                label: a.firstNames,
                autofillHints: const [AutofillHints.givenName],
              ),
              gap12,
              LabeledField(
                controller: _last,
                label: a.lastNames,
                autofillHints: const [AutofillHints.familyName],
              ),
              gap4,
              Text(
                a.realNameHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              gap12,
              LabeledField(
                controller: _email,
                label: a.email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        gap16,
        PrimaryButton(
          label: a.continue_,
          busyLabel: a.sending,
          busy: _pending,
          onPressed: _submit,
        ),
        gap8,
        Text(t.passwordByEmail, style: Theme.of(context).textTheme.bodySmall),
        gap8,
        const SignupPrivacyNote(),
      ],
    );
  }
}

/// `/invitationer/personlig/:token`: a member's personal invitation link
/// to Theta (upstream `PersonalInviteClient.tsx`). Signed in: what the
/// inviter recommends. Signed out: who invited, the groups, and the inline
/// sign-up. A deactivated link and one that never existed are one `404`.
class PersonalInviteScreen extends StatefulWidget {
  const PersonalInviteScreen({super.key, required this.token});

  final String token;

  @override
  State<PersonalInviteScreen> createState() => _PersonalInviteScreenState();
}

class _PersonalInviteScreenState extends State<PersonalInviteScreen> {
  late final Future<PublicPersonalInviteLink> _link = AppScope.api(context)
      .publicPersonalInviteLink(widget.token);

  @override
  Widget build(BuildContext context) {
    final t = InvitationsMessages.of(context);
    final a = AuthMessages.of(context);
    final me = AppScope.of(context).me;
    final here = '/invitationer/personlig/${widget.token}';
    return FutureBuilder<PublicPersonalInviteLink>(
      future: _link,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return InvitationShell(
            children: [
              Center(child: Text(a.loading)),
              gap16,
              const Center(child: CircularProgressIndicator()),
            ],
          );
        }
        if (snap.hasError) {
          return InvitationShell(
            children: [
              InvitationMessage(
                heading: t.invalidLinkHeading,
                body: t.invalidLink,
              ),
            ],
          );
        }
        final link = snap.data!;
        final inviter = link.inviter;
        final groups = link.groups;
        final who = Row(
          children: [
            UserAvatar(avatar: inviter.avatar, name: inviter.name, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                header: true,
                child: msgText(
                  me != null && groups.isNotEmpty
                      ? t.recommends(inviter.name)
                      : t.invitedToTheta(inviter.name),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
          ],
        );
        if (me != null) {
          return InvitationShell(
            children: [
              who,
              gap16,
              if (groups.isNotEmpty)
                RecommendedGroupsList(groups: groups, signedIn: true)
              else
                Text(t.alreadyOnTheta),
              gap24,
              OutlinedButton(
                onPressed: () => context.go('/feed'),
                child: Text(t.goToFeed),
              ),
            ],
          );
        }
        return InvitationShell(
          askLanguage: true,
          children: [
            who,
            gap16,
            if (groups.isNotEmpty) ...[
              msgText(
                t.recommends(inviter.name),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              RecommendedGroupsList(groups: groups, signedIn: false),
              gap16,
            ],
            _InlineSignup(
              here: here,
              intro: t.createAccountForTheta,
              submit: (first, last, email) => AppScope.api(context)
                  .registerViaPersonalInviteLink(
                    widget.token,
                    firstName: first,
                    lastName: last,
                    email: email,
                  ),
              sent: (context, email) => [
                AuthHeading(a.checkEmail),
                AuthIntro(t.emailSentTheta(RichSpan.bold(email))),
                gap12,
                Text(
                  t.hadAccountTheta,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// `/invitationer/messenger/:token`: one Messenger name's invitation
/// (upstream `experiments/messenger-import/ClaimPage.tsx`). Signed in: join
/// the group and take over the name's messages. Signed out: the inline
/// sign-up, the name guessed from the Messenger one; the activation mail
/// comes back here, signed in, for the button.
class MessengerClaimScreen extends StatefulWidget {
  const MessengerClaimScreen({super.key, required this.token});

  final String token;

  @override
  State<MessengerClaimScreen> createState() => _MessengerClaimScreenState();
}

class _MessengerClaimScreenState extends State<MessengerClaimScreen> {
  late final Future<MessengerClaim> _claim = AppScope.api(context)
      .messengerClaim(widget.token);
  bool _pending = false;
  String? _error;

  Future<void> _take() async {
    if (_pending) return;
    final app = AccountTexts.of(context);
    setState(() {
      _pending = true;
      _error = null;
    });
    try {
      final done = await AppScope.api(context).claimMessengerName(widget.token);
      if (!mounted) return;
      final conversation = done['conversationId'];
      context.go(
        conversation is int
            ? '/beskeder/$conversation'
            : '/grupper/${done['groupId']}',
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _pending = false;
        _error = e.message.isNotEmpty && e.code != 'network'
            ? e.message
            : app.claimGone;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AccountTexts.of(context);
    final a = AuthMessages.of(context);
    final t = InvitationsMessages.of(context);
    final me = AppScope.of(context).me;
    final here = '/invitationer/messenger/${widget.token}';
    return FutureBuilder<MessengerClaim>(
      future: _claim,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const InvitationShell(
            children: [Center(child: CircularProgressIndicator())],
          );
        }
        if (snap.hasError) {
          return InvitationShell(
            children: [
              InvitationMessage(
                heading: app.claimGone,
                body: app.claimGoneHint,
              ),
              if (me != null) ...[
                PrimaryButton(
                  label: app.goToMessages,
                  onPressed: () => context.go('/beskeder'),
                ),
                gap8,
                OutlinedButton(
                  onPressed: () => context.go('/feed'),
                  child: Text(t.goToFeed),
                ),
              ] else
                PrimaryButton(
                  label: a.signIn,
                  onPressed: () => context.push(loginHref('/beskeder')),
                ),
            ],
          );
        }
        final claim = snap.data!;
        final words = claim.authorName.trim().split(RegExp(r'\s+'));
        final guessFirst = words.length > 1
            ? words.sublist(0, words.length - 1).join(' ')
            : (words.isEmpty ? '' : words.first);
        final guessLast = words.length > 1 ? words.last : '';
        return InvitationShell(
          askLanguage: me == null,
          children: [
            AuthHeading(app.claimTitle(claim.groupName)),
            gap8,
            Text(app.claimBody(claim.authorName, claim.messageCount)),
            gap16,
            if (me != null)
              PrimaryButton(
                label: app.claimButton,
                busy: _pending,
                onPressed: _take,
              )
            else
              _InlineSignup(
                here: here,
                intro: t.createAccountToJoin,
                firstName: guessFirst,
                lastName: guessLast,
                submit: (first, last, email) => AppScope.api(context)
                    .registerThroughClaim(
                      widget.token,
                      firstName: first,
                      lastName: last,
                      email: email,
                    ),
                sent: (context, email) => [
                  Text(
                    a.checkEmail,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  gap8,
                  msgText(t.emailSent(RichSpan.bold(email), claim.groupName)),
                  gap12,
                  Text(
                    t.hadAccount,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            if (_error != null) ...[gap12, ErrorLine(_error!)],
          ],
        );
      },
    );
  }
}

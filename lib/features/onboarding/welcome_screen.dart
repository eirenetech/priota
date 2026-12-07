import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/auth/widgets.dart';
import 'package:priota/features/invitations/widgets.dart';
import 'package:priota/features/onboarding/onboarding_api.dart';
import 'package:priota/features/onboarding/verification_widgets.dart';
import 'package:priota/l10n/app/account.dart';
import 'package:priota/l10n/theta/dm_invite.dart';
import 'package:priota/l10n/theta/verification_gate.dart';
import 'package:priota/l10n/theta/verify.dart';
import 'package:priota/l10n/theta/welcome.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/rich_content.dart' show openLink;

/// `/velkommen`: a new member's welcome (upstream `app/velkommen/page.tsx`).
/// Who invited them, what that person recommends, and where to find more.
/// Shown once (`POST /me/welcome/seen` as it shows). Once verification has
/// a date, it first asks for MitID; "Kig dig omkring først" skips that.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late final Future<Welcome> _welcome;
  Future<MyVerification>? _mine;
  bool _lookingAround = false;

  @override
  void initState() {
    super.initState();
    final api = AppScope.api(context);
    _welcome = api.welcome();
    api.markWelcomeSeen().catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final rule = verificationRuleOf(context);
    if (rule != null &&
        rule.requiredFrom != null &&
        !rule.isVerified &&
        !_lookingAround) {
      if (rule.enforced) {
        _mine ??= AppScope.api(context).myVerification();
      }
      return _verifyFirst(context, rule);
    }
    final t = WelcomeMessages.of(context);
    return AuthPage(
      back: '/feed',
      maxWidth: 480,
      children: [
        FutureBuilder<Welcome>(
          future: _welcome,
          builder: (context, snap) {
            final welcome = snap.data;
            final inviter = welcome?.inviter;
            final groups = welcome?.groups ?? const [];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (inviter != null) ...[
                  Row(
                    children: [
                      UserAvatar(
                        avatar: inviter.avatar,
                        name: inviter.name,
                        size: 48,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: msgText(t.invitedBy(inviter.name))),
                    ],
                  ),
                  gap16,
                ],
                AuthHeading(t.title),
                AuthIntro(t.intro),
                gap24,
                if (inviter != null && groups.isNotEmpty) ...[
                  msgText(
                    t.recommends(inviter.name),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  RecommendedGroupsList(groups: groups, signedIn: true),
                  gap24,
                ],
              ],
            );
          },
        ),
        Text(t.findMore, style: Theme.of(context).textTheme.titleSmall),
        gap8,
        OutlinedButton(
          onPressed: () => context.push('/soeg'),
          child: Text(t.search),
        ),
        gap8,
        OutlinedButton(
          onPressed: () => context.go('/grupper'),
          child: Text(t.explore),
        ),
        gap24,
        PrimaryButton(label: t.continue_, onPressed: () => context.go('/feed')),
      ],
    );
  }

  Widget _verifyFirst(BuildContext context, VerificationRule rule) {
    final tg = VerificationGateMessages.of(context);
    final ti = DmInviteMessages.of(context);
    return AuthPage(
      back: '/feed',
      maxWidth: 480,
      children: [
        AuthHeading(tg.signupTitle),
        AuthIntro(
          rule.enforced
              ? tg.enforcedBody
              : tg.announcedBody(formatRuleDate(context, rule.requiredFrom!)),
        ),
        gap16,
        if (_mine != null)
          FutureBuilder<MyVerification>(
            future: _mine,
            builder: (context, snap) {
              final mine = snap.data;
              if (mine == null) return const SizedBox.shrink();
              final groups = mine.heldJoinGroups.map((g) => g.name).toList();
              final chats = mine.heldConversationNames
                  .map((n) => n ?? ti.aGroupChat)
                  .toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (groups.isNotEmpty) ...[
                    msgText(tg.signupKept(joinNames(context, groups))),
                    gap16,
                  ],
                  if (chats.isNotEmpty) ...[
                    msgText(
                      ti.signupKeptConversations(
                        joinNames(context, chats),
                        chats.length,
                      ),
                    ),
                    gap16,
                  ],
                ],
              );
            },
          ),
        Text(tg.mitidPromise),
        gap16,
        const MitidButton(returnTo: '/velkommen'),
        gap12,
        OutlinedButton(
          onPressed: () => setState(() => _lookingAround = true),
          child: Text(tg.lookAroundFirst),
        ),
        TextButton(
          onPressed: () => showVerificationRequestDialog(context),
          child: Text(tg.noMitid),
        ),
        TextButton(
          onPressed: () => showVerificationWhyDialog(context),
          child: Text(tg.whyLink),
        ),
      ],
    );
  }
}

/// `/verificer?return=`: MitID (upstream `app/verificer/page.tsx`).
///
/// MitID goes through Theta's OIDC broker (Idura/Criipto), which only
/// returns to Theta's own website or to Theta's own app's `theta://`
/// scheme; Priota is neither. So the page says so, opens the website's
/// `/verificer` in the browser (signed in there with the same account, the
/// person confirms with MitID), and reads `GET /me/verification` when they
/// come back. "Har du ikke MitID?" asks for Theta's video meeting instead.
class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key, this.returnTo = '/feed'});

  /// `?return=`: a safe path, where "Fortsæt" and "Afbryd" go.
  final String returnTo;

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  late Future<MyVerification> _mine = AppScope.api(context).myVerification();
  bool _opened = false;
  bool _checking = false;
  bool _notYet = false;

  Future<void> _check() async {
    final auth = AppScope.read(context);
    setState(() {
      _checking = true;
      _notYet = false;
    });
    final next = auth.api.myVerification();
    setState(() {
      _mine = next;
    });
    try {
      final v = await next;
      if (v.isVerified) {
        // The badge, the rule and whatever being verified ran.
        await auth.refreshMe();
        // Anything still kept from an interrupted first run (upstream
        // `useCompleteHeld`); nothing to do is an empty answer.
        try {
          await auth.api.completeHeld();
        } on ApiException {
          // The website ran it already.
        }
      } else if (mounted) {
        setState(() => _notYet = true);
      }
    } on ApiException {
      // The FutureBuilder says so.
    }
    if (mounted) setState(() => _checking = false);
  }

  String get _continueHref => widget.returnTo.contains('?')
      ? '${widget.returnTo}&mitid=verified'
      : '${widget.returnTo}?mitid=verified';

  @override
  Widget build(BuildContext context) {
    final t = VerifyMessages.of(context);
    final tg = VerificationGateMessages.of(context);
    final app = AccountTexts.of(context);
    return AuthPage(
      back: widget.returnTo,
      maxWidth: 480,
      children: [
        FutureBuilder<MyVerification>(
          future: _mine,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done && !_checking) {
              return const Center(child: CircularProgressIndicator());
            }
            final mine = snap.data;
            if (mine != null && mine.isVerified) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.verified, size: 48),
                  gap12,
                  AuthHeading(t.verified),
                  AuthIntro(t.verifiedIntro),
                  gap24,
                  PrimaryButton(
                    label: t.continue_,
                    onPressed: () => context.go(_continueHref),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeading(t.title),
                AuthIntro(app.mitidInBrowser),
                gap24,
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0060E6),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.open_in_browser),
                  label: Text(app.mitidOpenBrowser),
                  onPressed: () async {
                    await openLink(
                      Uri(
                        path: '/verificer',
                        queryParameters: {'return': widget.returnTo},
                      ).toString(),
                    );
                    if (mounted) setState(() => _opened = true);
                  },
                ),
                if (_opened) ...[gap8, Text(app.mitidOpened)],
                gap12,
                OutlinedButton(
                  onPressed: _checking ? null : _check,
                  child: Text(app.mitidCheckAgain),
                ),
                if (_notYet) ...[gap8, ErrorLine(app.mitidNotYet)],
                if (snap.hasError) ...[
                  gap8,
                  ErrorLine(
                    snap.error is ApiException
                        ? (snap.error as ApiException).message
                        : t.unexpected,
                  ),
                ],
                const Divider(height: 48),
                Text(
                  tg.meetingHeading,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                gap8,
                VerificationRequestForm(existing: mine?.request),
                gap24,
                TextButton(
                  onPressed: () => showVerificationWhyDialog(context),
                  child: Text(tg.whyLink),
                ),
                TextButton(
                  onPressed: () => context.go(widget.returnTo),
                  child: Text(t.abort),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

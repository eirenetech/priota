import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/auth/session.dart';
import 'package:priota/features/auth/widgets.dart';
import 'package:priota/features/invitations/invitations_api.dart';
import 'package:priota/features/invitations/models.dart';
import 'package:priota/features/invitations/widgets.dart';
import 'package:priota/features/onboarding/verification_widgets.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/l10n/theta/c_sub_group_tree.dart';
import 'package:priota/l10n/theta/dm_invite.dart';
import 'package:priota/l10n/theta/invitations.dart';

/// A loading invitation page: the shell, and "Indlæser...".
Widget _loading(BuildContext context) => InvitationShell(
  children: [
    Center(child: Text(AuthMessages.of(context).loading)),
    gap16,
    const Center(child: CircularProgressIndicator()),
  ],
);

/// "Velkommen!": joined, and the parents joined with it, then the way in.
List<Widget> _joinedView(
  BuildContext context,
  String groupName,
  String slug,
  List<InviteChainGroup> alsoJoined,
) {
  final t = InvitationsMessages.of(context);
  final tt = CSubGroupTreeMessages.of(context);
  final parents = alsoJoined.reversed.map((g) => g.name).toList();
  return [
    InvitationMessage(
      heading: t.welcome,
      body: parents.isNotEmpty
          ? tt.nowMemberOfAll([groupName, ...parents])
          : t.nowMember(RichSpan.bold(groupName)),
    ),
    PrimaryButton(
      label: msgPlain(tt.goTo(groupName)),
      onPressed: () => context.go('/grupper/$slug'),
    ),
  ];
}

/// `/invitationer/:token`: a personal group invitation (upstream
/// `app/invitationer/[token]/page.tsx`). Preview for everybody; a guest
/// signs in (and comes back) or makes the account the invitation names;
/// signed in, accept or "Nej tak". A spent invitation is `410` ("already
/// used"), anything else "not valid", and neither says a word about the
/// group. Signed in as somebody else, the server's refusal is said.
class InviteScreen extends StatefulWidget {
  const InviteScreen({super.key, required this.token});

  final String token;

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  late Future<PublicInvite> _invite;
  String? _outcome;
  InviteAccepted? _accepted;
  String? _error;
  bool _held = false;
  bool _acting = false;
  bool _accepting = false;

  String get _here => '/invitationer/${widget.token}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  String? _loadedFor;

  void _load() {
    // Read again when the reader signs in or out: `alreadyMember` is theirs.
    final me = AppScope.of(context).me?.id.toString() ?? '';
    if (_loadedFor == me) return;
    _loadedFor = me;
    _invite = AppScope.api(context).publicInvite(widget.token);
  }

  void _handleError(ApiException e) {
    final a = AuthMessages.of(context);
    final signedIn = AppScope.read(context).me != null;
    if (e.code == 'joinHeld') {
      setState(() => _held = true);
    } else if (signedIn && e.code == 'forbidden') {
      setState(() => _error = e.message);
    } else if (e.code == 'forbidden' || e.isUnauthenticated) {
      context.push(loginHref(_here));
    } else {
      setState(() => _error = a.somethingWentWrong);
    }
  }

  Future<void> _answer(bool accept) async {
    // One answer per invitation: a double press sends one.
    if (_acting) return;
    final api = AppScope.api(context);
    setState(() {
      _acting = true;
      _accepting = accept;
      _error = null;
    });
    try {
      if (accept) {
        final r = await api.acceptInvite(widget.token);
        if (!mounted) return;
        setState(() {
          _accepted = r;
          _outcome = 'accepted';
        });
      } else {
        await api.declineInvite(widget.token);
        if (!mounted) return;
        setState(() => _outcome = 'declined');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _acting = false);
      _handleError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = InvitationsMessages.of(context);
    final tt = CSubGroupTreeMessages.of(context);
    final a = AuthMessages.of(context);
    final me = AppScope.of(context).me;
    return FutureBuilder<PublicInvite>(
      future: _invite,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return _loading(context);
        }
        if (snap.hasError) {
          final err = snap.error;
          final spent = err is ApiException && err.code == 'gone';
          return InvitationShell(
            children: [
              InvitationMessage(
                heading: spent ? t.inviteUsedHeading : t.invalidInviteHeading,
                body: spent ? t.inviteUsed : t.inviteInvalid,
              ),
            ],
          );
        }
        final invite = snap.data!;
        final name = invite.groupName;
        if (invite.alreadyMember) {
          return InvitationShell(
            children: [
              InvitationMessage(
                heading: t.alreadyMember(name),
                body: t.nothingMore,
              ),
              PrimaryButton(
                label: t.goToGroup,
                onPressed: () => context.go('/grupper/${invite.groupSlug}'),
              ),
            ],
          );
        }
        if (_outcome == 'accepted') {
          final slug = _accepted?.group.slug ?? '';
          return InvitationShell(
            children: _joinedView(
              context,
              name,
              slug.isNotEmpty ? slug : invite.groupSlug,
              _accepted?.alsoJoined ?? const [],
            ),
          );
        }
        if (_outcome == 'declined') {
          return InvitationShell(
            children: [
              InvitationMessage(
                heading: t.declinedHeading,
                body: t.declined(name),
              ),
              PrimaryButton(
                label: t.goToFeed,
                onPressed: () => context.go('/feed'),
              ),
            ],
          );
        }
        final rule = verificationRuleOf(context);
        return InvitationShell(
          children: [
            InvitationHero(
              name: name,
              coverUrl: invite.groupCoverImageUrl,
              inviter: invite.inviter,
              descriptionHtml: invite.groupDescriptionHtml,
              extra: [
                if (invite.alsoJoins.isNotEmpty)
                  msgText(
                    tt.alsoJoins(invite.alsoJoins.map((g) => g.name).toList()),
                  ),
              ],
            ),
            if (me == null)
              invite.isExistingUser
                  ? PrimaryButton(
                      label: t.signInToTheta,
                      onPressed: () => context.push(loginHref(_here)),
                    )
                  : InvitationGuestActions(
                      signInHref: loginHref(_here),
                      signUpHref:
                          '/login/opret-konto?invite=${Uri.encodeComponent(widget.token)}',
                    )
            else
              KeptJoinBuilder(
                group: invite.groupSlug,
                builder: (context, kept) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if ((rule?.readOnly ?? false) && !_held && !kept) ...[
                      InvitationMitidAsk(here: _here),
                      gap16,
                    ],
                    if (_error != null) ...[ErrorLine(_error!), gap16],
                    if (_held || kept)
                      HeldJoinNotice(returnTo: '/grupper/${invite.groupSlug}')
                    else ...[
                      PrimaryButton(
                        label: t.acceptInvitation,
                        busyLabel: _accepting
                            ? a.oneMoment
                            : t.acceptInvitation,
                        busy: _acting,
                        onPressed: () => _answer(true),
                      ),
                      gap8,
                      TextButton(
                        onPressed: _acting ? null : () => _answer(false),
                        child: Text(t.noThanks),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// `/invitationer/link/:token`: a group's open invitation link (upstream
/// `InviteLinkClient.tsx`). Signed in: "Bliv medlem". A guest: sign in and
/// come back, or the open sign-up that joins through this link. Revoked and
/// never-existed are one screen.
class InviteLinkScreen extends StatefulWidget {
  const InviteLinkScreen({super.key, required this.token});

  final String token;

  @override
  State<InviteLinkScreen> createState() => _InviteLinkScreenState();
}

class _InviteLinkScreenState extends State<InviteLinkScreen> {
  late Future<(PublicGroupInviteLink, bool)> _load;
  String? _loadedFor;
  String? _error;
  bool _held = false;
  bool _joining = false;
  InviteAccepted? _joined;

  String get _here => '/invitationer/link/${widget.token}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final me = AppScope.of(context).me?.id.toString() ?? '';
    if (_loadedFor == me) return;
    _loadedFor = me;
    final api = AppScope.api(context);
    final signedIn = me.isNotEmpty;
    _load = () async {
      final link = await api.publicInviteLink(widget.token);
      // Is the reader already in? (OSO-580) A link followed again is not a
      // request to join. Only asked of somebody signed in.
      var member = false;
      if (signedIn && link.groupSlug.isNotEmpty) {
        try {
          final res = await api.get('/groups/${link.groupSlug}');
          final g = res.data;
          if (g is Map) {
            final vm = g['viewerMembership'];
            member = vm is Map && vm['status'] == 'active';
          }
        } on ApiException {
          member = false;
        }
      }
      return (link, member);
    }();
  }

  Future<void> _join() async {
    if (_joining) return;
    final t = InvitationsMessages.of(context);
    final a = AuthMessages.of(context);
    setState(() {
      _joining = true;
      _error = null;
    });
    try {
      final r = await AppScope.api(context).joinViaInviteLink(widget.token);
      if (mounted) setState(() => _joined = r);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _joining = false;
        if (e.code == 'joinHeld') {
          _held = true;
        } else {
          _error = e.code == 'forbidden' ? t.noAccess : a.somethingWentWrong;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = InvitationsMessages.of(context);
    final tt = CSubGroupTreeMessages.of(context);
    final a = AuthMessages.of(context);
    final me = AppScope.of(context).me;
    return FutureBuilder<(PublicGroupInviteLink, bool)>(
      future: _load,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return _loading(context);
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
        final (link, member) = snap.data!;
        final name = link.groupName;
        if (_joined != null) {
          return InvitationShell(
            children: _joinedView(
              context,
              name,
              link.groupSlug,
              _joined!.alsoJoined,
            ),
          );
        }
        if (member) {
          return InvitationShell(
            children: [
              InvitationMessage(
                heading: t.alreadyMember(name),
                body: t.nothingMore,
              ),
              PrimaryButton(
                label: t.goToGroup,
                onPressed: () => context.go('/grupper/${link.groupSlug}'),
              ),
            ],
          );
        }
        final rule = verificationRuleOf(context);
        return InvitationShell(
          askLanguage: me == null,
          children: [
            InvitationHero(
              name: name,
              coverUrl: link.groupCoverImageUrl,
              inviter: link.inviter,
              descriptionHtml: link.groupDescriptionHtml,
              extra: [
                if (link.alsoJoins.isNotEmpty)
                  msgText(
                    tt.alsoJoins(link.alsoJoins.map((g) => g.name).toList()),
                  ),
              ],
            ),
            if (me == null)
              InvitationGuestActions(
                signInHref: loginHref(_here),
                signUpHref:
                    '/login/opret-konto?link=${Uri.encodeComponent(widget.token)}',
              )
            else
              KeptJoinBuilder(
                group: link.groupSlug,
                builder: (context, kept) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if ((rule?.readOnly ?? false) && !_held && !kept) ...[
                      InvitationMitidAsk(here: _here),
                      gap16,
                    ],
                    if (_error != null) ...[ErrorLine(_error!), gap16],
                    if (_held || kept)
                      HeldJoinNotice(returnTo: '/grupper/${link.groupSlug}')
                    else
                      PrimaryButton(
                        label: a.join,
                        busyLabel: a.oneMoment,
                        busy: _joining,
                        onPressed: _join,
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// `/invitationer/samtale/:token`: a group conversation's link (upstream
/// `ConversationInviteClient.tsx`). Signed in: "Gå med i samtalen", then
/// into it; already in it, straight there. A guest: sign in, or the open
/// sign-up that joins the chat once the account exists. What it shows is
/// all a stranger may know: the chat's name, who invited, how many are in.
class ConversationInviteScreen extends StatefulWidget {
  const ConversationInviteScreen({super.key, required this.token});

  final String token;

  @override
  State<ConversationInviteScreen> createState() =>
      _ConversationInviteScreenState();
}

class _ConversationInviteScreenState extends State<ConversationInviteScreen> {
  late Future<PublicConversationInviteLink> _link;
  String? _loadedFor;
  String? _error;
  bool _held = false;
  bool _joining = false;
  String? _refused;
  bool _redirected = false;

  String get _here => '/invitationer/samtale/${widget.token}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final me = AppScope.of(context).me?.id.toString() ?? '';
    if (_loadedFor == me) return;
    _loadedFor = me;
    _link = AppScope.api(context).publicConversationInviteLink(widget.token);
  }

  Future<void> _join() async {
    if (_joining) return;
    final a = AuthMessages.of(context);
    setState(() {
      _joining = true;
      _error = null;
    });
    try {
      final id = await AppScope.api(context)
          .joinViaConversationInviteLink(widget.token);
      if (mounted) context.go('/beskeder/$id');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _joining = false;
        switch (e.code) {
          case 'joinHeld':
            _held = true;
          case 'notFound':
            _refused = 'dead';
          case 'validationFailed':
            _refused = 'full';
          default:
            _error = a.somethingWentWrong;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = DmInviteMessages.of(context);
    final ti = InvitationsMessages.of(context);
    final me = AppScope.of(context).me;
    return FutureBuilder<PublicConversationInviteLink>(
      future: _link,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return _loading(context);
        }
        if (snap.hasError || _refused == 'dead') {
          return InvitationShell(
            children: [
              InvitationMessage(
                heading: ti.invalidLinkHeading,
                body: ti.invalidLink,
              ),
            ],
          );
        }
        if (_refused == 'full') {
          return InvitationShell(
            children: [
              InvitationMessage(heading: t.fullHeading, body: t.fullBody),
            ],
          );
        }
        final link = snap.data!;
        // Already seated: the link is the way into the chat.
        if (me != null &&
            link.alreadyParticipant &&
            link.conversationId != null) {
          if (!_redirected) {
            _redirected = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) context.go('/beskeder/${link.conversationId}');
            });
          }
          return InvitationShell(children: [Center(child: Text(t.opening))]);
        }
        final rule = verificationRuleOf(context);
        return InvitationShell(
          askLanguage: me == null,
          children: [
            InvitationHero(
              name: link.conversationName != null
                  ? msgPlain(t.theGroupChat(link.conversationName!))
                  : t.aGroupChat,
              inviter: link.inviter,
              icon: Icons.forum_outlined,
              extra: [
                msgText(
                  t.peopleIn(link.participantCount),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            if (me == null)
              InvitationGuestActions(
                signInHref: loginHref(_here),
                signUpHref:
                    '/login/opret-konto?samtale=${Uri.encodeComponent(widget.token)}',
              )
            else ...[
              if ((rule?.readOnly ?? false) && !_held) ...[
                InvitationMitidAsk(here: _here, title: t.mitidRequiredTitle),
                gap16,
              ],
              if (_error != null) ...[ErrorLine(_error!), gap16],
              if (_held) ...[
                Semantics(
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.heldTitle,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(t.heldBody),
                      ],
                    ),
                  ),
                ),
                gap12,
                MitidButton(returnTo: _here),
              ] else
                PrimaryButton(
                  label: t.join,
                  busyLabel: AuthMessages.of(context).oneMoment,
                  busy: _joining,
                  onPressed: _join,
                ),
            ],
          ],
        );
      },
    );
  }
}

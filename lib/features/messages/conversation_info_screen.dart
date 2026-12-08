import 'package:material_ui/material_ui.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/theme/skin_widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/messages/messages_api.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/features/messages/participants.dart';
import 'package:priota/features/messages/widgets/add_participants.dart';
import 'package:priota/features/messages/widgets/conversation_actions.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/dm_invite.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/l10n/theta/dms_compose.dart';
import 'package:priota/l10n/theta/dms_menu.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';

/// "Medlem i 3 uger" (`membershipTenure` upstream).
String membershipTenure(DateTime? joinedAt, DmsMessages t, {DateTime? now}) {
  if (joinedAt == null) return t.tenureMember;
  final days = (now ?? DateTime.now()).difference(joinedAt).inDays;
  if (days < 1) return t.tenureToday;
  if (days < 7) return t.tenureDays(days);
  if (days < 60) return t.tenureWeeks(days ~/ 7);
  if (days < 365) return t.tenureMonths(days ~/ 30);
  return t.tenureYears(days ~/ 365, (days % 365) ~/ 30);
}

/// `/beskeder/om/:id`: who is in the conversation, the groups you share,
/// and what can be done with it (`ConversationDetailsContent` upstream, with
/// the native info screen's mute, rename, link and leave).
class ConversationInfoScreen extends StatefulWidget {
  const ConversationInfoScreen({super.key, required this.conversationId});

  final int? conversationId;

  @override
  State<ConversationInfoScreen> createState() => _ConversationInfoScreenState();
}

class _ConversationInfoScreenState extends State<ConversationInfoScreen> {
  Conversation? _c;
  Object? _error;
  bool _loading = true;
  bool _rejoining = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final id = widget.conversationId;
    if (id == null) {
      setState(() {
        _loading = false;
        _error = ApiException(404, 'notFound', '');
      });
      return;
    }
    try {
      final c = await AppScope.api(context).conversation(id);
      if (!mounted) return;
      setState(() {
        _c = c;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _remove(UserSummary u) async {
    final ti = DmInviteMessages.of(context);
    final name = personName(u, DmsMessages.of(context));
    final ok = await showConfirmDialog(
      context,
      title: ti.removeTitle(name),
      body: ti.removeBody(name),
      confirmLabel: ti.remove,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      final c = await AppScope.api(context).removeParticipant(_c!.id, u.id);
      if (mounted) setState(() => _c = c);
    } catch (_) {
      if (mounted) showToast(context, ti.removeFailed);
    }
  }

  Future<void> _rejoin() async {
    setState(() => _rejoining = true);
    try {
      await AppScope.api(context).rejoinConversation(_c!.id);
      if (mounted) context.go('/beskeder/${_c!.id}');
    } catch (_) {
      if (!mounted) return;
      setState(() => _rejoining = false);
      showToast(context, DmsComposeMessages.of(context).rejoinFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = DmsMessages.of(context);
    final err = _error;
    return Scaffold(
      appBar: AppBar(
        title: barTitle(context, Text(t.aboutConversation)),
        actions: [DesktopRefreshButton(onPressed: _load)],
      ),
      body: _loading
          ? const LoadingView()
          : err != null || _c == null
          ? (err is ApiException &&
                    (err.code == 'notFound' || err.status == 404)
                ? EmptyView(text: t.notFound)
                : ErrorView(
                    error: ApiException(0, 'threadFailed', t.threadFailed),
                    onRetry: _load,
                  ))
          : LayoutBuilder(
              builder: (context, constraints) => RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: isStudio(context)
                      ? pagePadding(context, constraints.maxWidth)
                      : readablePadding(constraints.maxWidth, vertical: 16),
                  children: isStudio(context)
                      // Studio skins: the heading over one panel.
                      ? [
                          SkinPageHeading(t.aboutConversation),
                          PanelGroup(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: _content(context, _c!),
                            ),
                          ),
                        ]
                      : _content(context, _c!),
                ),
              ),
            ),
    );
  }

  List<Widget> _content(BuildContext context, Conversation c) {
    final t = DmsMessages.of(context);
    final tm = DmsMenuMessages.of(context);
    final ti = DmInviteMessages.of(context);
    final theme = Theme.of(context);
    final participants = otherParticipants(c.participants);
    final self = c.self;
    final title = conversationTitle(c, t);
    final tp = titleParticipants(c);
    final gone = !c.isGroup && c.group == null && tp.allLeft ? tp : null;
    final common = c.sharedGroups
        .where((g) => g.members.length == participants.length)
        .toList();
    final groupsByUser = <int, List<(GroupSummary, DateTime?)>>{};
    for (final g in c.sharedGroups) {
      for (final m in g.members) {
        (groupsByUser[m.user.id] ??= []).add((g.group, m.joinedAt));
      }
    }
    final group = c.group;
    final unmute = unmuteLabel(context, c);
    final more =
        c.participantCount - participants.length - (self != null ? 1 : 0);

    Widget person(
      UserSummary u, {
      List<Widget> lines = const [],
      bool removable = false,
      String? extra,
    }) {
      final name = personName(u, t);
      return ListTile(
        leading: UserAvatar(avatar: u.avatar, name: name, size: 36),
        title: Text(extra == null ? name : '$name · $extra'),
        subtitle: lines.isEmpty
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: lines,
              ),
        onTap: () => context.push('/profil/${u.id}'),
        trailing: removable
            ? IconButton(
                tooltip: ti.removePerson(name),
                icon: const Icon(Icons.person_remove_outlined),
                onPressed: () => _remove(u),
              )
            : null,
      );
    }

    return [
      Center(
        child: UserAvatar(avatar: c.avatar, name: title, size: 72),
      ),
      const SizedBox(height: 8),
      Text(
        title,
        textAlign: TextAlign.center,
        style: theme.textTheme.titleLarge,
      ),
      if (group == null && c.name != null && participants.isNotEmpty)
        Text(
          participantNames(participants, t),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      if (c.isGroup)
        Text(
          t.participantCount(c.participantCount),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      const SizedBox(height: 12),
      if (group != null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: msgWidget(
            t.groupChatFor(
              RichSpan.link(group.name, '/grupper/${group.slug}'),
              group.name,
            ),
            textAlign: TextAlign.center,
          ),
        )
      else if (common.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            alignment: WrapAlignment.center,
            children: [
              Text(participants.length == 1 ? t.bothMembersOf : t.allMembersOf),
              for (var i = 0; i < common.length; i++) ...[
                Text(t.listSeparator(i, common.length)),
                InkWell(
                  onTap: () => openGroup(context, common[i].group.slug),
                  child: Text(
                    common[i].group.name,
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      if (c.state == 'left')
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _rejoining ? null : _rejoin,
            child: Text(DmsComposeMessages.of(context).returnToConversation),
          ),
        ),
      const Divider(height: 32),
      _Heading(t.participantsHeading),
      if ((c.isGroup || c.isSelfConversation) && self != null)
        person(self, extra: t.youParticipant),
      for (final u in participants)
        person(
          u,
          removable: c.canDo('removeParticipants'),
          lines: group != null
              ? const []
              : (groupsByUser[u.id] ?? const []).isEmpty
              ? [Text(t.noSharedGroupsWithYou)]
              : [
                  for (final (g, joined) in groupsByUser[u.id]!)
                    Text('${g.name} · ${membershipTenure(joined, t)}'),
                ],
        ),
      if (gone != null)
        for (final u in gone.users) person(u, lines: [Text(t.allLeft)]),
      if (gone?.deleted ?? false)
        ListTile(
          leading: UserAvatar(avatar: c.avatar, name: t.deletedPerson),
          title: Text(t.deletedPerson),
          subtitle: Text(t.allLeft),
        ),
      if (group != null && more > 0)
        TextButton(
          onPressed: () => context.push('/grupper/${group.slug}/medlemmer'),
          child: Text(t.andMoreMembers(more)),
        ),
      if (canAddAnyone(c))
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: OutlinedButton.icon(
            icon: const Icon(Icons.person_add_alt),
            label: Text(tm.addParticipants),
            onPressed: () async {
              final updated = await showAddParticipants(context, c);
              if (updated != null && mounted) setState(() => _c = updated);
            },
          ),
        ),
      if (c.canDo('inviteLink') || c.canDo('removeParticipants')) ...[
        const Divider(height: 32),
        _Heading(ti.shareLink),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: c.canDo('inviteLink')
              ? InviteLinkSection(
                  conversationId: c.id,
                  canRevoke: c.canDo('removeParticipants'),
                )
              : _RevokeOnly(conversationId: c.id),
        ),
      ],
      const Divider(height: 32),
      if (c.canDo('mute'))
        ListTile(
          leading: Icon(
            unmute != null
                ? Icons.notifications_off_outlined
                : Icons.notifications_none,
          ),
          title: Text(unmute ?? tm.mute),
          onTap: () async {
            final bool changed;
            if (unmute != null) {
              changed = await unmuteAndReport(context, c);
            } else {
              changed = await pickMuteAndApply(context, c);
            }
            if (changed) await _load();
          },
        ),
      if (c.postCardPush != null)
        SwitchListTile(
          secondary: const Icon(Icons.campaign_outlined),
          title: Text(tm.postCardPush),
          value: c.postCardPush!,
          onChanged: (on) async {
            try {
              await AppScope.api(context).setPostCardPush(c.id, on);
              await _load();
            } catch (_) {
              if (context.mounted) showToast(context, tm.muteFailed);
            }
          },
        ),
      if (c.canDo('rename'))
        ListTile(
          leading: const Icon(Icons.drive_file_rename_outline),
          title: Text(c.name != null ? tm.rename : tm.giveName),
          onTap: () async {
            final renamed = await renameDialog(
              context,
              c,
              placeholder: conversationTitle(c, t, ignoreName: true),
            );
            if (renamed != null && mounted) setState(() => _c = renamed);
          },
        ),
      if (c.canDo('leave'))
        ListTile(
          leading: Icon(Icons.logout, color: theme.colorScheme.error),
          title: Text(
            tm.leaveConversation,
            style: TextStyle(color: theme.colorScheme.error),
          ),
          onTap: () async {
            if (await confirmAndLeave(context, c) && context.mounted) {
              context.go('/beskeder');
            }
          },
        ),
    ];
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

/// The conversation is full, so no new link, but the old one can be closed.
class _RevokeOnly extends StatefulWidget {
  const _RevokeOnly({required this.conversationId});

  final int conversationId;

  @override
  State<_RevokeOnly> createState() => _RevokeOnlyState();
}

class _RevokeOnlyState extends State<_RevokeOnly> {
  bool _done = false;
  bool _failed = false;

  Future<void> _revoke() async {
    final ti = DmInviteMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: ti.revokeTitle,
      body: ti.revokeBody,
      confirmLabel: ti.revokeLink,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await AppScope.api(context).revokeInviteLink(widget.conversationId);
      if (mounted) setState(() => _done = true);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ti = DmInviteMessages.of(context);
    if (_done) return Text(ti.revoked);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton(onPressed: _revoke, child: Text(ti.revokeLink)),
        if (_failed)
          Text(
            ti.revokeFailed,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/l10n/theta/c_sub_group_tree.dart';
import 'package:priota/l10n/theta/groups_admin2.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';

/// `/grupper/:slug/admin/invitationer` (upstream `InvitationsBody`): the
/// open invitation link, inviting a person by name or e-mail, the pending
/// invitations, and who may invite. Administrators only.
class InvitationsScreen extends StatelessWidget {
  const InvitationsScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) => AdminGroupPage(
    slug: slug,
    title: (c) => GroupsAdmin2Messages.of(c).invitations,
    allowed: AdminGroupPage.administers,
    builder: (context, scope) {
      final g = scope.group;
      return AdminListView(
        onRefresh: scope.reload,
        children: [
          OpenInviteLink(scope: scope),
          InvitePerson(scope: scope),
          if (g.privacyLevel != 'public_group' && g.audience != 'members_only')
            WhoCanInvite(scope: scope),
        ],
      );
    },
  );
}

Future<bool> _copy(String text) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    return true;
  } catch (_) {
    return false;
  }
}

/// The group's one open link: create (and copy), copy, delete.
class OpenInviteLink extends StatefulWidget {
  const OpenInviteLink({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<OpenInviteLink> createState() => _OpenInviteLinkState();
}

class _OpenInviteLinkState extends State<OpenInviteLink> {
  GroupInviteLink? _link;
  String? _url;
  bool _loading = true;
  bool _creating = false;
  bool _copied = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = AppScope.api(context);
    try {
      final link = await api.groupInviteLink(widget.scope.slug);
      String? url;
      if (link != null) url = await api.groupInviteLinkUrl(link.id);
      if (mounted) {
        setState(() {
          _link = link;
          _url = url;
        });
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _create() async {
    final t = GroupsAdmin2Messages.of(context);
    final api = AppScope.api(context);
    setState(() {
      _creating = true;
      _status = null;
    });
    try {
      final link = await api.createGroupInviteLink(widget.scope.slug);
      final url = await api.groupInviteLinkUrl(link.id);
      if (!mounted) return;
      setState(() {
        _link = link;
        _url = url;
      });
      final copied = await _copy(url);
      if (mounted) {
        setState(() {
          _copied = copied;
          if (!copied) _status = t.couldNotCopyLink;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _status = t.couldNotCreateLink);
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Future<void> _copyUrl() async {
    final t = GroupsAdmin2Messages.of(context);
    final ok = await _copy(_url!);
    if (mounted) {
      setState(() {
        _copied = ok;
        _status = ok ? null : t.couldNotCopyLink;
      });
    }
  }

  Future<void> _delete() async {
    final t = GroupsAdmin2Messages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: t.deleteLinkTitle,
      body: t.deleteLinkDescription,
      confirmLabel: t.delete,
      destructive: true,
    );
    if (!ok || !mounted || _link == null) return;
    try {
      await AppScope.api(context).revokeGroupInviteLink(_link!.id);
      if (mounted) {
        setState(() {
          _link = null;
          _url = null;
          _copied = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(
          () => _status = e.code == 'notFound'
              ? t.linkAlreadyDeleted
              : t.couldNotDeleteLink,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdmin2Messages.of(context);
    final tt = CSubGroupTreeMessages.of(context);
    final link = _link;
    return AdminCard(
      title: t.openLink,
      subtitle: t.openLinkHelp,
      children: [
        if (_loading)
          const LoadingView()
        else if (link != null) ...[
          SelectableText(_url ?? t.fetchingLink),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: _url == null ? null : _copyUrl,
                child: Text(_copied ? t.copiedBang : t.copy),
              ),
              TextButton(onPressed: _delete, child: Text(t.delete)),
            ],
          ),
          const SizedBox(height: 4),
          Text(t.joinCount(link.joinCount)),
          if (link.alsoJoins.isNotEmpty) Text(tt.linkAlsoJoins(link.alsoJoins)),
        ] else
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: _creating ? null : _create,
              child: Text(_creating ? t.creating : t.createLink),
            ),
          ),
        if (_status != null) AlertText(_status!),
      ],
    );
  }
}

/// Invite by name (people one shares a group with) or by e-mail, and the
/// invitations still pending under it.
class InvitePerson extends StatefulWidget {
  const InvitePerson({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<InvitePerson> createState() => _InvitePersonState();
}

class _InvitePersonState extends State<InvitePerson> {
  final _field = TextEditingController();
  Timer? _debounce;
  List<UserSummary> _hits = const [];
  bool _sending = false;
  (bool, String)? _result;
  String? _parents;
  final _sentKey = GlobalKey<_SentInvitationsState>();

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _debounce?.cancel();
    _field.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    setState(() {});
    _debounce?.cancel();
    final q = v.trim();
    if (q.length < 2 || q.contains('@')) {
      setState(() => _hits = const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 250), () async {
      try {
        final hits = await AppScope.api(context).searchInvitees(q);
        if (mounted && _field.text.trim() == q) setState(() => _hits = hits);
      } catch (_) {}
    });
  }

  Future<void> _send({String? email, UserSummary? user}) async {
    final t = GroupsAdmin2Messages.of(context);
    final tt = CSubGroupTreeMessages.of(context);
    setState(() {
      _sending = true;
      _hits = const [];
    });
    try {
      final invite = await AppScope.api(context).createInvite(
        widget.scope.slug,
        email: email,
        userId: user?.id,
        idempotencyKey: const Uuid().v4(),
      );
      if (!mounted) return;
      final who = invite.user?.name ?? invite.email ?? email ?? '';
      setState(() {
        _field.clear();
        _parents = invite.alsoJoins.isEmpty
            ? null
            : tt.inviteeAlsoJoins(who, invite.alsoJoins);
        _result = (
          true,
          invite.user != null
              ? t.invitationSentTo(invite.user!.name ?? who)
              : t.invitationSent,
        );
      });
      _sentKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _parents = null;
          _result = (false, e.message);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _parents = null;
          _result = (false, t.somethingWentWrong);
        });
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdmin2Messages.of(context);
    final text = _field.text.trim();
    final isEmail = _email.hasMatch(text);
    final scheme = Theme.of(context).colorScheme;
    return AdminCard(
      title: t.invitePerson,
      children: [
        TextField(
          controller: _field,
          enabled: !_sending,
          decoration: InputDecoration(
            hintText: t.namePlaceholder,
            prefixIcon: const Icon(Icons.person_search_outlined),
          ),
          onChanged: _onChanged,
          onSubmitted: (_) {
            if (isEmail) _send(email: text);
          },
        ),
        if (isEmail)
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: Text(t.sendInvitationTo(text)),
            onTap: _sending ? null : () => _send(email: text),
          ),
        for (final u in _hits)
          ListTile(
            leading: UserAvatar(avatar: u.avatar, name: u.name, size: 32),
            title: Text(u.displayName),
            onTap: _sending ? null : () => _send(user: u),
          ),
        const SizedBox(height: 6),
        Text(t.inviteHelp, style: Theme.of(context).textTheme.bodySmall),
        if (_result != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _result!.$2,
              style: TextStyle(
                color: _result!.$1 ? scheme.primary : scheme.error,
              ),
            ),
          ),
        if (_parents != null) Text(_parents!),
        SentInvitations(key: _sentKey, slug: widget.scope.slug),
      ],
    );
  }
}

class SentInvitations extends StatefulWidget {
  const SentInvitations({super.key, required this.slug});
  final String slug;

  @override
  State<SentInvitations> createState() => _SentInvitationsState();
}

class _SentInvitationsState extends State<SentInvitations> {
  late final PagedItems<Invite> _list = PagedItems(
    (cursor) => AppScope.api(context).groupInvites(widget.slug, cursor: cursor),
  );
  int? _resending;
  int? _copiedId;
  (int, bool, String)? _status;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    await _list.refresh();
    if (mounted) setState(() {});
  }

  Future<void> _resend(Invite invite) async {
    final t = GroupsAdmin2Messages.of(context);
    setState(() {
      _resending = invite.id;
      _status = null;
    });
    try {
      await AppScope.api(context).resendInvite(invite.id);
      if (mounted) {
        setState(() => _status = (invite.id, true, t.invitationResent));
      }
    } on ApiException catch (e) {
      final msg = e.code == 'notFound'
          ? t.invitationNoLongerValid
          : e.code == 'rateLimited'
          ? t.waitBeforeResend
          : t.somethingWentWrong;
      if (mounted) setState(() => _status = (invite.id, false, msg));
    } finally {
      if (mounted) setState(() => _resending = null);
    }
  }

  Future<void> _copyLink(Invite invite) async {
    final t = GroupsAdmin2Messages.of(context);
    setState(() => _status = null);
    try {
      final url = await AppScope.api(context).inviteUrl(invite.id);
      final ok = await _copy(url);
      if (!mounted) return;
      setState(() {
        if (ok) {
          _copiedId = invite.id;
        } else {
          _status = (invite.id, false, t.couldNotCopyLink);
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() => _status = (invite.id, false, t.couldNotFetchLink));
      }
    }
  }

  Future<void> _revoke(Invite invite, String label) async {
    final t = GroupsAdmin2Messages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: t.deleteInvitationTitle,
      body: t.deleteInvitationDescription(label),
      confirmLabel: t.delete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await AppScope.api(context).revokeInvite(invite.id);
      await refresh();
    } on ApiException catch (e) {
      if (mounted) {
        setState(
          () => _status = (
            invite.id,
            false,
            e.code == 'notFound'
                ? t.invitationNoLongerValid
                : t.couldNotDeleteInvitation,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdmin2Messages.of(context);
    final invites = _list.items;
    if (invites.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 32),
        Text(
          t.pendingInvitations,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        for (final invite in invites)
          Builder(
            builder: (context) {
              final name = invite.user?.name ?? invite.email ?? '';
              final status = _status?.$1 == invite.id ? _status : null;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        invite.user != null
                            ? UserAvatar(
                                avatar: invite.user!.avatar,
                                name: name,
                                size: 28,
                              )
                            : const Icon(Icons.mail_outline),
                        const SizedBox(width: 8),
                        Expanded(child: Text(name)),
                        if (invite.createdAt != null)
                          Flexible(
                            child: Text(
                              t.sentOn(shortDate(context, invite.createdAt!)),
                              style: Theme.of(context).textTheme.bodySmall,
                              textAlign: TextAlign.end,
                            ),
                          ),
                      ],
                    ),
                    if (status != null)
                      Text(
                        status.$3,
                        style: TextStyle(
                          color: status.$2 ? scheme.primary : scheme.error,
                        ),
                      ),
                    Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: _resending == invite.id
                              ? null
                              : () => _resend(invite),
                          child: Text(
                            _resending == invite.id ? t.sending : t.resend,
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => _copyLink(invite),
                          child: Text(
                            _copiedId == invite.id ? t.copiedBang : t.copyLink,
                          ),
                        ),
                        TextButton(
                          onPressed: () => _revoke(
                            invite,
                            name.isEmpty ? t.theInvitation : name,
                          ),
                          child: Text(t.delete),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        if (_list.hasMore)
          ShowMoreButton(
            label: t.showMore,
            loadingLabel: t.loading,
            loading: _list.loading,
            onPressed: () async {
              setState(() {});
              await _list.more();
              if (mounted) setState(() {});
            },
          ),
      ],
    );
  }
}

/// Members, moderators or admins: who may invite to a non-public group.
class WhoCanInvite extends StatefulWidget {
  const WhoCanInvite({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<WhoCanInvite> createState() => _WhoCanInviteState();
}

class _WhoCanInviteState extends State<WhoCanInvite> {
  String? _chosen;
  String? _error;

  Future<void> _choose(String next) async {
    final t = GroupsAdmin2Messages.of(context);
    final api = AppScope.api(context);
    setState(() {
      _chosen = next;
      _error = null;
    });
    try {
      final g = await api.updateGroup(widget.scope.slug, {
        'whoCanInvite': next,
      });
      widget.scope.replace(g);
      if (mounted && _chosen == next) setState(() => _chosen = null);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _chosen = null;
          _error = e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _chosen = null;
          _error = t.couldNotSaveInvitePolicy;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdmin2Messages.of(context);
    final value = _chosen ?? widget.scope.group.whoCanInvite;
    final options = [
      ('members', t.inviteByMembers, t.inviteByMembersHelp, true),
      ('moderators', t.inviteByModerators, t.inviteByModeratorsHelp, false),
      ('admins', t.inviteByAdmins, t.inviteByAdminsHelp, false),
    ];
    return AdminCard(
      title: t.whoCanInvite,
      subtitle: t.whoCanInviteHelp,
      children: [
        RadioGroup<String>(
          groupValue: value,
          onChanged: (v) {
            if (v != null && v != value) _choose(v);
          },
          child: Column(
            children: [
              for (final (v, label, help, recommended) in options)
                RadioListTile<String>(
                  contentPadding: EdgeInsets.zero,
                  value: v,
                  title: Wrap(
                    spacing: 8,
                    children: [
                      Text(label),
                      if (recommended)
                        AdminBadge(t.recommended, tone: BadgeTone.success),
                    ],
                  ),
                  subtitle: Text(help),
                ),
            ],
          ),
        ),
        if (_error != null) AlertText(_error!),
      ],
    );
  }
}

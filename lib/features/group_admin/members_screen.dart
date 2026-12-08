import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/l10n/app/group_admin.dart';
import 'package:priota/l10n/theta/c_sub_group_tree.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/l10n/theta/groups_admin2.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';

/// `/grupper/:slug/admin/medlemmer` (upstream `MembersBody`): everyone with
/// a row in the group, by section, with roles and the actions the server
/// allows on each (`can`). `?search=` fills the search box, as the spam
/// page's "Se medlem" link does.
class MembersScreen extends StatelessWidget {
  const MembersScreen({
    super.key,
    required this.slug,
    this.search,
    this.exportClient,
  });

  final String slug;
  final String? search;

  /// For tests: the client the CSV export downloads with.
  final http.Client? exportClient;

  @override
  Widget build(BuildContext context) => AdminGroupPage(
    slug: slug,
    title: (c) => GroupsAdmin2Messages.of(c).membersAndRoles,
    allowed: AdminGroupPage.moderates,
    builder: (context, scope) =>
        MembersBody(scope: scope, search: search, exportClient: exportClient),
  );
}

enum MemberAction { tempBan, expel, ban, lift }

String _sectionOf(Membership m) => switch (m.status) {
  'invited' || 'pending' => 'waiting',
  'banned' || 'expelled' => 'removed',
  _ => 'active',
};

class MembersBody extends StatefulWidget {
  const MembersBody({
    super.key,
    required this.scope,
    this.search,
    this.exportClient,
  });
  final AdminGroupScope scope;
  final String? search;
  final http.Client? exportClient;

  @override
  State<MembersBody> createState() => _MembersBodyState();
}

class _MembersBodyState extends State<MembersBody> {
  late final _search = TextEditingController(text: widget.search ?? '');
  Timer? _debounce;
  String _q = '';
  late PagedItems<Membership> _list = _listFor('');
  bool _roleBusy = false;
  bool _exporting = false;

  PagedItems<Membership> _listFor(String q) => PagedItems(
    (cursor) => AppScope.api(context).groupMembers(
      widget.scope.slug,
      status: 'all',
      bots: 'include',
      query: q.isEmpty ? null : q,
      cursor: cursor,
    ),
  );

  @override
  void initState() {
    super.initState();
    _q = _search.text.trim();
    _list = _listFor(_q);
    _refresh();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {});
    await _list.refresh();
    if (mounted) setState(() {});
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      final q = v.trim();
      if (q == _q) return;
      setState(() {
        _q = q;
        _list = _listFor(q);
      });
      _refresh();
    });
  }

  Future<void> _changeRole(Membership m, String role) async {
    setState(() => _roleBusy = true);
    try {
      await AppScope.api(context)
          .changeMemberRole(widget.scope.slug, m.user.id, role);
      await _refresh();
    } catch (e) {
      // `lastAdmin` and the like: the server's own words.
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _roleBusy = false);
    }
  }

  Future<void> _act(Membership m, MemberAction action) async {
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => MemberActionDialog(
        slug: widget.scope.slug,
        member: m,
        action: action,
      ),
    );
    if (done == true) {
      await _refresh();
      await widget.scope.reload();
    }
  }

  /// The CSV comes with the session's token, so it is fetched here and saved
  /// where the person chooses; a browser would not be signed in.
  Future<void> _export() async {
    final t = GroupAdminAppMessages.of(context);
    final api = AppScope.api(context);
    setState(() => _exporting = true);
    try {
      final bytes = await api.exportMembersCsv(
        widget.scope.slug,
        client: widget.exportClient,
      );
      final name = '${widget.scope.slug}-members.csv';
      final saved = await FilePicker.saveFile(
        fileName: name,
        bytes: bytes,
        mimeType: 'text/csv',
      );
      if (saved != null && mounted) showToast(context, t.csvSaved);
    } catch (_) {
      if (mounted) showToast(context, t.csvFailed);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdmin2Messages.of(context);
    final g = widget.scope.group;
    final rows = _list.items;
    final sections = [
      ('active', t.activeMembers),
      ('waiting', t.sectionWaiting),
      ('removed', t.sectionRemoved),
    ];
    return AdminListView(
      onRefresh: _refresh,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: TextField(
                controller: _search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  labelText: t.searchMembersLabel,
                  hintText: t.searchMembers,
                  isDense: true,
                ),
                onChanged: _onSearch,
              ),
            ),
            if (g.can['administer'] ?? false)
              OutlinedButton.icon(
                icon: const Icon(Icons.download_outlined),
                label: Text(t.exportCsv),
                onPressed: _exporting ? null : _export,
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (!_list.loaded && _list.error == null)
          const LoadingView()
        else if (!_list.loaded)
          ErrorView(error: _list.error!, onRetry: _refresh)
        else
          for (final (key, title) in sections)
            ..._section(context, key, title, [
              for (final m in rows)
                if (_sectionOf(m) == key) m,
            ]),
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

  List<Widget> _section(
    BuildContext context,
    String key,
    String title,
    List<Membership> rows,
  ) {
    final t = GroupsAdmin2Messages.of(context);
    if (rows.isEmpty && key != 'active' && !_list.hasMore) return const [];
    final theme = Theme.of(context);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title.toUpperCase(),
                style: theme.textTheme.labelMedium,
              ),
            ),
            if (key == 'active' && _q.isEmpty)
              Flexible(
                child: Text(
                  memberCountLabel(context, widget.scope.group.memberCount),
                  style: theme.textTheme.labelMedium,
                  textAlign: TextAlign.end,
                ),
              ),
          ],
        ),
      ),
      PanelCard(
        margin: const EdgeInsets.only(bottom: 16),
        child: rows.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  key != 'active'
                      ? t.showMoreForRest
                      : _q.isEmpty
                      ? t.noMembersYet
                      : t.noMembersMatch,
                ),
              )
            : Column(
                children: [
                  for (final m in rows) ...[
                    MemberRow(
                      key: ValueKey('${m.user.id}-${m.id ?? 'inherited'}'),
                      member: m,
                      roleBusy: _roleBusy,
                      onChangeRole: (role) => _changeRole(m, role),
                      onAction: (a) => _act(m, a),
                    ),
                    if (m != rows.last) const Divider(height: 1),
                  ],
                ],
              ),
      ),
    ];
  }
}

class MemberRow extends StatelessWidget {
  const MemberRow({
    super.key,
    required this.member,
    required this.roleBusy,
    required this.onChangeRole,
    required this.onAction,
  });

  final Membership member;
  final bool roleBusy;
  final ValueChanged<String> onChangeRole;
  final ValueChanged<MemberAction> onAction;

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdmin2Messages.of(context);
    final theme = Theme.of(context);
    final m = member;
    final name = m.user.name ?? DmsMessages.of(context).unknownPerson;
    final until = m.suspendedUntil ?? m.bannedUntil;
    final note = m.suspensionReason ?? m.banReason;
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final roleLabels = {
      'member': t.roleMember,
      'moderator': t.roleModerator,
      'admin': t.roleAdmin,
    };
    final (String, BadgeTone)? status = switch (m.status) {
      'invited' => (t.statusInvited, BadgeTone.primary),
      'pending' => (t.statusPending, BadgeTone.warning),
      'expelled' => (t.statusExpelled, BadgeTone.warning),
      'banned' =>
        m.bannedUntil != null
            ? (t.statusSuspended, BadgeTone.warning)
            : (t.statusBanned, BadgeTone.destructive),
      'active' =>
        m.suspendedUntil != null
            ? (t.statusSuspended, BadgeTone.warning)
            : null,
      _ => (m.status, BadgeTone.warning),
    };
    final can = m.can;
    final hasActions =
        (can['ban'] ?? false) ||
        (can['expel'] ?? false) ||
        (can['suspend'] ?? false) ||
        (can['liftSuspension'] ?? false);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          InkWell(
            onTap: () => context.push('/profil/${m.user.id}'),
            child: UserAvatar(avatar: m.user.avatar, name: name, size: 40),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => context.push('/profil/${m.user.id}'),
                  child: Text(name, style: theme.textTheme.titleSmall),
                ),
                if (until != null)
                  Text(t.bannedUntil(shortDate(context, until)), style: small),
                if (m.hasJoinedVia)
                  Text(
                    t.joinedVia(
                      m.joinedViaGroupName ?? '',
                      m.joinedViaInviterName,
                    ),
                    style: small,
                  ),
                if (note != null) Text(note, style: small),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (m.user.isBot)
            AdminBadge(t.bot, tone: BadgeTone.primary)
          else if (can['changeRole'] ?? false)
            Semantics(
              label: t.roleFor(name),
              child: DropdownButton<String>(
                value: roleLabels.containsKey(m.role) ? m.role : 'member',
                onChanged: roleBusy
                    ? null
                    : (r) {
                        if (r != null && r != m.role) onChangeRole(r);
                      },
                items: [
                  for (final e in roleLabels.entries)
                    DropdownMenuItem(value: e.key, child: Text(e.value)),
                ],
              ),
            )
          else
            AdminBadge(
              status?.$1 ?? roleLabels[m.role] ?? m.role,
              tone: status?.$2 ?? BadgeTone.neutral,
            ),
          if (hasActions)
            PopupMenuButton<MemberAction>(
              tooltip: t.actionsFor(name),
              onSelected: onAction,
              itemBuilder: (context) {
                final error = Theme.of(context).colorScheme.error;
                return [
                  if (can['liftSuspension'] ?? false)
                    PopupMenuItem(
                      value: MemberAction.lift,
                      child: Text(t.liftSuspension),
                    ),
                  if (can['suspend'] ?? false)
                    PopupMenuItem(
                      value: MemberAction.tempBan,
                      child: Text(t.tempBan),
                    ),
                  if (can['expel'] ?? false)
                    PopupMenuItem(
                      value: MemberAction.expel,
                      child: Text(t.expel, style: TextStyle(color: error)),
                    ),
                  if (can['ban'] ?? false)
                    PopupMenuItem(
                      value: MemberAction.ban,
                      child: Text(
                        t.banPermanently,
                        style: TextStyle(color: error),
                      ),
                    ),
                ];
              },
            ),
        ],
      ),
    );
  }
}

/// Suspend, expel, ban or lift a suspension: the reason (required except
/// for lifting), the days for a suspension, and, for a removal, the
/// sub-groups the person also leaves (`removal-preview`). Pops `true` when
/// done.
class MemberActionDialog extends StatefulWidget {
  const MemberActionDialog({
    super.key,
    required this.slug,
    required this.member,
    required this.action,
  });

  final String slug;
  final Membership member;
  final MemberAction action;

  @override
  State<MemberActionDialog> createState() => _MemberActionDialogState();
}

class _MemberActionDialogState extends State<MemberActionDialog> {
  final _days = TextEditingController(text: '14');
  final _reason = TextEditingController();
  bool _busy = false;
  bool _previewLoading = false;
  bool _previewFailed = false;
  List<String> _lost = const [];

  bool get _removes =>
      widget.action == MemberAction.expel || widget.action == MemberAction.ban;
  bool get _needsReason => widget.action != MemberAction.lift;

  @override
  void initState() {
    super.initState();
    if (_removes) _loadPreview();
  }

  @override
  void dispose() {
    _days.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _loadPreview() async {
    setState(() => _previewLoading = true);
    try {
      final lost = await AppScope.api(context)
          .removalPreview(widget.slug, widget.member.user.id);
      if (mounted) setState(() => _lost = lost);
    } catch (_) {
      if (mounted) setState(() => _previewFailed = true);
    } finally {
      if (mounted) setState(() => _previewLoading = false);
    }
  }

  Future<void> _confirm() async {
    final api = AppScope.api(context);
    final id = widget.member.user.id;
    final reason = _reason.text.trim();
    setState(() => _busy = true);
    try {
      switch (widget.action) {
        case MemberAction.expel:
          await api.expelMember(widget.slug, id, reason: reason);
        case MemberAction.lift:
          await api.liftSuspension(widget.slug, id);
        case MemberAction.tempBan:
          final days = int.tryParse(_days.text.trim());
          await api.banMember(
            widget.slug,
            id,
            reason: reason,
            untilDays: days != null && days > 0 ? days : null,
          );
        case MemberAction.ban:
          await api.banMember(widget.slug, id, reason: reason);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdmin2Messages.of(context);
    final tt = CSubGroupTreeMessages.of(context);
    final who =
        widget.member.user.name ?? DmsMessages.of(context).unknownPerson;
    final title = switch (widget.action) {
      MemberAction.tempBan => t.tempBan,
      MemberAction.expel => t.expelMember,
      MemberAction.ban => t.banPermanently,
      MemberAction.lift => t.liftSuspension,
    };
    final description = switch (widget.action) {
      MemberAction.tempBan => t.tempBanDescription(who),
      MemberAction.expel => t.expelDescription(who),
      MemberAction.ban => t.banDescription(who),
      MemberAction.lift => t.liftSuspensionDescription(who),
    };
    final confirm = switch (widget.action) {
      MemberAction.tempBan => t.suspend,
      MemberAction.expel => t.expel,
      MemberAction.ban => t.ban,
      MemberAction.lift => t.lift,
    };
    final below = _lost.isNotEmpty
        ? tt.removalAlso(who, _lost)
        : _previewFailed
        ? tt.removalUnknown(who)
        : null;
    final destructive = widget.action != MemberAction.lift;
    final scheme = Theme.of(context).colorScheme;
    final canConfirm =
        !_busy &&
        !(_needsReason && _reason.text.trim().isEmpty) &&
        !(_removes && _previewLoading);
    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(below == null ? description : '$description $below'),
            if (widget.action == MemberAction.tempBan) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _days,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: t.numberOfDays),
              ),
            ],
            if (_needsReason) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _reason,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: t.reason,
                  hintText: t.reasonPlaceholder,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                )
              : null,
          onPressed: canConfirm ? _confirm : null,
          child: Text(_busy ? t.wait : confirm),
        ),
      ],
    );
  }
}

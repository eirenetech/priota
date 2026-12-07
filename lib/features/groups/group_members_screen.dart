// `/grupper/[slug]/medlemmer`: the member list as members see it (upstream
// medlemmer/page.tsx, MemberGrid, AdminQueue's PendingRequestsSection).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/core/util/format.dart';
import 'package:priota/features/groups/group_frame.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/members_api.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/features/groups/widgets.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/c_admin.dart';
import 'package:priota/l10n/theta/c_members.dart';
import 'package:priota/l10n/theta/c_sign_in.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/l10n/theta/suspension.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';

class GroupMembersScreen extends StatelessWidget {
  const GroupMembersScreen({super.key, required this.slug, this.initial});

  final String slug;
  final Group? initial;

  @override
  Widget build(BuildContext context) => GroupFrame(
    slug: slug,
    initial: initial,
    tab: GroupTab.members,
    builder: (context, group, header) =>
        MembersBody(group: group, header: header),
  );
}

/// The pending requests (moderators), the search, the bot, the viewer's own
/// row, then everyone else.
class MembersBody extends StatefulWidget {
  const MembersBody({super.key, required this.group, required this.header});

  final Group group;
  final Widget header;

  @override
  State<MembersBody> createState() => _MembersBodyState();
}

class _MembersBodyState extends State<MembersBody> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _query = '';

  final _rows = <MemberRow>[];
  String? _cursor;
  bool _hasMore = false;
  bool _loading = false;
  ApiException? _error;
  int _generation = 0;

  MemberRow? _own;
  List<MemberRow> _bots = const [];

  ApiClient get _api => AppScope.api(context);
  Group get g => widget.group;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      final q = text.trim();
      if (q == _query) return;
      _query = q;
      _reload();
    });
  }

  Future<void> _reload() async {
    _generation++;
    setState(() {
      _rows.clear();
      _cursor = null;
      _hasMore = false;
      _error = null;
      if (_query.isNotEmpty) {
        _own = null;
        _bots = const [];
      }
    });
    if (_query.isEmpty) {
      _loadOwn();
      _loadBots();
    }
    await _loadMore();
  }

  Future<void> _loadMore() async {
    final gen = _generation;
    setState(() => _loading = true);
    try {
      final page = await _api.fetchMembers(
        g.slug,
        q: _query,
        includeInherited: true,
        cursor: _cursor,
      );
      if (!mounted || gen != _generation) return;
      setState(() {
        _rows.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || gen != _generation) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  /// The viewer's own row, pinned first: only for an active member.
  Future<void> _loadOwn() async {
    final me = AppScope.read(context).me;
    if (me == null || g.membershipStatus != 'active') return;
    final name = me.name;
    if (name == null || name.isEmpty) return;
    try {
      final page = await _api.fetchMembers(
        g.slug,
        q: name,
        includeInherited: true,
      );
      if (!mounted || _query.isNotEmpty) return;
      final own = page.items.where((r) => r.user.id == me.id);
      setState(() => _own = own.isEmpty ? null : own.first);
    } on ApiException {
      // The row then stays where the list puts it.
    }
  }

  Future<void> _loadBots() async {
    try {
      final page = await _api.fetchMembers(g.slug, bots: 'only');
      if (mounted && _query.isEmpty) setState(() => _bots = page.items);
    } on ApiException {
      // An older backend answers 400: no bot section.
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = CMembersMessages.of(context);
    final groups = GroupsMessages.of(context);
    final e = _error;
    final own = _own;
    final rest = [
      for (final r in _rows)
        if (own == null || r.user.id != own.user.id) r,
    ];
    final unauthenticated = e != null && e.isUnauthenticated;

    return LayoutBuilder(
      builder: (context, c) => RefreshIndicator(
        onRefresh: () async {
          await context.findAncestorStateOfType<GroupFrameState>()?.reload();
          await _reload();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: readablePadding(c.maxWidth),
          children: [
            widget.header,
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    groups.membersTitle(g.name),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  if (unauthenticated)
                    _SignInToSee(what: m.theGroupsMembers)
                  else ...[
                    if (g.canModerate) PendingRequestsSection(group: g),
                    TextField(
                      controller: _search,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: m.searchMembers,
                        labelText: m.searchMembers,
                      ),
                      onChanged: _onSearch,
                    ),
                    const SizedBox(height: 8),
                    if (_bots.isNotEmpty && _query.isEmpty) ...[
                      Text(
                        m.theGroupsBot,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      for (final b in _bots) MemberTile(row: b),
                      const Divider(),
                    ],
                    if (own != null && _query.isEmpty) MemberTile(row: own),
                    for (final r in rest) MemberTile(row: r),
                    if (e != null)
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            Text(e.message, textAlign: TextAlign.center),
                            TextButton(
                              onPressed: _loadMore,
                              child: Text(CommonMessages.of(context).tryAgain),
                            ),
                          ],
                        ),
                      )
                    else if (_loading && _rows.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_hasMore)
                      Center(
                        child: OutlinedButton(
                          onPressed: _loading ? null : _loadMore,
                          child: Text(
                            _loading
                                ? m.loadingDots
                                : CommonMessages.of(context).showMore,
                          ),
                        ),
                      ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    m.inTotal(memberCountLabel(context, g.memberCount)),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignInToSee extends StatelessWidget {
  const _SignInToSee({required this.what});

  final String what;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Column(
      children: [
        TextButton(
          onPressed: () => context.push('/login'),
          child: Text(CommonMessages.of(context).signIn),
        ),
        Text(CSignInMessages.of(context).toSee(what)),
      ],
    ),
  );
}

/// One member: avatar, name (to the profile), bot, suspension, the parent
/// group they are in through, and the role.
class MemberTile extends StatelessWidget {
  const MemberTile({super.key, required this.row});

  final MemberRow row;

  @override
  Widget build(BuildContext context) {
    final m = CMembersMessages.of(context);
    final u = row.user;
    final role = switch (row.role) {
      'admin' => m.roleAdmin,
      'moderator' => m.roleModerator,
      'member' => m.roleMember,
      _ => row.role,
    };
    final until = row.suspendedUntil;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: UserAvatar(avatar: u.avatar, name: u.name ?? ''),
      title: Text(u.displayName),
      subtitle: Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (u.isBot) const Icon(Icons.smart_toy_outlined, size: 16),
          if (until != null)
            Chip(
              visualDensity: VisualDensity.compact,
              avatar: const Icon(Icons.block, size: 14),
              label: Text(
                SuspensionMessages.of(
                  context,
                ).suspendedUntilShort(shortDate(context, until)),
              ),
            ),
          if (row.isInherited && row.inheritedFrom != null)
            Chip(
              visualDensity: VisualDensity.compact,
              label: Text(row.inheritedFrom!.name),
            ),
        ],
      ),
      trailing: Chip(label: Text(role), visualDensity: VisualDensity.compact),
      onTap: () => context.push('/profil/${u.id}'),
    );
  }
}

/// "Anmodninger om medlemskab (N)": the first three requests, answerable
/// here, and a link to the whole queue. Only for moderators with requests
/// waiting; nothing is read otherwise.
class PendingRequestsSection extends StatefulWidget {
  const PendingRequestsSection({super.key, required this.group});

  final Group group;

  @override
  State<PendingRequestsSection> createState() => _PendingRequestsSectionState();
}

class _PendingRequestsSectionState extends State<PendingRequestsSection> {
  List<MemberRow>? _rows;
  bool _more = false;
  final _busy = <int>{};
  final _errors = <int, String>{};

  int get _count {
    final v = widget.group.pendingCounts?['requests'];
    return v is num ? v.toInt() : 0;
  }

  @override
  void initState() {
    super.initState();
    if (_count > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  Future<void> _load() async {
    try {
      final page = await AppScope.api(
        context,
      ).fetchMembers(widget.group.slug, status: 'pending');
      if (!mounted) return;
      setState(() {
        _rows = page.items;
        _more = page.items.length > 3 || page.hasMore;
      });
    } on ApiException {
      if (mounted) setState(() => _rows = const []);
    }
  }

  Future<void> _answer(MemberRow r, bool approve) async {
    final m = CAdminMessages.of(context);
    final api = AppScope.api(context);
    final name = r.user.displayName;
    setState(() {
      _busy.add(r.user.id);
      _errors.remove(r.user.id);
    });
    try {
      if (approve) {
        await api.approveMember(widget.group.slug, r.user.id);
      } else {
        await api.rejectMember(widget.group.slug, r.user.id);
      }
      if (!mounted) return;
      showToast(context, approve ? m.approvedName(name) : m.rejectedName(name));
      setState(
        () => _rows = [
          for (final x in _rows ?? const <MemberRow>[])
            if (x.user.id != r.user.id) x,
        ],
      );
      context.findAncestorStateOfType<GroupFrameState>()?.reload();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errors[r.user.id] = e.status == 404 || e.status == 409
            ? m.alreadyAnswered
            : (approve ? m.approveFailed : m.rejectFailed);
      });
    } finally {
      if (mounted) setState(() => _busy.remove(r.user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = _count;
    final rows = _rows;
    if (count <= 0 || (rows != null && rows.isEmpty)) {
      return const SizedBox.shrink();
    }
    final m = CAdminMessages.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(m.requestsHeading(count), style: theme.textTheme.titleMedium),
            if (rows == null)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              for (final r in rows.take(3)) _requestRow(context, r),
            if (_more)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => context.push(
                    '/grupper/${widget.group.slug}/admin/anmodninger',
                  ),
                  child: Text(m.seeAllRequests),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _requestRow(BuildContext context, MemberRow r) {
    final m = CAdminMessages.of(context);
    final theme = Theme.of(context);
    final busy = _busy.contains(r.user.id);
    final error = _errors[r.user.id];
    final name = r.user.displayName;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.push('/profil/${r.user.id}'),
            child: Row(
              children: [
                UserAvatar(avatar: r.user.avatar, name: r.user.name ?? ''),
                const SizedBox(width: 10),
                Expanded(child: Text(name, style: theme.textTheme.titleSmall)),
              ],
            ),
          ),
          if (r.createdAt != null)
            messageText(
              m.requested(RichSpan.text(relativeTime(r.createdAt!))),
              style: theme.textTheme.bodySmall,
            ),
          if (r.viaEventId != null)
            messageText(
              m.viaEventSignup(
                RichSpan.link(
                  r.viaEventTitle ?? '',
                  '/begivenheder/${r.viaEventId}',
                ),
              ),
              style: theme.textTheme.bodySmall,
            ),
          for (final a in r.applicationAnswers.entries) ...[
            const SizedBox(height: 6),
            Text(a.key, style: theme.textTheme.labelLarge),
            Text(a.value),
          ],
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              if (r.can['approve'] == true)
                Semantics(
                  label: m.approveName(name),
                  excludeSemantics: true,
                  child: FilledButton(
                    onPressed: busy ? null : () => _answer(r, true),
                    child: Text(m.approve),
                  ),
                ),
              if (r.can['reject'] == true)
                Semantics(
                  label: m.rejectName(name),
                  excludeSemantics: true,
                  child: OutlinedButton(
                    onPressed: busy ? null : () => _answer(r, false),
                    child: Text(m.reject),
                  ),
                ),
            ],
          ),
          if (error != null)
            Text(error, style: TextStyle(color: theme.colorScheme.error)),
        ],
      ),
    );
  }
}

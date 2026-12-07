// `/grupper/[slug]/undergrupper`: the sub-groups (upstream
// undergrupper/page.tsx, SubGroups.tsx's CreateSubGroupForm, WhoChoice).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/groups/group_frame.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/features/groups/subgroups_api.dart';
import 'package:priota/features/groups/widgets.dart';
import 'package:priota/l10n/theta/c_sub_group_tree.dart';
import 'package:priota/l10n/theta/c_sub_groups.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/groups.dart';

/// Up to this many sub-groups the page is a plain list; past it, a search.
const int kSimpleSubGroupList = 4;

class GroupSubgroupsScreen extends StatelessWidget {
  const GroupSubgroupsScreen({super.key, required this.slug, this.initial});

  final String slug;
  final Group? initial;

  @override
  Widget build(BuildContext context) => GroupFrame(
    slug: slug,
    initial: initial,
    tab: GroupTab.subgroups,
    builder: (context, group, header) =>
        SubgroupsBody(group: group, header: header),
  );
}

class SubgroupsBody extends StatefulWidget {
  const SubgroupsBody({super.key, required this.group, required this.header});

  final Group group;
  final Widget header;

  @override
  State<SubgroupsBody> createState() => _SubgroupsBodyState();
}

class _SubgroupsBodyState extends State<SubgroupsBody> {
  bool _creating = false;
  Timer? _debounce;
  String _query = '';

  final _rows = <Group>[];
  String? _cursor;
  bool _hasMore = false;
  bool _loading = true;
  ApiException? _error;
  int _generation = 0;

  ApiClient get _api => AppScope.api(context);
  Group get g => widget.group;
  bool get _advanced => g.subGroupCount > kSimpleSubGroupList;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _reload() async {
    _generation++;
    setState(() {
      _rows.clear();
      _cursor = null;
      _hasMore = false;
      _error = null;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    final gen = _generation;
    setState(() => _loading = true);
    try {
      final page = await _api.listGroups(
        parent: g.slug,
        sort: 'newest',
        q: _advanced ? _query : null,
        limit: _advanced ? 24 : null,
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

  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      final q = text.trim();
      if (q == _query) return;
      _query = q;
      _reload();
    });
  }

  Future<void> _created() async {
    setState(() => _creating = false);
    await context.findAncestorStateOfType<GroupFrameState>()?.reload();
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupsMessages.of(context);
    final sm = CSubGroupsMessages.of(context);
    final canCreate = g.can['createSubGroup'] == true;
    final theme = Theme.of(context);
    final children = <Widget>[
      Text(m.subGroupsTitle(g.name), style: theme.textTheme.titleLarge),
      const SizedBox(height: 8),
      if (canCreate)
        _creating
            ? CreateSubGroupForm(
                parent: g,
                onCancel: () => setState(() => _creating = false),
                onCreated: _created,
              )
            : Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton(
                  onPressed: () => setState(() => _creating = true),
                  child: Text(sm.addSubGroup),
                ),
              ),
      const SizedBox(height: 8),
      if (_advanced) ...[
        TextField(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: m.searchSubGroups,
            labelText: m.searchSubGroups,
          ),
          onChanged: _onSearch,
        ),
        const SizedBox(height: 8),
        if (!_loading || _rows.isNotEmpty)
          Text(
            _query.isNotEmpty
                ? m.matchCount(_rows.length, _hasMore)
                : m.subGroupCount(g.subGroupCount),
            style: theme.textTheme.bodySmall,
          ),
      ],
      for (final child in _rows) SubGroupCard(child: child, parent: g),
      if (_error != null)
        Column(
          children: [
            Text(_error!.message, textAlign: TextAlign.center),
            TextButton(
              onPressed: _loadMore,
              child: Text(CommonMessages.of(context).tryAgain),
            ),
          ],
        )
      else if (_loading && _rows.isEmpty)
        const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        )
      else if (_rows.isEmpty)
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _query.isNotEmpty
                ? m.noSubGroupsMatch(_query)
                : (canCreate ? sm.noneYet : m.noSubGroupsYet),
            textAlign: TextAlign.center,
          ),
        )
      else if (_hasMore)
        ShowMoreButton(
          loading: _loading,
          onPressed: _loadMore,
          label: m.showMore,
        ),
    ];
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
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One sub-group: picture, name, one line of description, members, the
/// members-only marker, and its own sub-groups as links.
class SubGroupCard extends StatefulWidget {
  const SubGroupCard({super.key, required this.child, required this.parent});

  final Group child;
  final Group parent;

  @override
  State<SubGroupCard> createState() => _SubGroupCardState();
}

class _SubGroupCardState extends State<SubGroupCard> {
  List<Group>? _children;
  bool _more = false;

  @override
  void initState() {
    super.initState();
    if (widget.child.subGroupCount > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  Future<void> _load() async {
    try {
      final page = await AppScope.api(
        context,
      ).listGroups(parent: widget.child.slug, sort: 'newest', limit: 10);
      if (!mounted) return;
      setState(() {
        _children = page.items;
        _more = page.hasMore;
      });
    } on ApiException {
      // The card stands without its children.
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.child;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final description = groupDescriptionText(c);
    final children = _children ?? const <Group>[];
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: GroupSquare(
              id: c.id,
              name: c.name,
              url: c.coverSquareUrl ?? c.coverImageUrl,
            ),
            title: Text(c.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (description.isNotEmpty)
                  Text(
                    description.split('\n').first,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                Text(memberCountLabel(context, c.memberCount), style: muted),
                if (c.audience == 'members_only')
                  Text(
                    CSubGroupTreeMessages.of(
                      context,
                    ).membersOnlyMarker(widget.parent.name),
                    style: muted,
                  ),
              ],
            ),
            onTap: () => openGroup(context, c.slug, title: c.name),
          ),
          if (children.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(72, 0, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final gc in children)
                    InkWell(
                      onTap: () => openGroup(context, gc.slug, title: gc.name),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          '${gc.name} · ${memberCountLabel(context, gc.memberCount)}',
                        ),
                      ),
                    ),
                  if (_more)
                    TextButton(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () =>
                          context.push('/grupper/${c.slug}/undergrupper'),
                      child: Text(GroupsMessages.of(context).showMore),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// "Opret undergruppe": name, description and who may join.
class CreateSubGroupForm extends StatefulWidget {
  const CreateSubGroupForm({
    super.key,
    required this.parent,
    required this.onCancel,
    required this.onCreated,
  });

  final Group parent;
  final VoidCallback onCancel;
  final Future<void> Function() onCreated;

  @override
  State<CreateSubGroupForm> createState() => _CreateSubGroupFormState();
}

class _CreateSubGroupFormState extends State<CreateSubGroupForm> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  SubGroupWho _who = SubGroupWho.members;
  bool _sending = false;
  bool _failed = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_sending || _name.text.trim().isEmpty) return;
    setState(() {
      _sending = true;
      _failed = false;
    });
    try {
      await AppScope.api(context).createSubGroup(
        parentGroupId: widget.parent.id,
        name: _name.text,
        description: _description.text,
        who: _who,
      );
      if (mounted) await widget.onCreated();
    } on ApiException {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = CSubGroupsMessages.of(context);
    final t = CSubGroupTreeMessages.of(context);
    final common = CommonMessages.of(context);
    final theme = Theme.of(context);
    final parentName = widget.parent.name;
    final options = [
      (SubGroupWho.members, t.whoMembers(parentName), t.whoMembersHelp),
      (
        SubGroupWho.membersApproval,
        t.whoMembersApproval(parentName),
        t.whoMembersApprovalHelp,
      ),
      (SubGroupWho.everyone, t.whoEveryone, t.whoEveryoneHelp),
      (
        SubGroupWho.everyoneApproval,
        t.whoEveryoneApproval,
        t.whoEveryoneApprovalHelp,
      ),
      (SubGroupWho.invited, t.whoInvited, t.whoInvitedHelp),
    ];
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(m.createSubGroup, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(
                labelText: m.name,
                hintText: m.namePlaceholder,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _description,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(labelText: m.descriptionOptional),
            ),
            const SizedBox(height: 12),
            Text(t.whoLegend, style: theme.textTheme.titleSmall),
            RadioGroup<SubGroupWho>(
              groupValue: _who,
              onChanged: (v) {
                if (v != null) setState(() => _who = v);
              },
              child: Column(
                children: [
                  for (final (value, label, help) in options)
                    RadioListTile<SubGroupWho>(
                      value: value,
                      title: Text(label),
                      subtitle: Text(help),
                      contentPadding: EdgeInsets.zero,
                    ),
                ],
              ),
            ),
            if (_failed)
              Text(
                m.createFailed,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: _sending ? null : widget.onCancel,
                  child: Text(common.cancel),
                ),
                FilledButton(
                  onPressed: _sending || _name.text.trim().isEmpty
                      ? null
                      : _create,
                  child: Text(_sending ? m.creating : common.create),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// `/grupper/[slug]/begivenheder`: the group's events, upcoming or past
// (upstream begivenheder/page.tsx). Each opens `/begivenheder/<id>`, which
// the events area builds.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/groups/events_list_api.dart';
import 'package:priota/features/groups/group_frame.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/ui/net_image.dart';

class GroupEventsScreen extends StatelessWidget {
  const GroupEventsScreen({super.key, required this.slug, this.initial});

  final String slug;
  final Group? initial;

  @override
  Widget build(BuildContext context) => GroupFrame(
    slug: slug,
    initial: initial,
    tab: GroupTab.events,
    builder: (context, group, header) =>
        GroupEventsBody(group: group, header: header),
  );
}

class GroupEventsBody extends StatefulWidget {
  const GroupEventsBody({super.key, required this.group, required this.header});

  final Group group;
  final Widget header;

  @override
  State<GroupEventsBody> createState() => _GroupEventsBodyState();
}

class _GroupEventsBodyState extends State<GroupEventsBody> {
  bool _past = false;
  final _rows = <GroupEventItem>[];
  String? _cursor;
  bool _hasMore = false;
  bool _loading = true;
  ApiException? _error;
  int _generation = 0;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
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
      final page = await _api.fetchGroupEvents(
        widget.group.slug,
        past: _past,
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

  @override
  Widget build(BuildContext context) {
    final m = GroupsMessages.of(context);
    final g = widget.group;
    final theme = Theme.of(context);
    final children = <Widget>[
      Text(m.eventsTitle(g.name), style: theme.textTheme.titleLarge),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Semantics(
            label: m.showWhichEvents,
            container: true,
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(m.upcoming)),
                ButtonSegment(value: true, label: Text(m.past)),
              ],
              selected: {_past},
              onSelectionChanged: (s) {
                _past = s.first;
                _reload();
              },
            ),
          ),
          if (g.can['createPost'] == true)
            FilledButton.icon(
              icon: const Icon(Icons.add),
              label: Text(m.create),
              onPressed: () =>
                  context.push('/begivenheder/opret?gruppe=${g.id}'),
            ),
        ],
      ),
      const SizedBox(height: 12),
      for (final e in _rows) GroupEventTile(event: e),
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
          child: Column(
            children: [
              Text(
                _past ? m.noPastEvents : m.noUpcomingEvents,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                _past ? m.noPastEventsBody : m.firstEventBody,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        )
      else if (_hasMore)
        Center(
          child: OutlinedButton(
            onPressed: _loading ? null : _loadMore,
            child: Text(_loading ? m.loading : m.showMoreEvents),
          ),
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

/// One event: cover, title, when, where.
class GroupEventTile extends StatelessWidget {
  const GroupEventTile({super.key, required this.event});

  final GroupEventItem event;

  @override
  Widget build(BuildContext context) {
    final e = event;
    final tag = appLocaleOf(context).intlTag;
    final when = e.startsAt == null
        ? null
        : DateFormat.yMMMMEEEEd(tag).add_Hm().format(e.startsAt!);
    final where = e.location ?? e.address;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: e.coverUrl == null
            ? const CircleAvatar(child: Icon(Icons.event_outlined))
            : ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: NetImage(e.coverUrl, width: 48, height: 48),
              ),
        title: Text(e.title),
        subtitle: Text([?when, ?where].join('\n')),
        isThreeLine: when != null && where != null,
        onTap: () => context.push('/begivenheder/${e.id}'),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/groups_admin2.dart';
import 'package:priota/ui/states.dart';

/// `/grupper/:slug/admin/massepost` (upstream `BroadcastBody`): one post
/// into many sub-groups, narrowed by size and postcode, with its progress
/// and the history. Only a top-level group with sub-groups, administered.
class BroadcastScreen extends StatelessWidget {
  const BroadcastScreen({super.key, required this.slug});

  final String slug;

  static bool allowed(Group g, Me? me) =>
      (g.can['administer'] ?? false) && g.depth == 1 && g.subGroupCount > 0;

  @override
  Widget build(BuildContext context) => AdminGroupPage(
    slug: slug,
    title: (c) => GroupsAdmin2Messages.of(c).broadcast,
    allowed: allowed,
    builder: (context, scope) => BroadcastBody(scope: scope),
  );
}

/// `filterTargets`: at least [minMembers] members, and a base location
/// starting `postnummer:<prefix>` for one of the comma-separated prefixes.
List<Group> filterTargets(
  List<Group> subGroups,
  String minMembers,
  String prefixes,
) {
  final min = int.tryParse(minMembers.trim());
  final list = prefixes
      .split(',')
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();
  return subGroups.where((g) {
    if (min != null && g.memberCount < min) return false;
    if (list.isNotEmpty) {
      final loc = g.baseLocation ?? '';
      if (!list.any((p) => loc.startsWith('postnummer:$p'))) return false;
    }
    return true;
  }).toList();
}

String firstLine(String markdown) => markdown
    .split('\n')
    .map((l) => l.trim())
    .firstWhere((l) => l.isNotEmpty, orElse: () => '');

class BroadcastBody extends StatefulWidget {
  const BroadcastBody({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<BroadcastBody> createState() => _BroadcastBodyState();
}

class _BroadcastBodyState extends State<BroadcastBody> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _min = TextEditingController();
  final _prefixes = TextEditingController();
  List<Group>? _subGroups;
  bool _sending = false;
  bool _sendFailed = false;
  String _key = const Uuid().v4();

  Broadcast? _active;
  String? _state;
  Timer? _poll;
  final _historyKey = GlobalKey<_BroadcastHistoryState>();

  @override
  void initState() {
    super.initState();
    _loadTree();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _title.dispose();
    _body.dispose();
    _min.dispose();
    _prefixes.dispose();
    super.dispose();
  }

  /// The whole tree under the group (`?ancestor=`), every page.
  Future<void> _loadTree() async {
    final api = AppScope.api(context);
    final all = <Group>[];
    String? cursor;
    try {
      do {
        final page = await api.groupsUnder(
          widget.scope.slug,
          wholeTree: true,
          cursor: cursor,
        );
        all.addAll(page.items);
        cursor = page.hasMore ? page.nextCursor : null;
      } while (cursor != null);
    } catch (_) {}
    if (mounted) setState(() => _subGroups = all);
  }

  Future<void> _send(List<Group> targets) async {
    final api = AppScope.api(context);
    setState(() {
      _sending = true;
      _sendFailed = false;
    });
    try {
      final b = await api.createBroadcast(
        widget.scope.slug,
        title: _title.text.trim().isEmpty ? null : _title.text.trim(),
        bodyMarkdown: _body.text.trim(),
        targetGroupIds: [for (final g in targets) g.id],
        idempotencyKey: _key,
      );
      if (!mounted) return;
      _title.clear();
      _body.clear();
      _key = const Uuid().v4();
      _follow(b.id, initial: b);
      _historyKey.currentState?.refresh();
    } catch (_) {
      if (mounted) setState(() => _sendFailed = true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// Polls the broadcast with `?ifChanged=` for as long as the server sends
  /// `pollAfterMs`; its absence means the fan-out is over.
  void _follow(int id, {Broadcast? initial}) {
    _poll?.cancel();
    setState(() {
      _active = initial;
      _state = null;
    });
    Future<void> tick() async {
      try {
        final r = await AppScope.api(
          context,
        ).broadcastProgress(widget.scope.slug, id, ifChanged: _state);
        if (!mounted) return;
        setState(() {
          if (!r.unchanged && r.data != null) _active = r.data;
          _state = r.state ?? _state;
        });
        if (r.pollAfterMs != null) {
          _poll = Timer(Duration(milliseconds: r.pollAfterMs!), tick);
        } else {
          _historyKey.currentState?.refresh();
        }
      } catch (_) {}
    }

    tick();
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdmin2Messages.of(context);
    final subs = _subGroups;
    final targets = subs == null
        ? const <Group>[]
        : filterTargets(subs, _min.text, _prefixes.text);
    final canSubmit =
        _body.text.trim().isNotEmpty && targets.isNotEmpty && !_sending;
    final active = _active;
    return AdminListView(
      children: [
        AdminCard(
          children: [
            Text(t.broadcastIntro(widget.scope.group.name)),
            const SizedBox(height: 12),
            if (active != null)
              _BroadcastStatus(
                broadcast: active,
                onNew: () {
                  _poll?.cancel();
                  setState(() => _active = null);
                },
              )
            else ...[
              TextField(
                controller: _title,
                decoration: InputDecoration(
                  labelText: t.titleOptional,
                  hintText: t.titlePlaceholder,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _body,
                minLines: 5,
                maxLines: 12,
                decoration: InputDecoration(
                  labelText: t.message,
                  hintText: t.messagePlaceholder,
                  alignLabelWithHint: true,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              Text(
                t.narrowRecipients,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 200,
                    child: TextField(
                      controller: _min,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: t.minMembers,
                        hintText: t.minMembersPlaceholder,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 280,
                    child: TextField(
                      controller: _prefixes,
                      decoration: InputDecoration(
                        labelText: t.postcodes,
                        hintText: t.postcodesPlaceholder,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (subs == null)
                    Text(t.loadingSubGroups)
                  else
                    MsgText(
                      t.sendingTo(
                        RichSpan.bold('${targets.length}'),
                        subs.length,
                      ),
                    ),
                  FilledButton(
                    onPressed: canSubmit && subs != null
                        ? () => _send(targets)
                        : null,
                    child: Text(
                      _sending
                          ? t.sendingEllipsis
                          : t.sendToGroups(targets.length),
                    ),
                  ),
                ],
              ),
              if (_sendFailed) AlertText(t.sendFailed),
            ],
          ],
        ),
        BroadcastHistory(
          key: _historyKey,
          slug: widget.scope.slug,
          onFollow: (id) => _follow(id),
        ),
      ],
    );
  }
}

class _BroadcastStatus extends StatelessWidget {
  const _BroadcastStatus({required this.broadcast, required this.onNew});
  final Broadcast broadcast;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdmin2Messages.of(context);
    final done = broadcast.status == 'completed';
    final failed = broadcast.status == 'failed';
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (done)
              Icon(Icons.check_circle, color: scheme.primary)
            else if (failed)
              Icon(Icons.error, color: scheme.error)
            else
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            const SizedBox(width: 8),
            Text(
              done
                  ? t.broadcastSent
                  : failed
                  ? t.broadcastFailed
                  : t.sendingBroadcast,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(t.groupsProgress(broadcast.createdCount, broadcast.targetCount)),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: broadcast.targetCount == 0
              ? 0
              : broadcast.createdCount / broadcast.targetCount,
        ),
        if (done || failed)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: OutlinedButton(
              onPressed: onNew,
              child: Text(t.newBroadcast),
            ),
          ),
      ],
    );
  }
}

class BroadcastHistory extends StatefulWidget {
  const BroadcastHistory({super.key, required this.slug, this.onFollow});
  final String slug;
  final ValueChanged<int>? onFollow;

  @override
  State<BroadcastHistory> createState() => _BroadcastHistoryState();
}

class _BroadcastHistoryState extends State<BroadcastHistory> {
  late final PagedItems<Broadcast> _list = PagedItems(
    (cursor) => AppScope.api(context).broadcasts(widget.slug, cursor: cursor),
  );

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    await _list.refresh();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdmin2Messages.of(context);
    final tag = appLocaleOf(context).intlTag;
    final small = Theme.of(context).textTheme.bodySmall;
    return AdminCard(
      title: t.sentBroadcasts,
      children: [
        if (!_list.loaded && _list.error == null)
          const LoadingView()
        else if (!_list.loaded)
          Text(t.historyLoadFailed)
        else if (_list.items.isEmpty)
          Text(t.noBroadcastsYet)
        else
          for (final b in _list.items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      b.title?.isNotEmpty == true
                          ? b.title!
                          : firstLine(b.bodyMarkdown),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AdminBadge(
                    switch (b.status) {
                      'pending' => t.statusQueued,
                      'processing' => t.statusSending,
                      'completed' => t.statusSent,
                      _ => t.statusFailed,
                    },
                    tone: b.status == 'failed'
                        ? BadgeTone.destructive
                        : BadgeTone.neutral,
                  ),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (b.title?.isNotEmpty == true)
                    Text(
                      firstLine(b.bodyMarkdown),
                      overflow: TextOverflow.ellipsis,
                    ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        [
                          if (b.createdAt != null)
                            DateFormat.yMd(tag).add_Hm().format(b.createdAt!),
                          b.sentBy?.name ?? t.unknownSender,
                          t.subGroupsProgress(b.createdCount, b.targetCount),
                        ].join(' · '),
                        style: small,
                      ),
                      if (b.isRunning && widget.onFollow != null)
                        TextButton(
                          onPressed: () => widget.onFollow!(b.id),
                          child: Text(t.follow),
                        ),
                    ],
                  ),
                ],
              ),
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

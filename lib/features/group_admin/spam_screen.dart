import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/l10n/theta/c_dms.dart';
import 'package:priota/l10n/theta/c_moderation.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/l10n/theta/groups_admin.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';

/// `/grupper/:slug/admin/spam`: reported direct messages (upstream
/// `SpamBody` + `DmReportQueue`). A moderator may open it, and so may a site
/// admin, who holds no group role (OSO-517): the one exception to `can.*`.
class SpamScreen extends StatelessWidget {
  const SpamScreen({super.key, required this.slug});

  final String slug;

  static bool allowed(Group g, Me? me) =>
      (g.can['moderate'] ?? false) || (me?.can['administerSite'] ?? false);

  @override
  Widget build(BuildContext context) => AdminGroupPage(
    slug: slug,
    title: (c) => GroupsAdminMessages.of(c).spamReports,
    allowed: allowed,
    builder: (context, scope) => DmReportQueue(scope: scope),
  );
}

class DmReportQueue extends StatefulWidget {
  const DmReportQueue({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<DmReportQueue> createState() => _DmReportQueueState();
}

class _DmReportQueueState extends State<DmReportQueue> {
  static const _tabs = ['pending', 'handled', 'dismissed', 'all'];
  String _status = 'pending';
  bool _resolving = false;
  late PagedItems<DmReport> _list = _listFor(_status);

  PagedItems<DmReport> _listFor(String status) => PagedItems(
    (cursor) =>
        AppScope.api(context)
            .dmReports(widget.scope.slug, status, cursor: cursor),
  );

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {});
    await _list.refresh();
    if (mounted) setState(() {});
  }

  void _choose(String status) {
    setState(() {
      _status = status;
      _list = _listFor(status);
    });
    _refresh();
  }

  String _tabLabel(CDmsMessages t, String s) => switch (s) {
    'pending' => t.statusPending,
    'handled' => t.statusHandled,
    'dismissed' => t.statusDismissed,
    _ => t.statusAll,
  };

  /// Asks for a note, then closes the report: handled or dismissed.
  Future<void> _resolve(DmReport report, String next) async {
    final t = CDmsMessages.of(context);
    final title = next == 'dismissed' ? t.dismissReport : t.markHandled;
    final description = next == 'dismissed' ? t.noteDismissed : t.noteHandled;
    final note = TextEditingController();
    final api = AppScope.api(context);
    String? error;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(description),
              const SizedBox(height: 8),
              TextField(
                controller: note,
                autofocus: true,
                minLines: 3,
                maxLines: 5,
                decoration: InputDecoration(labelText: description),
              ),
              if (error != null) AlertText(error!),
            ],
          ),
          actions: [
            TextButton(
              onPressed: _resolving ? null : () => Navigator.pop(ctx),
              child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: _resolving
                  ? null
                  : () async {
                      setDialog(() {
                        _resolving = true;
                        error = null;
                      });
                      try {
                        await api.resolveDmReport(
                          widget.scope.slug,
                          report.id,
                          next,
                          note: note.text.trim(),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                        _resolving = false;
                        await _refresh();
                        await widget.scope.reload();
                      } catch (_) {
                        setDialog(() {
                          _resolving = false;
                          error = t.updateFailed;
                        });
                      }
                    },
              child: Text(title),
            ),
          ],
        ),
      ),
    );
    note.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = CDmsMessages.of(context);
    final pendingTotal = widget.scope.group.pendingCounts?.spamReports ?? 0;
    final reports = _list.items;
    return AdminListView(
      onRefresh: _refresh,
      children: [
        ChoiceRow<String>(
          options: [
            for (final s in _tabs)
              (
                s,
                _tabLabel(t, s) +
                    (s == 'pending' && pendingTotal > 0
                        ? ' ($pendingTotal)'
                        : ''),
              ),
          ],
          value: _status,
          onChanged: _choose,
        ),
        const SizedBox(height: 12),
        if (!_list.loaded && _list.error == null)
          const LoadingView()
        else if (!_list.loaded)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(t.loadFailed, textAlign: TextAlign.center),
          )
        else if (reports.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Text(t.noReportsYet, textAlign: TextAlign.center),
          )
        else
          for (final r in reports)
            _DmReportCard(
              report: r,
              groupSlug: widget.scope.slug,
              busy: _resolving,
              onResolve: (next) => _resolve(r, next),
            ),
        if (_list.hasMore)
          ShowMoreButton(
            label: t.loadMore,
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

class _DmReportCard extends StatelessWidget {
  const _DmReportCard({
    required this.report,
    required this.groupSlug,
    required this.busy,
    required this.onResolve,
  });

  final DmReport report;
  final String groupSlug;
  final bool busy;
  final void Function(String next) onResolve;

  @override
  Widget build(BuildContext context) {
    final t = CDmsMessages.of(context);
    final tm = CModerationMessages.of(context);
    final deleted = DmsMessages.of(context).deletedPerson;
    final theme = Theme.of(context);
    String nameOf(UserSummary? u) => u?.name ?? deleted;
    final reportedName = nameOf(report.reportedUser);
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final statusLabel = switch (report.status) {
      'handled' => t.statusHandled,
      'dismissed' => t.statusDismissed,
      _ => null,
    };
    return PanelCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UserAvatar(
              avatar: report.reportedUser?.avatar,
              name: reportedName,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      MsgText(
                        t.reported(nameOf(report.reportedBy), reportedName),
                        style: theme.textTheme.titleSmall,
                      ),
                      if (statusLabel != null) AdminBadge(statusLabel),
                    ],
                  ),
                  MsgText(
                    t.reportedAt(timeAgoSpan(context, report.createdAt)),
                    style: small,
                  ),
                  if (report.reason != null) ...[
                    const SizedBox(height: 8),
                    Text(report.reason!),
                  ],
                  for (final (i, msg) in report.messages.indexed)
                    Container(
                      key: ValueKey('${report.id}-$i'),
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.only(left: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: theme.colorScheme.outlineVariant,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(msg.text),
                          for (final (k, words)
                              in msg.pictureDescriptions.indexed)
                            Text(
                              '${tm.pictureDescription(k + 1)} $words',
                              style: small,
                            ),
                          Text(timeAgo(context, msg.createdAt), style: small),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  MsgText(t.onlyTheirMessages(reportedName), style: small),
                  if (report.handledBy != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Wrap(
                        children: [
                          MsgText(
                            t.handledBy(
                              report.handledBy!.name ?? deleted,
                              report.handledAt == null
                                  ? null
                                  : timeAgoSpan(context, report.handledAt),
                            ),
                            style: small,
                          ),
                          if (report.note != null)
                            Text(': ${report.note}', style: small),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (report.can['resolve'] ?? false) ...[
                        Semantics(
                          label: msgPlain(t.markHandledOf(reportedName)),
                          child: FilledButton(
                            onPressed: busy ? null : () => onResolve('handled'),
                            child: Text(t.markHandled),
                          ),
                        ),
                        Semantics(
                          label: msgPlain(t.dismissReportOf(reportedName)),
                          child: OutlinedButton(
                            onPressed: busy
                                ? null
                                : () => onResolve('dismissed'),
                            child: Text(t.dismissReport),
                          ),
                        ),
                      ],
                      if (report.reportedUser != null)
                        TextButton(
                          onPressed: () => context.push(
                            Uri(
                              path:
                                  '/grupper/${Uri.encodeComponent(groupSlug)}/admin/medlemmer',
                              queryParameters: {'search': reportedName},
                            ).toString(),
                          ),
                          child: Text(t.seeMember),
                        ),
                    ],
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

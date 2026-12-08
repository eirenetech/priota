import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/c_admin.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/groups_admin.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';

/// `/grupper/:slug/admin/anmodninger`: the membership requests (upstream
/// `RequestsBody` + `AdminQueue`). Moderators may open it.
class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) => AdminGroupPage(
    slug: slug,
    title: (c) => GroupsAdminMessages.of(c).pendingRequests,
    allowed: AdminGroupPage.moderates,
    builder: (context, scope) => AdminQueue(scope: scope),
  );
}

class AdminQueue extends StatefulWidget {
  const AdminQueue({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<AdminQueue> createState() => _AdminQueueState();
}

class _AdminQueueState extends State<AdminQueue> {
  late final PagedItems<Membership> _queue = PagedItems(
    (cursor) =>
        AppScope.api(context)
            .groupMembers(widget.scope.slug, status: 'pending', cursor: cursor),
  );
  bool _askingAll = false;
  bool _approvingAll = false;
  String? _allFailed;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {});
    await _queue.refresh();
    if (mounted) setState(() {});
  }

  Future<void> _answered(String said) async {
    showToast(context, said);
    await _refresh();
    await widget.scope.reload();
  }

  /// One request after another, as upstream does: an answer that was
  /// already given (404/409) is not a failure.
  Future<void> _approveAll(List<int> ids) async {
    final t = CAdminMessages.of(context);
    final api = AppScope.api(context);
    setState(() {
      _approvingAll = true;
      _allFailed = null;
    });
    var approved = 0;
    var failed = 0;
    for (final id in ids) {
      try {
        await api.approveMember(widget.scope.slug, id);
        approved++;
      } on ApiException catch (e) {
        if (e.status != 404 && e.status != 409) failed++;
      } catch (_) {
        failed++;
      }
    }
    if (!mounted) return;
    setState(() {
      _approvingAll = false;
      _askingAll = false;
      if (failed > 0) _allFailed = t.approveAllFailed(failed);
    });
    if (approved > 0) await _answered(t.approvedAll(approved));
  }

  @override
  Widget build(BuildContext context) {
    final t = CAdminMessages.of(context);
    final tc = CommonMessages.of(context);
    final rows = _queue.items;
    if (!_queue.loaded && _queue.error == null) return const LoadingView();
    if (!_queue.loaded) {
      return ErrorView(error: _queue.error!, onRetry: _refresh);
    }
    final approvable = [
      for (final m in rows)
        if (m.can['approve'] ?? false) m.user.id,
    ];
    return AdminListView(
      onRefresh: _refresh,
      children: [
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Text(t.noPendingRequests, textAlign: TextAlign.center),
          )
        else ...[
          if (approvable.length >= 2 || _allFailed != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (approvable.length >= 2 && !_askingAll)
                    OutlinedButton(
                      onPressed: () => setState(() => _askingAll = true),
                      child: Text(t.approveAll),
                    ),
                  if (approvable.length >= 2 && _askingAll) ...[
                    Text(t.approveAllAsk(approvable.length)),
                    FilledButton(
                      onPressed: _approvingAll
                          ? null
                          : () => _approveAll(approvable),
                      child: Text(t.approveAllYes(approvable.length)),
                    ),
                    OutlinedButton(
                      onPressed: _approvingAll
                          ? null
                          : () => setState(() => _askingAll = false),
                      child: Text(t.approveAllNo),
                    ),
                  ],
                  if (_allFailed != null) AlertText(_allFailed!),
                ],
              ),
            ),
          PanelCard(
            child: Column(
              children: [
                for (final m in rows) ...[
                  RequestRow(
                    key: ValueKey(m.user.id),
                    groupRef: widget.scope.slug,
                    member: m,
                    onAnswered: _answered,
                  ),
                  if (m != rows.last) const Divider(height: 1),
                ],
              ],
            ),
          ),
          if (_queue.hasMore)
            ShowMoreButton(
              label: tc.showMore,
              loadingLabel: t.loadingDots,
              loading: _queue.loading,
              onPressed: () async {
                setState(() {});
                await _queue.more();
                if (mounted) setState(() {});
              },
            ),
        ],
      ],
    );
  }
}

/// One request: who, when, their answers, and approve / reject / ban.
class RequestRow extends StatefulWidget {
  const RequestRow({
    super.key,
    required this.groupRef,
    required this.member,
    required this.onAnswered,
    this.showBan = true,
  });

  final String groupRef;
  final Membership member;
  final Future<void> Function(String said) onAnswered;
  final bool showBan;

  @override
  State<RequestRow> createState() => _RequestRowState();
}

class _RequestRowState extends State<RequestRow> {
  bool _busy = false;
  String? _failed;

  Future<void> _answer(
    Future<void> Function() write,
    String said,
    String failedText,
  ) async {
    if (_busy) return;
    final t = CAdminMessages.of(context);
    setState(() {
      _busy = true;
      _failed = null;
    });
    try {
      await write();
      if (!mounted) return;
      await widget.onAnswered(said);
    } on ApiException catch (e) {
      if (!mounted) return;
      final gone = e.status == 404 || e.status == 409;
      setState(() {
        _failed = gone ? t.alreadyAnswered : failedText;
        _busy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = failedText;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CAdminMessages.of(context);
    final theme = Theme.of(context);
    final api = AppScope.api(context);
    final m = widget.member;
    final name = m.user.name ?? '';
    final id = m.user.id;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.push('/profil/$id'),
            child: UserAvatar(avatar: m.user.avatar, name: name, size: 40),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => context.push('/profil/$id'),
                  child: Text(name, style: theme.textTheme.titleSmall),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  children: [
                    MsgText(
                      t.requested(timeAgoSpan(context, m.createdAt)),
                      style: theme.textTheme.bodySmall,
                    ),
                    if (m.viaEventId != null)
                      MsgText(
                        t.viaEventSignup(
                          RichSpan.link(
                            m.viaEventTitle ?? '',
                            '/begivenheder/${m.viaEventId}',
                          ),
                        ),
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
                if (m.applicationAnswers.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final e in m.applicationAnswers.entries) ...[
                          Text(e.key, style: theme.textTheme.labelMedium),
                          Padding(
                            padding: const EdgeInsets.only(top: 2, bottom: 8),
                            child: Text(e.value),
                          ),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (m.can['approve'] ?? false)
                      Semantics(
                        label: t.approveName(name),
                        child: FilledButton(
                          onPressed: _busy
                              ? null
                              : () => _answer(
                                  () => api.approveMember(widget.groupRef, id),
                                  t.approvedName(name),
                                  t.approveFailed,
                                ),
                          child: Text(t.approve),
                        ),
                      ),
                    if (m.can['reject'] ?? false)
                      Semantics(
                        label: t.rejectName(name),
                        child: OutlinedButton(
                          onPressed: _busy
                              ? null
                              : () => _answer(
                                  () => api.rejectMember(widget.groupRef, id),
                                  t.rejectedName(name),
                                  t.rejectFailed,
                                ),
                          child: Text(t.reject),
                        ),
                      ),
                    if (widget.showBan && (m.can['ban'] ?? false))
                      Semantics(
                        label: t.banName(name),
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: theme.colorScheme.error,
                            foregroundColor: theme.colorScheme.onError,
                          ),
                          onPressed: _busy
                              ? null
                              : () async {
                                  final ok = await showConfirmDialog(
                                    context,
                                    title: t.banName(name),
                                    confirmLabel: t.ban,
                                    destructive: true,
                                  );
                                  if (ok) await _ban(api, id, name);
                                },
                          child: Text(t.ban),
                        ),
                      ),
                  ],
                ),
                if (_failed != null) AlertText(_failed!),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _ban(ApiClient api, int id, String name) {
    final t = CAdminMessages.of(context);
    return _answer(
      // The reason is written in Danish for the
      // record, as upstream does (`m.da`).
      () => api.banMember(
        widget.groupRef,
        id,
        reason: CAdminMessages.da.banReason,
      ),
      t.bannedName(name),
      t.banFailed,
    );
  }
}

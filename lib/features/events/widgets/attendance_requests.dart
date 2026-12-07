import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/events/event_format.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/l10n/theta/c_profile.dart';
import 'package:priota/l10n/theta/dms_compose.dart';
import 'package:priota/l10n/theta/event_attendance_admin.dart';
import 'package:priota/l10n/theta/verification_gate.dart';
import 'package:priota/ui/net_image.dart';

const maxDeclineMessage = 500;

String _decisionError(EventAttendanceAdminMessages t, Object e) =>
    e is ApiException && e.code == 'eventAtCapacity'
    ? t.atCapacity
    : (e is ApiException ? e.message : t.decisionFailed);

/// The organisers' "Anmodninger" tab (`EventAttendanceRequests`): pending
/// and declined requests, approve or decline one or several (a decline may
/// carry a message), and "Godkend alligevel" for a declined one.
class EventAttendanceRequestsView extends StatefulWidget {
  const EventAttendanceRequestsView({
    super.key,
    required this.event,
    required this.onDecided,
  });

  final ThetaEvent event;

  /// A decision changed the counts: the caller reads the event again.
  final VoidCallback onDecided;

  @override
  State<EventAttendanceRequestsView> createState() =>
      _EventAttendanceRequestsViewState();
}

class _EventAttendanceRequestsViewState
    extends State<EventAttendanceRequestsView> {
  String _status = 'pending';
  final _requests = <AttendanceRequest>[];
  final _selected = <int>{};
  String? _cursor;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  bool _loadFailed = false;
  bool _busy = false;
  String? _notice;
  String? _error;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({bool more = false}) async {
    setState(() {
      if (more) {
        _loadingMore = true;
      } else {
        _loading = true;
        _loadFailed = false;
      }
    });
    try {
      final page = await _api.attendanceRequests(
        widget.event.id,
        status: _status,
        cursor: more ? _cursor : null,
      );
      if (!mounted) return;
      setState(() {
        if (!more) _requests.clear();
        _requests.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadingMore = false;
        _loadFailed = !more;
      });
    }
  }

  /// Returns null on success, else the error to show.
  Future<String?> _run(
    List<int> userIds,
    String decision, {
    String? message,
  }) async {
    final t = EventAttendanceAdminMessages.of(context);
    setState(() {
      _busy = true;
      _notice = null;
      _error = null;
    });
    try {
      final r = await _api.decideAttendance(
        widget.event.id,
        userIds: userIds,
        decision: decision,
        message: message,
      );
      if (!mounted) return null;
      setState(() {
        _busy = false;
        _selected.clear();
        _notice = decision == 'approve'
            ? t.approvedN(r.approved)
            : t.declinedN(r.declined);
      });
      widget.onDecided();
      await _load();
      return null;
    } catch (e) {
      final text = _decisionError(t, e);
      if (mounted) {
        setState(() {
          _busy = false;
          _error = text;
        });
      }
      return text;
    }
  }

  Future<void> _decline(List<int> ids) async {
    await showDialog<void>(
      context: context,
      builder: (_) => DeclineDialog(
        count: ids.length,
        onConfirm: (message) => _run(ids, 'decline', message: message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = EventAttendanceAdminMessages.of(context);
    final theme = Theme.of(context);
    final pending = _status == 'pending';
    final ticked = _requests
        .where((r) => _selected.contains(r.user.id))
        .map((r) => r.user.id)
        .toList();
    final allTicked = _requests.isNotEmpty && ticked.length == _requests.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: t.requestsView,
          child: SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'pending', label: Text(t.pending)),
              ButtonSegment(value: 'declined', label: Text(t.declined)),
            ],
            selected: {_status},
            onSelectionChanged: (s) {
              setState(() {
                _status = s.first;
                _selected.clear();
                _notice = null;
                _error = null;
              });
              _load();
            },
          ),
        ),
        if (_notice != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(liveRegion: true, child: Text(_notice!)),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        if (pending && _requests.isNotEmpty)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Checkbox(
                    value: allTicked,
                    onChanged: (_) => setState(() {
                      if (allTicked) {
                        _selected.clear();
                      } else {
                        _selected.addAll(_requests.map((r) => r.user.id));
                      }
                    }),
                  ),
                  Text(t.selectAll),
                ],
              ),
              FilledButton(
                onPressed: ticked.isEmpty || _busy
                    ? null
                    : () => _run(ticked, 'approve'),
                child: Text(t.approveSelected(ticked.length)),
              ),
              OutlinedButton(
                onPressed: ticked.isEmpty || _busy
                    ? null
                    : () => _decline(ticked),
                child: Text(t.declineSelected(ticked.length)),
              ),
            ],
          ),
        const SizedBox(height: 8),
        if (_loading)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(child: Text(t.loading)),
          )
        else if (_loadFailed && _requests.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                t.requestsUnreadable,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          )
        else if (_requests.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(child: Text(pending ? t.noPending : t.noDeclined)),
          )
        else
          for (final r in _requests) ...[
            _RequestRow(
              request: r,
              selected: _selected.contains(r.user.id),
              busy: _busy,
              onToggle: () => setState(() {
                if (!_selected.remove(r.user.id)) _selected.add(r.user.id);
              }),
              onApprove: () => _run([r.user.id], 'approve'),
              onDecline: () => _decline([r.user.id]),
            ),
            const Divider(height: 1),
          ],
        if (_hasMore)
          Center(
            child: TextButton(
              onPressed: _loadingMore ? null : () => _load(more: true),
              child: Text(_loadingMore ? t.loading : t.showMore),
            ),
          ),
      ],
    );
  }
}

class _RequestRow extends StatelessWidget {
  const _RequestRow({
    required this.request,
    required this.selected,
    required this.busy,
    required this.onToggle,
    required this.onApprove,
    required this.onDecline,
  });

  final AttendanceRequest request;
  final bool selected;
  final bool busy;
  final VoidCallback onToggle;
  final VoidCallback onApprove;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final t = EventAttendanceAdminMessages.of(context);
    final tp = CProfileMessages.of(context);
    final td = DmsComposeMessages.of(context);
    final tg = VerificationGateMessages.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final name = request.user.name ?? '';
    final pending = request.status == 'pending';
    final when = pending || request.decidedAt == null
        ? t.requestedAt(
            request.createdAt == null
                ? ''
                : eventShortDateTime(context, request.createdAt!),
          )
        : t.declinedAt(eventShortDateTime(context, request.decidedAt!));
    final verified =
        request.mitIdVerifiedAt != null || request.thetaVerifiedAt != null;
    final more = request.sharedGroupsTotal - request.sharedGroups.length;
    void openProfile() => context.push('/profil/${request.user.id}');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.start,
        spacing: 8,
        runSpacing: 8,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (pending)
                  Checkbox(
                    value: selected,
                    onChanged: (_) => onToggle(),
                    semanticLabel: t.select(name),
                  ),
                InkWell(
                  onTap: openProfile,
                  customBorder: const CircleBorder(),
                  child: UserAvatar(
                    avatar: request.user.avatar,
                    name: name,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: openProfile,
                        child: Text(name, style: theme.textTheme.titleSmall),
                      ),
                      Text(when, style: muted),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (verified)
                            Text(
                              request.mitIdVerifiedAt != null
                                  ? tp.verifiedWithMitId
                                  : tg.verifiedByTheta,
                              style: muted,
                            ),
                          if (request.memberSince != null)
                            Text(
                              tp.memberSince(
                                eventMonthYear(context, request.memberSince!),
                              ),
                              style: muted,
                            ),
                          if (request.sharedGroups.isNotEmpty)
                            Text(
                              '${td.sharedGroups(request.sharedGroups.map((g) => g.name).toList())}'
                              '${more > 0 ? ' +$more' : ''}',
                              style: muted,
                              semanticsLabel: more > 0
                                  ? '${td.sharedGroups(request.sharedGroups.map((g) => g.name).toList())} ${t.moreSharedGroups(more)}'
                                  : null,
                            ),
                        ],
                      ),
                      if (request.note != null && request.note!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            request.note!,
                            semanticsLabel: '${t.theirNote} ${request.note}',
                          ),
                        ),
                      if (!pending &&
                          request.responseMessage != null &&
                          request.responseMessage!.isNotEmpty)
                        Text(
                          '${t.yourAnswer} ${request.responseMessage}',
                          style: muted,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (request.can['message'] == true)
                OutlinedButton.icon(
                  onPressed: () =>
                      context.push('/beskeder/ny?til-id=${request.user.id}'),
                  icon: const Icon(Icons.mail_outline, size: 16),
                  label: Semantics(
                    label: t.writeTo(name),
                    excludeSemantics: true,
                    child: Text(t.write),
                  ),
                ),
              if (pending) ...[
                FilledButton(
                  onPressed: busy ? null : onApprove,
                  child: Semantics(
                    label: t.approveOne(name),
                    excludeSemantics: true,
                    child: Text(t.approve),
                  ),
                ),
                OutlinedButton(
                  onPressed: busy ? null : onDecline,
                  child: Semantics(
                    label: t.declineOne(name),
                    excludeSemantics: true,
                    child: Text(t.decline),
                  ),
                ),
              ] else
                OutlinedButton(
                  onPressed: busy ? null : onApprove,
                  child: Semantics(
                    label: t.approveAnywayOne(name),
                    excludeSemantics: true,
                    child: Text(t.approveAnyway),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Afvis" with an optional message (≤ 500) from "the organisers".
/// [onConfirm] returns null on success (the dialog closes) or the error.
class DeclineDialog extends StatefulWidget {
  const DeclineDialog({
    super.key,
    required this.count,
    required this.onConfirm,
    this.title,
    this.description,
    this.confirmLabel,
  });

  final int count;
  final String? title;
  final String? description;
  final String? confirmLabel;
  final Future<String?> Function(String message) onConfirm;

  @override
  State<DeclineDialog> createState() => _DeclineDialogState();
}

class _DeclineDialogState extends State<DeclineDialog> {
  final _message = TextEditingController();
  bool _pending = false;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    setState(() {
      _pending = true;
      _error = null;
    });
    final error = await widget.onConfirm(_message.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
    } else {
      setState(() {
        _pending = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = EventAttendanceAdminMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(widget.title ?? t.declineTitle(widget.count)),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.description != null) ...[
              Text(widget.description!),
              const SizedBox(height: 12),
            ],
            ValueListenableBuilder(
              valueListenable: _message,
              builder: (context, value, _) => TextField(
                controller: _message,
                minLines: 3,
                maxLines: 6,
                maxLength: maxDeclineMessage,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: t.declineMessage,
                  helperText: t.declineMessageHelp,
                  counterText: t.charCount(
                    value.text.length,
                    maxDeclineMessage,
                  ),
                ),
              ),
            ),
            if (_error != null)
              Text(_error!, style: TextStyle(color: scheme.error)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _pending ? null : () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: _pending ? null : _confirm,
          child: Text(
            _pending ? t.declining : (widget.confirmLabel ?? t.decline),
          ),
        ),
      ],
    );
  }
}

/// An organiser of an invite-only event takes somebody off the attendee
/// list: a decline, with the same optional message.
class RemoveAttendeeButton extends StatelessWidget {
  const RemoveAttendeeButton({
    super.key,
    required this.eventId,
    required this.user,
    required this.onRemoved,
  });

  final int eventId;
  final UserSummary user;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) {
    final t = EventAttendanceAdminMessages.of(context);
    final name = user.name ?? '';
    return IconButton(
      tooltip: t.removeAttendee(name),
      icon: const Icon(Icons.close, size: 18),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (ctx) => DeclineDialog(
          count: 1,
          title: t.removeTitle(name),
          description: t.removeBody,
          confirmLabel: t.remove,
          onConfirm: (message) async {
            try {
              await AppScope.api(context).decideAttendance(
                eventId,
                userIds: [user.id],
                decision: 'decline',
                message: message,
              );
              onRemoved();
              return null;
            } catch (e) {
              return _decisionError(t, e);
            }
          },
        ),
      ),
    );
  }
}

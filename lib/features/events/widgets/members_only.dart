import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/events/event_format.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/l10n/theta/c_event_members_only.dart';
import 'package:priota/l10n/theta/c_group_header.dart';
import 'package:priota/l10n/theta/c_post.dart';
import 'package:priota/l10n/theta/events.dart';
import 'package:priota/ui/net_image.dart';

/// The page for an event the viewer may not see but may be told about
/// (`EventMembersOnly`): whose members it is for and how in. Signed out, a
/// way to sign in instead.
class EventMembersOnly extends StatelessWidget {
  const EventMembersOnly({
    super.key,
    required this.eventId,
    required this.groups,
    required this.signedIn,
    required this.onMember,
  });

  final int eventId;
  final List<GroupSummary> groups;
  final bool signedIn;

  /// A join went through: read the event again.
  final VoidCallback onMember;

  @override
  Widget build(BuildContext context) {
    final t = CEventMembersOnlyMessages.of(context);
    final theme = Theme.of(context);
    if (!signedIn) {
      final ta = AuthMessages.of(context);
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 32),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.go(
                  Uri(
                    path: '/login',
                    queryParameters: {'next': eventPath(eventId)},
                  ).toString(),
                ),
                child: Text(ta.signIn),
              ),
            ],
          ),
        ),
      );
    }
    final only = groups.length == 1 ? groups.first : null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.lock_outline),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    only != null ? t.titleOne(only.name) : t.titleMany,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (only != null) ...[
              RichMessageText(
                _asRich(
                  t.bodyOne(RichSpan.link(only.name, '/grupper/${only.slug}')),
                ),
              ),
              const SizedBox(height: 12),
              GroupJoinRow(group: only, onMember: onMember, compact: true),
            ] else ...[
              Text(t.bodyMany),
              const SizedBox(height: 12),
              for (final g in groups)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GroupJoinRow(group: g, onMember: onMember),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// `bodyOne` returns a sentence with the group's link in it; until its port
/// lands it is a plain string.
RichMsg _asRich(Object msg) => msg is RichMsg ? msg : RichMsg.plainText('$msg');

/// "Bliv medlem for at tilmelde dig" (`JoinGroupsDialog`): any one of the
/// event's groups will do.
Future<void> showJoinGroupsDialog(
  BuildContext context, {
  required List<GroupSummary> groups,
  required VoidCallback onMember,
}) {
  final t = CEventMembersOnlyMessages.of(context);
  final te = EventsMessages.of(context);
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(te.joinToRsvp),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(groups.length == 1 ? t.joinBodyOne : t.joinBodyMany),
              const SizedBox(height: 12),
              for (final g in groups)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GroupJoinRow(
                    group: g,
                    onMember: () {
                      Navigator.of(ctx).pop();
                      onMember();
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(MaterialLocalizations.of(ctx).closeButtonLabel),
        ),
      ],
    ),
  );
}

/// One group with its join button: the group is read for its privacy, size
/// and whether a join is a request. A group that asks questions is joined
/// on its own page, where the application form is.
class GroupJoinRow extends StatefulWidget {
  const GroupJoinRow({
    super.key,
    required this.group,
    required this.onMember,
    this.compact = false,
  });

  final GroupSummary group;
  final VoidCallback onMember;

  /// Only the button (the single group is already named above it).
  final bool compact;

  @override
  State<GroupJoinRow> createState() => _GroupJoinRowState();
}

class _GroupJoinRowState extends State<GroupJoinRow> {
  Group? _group;
  bool _joining = false;
  String? _state; // joined, requested, refused
  String? _failure;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    try {
      final g = await _api.group(widget.group.slug);
      if (!mounted) return;
      setState(() {
        _group = g;
        if (g.membershipStatus == 'pending') _state = 'requested';
        if (g.membershipStatus != 'active' && !g.canJoin) _state ??= 'refused';
      });
      if (g.membershipStatus == 'active') widget.onMember();
    } catch (_) {
      // The row still offers the group's page.
    }
  }

  bool get _hasQuestions {
    final q = _group?.raw['applicationQuestions'];
    return q is List && q.isNotEmpty;
  }

  Future<void> _join() async {
    final tp = CPostMessages.of(context);
    if (_hasQuestions) {
      await context.push('/grupper/${widget.group.slug}');
      if (mounted) await _load();
      return;
    }
    setState(() {
      _joining = true;
      _failure = null;
    });
    try {
      final res = await _api.put(
        '/groups/${Uri.encodeComponent(widget.group.slug)}/membership',
      );
      if (!mounted) return;
      final status = res.data is Json ? (res.data as Json)['status'] : null;
      setState(() {
        _joining = false;
        _state = status == 'active' ? 'joined' : 'requested';
      });
      if (status == 'active') widget.onMember();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _joining = false;
        _failure = e.message.isNotEmpty ? e.message : tp.requestFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tp = CPostMessages.of(context);
    final tg = CGroupHeaderMessages.of(context);
    final theme = Theme.of(context);
    final g = _group;
    final wantsApproval = g?.requiresApproval ?? false;
    final label = _joining
        ? (wantsApproval ? tp.sendingRequest : tp.joining)
        : (wantsApproval ? tp.requestMembership : tp.join);
    final action = switch (_state) {
      'requested' => Chip(label: Text(tp.requestSent)),
      'refused' => Text(tp.cantJoinGroup),
      _ => FilledButton(
        onPressed: _joining || g == null ? null : _join,
        child: Text(label),
      ),
    };
    final failure = _failure == null
        ? null
        : Text(_failure!, style: TextStyle(color: theme.colorScheme.error));
    if (widget.compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [action, ?failure],
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox.square(
                  dimension: 36,
                  child: g?.coverSquareUrl != null || g?.coverImageUrl != null
                      ? NetImage(g!.coverSquareUrl ?? g.coverImageUrl)
                      : ColoredBox(
                          color: theme.colorScheme.primaryContainer,
                          child: Center(
                            child: Text(
                              widget.group.name.isEmpty
                                  ? '?'
                                  : widget.group.name[0],
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () =>
                          context.push('/grupper/${widget.group.slug}'),
                      child: Text(
                        widget.group.name,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    if (g != null)
                      Text(
                        '${tg.privacy(g.privacyLevel)} · ${memberCountLabel(context, g.memberCount)}',
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              action,
            ],
          ),
          ?failure,
        ],
      ),
    );
  }
}

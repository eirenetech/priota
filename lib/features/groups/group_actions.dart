// The group page's flows: join/apply, leave, withdraw, follow, favourite,
// notifications, report, share and invite (upstream GroupHeader,
// ApplicationModal, LeaveGroupFlow, GroupReport, GroupNotificationBell,
// GroupInvite).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/config.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/l10n/app/groups.dart';
import 'package:priota/l10n/theta/c_application.dart';
import 'package:priota/l10n/theta/c_group.dart';
import 'package:priota/l10n/theta/c_group_header.dart';
import 'package:priota/l10n/theta/c_group_notifications.dart';
import 'package:priota/l10n/theta/c_share.dart';
import 'package:priota/l10n/theta/c_sub_group_tree.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/group_follow.dart';
import 'package:priota/l10n/theta/group_report.dart';
import 'package:priota/l10n/theta/groups_admin2.dart';
import 'package:priota/l10n/theta/verification_gate.dart';
import 'package:priota/ui/dialogs.dart';

/// The group's public address: `{origin}/grupper/{slug}`.
String groupUrl(Group g) => '$kThetaUrl/grupper/${g.slug}';

/// Joins directly, or opens the application when the group asks questions.
/// Returns true when something changed (joined or applied).
Future<bool> joinGroupFlow(BuildContext context, Group g) async {
  final api = AppScope.api(context);
  final joinsDirectly = g.isInvited || g.isInheritedMember;
  Map<String, String>? answers;
  if (!joinsDirectly &&
      g.requiresApproval &&
      g.applicationQuestions.isNotEmpty) {
    answers = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => ApplicationDialog(group: g),
    );
    if (answers == null) return false;
  }
  if (!context.mounted) return false;
  try {
    await api.joinGroupWith(g.slug, applicationAnswers: answers);
    return true;
  } on ApiException catch (e) {
    if (!context.mounted) return false;
    if (e.code == 'joinHeld') {
      // Kept until the person verifies (upstream HeldJoinStatus).
      showToast(context, VerificationGateMessages.of(context).heldTitle);
      return true;
    }
    showError(context, e);
    return false;
  }
}

/// `ApplicationModal`: one answer per question; returns them keyed by the
/// question text.
class ApplicationDialog extends StatefulWidget {
  const ApplicationDialog({super.key, required this.group});

  final Group group;

  @override
  State<ApplicationDialog> createState() => _ApplicationDialogState();
}

class _ApplicationDialogState extends State<ApplicationDialog> {
  late final _questions = widget.group.applicationQuestions;
  late final _controllers = [
    for (final _ in _questions) TextEditingController(),
  ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _complete => _controllers.every((c) => c.text.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final m = CApplicationMessages.of(context);
    final common = CommonMessages.of(context);
    return AlertDialog(
      title: Text(m.title),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(m.intro),
              for (var i = 0; i < _questions.length; i++) ...[
                const SizedBox(height: 16),
                Text(
                  _questions[i],
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: _controllers[i],
                  minLines: 2,
                  maxLines: 6,
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(common.cancel),
        ),
        FilledButton(
          onPressed: _complete
              ? () => Navigator.pop(context, {
                  for (var i = 0; i < _questions.length; i++)
                    _questions[i]: _controllers[i].text.trim(),
                })
              : null,
          child: Text(m.submit),
        ),
      ],
    );
  }
}

/// "Forlad gruppen?" with the sub-groups the person also leaves.
Future<bool> leaveGroupFlow(BuildContext context, Group g) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => _LeaveDialog(group: g),
  );
  return ok == true;
}

class _LeaveDialog extends StatefulWidget {
  const _LeaveDialog({required this.group});

  final Group group;

  @override
  State<_LeaveDialog> createState() => _LeaveDialogState();
}

class _LeaveDialogState extends State<_LeaveDialog> {
  LeavePreview? _preview;
  bool _previewFailed = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPreview());
  }

  Future<void> _loadPreview() async {
    try {
      final p = await AppScope.api(
        context,
      ).fetchLeavePreview(widget.group.slug);
      if (mounted) setState(() => _preview = p);
    } on ApiException {
      if (mounted) setState(() => _previewFailed = true);
    }
  }

  Future<void> _leave() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AppScope.api(context).leaveOrWithdraw(widget.group.slug);
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message.isNotEmpty
              ? e.message
              : CGroupHeaderMessages.of(context).leaveFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = CGroupHeaderMessages.of(context);
    final tree = CSubGroupTreeMessages.of(context);
    final common = CommonMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    final also = _preview?.alsoLeaves ?? const <GroupSummary>[];
    final loading = _preview == null && !_previewFailed;
    return AlertDialog(
      title: Text(m.leaveTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(m.leaveBody(widget.group.name)),
          if (also.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(tree.alsoLeaves(also.map((g) => g.name).toList())),
          ],
          if (_previewFailed) ...[
            const SizedBox(height: 8),
            Text(tree.alsoLeavesUnknown),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: TextStyle(color: scheme.error)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: Text(common.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: _busy || loading ? null : _leave,
          child: Text(_busy ? m.leaving : m.leaveGroup),
        ),
      ],
    );
  }
}

/// "Træk anmodningen tilbage?"
Future<bool> withdrawFlow(BuildContext context, Group g) async {
  final m = CGroupHeaderMessages.of(context);
  final ok = await showConfirmDialog(
    context,
    title: m.withdrawTitle,
    body: m.withdrawBody(g.name),
    confirmLabel: m.withdraw,
    destructive: true,
  );
  if (!ok || !context.mounted) return false;
  try {
    await AppScope.api(context).leaveOrWithdraw(g.slug);
    return true;
  } on ApiException catch (e) {
    if (context.mounted) {
      showToast(context, e.message.isNotEmpty ? e.message : m.withdrawFailed);
    }
    return false;
  }
}

Future<bool> toggleFollow(BuildContext context, Group g) async {
  final api = AppScope.api(context);
  try {
    if (g.isFollowing) {
      await api.unfollowGroup(g.slug);
    } else {
      await api.followGroup(g.slug);
    }
    return true;
  } on ApiException {
    if (context.mounted) {
      showToast(context, GroupFollowMessages.of(context).followFailed);
    }
    return false;
  }
}

/// Sends the value shown flipped (never a server-side toggle).
Future<bool> toggleFavourite(BuildContext context, Group g) async {
  try {
    await AppScope.api(context).setFavourite(g.slug, !g.isFavourite);
    return true;
  } on ApiException catch (e) {
    if (context.mounted) showError(context, e);
    return false;
  }
}

/// Copies the group's link (the web uses the share sheet where there is one).
Future<void> shareGroupLink(BuildContext context, Group g) async {
  final c = CShareMessages.of(context);
  try {
    await Clipboard.setData(ClipboardData(text: groupUrl(g)));
    if (!context.mounted) return;
    showToast(
      context,
      g.privacyLevel == 'secret_group'
          ? '${c.linkCopied} ${CGroupMessages.of(context).hiddenLinkNote}'
          : c.linkCopied,
    );
  } catch (_) {
    if (context.mounted) showToast(context, c.copyFailed);
  }
}

/// `GroupReportForm` in a dialog.
Future<void> showReportGroupDialog(BuildContext context, Group g) =>
    showDialog<void>(
      context: context,
      builder: (_) => _ReportDialog(group: g),
    );

const _reportReasons = ['spam', 'hateful', 'impersonation', 'other'];

class _ReportDialog extends StatefulWidget {
  const _ReportDialog({required this.group});

  final Group group;

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  String? _reason;
  final _text = TextEditingController();
  bool _sending = false;

  /// null, `sent`, `already` or `failed`.
  String? _outcome;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _outcome = null;
    });
    try {
      await AppScope.api(
        context,
      ).reportGroup(widget.group.id, _reason!, _text.text);
      if (mounted) setState(() => _outcome = 'sent');
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _outcome = e.code == 'conflict' ? 'already' : 'failed');
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupReportMessages.of(context);
    final common = CommonMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    if (_outcome == 'sent' || _outcome == 'already') {
      return AlertDialog(
        title: Text(m.reportGroup),
        content: Text(
          _outcome == 'sent' ? '${m.thanks}\n\n${m.receipt}' : m.already,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(common.close),
          ),
        ],
      );
    }
    return AlertDialog(
      title: Text(m.reportGroup),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: RadioGroup<String>(
            groupValue: _reason,
            onChanged: (v) => setState(() => _reason = v),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(m.intro),
                const SizedBox(height: 12),
                Text(m.why, style: Theme.of(context).textTheme.titleSmall),
                for (final r in _reportReasons)
                  RadioListTile<String>(
                    value: r,
                    title: Text(m.reason(r)),
                    contentPadding: EdgeInsets.zero,
                  ),
                TextField(
                  controller: _text,
                  maxLength: 1000,
                  minLines: 2,
                  maxLines: 5,
                  decoration: InputDecoration(labelText: m.more),
                ),
                if (_outcome == 'failed')
                  Text(m.failed, style: TextStyle(color: scheme.error)),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(common.cancel),
        ),
        FilledButton(
          onPressed: _reason == null || _sending ? null : _send,
          child: Text(_sending ? m.sending : m.send),
        ),
      ],
    );
  }
}

/// The group's notification settings (upstream `GroupNotificationBell`), in
/// a bottom sheet.
Future<void> showGroupNotificationsSheet(BuildContext context, Group g) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _NotificationsSheet(group: g),
    );

class _NotificationsSheet extends StatefulWidget {
  const _NotificationsSheet({required this.group});

  final Group group;

  @override
  State<_NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends State<_NotificationsSheet> {
  GroupNotificationState? _state;
  Object? _error;
  bool _saving = false;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    try {
      final s = await _api.fetchGroupNotifications(widget.group.id);
      if (mounted) setState(() => _state = s);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _set(String field, bool value) async {
    final s = _state!;
    final body = s.body();
    // About me: on is "no override" (null), off is false.
    body[field] = field == 'aboutMeOverride' ? (value ? null : false) : value;
    setState(() => _saving = true);
    try {
      final o = await _api.putGroupNotifications(widget.group.slug, body);
      if (mounted) setState(() => _state = s.withOverride(o ?? body));
    } on ApiException catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _reset() async {
    setState(() => _saving = true);
    try {
      await _api.resetGroupNotifications(widget.group.slug);
      if (mounted) setState(() => _state = _state!.withOverride(null));
    } on ApiException catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = CGroupNotificationsMessages.of(context);
    final s = _state;
    final theme = Theme.of(context);
    Widget body;
    if (_error != null) {
      body = Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          _error is ApiException
              ? (_error as ApiException).message
              : CommonMessages.of(context).somethingWentWrong,
        ),
      );
    } else if (s == null) {
      body = Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text(m.loadingSettings),
          ],
        ),
      );
    } else {
      final summary = switch (s.summary) {
        'lydloes' => m.summaryMuted,
        'mig' => m.summaryMe,
        _ => m.summaryCustom,
      };
      SwitchListTile tile(String label, String hint, bool v, String field) =>
          SwitchListTile(
            title: Text(label),
            subtitle: Text(hint),
            value: v,
            onChanged: _saving ? null : (nv) => _set(field, nv),
          );
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              s.muted ? m.mutedStatus : summary,
              style: theme.textTheme.bodySmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(m.whenQuestion, style: theme.textTheme.titleSmall),
          ),
          tile(m.togglePostsLabel, m.togglePostsHint, s.posts, 'postsOverride'),
          tile(
            m.toggleCommentsLabel,
            m.toggleCommentsHint,
            s.comments,
            'commentsOverride',
          ),
          tile(
            m.toggleEventsLabel,
            m.toggleEventsHint,
            s.events,
            'eventsOverride',
          ),
          tile(
            m.toggleAboutMeLabel,
            m.toggleAboutMeHint,
            s.aboutMe,
            'aboutMeOverride',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(m.digestQuestion, style: theme.textTheme.titleSmall),
          ),
          SwitchListTile(
            title: Text(m.toggleDigestLabel),
            value: s.digest,
            onChanged: _saving ? null : (v) => _set('digestOverride', v),
          ),
          if (s.override != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: TextButton(
                  onPressed: _saving ? null : _reset,
                  child: Text(m.reset),
                ),
              ),
            ),
        ],
      );
    }
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(m.fromTheGroup, style: theme.textTheme.titleMedium),
            ),
            body,
          ],
        ),
      ),
    );
  }
}

/// "Inviter til gruppen": invite one person by e-mail (upstream also picks
/// people by name; see docs/dev/status/groups.md).
Future<void> showInviteDialog(BuildContext context, Group g) =>
    showDialog<void>(
      context: context,
      builder: (_) => _InviteDialog(group: g),
    );

class _InviteDialog extends StatefulWidget {
  const _InviteDialog({required this.group});

  final Group group;

  @override
  State<_InviteDialog> createState() => _InviteDialogState();
}

class _InviteDialogState extends State<_InviteDialog> {
  final _email = TextEditingController();
  bool _sending = false;
  String? _result;
  bool _ok = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _email.text.trim();
    if (email.isEmpty) return;
    final m = GroupsAdmin2Messages.of(context);
    setState(() => _sending = true);
    try {
      final res = await AppScope.api(context).post(
        '/groups/${Uri.encodeComponent(widget.group.slug)}/invites',
        body: {'email': email},
      );
      final data = res.data;
      final user = data is Json ? UserSummary.maybe(data['user']) : null;
      if (!mounted) return;
      setState(() {
        _ok = true;
        _result = user?.name != null
            ? m.invitationSentTo(user!.name!)
            : m.invitationSent;
        _email.clear();
      });
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _ok = false;
          _result = e.message.isNotEmpty ? e.message : m.somethingWentWrong;
        });
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupsAdmin2Messages.of(context);
    final app = GroupsAppMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(m.inviteToGroup),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(m.invitePerson),
            const SizedBox(height: 8),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: app.emailAddress),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _send(),
            ),
            const SizedBox(height: 4),
            Text(m.inviteHelp, style: Theme.of(context).textTheme.bodySmall),
            if (_result != null) ...[
              const SizedBox(height: 8),
              Text(
                _result!,
                style: TextStyle(color: _ok ? null : scheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(CommonMessages.of(context).close),
        ),
        FilledButton(
          onPressed: _sending || _email.text.trim().isEmpty ? null : _send,
          child: Text(
            _email.text.trim().isEmpty
                ? m.inviteButton
                : m.sendInvitationTo(_email.text.trim()),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

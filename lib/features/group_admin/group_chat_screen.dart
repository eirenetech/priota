import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/features/group_admin/setting_saves.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/groups_admin.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/states.dart';

/// `/grupper/:slug/admin/gruppechat` (upstream `GroupChatBody`): the group's
/// own chat on or off, and what is shared into it. Administrators only.
class GroupChatScreen extends StatelessWidget {
  const GroupChatScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) => AdminGroupPage(
    slug: slug,
    title: (c) => GroupsAdminMessages.of(c).groupChat,
    allowed: AdminGroupPage.administers,
    builder: (context, scope) => GroupChatBody(scope: scope),
  );
}

class GroupChatBody extends StatefulWidget {
  const GroupChatBody({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<GroupChatBody> createState() => _GroupChatBodyState();
}

class _GroupChatBodyState extends State<GroupChatBody> with SettingSaves {
  @override
  AdminGroupScope get saveScope => widget.scope;

  GroupChat? _chat;
  Object? _loadError;
  bool _creating = false;
  bool _createFailed = false;
  bool _checking = false;
  bool _checkFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final c = await AppScope.api(context).groupChat(widget.scope.slug);
      if (mounted) setState(() => _chat = c);
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  Future<void> _turnOn() async {
    final t = GroupsAdminMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: t.groupChatOnTitle,
      body: t.groupChatOnBody,
      confirmLabel: t.groupChatOn,
    );
    if (!ok || !mounted) return;
    final api = AppScope.api(context);
    setState(() {
      _creating = true;
      _createFailed = false;
    });
    try {
      final c = await api.createGroupChat(widget.scope.slug);
      if (mounted) setState(() => _chat = c);
    } catch (_) {
      if (mounted) setState(() => _createFailed = true);
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  /// Counts the messages fresh, then asks; a chat with messages in it asks
  /// for the group's name too (upstream `DeleteChatDialog`).
  Future<void> _askDelete() async {
    final api = AppScope.api(context);
    setState(() {
      _checking = true;
      _checkFailed = false;
    });
    GroupChat fresh;
    try {
      fresh = await api.groupChat(widget.scope.slug, count: true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _checking = false;
          _checkFailed = true;
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() => _checking = false);
    if (!fresh.exists) {
      setState(() => _chat = fresh);
      return;
    }
    final deleted = await showDialog<GroupChat>(
      context: context,
      builder: (_) => _DeleteChatDialog(
        slug: widget.scope.slug,
        groupName: widget.scope.group.name,
        messages: fresh.messageCount,
      ),
    );
    if (deleted != null && mounted) setState(() => _chat = deleted);
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdminMessages.of(context);
    final g = widget.scope.group;
    final chat = _chat;
    if (chat == null && _loadError == null) return const LoadingView();
    if (chat == null) return ErrorView(error: _loadError!, onRetry: _load);
    final hasChat = chat.exists;
    final sharePosts = shown<bool>('sharePostsInChat', g.sharePostsInChat);
    final shareEvents = shown<bool>('shareEventsInChat', g.shareEventsInChat);
    return AdminListView(
      children: [
        AdminCard(
          children: [
            SwitchRow(
              label: t.groupChat,
              help: t.groupChatDescription,
              value: hasChat,
              onChanged: hasChat
                  ? (_checking ? null : (_) => _askDelete())
                  : (!chat.canCreate || _creating ? null : (_) => _turnOn()),
            ),
            if (!hasChat && !chat.canCreate) Text(t.groupChatMemberOnly),
            if (_checkFailed) AlertText(t.groupChatDeleteFailed),
            if (_createFailed) AlertText(t.groupChatFailed),
            if (hasChat) ...[
              const Divider(),
              Text(
                t.shareHeading,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(t.shareIntro, style: Theme.of(context).textTheme.bodySmall),
              SwitchRow(
                label: t.sharePostsInChat,
                help: t.sharePostsInChatDescription,
                value: sharePosts,
                onChanged: (_) => save({'sharePostsInChat': !sharePosts}),
              ),
              SwitchRow(
                label: t.shareEventsInChat,
                help: t.shareEventsInChatDescription,
                value: shareEvents,
                onChanged: (_) => save({'shareEventsInChat': !shareEvents}),
              ),
              if (failed) AlertText(t.settingSaveFailed),
              const SizedBox(height: 8),
              Text(
                t.shareByHandNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _DeleteChatDialog extends StatefulWidget {
  const _DeleteChatDialog({
    required this.slug,
    required this.groupName,
    required this.messages,
  });

  final String slug;
  final String groupName;
  final int? messages;

  @override
  State<_DeleteChatDialog> createState() => _DeleteChatDialogState();
}

class _DeleteChatDialogState extends State<_DeleteChatDialog> {
  final _typed = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final t = GroupsAdminMessages.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final c = await AppScope.api(context).deleteGroupChat(widget.slug);
      if (mounted) Navigator.pop(context, c);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = t.groupChatDeleteFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdminMessages.of(context);
    final tc = CommonMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    final full = widget.messages != 0;
    final named =
        _typed.text.trim().toLowerCase() ==
        widget.groupName.trim().toLowerCase();
    return AlertDialog(
      title: Text(t.groupChatDeleteTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            full && widget.messages != null
                ? t.groupChatDeleteFull(widget.messages!)
                : t.groupChatDeleteEmpty,
          ),
          if (full) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _typed,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: t.groupChatDeleteTypeName(widget.groupName),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
          if (_error != null) AlertText(_error!),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(tc.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: _busy || (full && !named) ? null : _delete,
          child: Text(t.groupChatDelete),
        ),
      ],
    );
  }
}

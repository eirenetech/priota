import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/config.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/l10n/app/group_admin.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/rich_content.dart' show openLink;
import 'package:priota/ui/states.dart';

/// `/grupper/:slug/admin/messenger` (upstream `ImportPage`, an experiment):
/// the group chat to import into, and the latest import: under way, done
/// (with undo), or failed (with discard). Starting a new import (reading a
/// Facebook export in the browser, matching names, uploading in portions)
/// is not ported: the page links to Theta's web page for it.
class MessengerScreen extends StatelessWidget {
  const MessengerScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) => AdminGroupPage(
    slug: slug,
    title: (c) => GroupAdminAppMessages.of(c).messengerHeading,
    // The page itself says when the viewer may not import (`onlyAdmins`).
    allowed: AdminGroupPage.moderates,
    builder: (context, scope) => MessengerBody(scope: scope),
  );
}

class MessengerBody extends StatefulWidget {
  const MessengerBody({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<MessengerBody> createState() => _MessengerBodyState();
}

class _MessengerBodyState extends State<MessengerBody> {
  bool _loading = true;
  bool _enabled = true;
  bool _canImport = false;
  MessengerImport? _import;
  GroupChat? _chat;
  bool _busy = false;
  String? _notice;
  String? _error;

  bool get _isAdmin => widget.scope.group.can['administer'] ?? false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_isAdmin) {
      setState(() => _loading = false);
      return;
    }
    final api = AppScope.api(context);
    try {
      _chat = await api.groupChat(widget.scope.slug);
    } catch (_) {}
    try {
      _import = await api.messengerImport(widget.scope.slug);
      _canImport = true;
    } on ApiException catch (e) {
      _enabled = !(e.code == 'notFound' || e.status == 404);
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _createChat() async {
    final t = GroupAdminAppMessages.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final c = await AppScope.api(context).createGroupChat(widget.scope.slug);
      if (mounted) setState(() => _chat = c);
    } catch (_) {
      if (mounted) setState(() => _error = t.messengerSomethingWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete({required bool undo}) async {
    final t = GroupAdminAppMessages.of(context);
    final imp = _import!;
    if (undo) {
      final ok = await showConfirmDialog(
        context,
        title: t.messengerUndoTitle,
        body: t.messengerUndoBody,
        confirmLabel: t.messengerUndo,
        destructive: true,
      );
      if (!ok || !mounted) return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final next = await AppScope.api(context).deleteMessengerImport(imp.id);
      if (!mounted) return;
      setState(() {
        _import = next;
        if (next?.status == 'undone') _notice = t.messengerUndone(next!.title);
      });
    } catch (_) {
      if (mounted) setState(() => _error = t.messengerSomethingWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupAdminAppMessages.of(context);
    if (_loading) return const LoadingView();
    if (_isAdmin && !_enabled) {
      return EmptyView(text: t.messengerNotAvailable);
    }
    if (!_canImport) return EmptyView(text: t.messengerOnlyAdmins);
    final conversationId = _chat?.conversationId;
    final imp = _import;
    final theme = Theme.of(context);
    return AdminListView(
      children: [
        AdminCard(
          title: t.messengerChatTitle,
          subtitle: t.messengerChatIntro,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: conversationId != null
                  ? OutlinedButton(
                      onPressed: () =>
                          context.push('/beskeder/$conversationId'),
                      child: Text(t.messengerOpenChat),
                    )
                  : FilledButton(
                      onPressed: _busy ? null : _createChat,
                      child: Text(t.messengerCreateChat),
                    ),
            ),
          ],
        ),
        if (_notice != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(_notice!),
          ),
        if (_error != null) AlertText(_error!),
        if (imp?.status == 'done')
          AdminCard(
            title: t.messengerDoneTitle(imp!.title),
            children: [
              if (imp.committedAt != null)
                Text(
                  t.messengerDoneSummary(
                    imp.importedCount ?? imp.messageCount,
                    DateFormat.yMMMMd(
                      appLocaleOf(context).intlTag,
                    ).format(imp.committedAt!),
                  ),
                ),
              const SizedBox(height: 12),
              Text(t.messengerNamesTitle, style: theme.textTheme.titleSmall),
              for (final a in imp.authors)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(a.name),
                  subtitle: a.user == null ? null : Text(a.user!.displayName),
                ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                  ),
                  onPressed: _busy || !(imp.can['undo'] ?? true)
                      ? null
                      : () => _delete(undo: true),
                  child: Text(t.messengerUndo),
                ),
              ),
            ],
          )
        else if (imp?.status == 'committing')
          AdminCard(
            children: [
              Row(
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(t.messengerCommitting)),
                ],
              ),
            ],
          )
        else if (imp?.status == 'failed')
          AdminCard(
            title: t.messengerFailedTitle,
            children: [
              if (imp!.error != null) AlertText(imp.error!),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _delete(undo: false),
                  child: Text(t.messengerDiscard),
                ),
              ),
            ],
          )
        else
          AdminCard(
            children: [
              if (imp?.status == 'draft') ...[
                Text(t.messengerDraft(imp!.title)),
                const SizedBox(height: 8),
              ],
              Text(t.messengerWizardOnWeb),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.open_in_new),
                  label: Text(t.openInBrowser),
                  onPressed: () => openLink(
                    '$kThetaUrl/grupper/${Uri.encodeComponent(widget.scope.slug)}/admin/messenger',
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

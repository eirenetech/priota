import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/features/group_admin/subgroups_screen.dart';
import 'package:priota/l10n/theta/c_group_rules.dart';
import 'package:priota/l10n/theta/c_sub_group_tree.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/groups_admin.dart';
import 'package:priota/ui/dialogs.dart';

/// The most numbered rules a group may have (upstream `MAX_GROUP_RULES`).
const maxGroupRules = 15;

String privacyLabel(GroupsAdminMessages t, String level) => switch (level) {
  'private_group' => t.privacyPrivate,
  'secret_group' => t.privacySecret,
  _ => t.privacyPublic,
};

String privacyWarning(GroupsAdminMessages t, String level) => switch (level) {
  'private_group' => t.privacyWarningPrivate,
  'secret_group' => t.privacyWarningSecret,
  _ => t.privacyWarningPublic,
};

/// The group's numbered rules: add, edit, reorder, delete (upstream
/// `GroupRulesEditor`). Each change is saved at once.
class GroupRulesEditor extends StatefulWidget {
  const GroupRulesEditor({super.key, required this.groupRef});
  final String groupRef;

  @override
  State<GroupRulesEditor> createState() => _GroupRulesEditorState();
}

class _GroupRulesEditorState extends State<GroupRulesEditor> {
  List<GroupRule> _rules = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  bool _showAdd = false;
  int? _editingId;
  final _newTitle = TextEditingController();
  final _newBody = TextEditingController();
  final _editTitle = TextEditingController();
  final _editBody = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _newTitle.dispose();
    _newBody.dispose();
    _editTitle.dispose();
    _editBody.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final rules = await AppScope.api(context).groupRules(widget.groupRef);
      if (mounted) setState(() => _rules = rules);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _run(Future<void> Function() write) async {
    final t = CGroupRulesMessages.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await write();
      await _load();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = t.saveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CGroupRulesMessages.of(context);
    final tc = CommonMessages.of(context);
    final api = AppScope.api(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(t.rules, style: theme.textTheme.titleSmall)),
            Text(
              '${_rules.length}/$maxGroupRules',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        Text(t.intro, style: theme.textTheme.bodySmall),
        if (_error != null) AlertText(_error!),
        for (final (index, rule) in _rules.indexed)
          if (_editingId == rule.id)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _editTitle,
                    maxLength: 120,
                    decoration: InputDecoration(
                      labelText: t.titleOf(rule.position),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  TextField(
                    controller: _editBody,
                    maxLength: 8000,
                    minLines: 2,
                    maxLines: 6,
                    decoration: InputDecoration(
                      labelText: t.bodyOf(rule.position),
                      hintText: t.bodyPlaceholder,
                    ),
                  ),
                  Row(
                    children: [
                      FilledButton(
                        onPressed: _busy || _editTitle.text.trim().isEmpty
                            ? null
                            : () {
                                final title = _editTitle.text.trim();
                                final bodyText = _editBody.text.trim();
                                final body = bodyText.isEmpty ? null : bodyText;
                                _run(() async {
                                  await api.updateRule(
                                    widget.groupRef,
                                    rule.id,
                                    {
                                      if (title != rule.title) 'title': title,
                                      if (body != rule.body) 'body': body,
                                    },
                                  );
                                  _editingId = null;
                                });
                              },
                        child: Text(tc.save),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _editingId = null),
                        child: Text(t.cancel),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${rule.position}. ${rule.title}'),
              subtitle: rule.body == null ? null : Text(rule.body!),
              trailing: Wrap(
                children: [
                  IconButton(
                    tooltip: t.moveUp(rule.position),
                    icon: const Icon(Icons.arrow_upward),
                    onPressed: _busy || index == 0
                        ? null
                        : () => _run(
                            () => api.updateRule(widget.groupRef, rule.id, {
                              'position': rule.position - 1,
                            }),
                          ),
                  ),
                  IconButton(
                    tooltip: t.moveDown(rule.position),
                    icon: const Icon(Icons.arrow_downward),
                    onPressed: _busy || index == _rules.length - 1
                        ? null
                        : () => _run(
                            () => api.updateRule(widget.groupRef, rule.id, {
                              'position': rule.position + 1,
                            }),
                          ),
                  ),
                  IconButton(
                    tooltip: t.edit,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _editingId = rule.id;
                            _editTitle.text = rule.title;
                            _editBody.text = rule.body ?? '';
                          }),
                  ),
                  IconButton(
                    tooltip: tc.delete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: _busy
                        ? null
                        : () async {
                            final ok = await showConfirmDialog(
                              context,
                              title: t.deleteTitle,
                              body: t.deleteBody(rule.position, rule.title),
                              confirmLabel: tc.delete,
                              destructive: true,
                            );
                            if (ok) {
                              _run(
                                () => api.deleteRule(widget.groupRef, rule.id),
                              );
                            }
                          },
                  ),
                ],
              ),
            ),
        if (_rules.isEmpty && !_loading && !_showAdd)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(t.noRulesYet, style: theme.textTheme.bodySmall),
          ),
        if (_showAdd)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _newTitle,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: t.newTitleLabel,
                  hintText: t.newTitlePlaceholder(_rules.length + 1),
                ),
                onChanged: (_) => setState(() {}),
              ),
              TextField(
                controller: _newBody,
                maxLength: 8000,
                minLines: 2,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: t.newBodyLabel,
                  hintText: t.bodyPlaceholder,
                ),
              ),
              Row(
                children: [
                  FilledButton(
                    onPressed: _busy || _newTitle.text.trim().isEmpty
                        ? null
                        : () => _run(() async {
                            final body = _newBody.text.trim();
                            await api.createRule(
                              widget.groupRef,
                              _newTitle.text.trim(),
                              body.isEmpty ? null : body,
                            );
                            _newTitle.clear();
                            _newBody.clear();
                            _showAdd = false;
                          }),
                    child: Text(tc.add),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _showAdd = false),
                    child: Text(t.cancel),
                  ),
                ],
              ),
            ],
          )
        else
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: _rules.length >= maxGroupRules
                  ? null
                  : () => setState(() => _showAdd = true),
              child: Text(t.addRule),
            ),
          ),
      ],
    );
  }
}

/// `whoPatch`: what to send to move a sub-group from its saved pair to [next].
Json whoPatch(Group saved, String next) {
  if (whoOf(saved.audience, saved.privacyLevel) == next) return {};
  final pair = whoPairs[next]!;
  final toPublic =
      pair.privacyLevel == 'public_group' &&
      saved.privacyLevel != 'public_group';
  return {
    if (pair.audience != (saved.audience ?? 'open')) 'audience': pair.audience,
    if (pair.privacyLevel != saved.privacyLevel)
      'privacyLevel': pair.privacyLevel,
    if (toPublic && saved.requiresApproval) 'requiresApproval': false,
  };
}

/// A sub-group's who-choice, saved at once (upstream `AudienceSetting`).
/// Turning it members-only asks the server what it would remove first, and
/// shows the names before `confirmRemovals`.
class AudienceSetting extends StatefulWidget {
  const AudienceSetting({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<AudienceSetting> createState() => _AudienceSettingState();
}

class _AudienceSettingState extends State<AudienceSetting> {
  bool _checking = false;
  bool _saving = false;
  String? _failure;

  String? get _parentName => widget.scope.group.directParent?.name;

  Future<void> _write(Json patch, String next, {bool confirm = false}) async {
    final t = CSubGroupTreeMessages.of(context);
    final api = AppScope.api(context);
    setState(() {
      _saving = true;
      _failure = null;
    });
    try {
      final g = await api.updateGroup(widget.scope.slug, {
        ...patch,
        if (confirm) 'confirmRemovals': true,
      });
      widget.scope.replace(g);
      if (mounted) {
        showToast(context, t.whoSaved(whoText(t, next, _parentName).$1));
      }
    } on ApiException catch (e) {
      if (e.code == 'audienceChangeRemovesMembers' && !confirm) {
        if (mounted) setState(() => _saving = false);
        await _ask(patch, next);
        return;
      }
      if (mounted) setState(() => _failure = e.message);
    } catch (_) {
      if (mounted) setState(() => _failure = t.audienceChangeFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _ask(Json patch, String next) async {
    final t = CSubGroupTreeMessages.of(context);
    setState(() => _checking = true);
    AudiencePreview preview;
    try {
      preview = await AppScope.api(context)
          .audiencePreview(widget.scope.slug, 'members_only');
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _checking = false;
          _failure = e.message;
        });
      }
      return;
    } catch (_) {
      if (mounted) {
        setState(() {
          _checking = false;
          _failure = t.audienceChangeFailed;
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() => _checking = false);
    if (!preview.isEmpty) {
      final ok = await _flipDialog(preview, patch);
      if (ok) await _write(patch, next, confirm: true);
    } else if (patch.containsKey('privacyLevel')) {
      if (await _levelDialog(patch)) await _write(patch, next);
    } else {
      await _write(patch, next);
    }
  }

  String _levelSentence(Json patch) {
    final t = CSubGroupTreeMessages.of(context);
    final ta = GroupsAdminMessages.of(context);
    final level = patch['privacyLevel'] as String;
    final audience =
        patch['audience'] as String? ?? widget.scope.group.audience ?? 'open';
    final parent = _parentName ?? t.theParentGroup;
    if (level == 'public_group' && audience == 'members_only') {
      return t.privacyWarningPublicMembersOnly(parent);
    }
    return privacyWarning(ta, level);
  }

  Future<bool> _levelDialog(Json patch) {
    final ta = GroupsAdminMessages.of(context);
    return showConfirmDialog(
      context,
      title: ta.changePrivacy,
      body: _levelSentence(patch),
      confirmLabel: ta.changePrivacy,
    );
  }

  Future<bool> _flipDialog(AudiencePreview preview, Json patch) async {
    final t = CSubGroupTreeMessages.of(context);
    final parent = _parentName ?? t.theParentGroup;
    final active = [
      for (final r in preview.removed)
        if (r.status == 'active') r.user.displayName,
    ];
    final requests = preview.removed.where((r) => r.status == 'pending').length;
    final invitations =
        preview.removed.where((r) => r.status == 'invited').length +
        preview.withdrawnInviteCount;
    final unnamed = preview.removedCount - preview.removed.length;
    final also = [
      if (requests + invitations > 0) t.flipWithdrawn(requests, invitations),
      if (preview.descendantRemovedCount > 0)
        t.flipDescendants(preview.descendantRemovedCount),
    ];
    final level = patch.containsKey('privacyLevel')
        ? _levelSentence(patch)
        : null;
    final scheme = Theme.of(context).colorScheme;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.flipTitle(parent)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (preview.actorRemoved)
                Text(t.flipActorRemoved(parent))
              else ...[
                if (active.isNotEmpty) ...[
                  Text(t.flipBody(parent)),
                  for (final n in active) Text('• $n'),
                  if (unnamed > 0) Text(t.flipMore(unnamed)),
                  const SizedBox(height: 8),
                ],
                if (also.isNotEmpty) Text(also.join(' ')),
                if (level != null) ...[const SizedBox(height: 8), Text(level)],
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(CommonMessages.of(ctx).cancel),
          ),
          if (!preview.actorRemoved)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t.flipConfirm(preview.removedCount)),
            ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _choose(String next) async {
    final g = widget.scope.group;
    final saved = whoOf(g.audience, g.privacyLevel);
    if (next == saved || _saving || _checking) return;
    final patch = whoPatch(g, next);
    setState(() => _failure = null);
    if (patch['audience'] == 'members_only') {
      await _ask(patch, next);
    } else if (patch.containsKey('privacyLevel')) {
      if (await _levelDialog(patch)) await _write(patch, next);
    } else {
      await _write(patch, next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CSubGroupTreeMessages.of(context);
    final g = widget.scope.group;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WhoChoice(
          value: whoOf(g.audience, g.privacyLevel),
          parentName: _parentName,
          onChanged: _saving || _checking ? null : _choose,
        ),
        if (_checking) Text(t.flipChecking),
        if (_saving) Text(t.switching),
        if (_failure != null) AlertText(_failure!),
      ],
    );
  }
}

/// Where the group sits, and moving it: standalone, or under another group
/// (upstream `MoveSection`), each with the server's preview first.
class MoveSection extends StatelessWidget {
  const MoveSection({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  Widget build(BuildContext context) {
    final t = CSubGroupTreeMessages.of(context);
    final g = scope.group;
    final placement = !g.isSubGroup
        ? t.placedTop
        : g.ancestors.isNotEmpty
        ? t.placedUnder(g.ancestors.map((a) => a.name).join(' › '))
        : t.placedUnderHidden;
    Future<void> open(Widget dialog) async {
      final moved = await showDialog<Group>(
        context: context,
        builder: (_) => dialog,
      );
      if (moved != null) {
        scope.replace(moved);
        if (context.mounted) showToast(context, t.moved);
      }
    }

    return AdminCard(
      title: t.moveTitle,
      subtitle: placement,
      children: [
        if (g.isSubGroup)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.detach),
            subtitle: Text(t.detachHelp),
            trailing: OutlinedButton(
              onPressed: () => open(_DetachDialog(group: g)),
              child: Text(t.detach),
            ),
          ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.attach),
          subtitle: Text(t.attachHelp),
          trailing: OutlinedButton(
            onPressed: () => open(_AttachDialog(group: g)),
            child: Text(t.attach),
          ),
        ),
      ],
    );
  }
}

class _PreviewLines extends StatelessWidget {
  const _PreviewLines({
    required this.loading,
    this.preview,
    this.parentName,
    this.wasMembersOnly = false,
  });

  final bool loading;
  final MovePreview? preview;
  final String? parentName;
  final bool wasMembersOnly;

  @override
  Widget build(BuildContext context) {
    final t = CSubGroupTreeMessages.of(context);
    final p = preview;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (loading) Text(t.previewChecking),
        if (p != null && parentName != null)
          Text(
            p.audience == 'members_only'
                ? t.previewMembersOnly(parentName!)
                : wasMembersOnly
                ? t.previewBecomesOpen
                : t.previewOpen,
          ),
        if (p != null && p.removedCount > 0)
          Text(t.previewRemoved(p.removedCount)),
        if (p != null && p.actorRemoved) Text(t.previewActorRemoved),
      ],
    );
  }
}

class _DetachDialog extends StatefulWidget {
  const _DetachDialog({required this.group});
  final Group group;

  @override
  State<_DetachDialog> createState() => _DetachDialogState();
}

class _DetachDialogState extends State<_DetachDialog> {
  late String _privacy = widget.group.privacyLevel;
  MovePreview? _preview;
  bool _loading = false;
  bool _moving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  Future<void> _loadPreview() async {
    setState(() {
      _loading = true;
      _preview = null;
      _error = null;
    });
    try {
      final p = await AppScope.api(context)
          .movePreview(widget.group.slug, privacyLevel: _privacy);
      if (mounted) setState(() => _preview = p);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _move() async {
    final t = CSubGroupTreeMessages.of(context);
    setState(() {
      _moving = true;
      _error = null;
    });
    try {
      final g = await AppScope.api(context).moveGroup(
        widget.group.slug,
        parentGroupId: null,
        privacyLevel: _privacy,
      );
      if (mounted) Navigator.pop(context, g);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = t.moveFailed);
    } finally {
      if (mounted) setState(() => _moving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CSubGroupTreeMessages.of(context);
    final ta = GroupsAdminMessages.of(context);
    return AlertDialog(
      title: Text(t.detachTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.detachHelp),
            const SizedBox(height: 12),
            Text(
              t.detachPrivacy,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            RadioGroup<String>(
              groupValue: _privacy,
              onChanged: (v) {
                if (v == null || v == _privacy) return;
                setState(() => _privacy = v);
                _loadPreview();
              },
              child: Column(
                children: [
                  for (final level in [
                    'public_group',
                    'private_group',
                    'secret_group',
                  ])
                    RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      value: level,
                      title: Text(privacyLabel(ta, level)),
                    ),
                ],
              ),
            ),
            if (_privacy == 'public_group') Text(t.visibleToAll),
            _PreviewLines(loading: _loading, preview: _preview),
            if (_error != null) AlertText(_error!),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _moving ? null : () => Navigator.pop(context),
          child: Text(CommonMessages.of(context).cancel),
        ),
        FilledButton(
          onPressed: _moving || _preview == null ? null : _move,
          child: Text(_moving ? t.moving : t.detachConfirm),
        ),
      ],
    );
  }
}

class _AttachDialog extends StatefulWidget {
  const _AttachDialog({required this.group});
  final Group group;

  @override
  State<_AttachDialog> createState() => _AttachDialogState();
}

class _AttachDialogState extends State<_AttachDialog> {
  final _q = TextEditingController();
  Timer? _debounce;
  List<Group>? _targets;
  Group? _target;
  MovePreview? _preview;
  bool _loadingPreview = false;
  bool _moving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _q.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    try {
      final list = await AppScope.api(context)
          .moveTargets(widget.group.slug, q);
      if (mounted && _q.text.trim() == q) setState(() => _targets = list);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _pick(Group target) async {
    setState(() {
      _target = target;
      _preview = null;
      _error = null;
      _loadingPreview = true;
    });
    try {
      final p = await AppScope.api(context)
          .movePreview(widget.group.slug, parentGroupId: target.id);
      if (mounted) setState(() => _preview = p);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loadingPreview = false);
    }
  }

  Future<void> _move() async {
    final t = CSubGroupTreeMessages.of(context);
    setState(() {
      _moving = true;
      _error = null;
    });
    try {
      final g = await AppScope.api(context)
          .moveGroup(widget.group.slug, parentGroupId: _target!.id);
      if (mounted) Navigator.pop(context, g);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = t.moveFailed);
    } finally {
      if (mounted) setState(() => _moving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CSubGroupTreeMessages.of(context);
    final target = _target;
    final list = _targets;
    return AlertDialog(
      title: Text(target == null ? t.attach : t.attachTitle(target.name)),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (target == null) ...[
                Text(t.attachAdminOnly),
                const SizedBox(height: 8),
                TextField(
                  controller: _q,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: t.attachSearch,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (v) {
                    _debounce?.cancel();
                    _debounce = Timer(
                      const Duration(milliseconds: 250),
                      () => _search(v.trim()),
                    );
                  },
                ),
                if (list == null)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (list.isEmpty && _q.text.trim().isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(t.attachNone),
                  )
                else
                  for (final g in list)
                    Builder(
                      builder: (context) {
                        final reason = g.raw['unavailableReason'];
                        final path = [
                          ...g.ancestors.map((a) => a.name),
                          g.name,
                        ].join(' › ');
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(g.name),
                          subtitle: Text(
                            reason == null
                                ? path
                                : reason == 'tooDeep'
                                ? t.unavailableTooDeep
                                : t.unavailable,
                          ),
                          enabled: reason == null,
                          onTap: reason == null ? () => _pick(g) : null,
                        );
                      },
                    ),
              ] else ...[
                Text(
                  [
                    ...target.ancestors.map((a) => a.name),
                    target.name,
                  ].join(' › '),
                ),
                const SizedBox(height: 8),
                _PreviewLines(
                  loading: _loadingPreview,
                  preview: _preview,
                  parentName: target.name,
                  wasMembersOnly: widget.group.audience == 'members_only',
                ),
              ],
              if (_error != null) AlertText(_error!),
            ],
          ),
        ),
      ),
      actions: [
        if (target == null)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(CommonMessages.of(context).cancel),
          )
        else ...[
          TextButton(
            onPressed: _moving
                ? null
                : () => setState(() {
                    _target = null;
                    _preview = null;
                    _error = null;
                  }),
            child: Text(t.attachBack),
          ),
          FilledButton(
            onPressed: _moving || _preview == null ? null : _move,
            child: Text(_moving ? t.moving : t.attachConfirm),
          ),
        ],
      ],
    );
  }
}

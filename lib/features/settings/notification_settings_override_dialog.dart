import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/settings/notification_settings_api.dart';
import 'package:priota/features/settings/notification_settings_models.dart';
import 'package:priota/l10n/theta/c_group_notifications.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/settings_notifications.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/states.dart';

/// A summary's name ("Lydløs", "Kun når det angår mig", "Tilpasset").
String summaryLabel(CGroupNotificationsMessages m, GroupSummaryKind kind) =>
    switch (kind) {
      GroupSummaryKind.muted => m.summaryMuted,
      GroupSummaryKind.me => m.summaryMe,
      GroupSummaryKind.custom => m.summaryCustom,
    };

/// What the dialog did to one group's row: [row] is the saved row, or null
/// when it was reset (deleted).
class GroupOverrideResult {
  const GroupOverrideResult(this.groupId, this.row);

  final int groupId;
  final GroupNotificationOverride? row;
}

/// "Gruppespecifik indstilling" (upstream `GroupOverrideModal`): pick one of
/// your groups, set its four switches, the digest, and the two per-channel
/// choices; save the whole row, or reset it.
Future<GroupOverrideResult?> showGroupOverrideDialog(
  BuildContext context, {
  required NotificationPreferences prefs,
}) => showDialog<GroupOverrideResult>(
  context: context,
  builder: (_) => _GroupOverrideDialog(prefs: prefs),
);

class _GroupOverrideDialog extends StatefulWidget {
  const _GroupOverrideDialog({required this.prefs});

  final NotificationPreferences prefs;

  @override
  State<_GroupOverrideDialog> createState() => _GroupOverrideDialogState();
}

class _GroupOverrideDialogState extends State<_GroupOverrideDialog> {
  List<Group>? _groups;
  Object? _error;
  int? _groupId;
  GroupOverrideDraft _draft = GroupOverrideDraft.inheritEverything;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final groups = await AppScope.api(context).allMyGroups();
      if (!mounted) return;
      setState(() {
        _groups = groups;
        if (groups.isNotEmpty) _pick(groups.first.id);
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  GroupNotificationOverride? get _stored {
    for (final o in widget.prefs.groupOverrides) {
      if (o.groupId == _groupId) return o;
    }
    return null;
  }

  void _pick(int id) {
    _groupId = id;
    _draft = _stored?.draft ?? GroupOverrideDraft.inheritEverything;
  }

  Future<void> _save() async {
    final id = _groupId;
    if (id == null) return;
    setState(() => _busy = true);
    try {
      final row = await AppScope.api(context).setGroupOverride(id, _draft);
      if (mounted) Navigator.pop(context, GroupOverrideResult(id, row));
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showError(context, e);
    }
  }

  Future<void> _reset() async {
    final id = _groupId;
    if (id == null) return;
    setState(() => _busy = true);
    try {
      await AppScope.api(context).deleteGroupOverride(id);
      if (mounted) Navigator.pop(context, GroupOverrideResult(id, null));
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = SettingsNotificationsMessages.of(context);
    final c = CommonMessages.of(context);
    final groups = _groups;
    final emptyCustom = _draft.saysNothing;
    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(t.overrideHeading)),
          IconButton(
            tooltip: c.close,
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: _error != null
            ? ErrorView(error: _error!, onRetry: _load)
            : groups == null
            ? const LoadingView()
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (groups.isEmpty)
                      Text(t.noGroups)
                    else
                      DropdownButtonFormField<int>(
                        initialValue: _groupId,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: t.chooseGroup),
                        items: [
                          for (final g in groups)
                            DropdownMenuItem(
                              value: g.id,
                              child: Text(
                                g.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: _busy
                            ? null
                            : (id) {
                                if (id != null) setState(() => _pick(id));
                              },
                      ),
                    if (_groupId != null) ...[
                      const SizedBox(height: 16),
                      _GroupSwitches(
                        draft: _draft,
                        defaults: AccountDefaults.of(widget.prefs),
                        disabled: _busy,
                        onChanged: (d) => setState(() => _draft = d),
                        onReset: _stored != null ? _reset : null,
                      ),
                      const Divider(height: 24),
                      Text(
                        t.channels,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      _ChannelChoice(
                        label: t.pushNotifications,
                        value: _draft.pushOverride,
                        onChanged: _busy
                            ? null
                            : (v) => setState(
                                () => _draft = _draft.copyWith(pushOverride: v),
                              ),
                      ),
                      _ChannelChoice(
                        label: t.emailNotifications,
                        value: _draft.emailOverride,
                        onChanged: _busy
                            ? null
                            : (v) => setState(
                                () =>
                                    _draft = _draft.copyWith(emailOverride: v),
                              ),
                      ),
                      if (emptyCustom)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            t.nothingToSave,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
      ),
      actions: [
        FilledButton(
          onPressed: _groupId == null || emptyCustom || _busy ? null : _save,
          child: Text(c.save),
        ),
      ],
    );
  }
}

/// The four "when" switches and the digest switch (upstream
/// `GroupNotificationSettings`), drawn in their resolved positions.
class _GroupSwitches extends StatelessWidget {
  const _GroupSwitches({
    required this.draft,
    required this.defaults,
    required this.disabled,
    required this.onChanged,
    this.onReset,
  });

  final GroupOverrideDraft draft;
  final AccountDefaults defaults;
  final bool disabled;
  final ValueChanged<GroupOverrideDraft> onChanged;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final m = CGroupNotificationsMessages.of(context);
    final theme = Theme.of(context);
    final resolved = draft.resolve(defaults);
    final muted = draft.summary(defaults) == GroupSummaryKind.muted;
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    Widget row(OverrideSwitch s, String label, String? hint) => SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: hint == null ? null : Text(hint),
      value: resolved[s]!,
      onChanged: disabled ? null : (v) => onChanged(draft.withSwitch(s, v)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(m.whenQuestion, style: small),
        row(OverrideSwitch.posts, m.togglePostsLabel, m.togglePostsHint),
        row(
          OverrideSwitch.comments,
          m.toggleCommentsLabel,
          m.toggleCommentsHint,
        ),
        row(OverrideSwitch.events, m.toggleEventsLabel, m.toggleEventsHint),
        row(OverrideSwitch.aboutMe, m.toggleAboutMeLabel, m.toggleAboutMeHint),
        if (muted)
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Semantics(
              liveRegion: true,
              child: Text(m.mutedStatus, style: small),
            ),
          ),
        const Divider(height: 24),
        Text(m.digestQuestion, style: small),
        row(OverrideSwitch.digest, m.toggleDigestLabel, null),
        if (onReset != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: disabled ? null : onReset,
              child: Text(m.reset),
            ),
          ),
      ],
    );
  }
}

/// Three answers, because the stored value has three: follow my settings,
/// always on, always off.
class _ChannelChoice extends StatelessWidget {
  const _ChannelChoice({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool? value;
  final ValueChanged<bool?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final t = SettingsNotificationsMessages.of(context);
    final key = value == null ? 'inherit' : (value! ? 'on' : 'off');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          DropdownButton<String>(
            value: key,
            items: [
              DropdownMenuItem(
                value: 'inherit',
                child: Text(t.channelInheritOption),
              ),
              DropdownMenuItem(value: 'on', child: Text(t.channelOnOption)),
              DropdownMenuItem(value: 'off', child: Text(t.channelOffOption)),
            ],
            onChanged: onChanged == null
                ? null
                : (v) => onChanged!(v == 'inherit' ? null : v == 'on'),
          ),
        ],
      ),
    );
  }
}

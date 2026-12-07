import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/settings/notification_settings_api.dart';
import 'package:priota/features/settings/notification_settings_models.dart';
import 'package:priota/features/settings/notification_settings_override_dialog.dart';
import 'package:priota/features/settings/settings_frame.dart';
import 'package:priota/l10n/app/settings.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_group_notifications.dart';
import 'package:priota/l10n/theta/settings_notifications.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/states.dart';

/// One category row of the push / e-mail / in-app grid. [inApp] is null for
/// messages: a message has its own inbox, never a bell row.
class _Category {
  const _Category(
    this.key,
    this.title,
    this.hint,
    this.pushLabel,
    this.emailLabel, {
    this.inApp = true,
  });

  final String key;
  final String Function(SettingsNotificationsMessages) title;
  final String Function(SettingsNotificationsMessages) hint;
  final String Function(SettingsNotificationsMessages) pushLabel;
  final String Function(SettingsNotificationsMessages) emailLabel;
  final bool inApp;
}

final _categories = <_Category>[
  _Category(
    'Activity',
    (t) => t.activity,
    (t) => t.activityHint,
    (t) => t.activityPush,
    (t) => t.activityEmail,
  ),
  _Category(
    'Reactions',
    (t) => t.reactions,
    (t) => t.reactionsHint,
    (t) => t.reactionsPush,
    (t) => t.reactionsEmail,
  ),
  _Category(
    'Mentions',
    (t) => t.mentions,
    (t) => t.mentionsHint,
    (t) => t.mentionsPush,
    (t) => t.mentionsEmail,
  ),
  _Category(
    'Messages',
    (t) => t.messages,
    (t) => t.messagesHint,
    (t) => t.messagesPush,
    (t) => t.messagesEmail,
    inApp: false,
  ),
  _Category(
    'Posts',
    (t) => t.posts,
    (t) => t.postsHint,
    (t) => t.postsPush,
    (t) => t.postsEmail,
  ),
  _Category(
    'Groups',
    (t) => t.groups,
    (t) => t.groupsHint,
    (t) => t.groupsPush,
    (t) => t.groupsEmail,
  ),
  _Category(
    'Events',
    (t) => t.events,
    (t) => t.eventsHint,
    (t) => t.eventsPush,
    (t) => t.eventsEmail,
  ),
  _Category(
    'Moderation',
    (t) => t.moderation,
    (t) => t.moderationHint,
    (t) => t.moderationPush,
    (t) => t.moderationEmail,
  ),
  _Category(
    'Invites',
    (t) => t.invites,
    (t) => t.invitesHint,
    (t) => t.invitesPush,
    (t) => t.invitesEmail,
  ),
];

const double _switchColumn = 60;

/// `/indstillinger/notifikationer` (upstream
/// next-app/app/indstillinger/notifikationer/page.tsx): what you are
/// notified about on each channel, news mail, quiet hours, the daily digest,
/// groups with their own settings, and the devices that get push.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  NotificationPreferences? _prefs;
  Object? _loadError;
  bool _allEmailsOffDone = false;
  bool _turningOff = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  ApiClient get _api => AppScope.api(context);

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final prefs = await _api.notificationPreferences();
      if (mounted) setState(() => _prefs = prefs);
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  /// Shown at once, written to the account, put back if that fails.
  Future<void> _update(Map<String, Object?> changes) async {
    final before = _prefs;
    if (before == null) return;
    setState(() {
      _allEmailsOffDone = false;
      _prefs = NotificationPreferences.fromJson({
        ...before.raw,
        ...changes,
      }).withOverridesOf(before);
    });
    try {
      final next = await _api.updateNotificationPreferences(changes);
      if (mounted) setState(() => _prefs = next);
    } catch (e) {
      if (!mounted) return;
      setState(() => _prefs = before);
      showError(context, e);
    }
  }

  Future<void> _turnOffAllEmails() async {
    setState(() => _turningOff = true);
    try {
      final next = await _api.turnOffAllEmails();
      if (mounted) {
        setState(() {
          _prefs = next;
          _allEmailsOffDone = true;
        });
      }
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _turningOff = false);
    }
  }

  Future<void> _removeOverride(int groupId) async {
    try {
      await _api.deleteGroupOverride(groupId);
      if (mounted) {
        setState(() => _prefs = _prefs?.withOverride(groupId, null));
      }
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _editOverride() async {
    final prefs = _prefs;
    if (prefs == null) return;
    final result = await showGroupOverrideDialog(context, prefs: prefs);
    if (!mounted || result == null) return;
    setState(() => _prefs = _prefs?.withOverride(result.groupId, result.row));
  }

  @override
  Widget build(BuildContext context) {
    final prefs = _prefs;
    return SettingsScaffold(
      section: SettingsSection.notifications,
      body: prefs != null
          ? _body(context, prefs)
          : _loadError != null
          ? ErrorView(error: _loadError!, onRetry: _load)
          : const LoadingView(),
    );
  }

  Widget _body(BuildContext context, NotificationPreferences prefs) {
    final t = SettingsNotificationsMessages.of(context);
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final enabled = prefs.canUpdate;
    return SettingsList(
      onRefresh: _load,
      children: [
        SettingsCard(
          children: [
            // Priota has no push of its own, so the Push column only ever
            // reaches the person's other devices (listed further down).
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                t.pushInactiveNote,
                style: TextStyle(color: theme.colorScheme.onTertiaryContainer),
              ),
            ),
            const SizedBox(height: 12),
            for (final (term, means) in [
              (t.columnPush, t.pushMeans),
              (t.columnEmail, t.emailMeans),
              (t.columnInApp, t.inAppMeans),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$term: ',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      TextSpan(text: means),
                    ],
                  ),
                  style: small,
                ),
              ),
            Text(t.allOffNote, style: small),
            const SizedBox(height: 12),
            Row(
              children: [
                const Spacer(),
                for (final label in [
                  t.columnPush,
                  t.columnEmail,
                  t.columnInApp,
                ])
                  SizedBox(
                    width: _switchColumn,
                    child: Text(
                      label.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
              ],
            ),
            for (final (i, c) in _categories.indexed) ...[
              if (i > 0) const Divider(height: 1),
              _CategoryRow(
                title: c.title(t),
                hint: c.hint(t),
                switches: [
                  _GridSwitch(
                    label: c.pushLabel(t),
                    value: prefs.flag('push${c.key}'),
                    onChanged: enabled
                        ? (v) => _update({'push${c.key}': v})
                        : null,
                  ),
                  _GridSwitch(
                    label: c.emailLabel(t),
                    value: prefs.flag('email${c.key}'),
                    onChanged: enabled
                        ? (v) => _update({'email${c.key}': v})
                        : null,
                  ),
                  if (c.inApp)
                    _GridSwitch(
                      label: t.inAppFor(c.title(t)),
                      value: prefs.flag('inApp${c.key}'),
                      onChanged: enabled
                          ? (v) => _update({'inApp${c.key}': v})
                          : null,
                    )
                  else
                    const SizedBox(width: _switchColumn),
                ],
              ),
            ],
            const Divider(height: 24),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton(
                onPressed: enabled && !_turningOff ? _turnOffAllEmails : null,
                child: Text(t.allEmailsOff),
              ),
            ),
            if (_allEmailsOffDone)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(t.allEmailsOffDone),
                ),
              ),
          ],
        ),
        SettingsCard(
          heading: t.newsHeading,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.newsToggle),
              subtitle: Text(t.newsHint),
              value: prefs.flag('emailNews'),
              onChanged: enabled ? (v) => _update({'emailNews': v}) : null,
            ),
          ],
        ),
        SettingsCard(
          heading: t.quietHoursHeading,
          intro: t.quietHoursIntro,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.quietHoursToggle),
              value: prefs.quietHoursStart != null,
              onChanged: enabled
                  ? (v) => _update(
                      v
                          ? {'quietHoursStart': 22, 'quietHoursEnd': 7}
                          : {'quietHoursStart': null, 'quietHoursEnd': null},
                    )
                  : null,
            ),
            if (prefs.quietHoursStart != null)
              Wrap(
                spacing: 16,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  _HourPicker(
                    label: t.from,
                    value: prefs.quietHoursStart ?? 22,
                    onChanged: enabled
                        ? (h) => _update({'quietHoursStart': h})
                        : null,
                  ),
                  _HourPicker(
                    label: t.to,
                    value: prefs.quietHoursEnd ?? 7,
                    onChanged: enabled
                        ? (h) => _update({'quietHoursEnd': h})
                        : null,
                  ),
                ],
              ),
          ],
        ),
        SettingsCard(
          heading: t.digestHeading,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.digestToggle),
              value: prefs.dailyDigest,
              onChanged: enabled ? (v) => _update({'dailyDigest': v}) : null,
            ),
            if (prefs.dailyDigest)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _HourPicker(
                  label: t.digestTime,
                  value: prefs.digestHour,
                  onChanged: enabled ? (h) => _update({'digestHour': h}) : null,
                ),
              ),
            const SizedBox(height: 8),
            Text(t.digestHint, style: small),
          ],
        ),
        _OverridesCard(
          prefs: prefs,
          onRemove: _removeOverride,
          onEdit: _editOverride,
        ),
        const _PushDevicesCard(),
      ],
    );
  }
}

extension on NotificationPreferences {
  /// The same document with [other]'s parsed overrides (an optimistic copy
  /// of `raw` would otherwise re-parse the stale list, which is the same).
  NotificationPreferences withOverridesOf(NotificationPreferences other) =>
      NotificationPreferences(
        raw: raw,
        digestHour: digestHour,
        quietHoursStart: quietHoursStart,
        quietHoursEnd: quietHoursEnd,
        groupOverrides: other.groupOverrides,
        canUpdate: canUpdate,
      );
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.title,
    required this.hint,
    required this.switches,
  });

  final String title;
  final String hint;
  final List<Widget> switches;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  hint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          ...switches,
        ],
      ),
    );
  }
}

class _GridSwitch extends StatelessWidget {
  const _GridSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: _switchColumn,
    child: Tooltip(
      message: label,
      child: Semantics(
        label: label,
        child: Switch(value: value, onChanged: onChanged),
      ),
    ),
  );
}

class _HourPicker extends StatelessWidget {
  const _HourPicker({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final t = SettingsNotificationsMessages.of(context);
    return SizedBox(
      width: 160,
      child: DropdownButtonFormField<int>(
        // A new value from the server (or a write put back) redraws it.
        key: ValueKey(value),
        initialValue: value.clamp(0, 23),
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (var h = 0; h < 24; h++)
            DropdownMenuItem(
              value: h,
              child: Text(
                t.hourOption(h.toString().padLeft(2, '0')),
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: onChanged == null
            ? null
            : (h) {
                if (h != null) onChanged!(h);
              },
      ),
    );
  }
}

class _OverridesCard extends StatelessWidget {
  const _OverridesCard({
    required this.prefs,
    required this.onRemove,
    required this.onEdit,
  });

  final NotificationPreferences prefs;
  final void Function(int groupId) onRemove;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final t = SettingsNotificationsMessages.of(context);
    final g = CGroupNotificationsMessages.of(context);
    final defaults = AccountDefaults.of(prefs);
    String channel(bool? v) => v == null
        ? t.channelInherit
        : v
        ? t.channelOn
        : t.channelOff;
    return SettingsCard(
      heading: t.overridesHeading,
      intro: t.overridesIntro,
      children: [
        for (final o in prefs.groupOverrides)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(o.group?.name ?? t.unknownGroup),
            subtitle: Text(
              [
                summaryLabel(g, o.draft.summary(defaults)),
                if (!o.muted &&
                    (o.draft.pushOverride != null ||
                        o.draft.emailOverride != null)) ...[
                  t.pushIs(channel(o.draft.pushOverride)),
                  t.emailIs(channel(o.draft.emailOverride)),
                ],
              ].join('  ·  '),
            ),
            trailing: IconButton(
              tooltip: t.removeOverrideFor(o.group?.name),
              icon: const Icon(Icons.close),
              onPressed: o.canRemove ? () => onRemove(o.groupId) : null,
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(onPressed: onEdit, child: Text(t.editOverride)),
        ),
      ],
    );
  }
}

/// The browsers and phones that get push for this account
/// (`GET /me/push-subscriptions`), each removable.
class _PushDevicesCard extends StatefulWidget {
  const _PushDevicesCard();

  @override
  State<_PushDevicesCard> createState() => _PushDevicesCardState();
}

class _PushDevicesCardState extends State<_PushDevicesCard> {
  List<PushDevice>? _devices;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final devices = await AppScope.api(context).pushDevices();
      if (mounted) setState(() => _devices = devices);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _remove(PushDevice d) async {
    try {
      await AppScope.api(context).deletePushDevice(d.id);
      if (mounted) {
        setState(
          () => _devices = _devices?.where((x) => x.id != d.id).toList(),
        );
      }
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  String _kindLabel(SettingsAppMessages a, PushDevice d) => switch (d.kind) {
    'voip' => a.notifDeviceCalls,
    'expo' => switch (d.platform) {
      'ios' => a.notifDeviceIphone,
      'android' => a.notifDeviceAndroid,
      _ => a.notifDeviceApp,
    },
    _ => a.notifDeviceBrowser,
  };

  @override
  Widget build(BuildContext context) {
    final a = SettingsAppMessages.of(context);
    final devices = _devices;
    final dateFormat = DateFormat.yMMMd(appLocaleOf(context).intlTag);
    return SettingsCard(
      heading: a.notifDevicesHeading,
      intro: a.notifDevicesIntro,
      children: [
        if (_error != null)
          ErrorView(error: _error!, onRetry: _load)
        else if (devices == null)
          const LoadingView()
        else if (devices.isEmpty)
          Text(a.notifDevicesEmpty)
        else
          for (final d in devices)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                d.kind == 'web' ? Icons.web_outlined : Icons.phone_iphone,
              ),
              title: Text(_kindLabel(a, d)),
              subtitle: Text(
                [
                  if (d.userAgent != null && d.userAgent!.isNotEmpty)
                    d.userAgent!,
                  if (d.createdAt != null)
                    a.notifDeviceAdded(dateFormat.format(d.createdAt!)),
                  if (d.errorCount > 0) a.notifDeviceFailing,
                ].join('\n'),
              ),
              isThreeLine: d.userAgent != null && d.createdAt != null,
              trailing: d.canDelete
                  ? IconButton(
                      tooltip: a.notifDeviceRemove,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _remove(d),
                    )
                  : null,
            ),
      ],
    );
  }
}

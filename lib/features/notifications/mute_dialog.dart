import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/notifications/models.dart';
import 'package:priota/features/notifications/notifications_api.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/notification_menu.dart';
import 'package:priota/l10n/theta/settings_notifications.dart';
import 'package:priota/ui/states.dart';

/// "Vis mig mindre som dette" (upstream `NotificationMuteDialog`): a box for
/// each thing the row offers, ticked as it stands now. "Gem" sends only what
/// changed; closing changes nothing. Then a notice with the way to every
/// setting.
Future<void> showNotificationMuteDialog(
  BuildContext context,
  int notificationId,
) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => NotificationMuteDialog(notificationId: notificationId),
  );
  if (saved == true && context.mounted) {
    final t = NotificationMenuMessages.of(context);
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(t.saved),
          action: SnackBarAction(
            label: t.seeAllSettings,
            onPressed: () => context.push('/indstillinger/notifikationer'),
          ),
        ),
      );
  }
}

class NotificationMuteDialog extends StatefulWidget {
  const NotificationMuteDialog({super.key, required this.notificationId});

  final int notificationId;

  @override
  State<NotificationMuteDialog> createState() => _NotificationMuteDialogState();
}

class _NotificationMuteDialogState extends State<NotificationMuteDialog> {
  NotificationMuteOptions? _options;
  bool _failed = false;

  // The form's state, set once the options arrive.
  late MuteDraft _opened;
  late MuteDraft _draft;
  bool _unfolded = false;
  bool _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _failed = false;
      _options = null;
    });
    try {
      final o = await AppScope.api(
        context,
      ).notificationMuteOptions(widget.notificationId);
      if (!mounted) return;
      final opened = MuteDraft.of(o);
      final hasInApp = o.category?.inApp != null;
      final allAtOpen =
          opened.push && opened.email && (!hasInApp || opened.inApp);
      setState(() {
        _options = o;
        _opened = opened;
        _draft = opened;
        // Open when only some channels were off, decided once.
        _unfolded =
            !allAtOpen &&
            (opened.push || opened.email || (hasInApp && opened.inApp));
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _submit() async {
    final o = _options!;
    final patch = muteOptionsPatch(o, _draft);
    if (patch == null) {
      Navigator.pop(context, false);
      return;
    }
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await AppScope.api(
        context,
      ).updateNotificationMuteOptions(widget.notificationId, patch);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = e is ApiException
            ? e.message
            : NotificationMenuMessages.of(context).saveFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = NotificationMenuMessages.of(context);
    final tc = CommonMessages.of(context);
    final o = _options;
    final Widget body;
    if (o != null && !o.offersAny) {
      body = Text(t.nothingOffered);
    } else if (o != null) {
      body = _form(o);
    } else if (_failed) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.loadFailed),
          TextButton(onPressed: _load, child: Text(tc.tryAgain)),
        ],
      );
    } else {
      body = const LoadingView();
    }
    return AlertDialog(
      title: Text(t.showLess),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.futureOnly, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              body,
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(tc.close),
        ),
        if (o != null && o.offersAny)
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: Text(_saving ? tc.saving : tc.save),
          ),
      ],
    );
  }

  Widget _form(NotificationMuteOptions o) {
    final t = NotificationMenuMessages.of(context);
    final c = o.category;
    final d = _draft;
    final hasInApp = c?.inApp != null;
    final channels = [d.push, d.email, if (hasInApp) d.inApp];
    final all = channels.every((x) => x);
    final some = channels.any((x) => x);
    final allAtOpen =
        _opened.push && _opened.email && (!hasInApp || _opened.inApp);
    void set(MuteDraft next) => setState(() => _draft = next);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (c != null) ...[
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            tristate: true,
            value: all ? true : (some ? null : false),
            title: Text(t.categoryEverywhere(categoryLabel(context, c.key))),
            onChanged: (_) {
              // Unticked, each channel goes back to how it stood, never all
              // on; only where all were off at the start does that mean on.
              final on = !all;
              if (on || allAtOpen) {
                set(d.copyWith(push: on, email: on, inApp: hasInApp && on));
              } else {
                set(
                  d.copyWith(
                    push: _opened.push,
                    email: _opened.email,
                    inApp: _opened.inApp,
                  ),
                );
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              initiallyExpanded: _unfolded,
              title: Text(
                t.turnOffFor,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              children: [
                _box(t.push, d.push, (v) => set(d.copyWith(push: v))),
                if (hasInApp)
                  _box(t.inApp, d.inApp, (v) => set(d.copyWith(inApp: v))),
                _box(t.email, d.email, (v) => set(d.copyWith(email: v))),
              ],
            ),
          ),
        ],
        if (o.post != null)
          _box(
            t.thisPost(o.post!.excerpt),
            d.post,
            (v) => set(d.copyWith(post: v)),
            maxLines: 2,
          ),
        if (o.event != null)
          _box(
            t.theEvent(o.event!.name),
            d.event,
            (v) => set(d.copyWith(event: v)),
          ),
        if (o.group != null)
          _box(
            t.theGroup(o.group!.name),
            d.group,
            (v) => set(d.copyWith(group: v)),
          ),
        if (_saveError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _saveError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }

  Widget _box(
    String label,
    bool value,
    ValueChanged<bool> onChanged, {
    int? maxLines,
  }) => CheckboxListTile(
    contentPadding: EdgeInsets.zero,
    controlAffinity: ListTileControlAffinity.leading,
    value: value,
    title: Text(
      label,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    ),
    onChanged: (v) => onChanged(v ?? false),
  );
}

/// A `NotificationCategory`'s name, from the notification settings' texts.
String categoryLabel(BuildContext context, String key) {
  final ts = SettingsNotificationsMessages.of(context);
  return switch (key) {
    'activity' => ts.activity,
    'reactions' => ts.reactions,
    'mentions' => ts.mentions,
    'groups' => ts.groups,
    'events' => ts.events,
    'messages' => ts.messages,
    'posts' => ts.posts,
    'invites' => ts.invites,
    _ => key,
  };
}

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/settings/notification_settings_api.dart';
import 'package:priota/features/settings/notification_settings_models.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/settings_notifications.dart';
import 'package:priota/ui/states.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/theme/skin_widgets.dart';

/// The e-mail column of /indstillinger/notifikationer, in its order and
/// words; the events hint is left out (it points at per-group settings).
final _rows =
    <
      (
        String,
        String Function(SettingsNotificationsMessages),
        String Function(SettingsNotificationsMessages)?,
      )
    >[
      ('emailActivity', (t) => t.activity, (t) => t.activityHint),
      ('emailReactions', (t) => t.reactions, (t) => t.reactionsHint),
      ('emailMentions', (t) => t.mentions, (t) => t.mentionsHint),
      ('emailMessages', (t) => t.messages, (t) => t.messagesHint),
      ('emailPosts', (t) => t.posts, (t) => t.postsHint),
      ('emailGroups', (t) => t.groups, (t) => t.groupsHint),
      ('emailEvents', (t) => t.events, null),
      ('emailModeration', (t) => t.moderation, (t) => t.moderationHint),
      ('emailInvites', (t) => t.invites, (t) => t.invitesHint),
      ('dailyDigest', (t) => t.digestHeading, (t) => t.digestHint),
      ('emailNews', (t) => t.newsToggle, (t) => t.newsHint),
    ];

/// `/email-indstillinger/{token}` (upstream EmailSettingsClient.tsx): the
/// signed link in a notification mail. The token is the credential and opens
/// only the e-mail switches, so this works signed out and shows nothing else.
class EmailPreferencesScreen extends StatefulWidget {
  const EmailPreferencesScreen({super.key, required this.token});

  final String token;

  @override
  State<EmailPreferencesScreen> createState() => _EmailPreferencesScreenState();
}

class _EmailPreferencesScreenState extends State<EmailPreferencesScreen> {
  EmailPreferences? _prefs;
  Object? _loadError;
  bool _failed = false;
  bool _allOffDone = false;
  bool _turningOff = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final prefs = await AppScope.api(context).emailPreferences(widget.token);
      if (mounted) setState(() => _prefs = prefs);
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  Future<void> _update(String field, bool value) async {
    final before = _prefs;
    if (before == null) return;
    setState(() {
      _failed = false;
      _allOffDone = false;
      _prefs = EmailPreferences({...before.raw, field: value});
    });
    try {
      final next = await AppScope.api(context)
          .updateEmailPreferences(widget.token, {field: value});
      if (mounted) setState(() => _prefs = next);
    } catch (_) {
      if (mounted) {
        setState(() {
          _prefs = before;
          _failed = true;
        });
      }
    }
  }

  Future<void> _allOff() async {
    setState(() {
      _failed = false;
      _turningOff = true;
    });
    try {
      final next = await AppScope.api(context)
          .unsubscribeAllEmails(widget.token);
      if (mounted) {
        setState(() {
          _prefs = next;
          _allOffDone = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _turningOff = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = SettingsNotificationsMessages.of(context);
    return Scaffold(
      appBar: AppBar(title: barTitle(context, Text(t.emailNotifications))),
      body: LayoutBuilder(
        builder: (context, constraints) => ListView(
          padding: isStudio(context)
              ? pagePadding(context, constraints.maxWidth)
              : readablePadding(
                  constraints.maxWidth,
                  vertical: 16,
                ).add(const EdgeInsets.symmetric(horizontal: 16)),
          children: [
            SkinPageHeading(t.emailNotifications),
            PanelGroup(
              padding: const EdgeInsets.all(20),
              child: _content(context, t),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, SettingsNotificationsMessages t) {
    final c = CommonMessages.of(context);
    final theme = Theme.of(context);
    final error = _loadError;
    if (error != null) {
      // Only a 404 means the link itself is bad; anything else is worth a retry.
      final badLink = error is ApiException && error.code == 'notFound';
      if (!badLink) return ErrorView(error: error, onRetry: _load);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.linkInvalid),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () =>
                context.push('/login?next=/indstillinger/notifikationer'),
            child: Text(c.signIn),
          ),
        ],
      );
    }
    final prefs = _prefs;
    if (prefs == null) return const LoadingView();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (field, title, hint)) in _rows.indexed) ...[
          if (i > 0) const Divider(height: 1),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(title(t)),
            subtitle: hint == null ? null : Text(hint(t)),
            value: prefs.flag(field),
            // News mail is consent, and this link can be forwarded: it may
            // turn it off (the API refuses `true` here), not on.
            onChanged: field == 'emailNews' && !prefs.flag(field)
                ? null
                : (v) => _update(field, v),
          ),
        ],
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: _turningOff ? null : _allOff,
          child: Text(t.allEmailsOff),
        ),
        if (_allOffDone)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(liveRegion: true, child: Text(t.allEmailsOffDone)),
          ),
        if (_failed)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                c.somethingWentWrongTryAgain,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          ),
        const SizedBox(height: 16),
        Text(
          t.accountMailNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/reports/widgets.dart' show MsgText;
import 'package:priota/features/settings/account_dialogs.dart';
import 'package:priota/features/settings/models.dart';
import 'package:priota/features/settings/settings_api.dart';
import 'package:priota/features/settings/settings_frame.dart';
import 'package:priota/l10n/app/settings.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/profile.dart';
import 'package:priota/l10n/theta/settings_account.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';

/// `/indstillinger/konto` (upstream `KontoPage`): the profile details, the
/// password, the e-mail address and deleting the account, plus Priota's
/// picture upload and the list of signed-in devices (`GET /sessions`).
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _sessions = GlobalKey<_SessionsCardState>();

  Future<void> _refresh() async {
    await Future.wait([
      AppScope.read(context).refreshMe(),
      ?_sessions.currentState?.reload(),
    ]);
  }

  Future<void> _deleteAccount() async {
    final auth = AppScope.read(context);
    final me = auth.me;
    if (me == null) return;
    final deleted = await showDialog<bool>(
      context: context,
      builder: (_) =>
          DeleteAccountDialog(hasPassword: me.hasPassword, email: me.email),
    );
    // The account is gone: sign out here too; the router goes to /login.
    if (deleted == true) await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final t = SettingsAccountMessages.of(context);
    final auth = AppScope.of(context);
    final me = auth.me;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    if (me == null) {
      return const SettingsScaffold(
        section: SettingsSection.account,
        body: LoadingView(),
      );
    }

    Widget value(String text) => Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SelectableText(text),
    );

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(text, style: theme.textTheme.labelMedium),
    );

    return SettingsScaffold(
      section: SettingsSection.account,
      body: SettingsList(
        onRefresh: _refresh,
        children: [
          SettingsCard(
            heading: t.profileHeading,
            children: [
              const _AvatarRow(),
              const SizedBox(height: 16),
              label(t.userId),
              // The id is the address: `/profil/{id}` is the only profile URL.
              value('${me.id}'),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(t.userIdHint, style: muted),
              ),
              const SizedBox(height: 16),
              label(t.name),
              value(me.name?.isNotEmpty == true ? me.name! : '—'),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: MsgText(
                  t.nameHint(
                    (String text) => RichSpan.link(text, '/profil/${me.id}'),
                  ),
                  style: muted,
                ),
              ),
              const SizedBox(height: 16),
              label(t.email),
              Row(
                children: [
                  Expanded(child: value(me.email)),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: t.changeEmail,
                    child: OutlinedButton(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) => EmailChangeDialog(
                          hasPassword: me.hasPassword,
                          email: me.email,
                        ),
                      ),
                      child: Text(t.change),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SettingsCard(
            heading: t.securityHeading,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.password),
                // No password (an event sign-up's account): how they sign in.
                subtitle: Text(
                  me.hasPassword ? t.passwordHint : t.noPasswordHint,
                ),
                trailing: Tooltip(
                  message: me.hasPassword ? t.changePassword : t.choosePassword,
                  child: OutlinedButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => PasswordDialog(
                        hasPassword: me.hasPassword,
                        email: me.email,
                      ),
                    ),
                    child: Text(me.hasPassword ? t.change : t.choose),
                  ),
                ),
              ),
            ],
          ),
          _SessionsCard(key: _sessions),
          SettingsCard(
            heading: t.dangerZone,
            destructive: true,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.deleteAccount,
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(t.deleteAccountHint, style: muted),
                      ],
                    ),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.error,
                      foregroundColor: theme.colorScheme.onError,
                    ),
                    onPressed: _deleteAccount,
                    child: Text(t.deleteAccount),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The picture, and "Skift profilbillede": an image uploaded with the avatar
/// scope, then `PATCH /me {avatarUploadId}`.
class _AvatarRow extends StatefulWidget {
  const _AvatarRow();

  @override
  State<_AvatarRow> createState() => _AvatarRowState();
}

class _AvatarRowState extends State<_AvatarRow> {
  bool _uploading = false;

  Future<void> _pick() async {
    final t = ProfileMessages.of(context);
    final auth = AppScope.read(context);
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty || !mounted) return;
    final file = files.first;
    setState(() => _uploading = true);
    try {
      final bytes = await file.readAsBytes();
      final upload = await auth.api.uploadBytes(
        bytes,
        filename: file.name,
        scope: const AvatarUploadScope(),
      );
      await auth.api.updateMe({'avatarUploadId': upload.id});
      await auth.refreshMe();
      if (mounted) showToast(context, t.avatarUpdated);
    } catch (_) {
      if (mounted) showToast(context, t.avatarFailed);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ProfileMessages.of(context);
    final me = AppScope.of(context).me;
    return Row(
      children: [
        UserAvatar(avatar: me?.avatar, name: me?.name, size: 64),
        const SizedBox(width: 16),
        if (_uploading)
          const SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else
          Flexible(
            child: OutlinedButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(t.changeAvatar, overflow: TextOverflow.ellipsis),
            ),
          ),
      ],
    );
  }
}

/// The devices signed in to the account (`GET /sessions`), each but this
/// one with "Log ud" (`DELETE /sessions/{id}`).
class _SessionsCard extends StatefulWidget {
  const _SessionsCard({super.key});

  @override
  State<_SessionsCard> createState() => _SessionsCardState();
}

class _SessionsCardState extends State<_SessionsCard> {
  List<SessionInfo>? _items;
  Object? _error;
  final _busy = <int>{};

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    setState(() => _error = null);
    try {
      final page = await AppScope.api(context).sessions();
      if (!mounted) return;
      // This device first, then the most recently used.
      final items = [...page.items]
        ..sort((a, b) {
          if (a.isCurrent != b.isCurrent) return a.isCurrent ? -1 : 1;
          final at = a.lastSeenAt ?? a.createdAt ?? DateTime(0);
          final bt = b.lastSeenAt ?? b.createdAt ?? DateTime(0);
          return bt.compareTo(at);
        });
      setState(() => _items = items);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _revoke(SessionInfo s) async {
    final a = SettingsAppMessages.of(context);
    final tc = CommonMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: a.accountSessionSignOutTitle,
      body: a.accountSessionSignOutBody,
      confirmLabel: tc.signOut,
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy.add(s.id));
    try {
      await AppScope.api(context).revokeSession(s.id);
      if (!mounted) return;
      setState(() => _items?.removeWhere((x) => x.id == s.id));
      showToast(context, a.accountSessionSignedOut);
    } on ApiException catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy.remove(s.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = SettingsAppMessages.of(context);
    final tc = CommonMessages.of(context);
    final fmt = DateFormat('d. MMM y HH.mm', appLocaleOf(context).intlTag);
    final items = _items;
    return SettingsCard(
      heading: a.accountSessionsHeading,
      intro: a.accountSessionsIntro,
      children: [
        if (_error != null)
          ErrorView(error: _error!, onRetry: reload)
        else if (items == null)
          const LoadingView()
        else
          for (final s in items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                s.isCurrent ? Icons.computer : Icons.devices_other_outlined,
              ),
              title: Text(
                s.userAgent?.isNotEmpty == true
                    ? s.userAgent!
                    : a.accountSessionUnknownDevice,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                [
                  if (s.isCurrent) a.accountSessionThisDevice,
                  if (s.lastSeenAt != null)
                    a.accountSessionLastSeen(fmt.format(s.lastSeenAt!))
                  else if (s.createdAt != null)
                    a.accountSessionSignedIn(fmt.format(s.createdAt!)),
                  if (s.ipAddress != null) s.ipAddress!,
                ].join(' · '),
              ),
              trailing: s.isCurrent || !s.canRevoke
                  ? null
                  : _busy.contains(s.id)
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : TextButton(
                      onPressed: () => _revoke(s),
                      child: Text(tc.signOut),
                    ),
            ),
      ],
    );
  }
}

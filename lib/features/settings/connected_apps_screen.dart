import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/settings/privacy_api.dart';
import 'package:priota/features/settings/privacy_models.dart';
import 'package:priota/features/settings/settings_frame.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/connected_apps.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';

/// `/indstillinger/forbundne-apps`: the apps the person let sign them in
/// with Theta, what each may see and since when, each with "Fjern adgang".
/// A disabled app stays listed so it can still be removed. Without the
/// feature the list is a 404, and the page says there is nothing here.
class ConnectedAppsScreen extends StatefulWidget {
  const ConnectedAppsScreen({super.key});

  @override
  State<ConnectedAppsScreen> createState() => _ConnectedAppsScreenState();
}

class _ConnectedAppsScreenState extends State<ConnectedAppsScreen> {
  List<ConnectedAppConsent>? _apps;
  bool _loading = true;
  bool _loadFailed = false;
  bool _removeFailed = false;
  String? _removing;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final apps = await AppScope.api(context).connectedApps();
      if (mounted) setState(() => _apps = apps);
    } on ApiException catch (e) {
      if (!mounted) return;
      // Off on this instance: nothing here (upstream reads the 404 as null).
      setState(() {
        if (e.status == 404) {
          _apps = const [];
        } else {
          _loadFailed = true;
        }
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<String> _scopeLabels(List<String> scopes, ConnectedAppsMessages t) => [
    if (scopes.contains('profile')) t.scopeProfile,
    if (scopes.contains('email')) t.scopeEmail,
    if (scopes.contains('verifications')) t.scopeVerifications,
    if (scopes.contains('groups')) t.scopeGroups,
    if (scopes.contains('feed')) t.scopeFeed,
    if (scopes.contains('posts')) t.scopePosts,
  ];

  Future<void> _remove(ConnectedAppConsent app) async {
    final t = ConnectedAppsMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: t.removeConfirmTitle(app.name),
      body: t.removeConfirmBody(app.name),
      confirmLabel: t.remove,
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() {
      _removing = app.slug;
      _removeFailed = false;
    });
    try {
      await AppScope.api(context).revokeConnectedApp(app.slug);
      if (mounted) {
        setState(() => _apps = [...?_apps]..remove(app));
      }
    } catch (_) {
      if (mounted) setState(() => _removeFailed = true);
    } finally {
      if (mounted) setState(() => _removing = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ConnectedAppsMessages.of(context);
    final theme = Theme.of(context);
    final tag = appLocaleOf(context).intlTag;
    final apps = _apps ?? const <ConnectedAppConsent>[];
    return SettingsScaffold(
      section: SettingsSection.connectedApps,
      body: SettingsList(
        onRefresh: _load,
        children: [
          SettingsCard(
            heading: t.settingsTitle,
            intro: t.settingsIntro,
            children: [
              if (_loading && _apps == null)
                const LoadingView()
              else if (_loadFailed) ...[
                SettingsAlert(t.loadFailed),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: _load,
                    child: Text(CommonMessages.of(context).tryAgain),
                  ),
                ),
              ],
              if (_removeFailed) ...[
                SettingsAlert(t.removeFailed),
                const SizedBox(height: 12),
              ],
              if (!_loading && !_loadFailed && apps.isEmpty)
                EmptyView(
                  icon: Icons.link,
                  text: t.empty,
                  action: Text(t.emptyHint, textAlign: TextAlign.center),
                ),
              for (final app in apps)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _AppLogo(app: app),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    app.name,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  if (app.disabled)
                                    Chip(
                                      label: Text(t.disabled),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                ],
                              ),
                              if (app.description != null)
                                Text(
                                  app.description!,
                                  style: theme.textTheme.bodySmall,
                                ),
                              if (_scopeLabels(app.scopes, t).isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  t.accessHeading,
                                  style: theme.textTheme.labelMedium,
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final l in _scopeLabels(app.scopes, t))
                                      Chip(
                                        label: Text(l),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                  ],
                                ),
                              ],
                              if (app.grantedAt != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  t.grantedOn(
                                    DateFormat.yMMMd(
                                      tag,
                                    ).format(app.grantedAt!),
                                  ),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton(
                          onPressed: _removing != null
                              ? null
                              : () => _remove(app),
                          child: Text(
                            _removing == app.slug ? t.removing : t.remove,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppLogo extends StatelessWidget {
  const _AppLogo({required this.app});

  final ConnectedAppConsent app;

  @override
  Widget build(BuildContext context) {
    final logo = app.logoUrl;
    if (logo == null || logo.isEmpty) {
      return CircleAvatar(
        radius: 24,
        child: Text(app.name.isEmpty ? '?' : app.name[0].toUpperCase()),
      );
    }
    return ClipOval(
      child: NetImage(logo, width: 48, height: 48, semanticLabel: app.name),
    );
  }
}

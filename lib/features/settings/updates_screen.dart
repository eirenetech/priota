import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:priota/core/update/update_controller.dart';
import 'package:priota/features/settings/settings_frame.dart';
import 'package:priota/l10n/app/updates.dart';
import 'package:priota/ui/skin_parts.dart';

Future<void> _open(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

/// `/indstillinger/opdateringer` (Priota's own): this version, the switch
/// for the automatic check, "Tjek nu", and the newer version when there is
/// one.
class UpdatesScreen extends StatelessWidget {
  const UpdatesScreen({super.key});

  @override
  Widget build(BuildContext context) => const SettingsScaffold(
    section: SettingsSection.updates,
    body: UpdatesList(),
  );
}

class UpdatesList extends StatelessWidget {
  const UpdatesList({super.key});

  @override
  Widget build(BuildContext context) {
    final t = UpdatesMessages.of(context);
    final updates = UpdateScope.maybeOf(context) ?? UpdateController.none();
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final available = updates.available;
    final android = updates.platform == TargetPlatform.android;

    final status = switch (updates.status) {
      UpdateStatus.checking => t.checking,
      UpdateStatus.upToDate => t.upToDate,
      UpdateStatus.failed => t.failed,
      _ => null,
    };

    return SettingsList(
      children: [
        SettingsCard(
          heading: t.currentVersion(kAppVersion),
          children: [
            if (!updates.supported)
              Text(t.notHere)
            else ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.autoToggle),
                subtitle: Text(t.autoExplain),
                value: updates.enabled,
                onChanged: updates.loaded ? updates.setEnabled : null,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: updates.status == UpdateStatus.checking
                        ? null
                        : updates.check,
                    icon: const Icon(Icons.refresh),
                    label: Text(t.checkNow),
                  ),
                  if (status != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        status,
                        style: TextStyle(
                          color: updates.status == UpdateStatus.failed
                              ? theme.colorScheme.error
                              : muted,
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => _open(kReleasesPage),
                child: Text(t.allReleases),
              ),
            ),
            if (android) Text(t.obtainium, style: TextStyle(color: muted)),
          ],
        ),
        if (available != null)
          SettingsCard(
            heading: t.ready(available.version),
            children: [_ReleaseActions(release: available, android: android)],
          ),
      ],
    );
  }
}

/// "Hent opdateringen" and "Se hvad der er nyt", with how to install.
class _ReleaseActions extends StatelessWidget {
  const _ReleaseActions({required this.release, required this.android});

  final ReleaseInfo release;
  final bool android;

  @override
  Widget build(BuildContext context) {
    final t = UpdatesMessages.of(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          android ? t.androidHint : t.linuxHint,
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () => _open(release.getUrl),
              icon: const Icon(Icons.download),
              label: Text(t.getUpdate),
            ),
            if (release.downloadUrl != null)
              TextButton(
                onPressed: () => _open(release.pageUrl),
                child: Text(t.whatsNew),
              ),
          ],
        ),
      ],
    );
  }
}

/// The card at the top of the feed when a newer Priota is out; "Ikke nu"
/// puts it away until the next version.
class UpdateNudge extends StatelessWidget {
  const UpdateNudge({super.key});

  @override
  Widget build(BuildContext context) {
    final updates = UpdateScope.maybeOf(context);
    final release = updates?.nudge;
    if (updates == null || release == null) return const SizedBox.shrink();
    final t = UpdatesMessages.of(context);
    final theme = Theme.of(context);
    return SkinCard(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      skinMargin: skinListInset(context).copyWith(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 10, right: 12),
                  child: Icon(
                    Icons.system_update_outlined,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.ready(release.version),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(t.youHave(updates.currentVersion)),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: t.notNow,
                  icon: const Icon(Icons.close),
                  onPressed: updates.dismiss,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _ReleaseActions(
                release: release,
                android: updates.platform == TargetPlatform.android,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

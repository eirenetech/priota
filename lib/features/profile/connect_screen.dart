import 'package:material_ui/material_ui.dart';
import 'package:priota/features/settings/panels.dart';

import 'package:priota/core/config.dart';
import 'package:priota/l10n/app/settings.dart';
import 'package:priota/l10n/theta/connect.dart';
import 'package:priota/ui/rich_content.dart' show openLink;

/// `/forbind/{uid}`: the consent step of Theta's OIDC provider (upstream
/// `ConsentClient`). Its interaction lives in the browser that started it
/// (`/oidc/interaction/{uid}` reads that browser's cookies, not this app's
/// bearer session), so the app hands it to the browser.
class ConnectScreen extends StatelessWidget {
  const ConnectScreen({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    final t = ConnectMessages.of(context);
    final ta = SettingsAppMessages.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: PanelCard(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.link, size: 40),
                  const SizedBox(height: 12),
                  Text(ta.connectInBrowserIntro, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => openLink(
                      '$kThetaUrl/forbind/${Uri.encodeComponent(uid)}',
                    ),
                    icon: const Icon(Icons.open_in_new),
                    label: Text(ta.connectOpenInBrowser),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

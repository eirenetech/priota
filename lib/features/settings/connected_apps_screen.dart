import 'package:flutter/material.dart';

import 'package:priota/features/settings/settings_frame.dart';

class ConnectedAppsScreen extends StatelessWidget {
  const ConnectedAppsScreen({super.key});

  @override
  Widget build(BuildContext context) => const SettingsScaffold(
    section: SettingsSection.connectedApps,
    body: SizedBox.shrink(),
  );
}

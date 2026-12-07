import 'package:flutter/material.dart';

import 'package:priota/features/settings/settings_frame.dart';

class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) => const SettingsScaffold(
    section: SettingsSection.appearance,
    body: SizedBox.shrink(),
  );
}

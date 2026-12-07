import 'package:flutter/material.dart';

import 'package:priota/features/settings/settings_frame.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) => const SettingsScaffold(
    section: SettingsSection.privacy,
    body: SizedBox.shrink(),
  );
}

import 'package:flutter/material.dart';

import 'package:priota/features/settings/settings_frame.dart';

class EmailPreferencesScreen extends StatelessWidget {
  const EmailPreferencesScreen({super.key, required this.token});

  final String token;

  @override
  Widget build(BuildContext context) => const SettingsScaffold(
    section: SettingsSection.account,
    body: SizedBox.shrink(),
  );
}

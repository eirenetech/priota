import 'package:flutter/material.dart';

import 'package:priota/features/settings/settings_frame.dart';

class VerificationSettingsScreen extends StatelessWidget {
  const VerificationSettingsScreen({super.key, this.query = const {}});

  final Map<String, String> query;

  @override
  Widget build(BuildContext context) => const SettingsScaffold(
    section: SettingsSection.verification,
    body: SizedBox.shrink(),
  );
}

import 'package:flutter/material.dart';

import 'package:priota/features/settings/settings_frame.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => const SettingsScaffold(
    section: SettingsSection.notifications,
    body: SizedBox.shrink(),
  );
}

import 'package:flutter/material.dart';

import 'package:priota/features/settings/settings_frame.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) => const SettingsScaffold(
    section: SettingsSection.account,
    body: SizedBox.shrink(),
  );
}

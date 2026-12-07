import 'package:flutter/material.dart';

import 'package:priota/features/settings/settings_frame.dart';

class ExperimentalScreen extends StatelessWidget {
  const ExperimentalScreen({super.key});

  @override
  Widget build(BuildContext context) => const SettingsScaffold(
    section: SettingsSection.experimental,
    body: SizedBox.shrink(),
  );
}

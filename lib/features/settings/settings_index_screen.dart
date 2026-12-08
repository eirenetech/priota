import 'package:material_ui/material_ui.dart';

import 'package:priota/features/settings/account_screen.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/features/settings/settings_frame.dart';
import 'package:priota/l10n/theta/c_settings_sidebar.dart';

/// `/indstillinger`. On the web it opens Konto, with the menu beside it; a
/// wide window here does the same. A narrow one shows the menu on its own
/// (upstream `SettingsMobileNav`), each page pushed from it.
class SettingsIndexScreen extends StatelessWidget {
  const SettingsIndexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = CSettingsSidebarMessages.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= kSettingsMenuBreakpoint) {
          return const AccountScreen();
        }
        return Scaffold(
          appBar: AppBar(title: barTitle(context, Text(m.settings))),
          body: const SettingsMenu(),
        );
      },
    );
  }
}

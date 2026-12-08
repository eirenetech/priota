import 'package:go_router/go_router.dart';

import 'package:priota/features/settings/settings_frame.dart';
import 'package:priota/modules/modules_screen.dart';

/// The modules' pages. lib/app/router.dart includes this list.
final List<RouteBase> modulesRoutes = [
  GoRoute(
    path: '/indstillinger/moduler',
    // In the settings frame, with the settings menu beside it.
    builder: (c, s) => const SettingsScaffold(
      section: SettingsSection.modules,
      body: ModulesList(),
    ),
  ),
];

import 'package:go_router/go_router.dart';

import 'package:priota/modules/modules_screen.dart';

/// The modules' pages. lib/app/router.dart includes this list.
final List<RouteBase> modulesRoutes = [
  GoRoute(
    path: '/indstillinger/moduler',
    builder: (c, s) => const ModulesScreen(),
  ),
];

import 'package:go_router/go_router.dart';

import 'package:priota/features/reports/decision_screen.dart';
import 'package:priota/features/reports/feedback_screen.dart';
import 'package:priota/features/reports/report_screen.dart';

/// The `reports` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `reports` area; lib/app/router.dart includes this list.
final List<RouteBase> reportsRoutes = [
  GoRoute(
    path: '/anmeld',
    builder: (c, s) => ReportScreen(query: s.uri.queryParameters),
  ),
  GoRoute(
    path: '/afgoerelser/:id',
    builder: (c, s) => DecisionScreen(id: s.pathParameters['id']!),
  ),
  GoRoute(path: '/feedback', builder: (c, s) => const FeedbackScreen()),
];

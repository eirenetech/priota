import 'package:go_router/go_router.dart';

import 'package:priota/features/group_admin/bot_screen.dart';
import 'package:priota/features/group_admin/broadcast_screen.dart';
import 'package:priota/features/group_admin/group_chat_screen.dart';
import 'package:priota/features/group_admin/invitations_screen.dart';
import 'package:priota/features/group_admin/members_screen.dart';
import 'package:priota/features/group_admin/messenger_screen.dart';
import 'package:priota/features/group_admin/moderation_screen.dart';
import 'package:priota/features/group_admin/overview_screen.dart';
import 'package:priota/features/group_admin/requests_screen.dart';
import 'package:priota/features/group_admin/settings_screen.dart';
import 'package:priota/features/group_admin/spam_screen.dart';
import 'package:priota/features/group_admin/stats_screen.dart';
import 'package:priota/features/group_admin/subgroups_screen.dart';
import 'package:priota/features/group_admin/tabs_screen.dart';

String _slug(GoRouterState s) => s.pathParameters['slug']!;

/// The `group_admin` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `group_admin` area; lib/app/router.dart includes this list.
/// Every page loads the group from the slug, so a link alone opens it.
final List<RouteBase> groupAdminRoutes = [
  GoRoute(
    path: '/grupper/:slug/admin',
    builder: (c, s) => AdminOverviewScreen(slug: _slug(s)),
  ),
  GoRoute(
    path: '/grupper/:slug/admin/anmodninger',
    builder: (c, s) => RequestsScreen(slug: _slug(s)),
  ),
  GoRoute(
    path: '/grupper/:slug/admin/bot',
    builder: (c, s) => BotScreen(slug: _slug(s)),
  ),
  GoRoute(
    path: '/grupper/:slug/admin/faner',
    builder: (c, s) => TabsScreen(slug: _slug(s)),
  ),
  GoRoute(
    path: '/grupper/:slug/admin/gruppechat',
    builder: (c, s) => GroupChatScreen(slug: _slug(s)),
  ),
  GoRoute(
    path: '/grupper/:slug/admin/indstillinger',
    builder: (c, s) => SettingsScreen(slug: _slug(s)),
  ),
  GoRoute(
    path: '/grupper/:slug/admin/invitationer',
    builder: (c, s) => InvitationsScreen(slug: _slug(s)),
  ),
  GoRoute(
    path: '/grupper/:slug/admin/massepost',
    builder: (c, s) => BroadcastScreen(slug: _slug(s)),
  ),
  GoRoute(
    path: '/grupper/:slug/admin/medlemmer',
    builder: (c, s) =>
        MembersScreen(slug: _slug(s), search: s.uri.queryParameters['search']),
  ),
  GoRoute(
    path: '/grupper/:slug/admin/messenger',
    builder: (c, s) => MessengerScreen(slug: _slug(s)),
  ),
  GoRoute(
    path: '/grupper/:slug/admin/moderering',
    builder: (c, s) =>
        ModerationScreen(slug: _slug(s), tab: s.uri.queryParameters['fane']),
  ),
  GoRoute(
    path: '/grupper/:slug/admin/spam',
    builder: (c, s) => SpamScreen(slug: _slug(s)),
  ),
  GoRoute(
    path: '/grupper/:slug/admin/statistik',
    builder: (c, s) => StatsScreen(slug: _slug(s)),
  ),
  GoRoute(
    path: '/grupper/:slug/admin/undergrupper',
    builder: (c, s) => SubGroupsScreen(slug: _slug(s)),
  ),
];

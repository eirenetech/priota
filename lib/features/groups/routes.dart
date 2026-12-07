import 'package:go_router/go_router.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/features/groups/group_about_screen.dart';
import 'package:priota/features/groups/group_create_screen.dart';
import 'package:priota/features/groups/group_documents_screen.dart';
import 'package:priota/features/groups/group_emojis_screen.dart';
import 'package:priota/features/groups/group_events_screen.dart';
import 'package:priota/features/groups/group_invite_screen.dart';
import 'package:priota/features/groups/group_media_screen.dart';
import 'package:priota/features/groups/group_members_screen.dart';
import 'package:priota/features/groups/group_screen.dart';
import 'package:priota/features/groups/group_subgroups_screen.dart';
import 'package:priota/features/groups/map_pages.dart';
import 'package:priota/features/groups/my_groups_screen.dart';

String _slug(GoRouterState s) => s.pathParameters['slug']!;
Group? _initial(GoRouterState s) => s.extra is Group ? s.extra as Group : null;

/// The `groups` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `groups` area; lib/app/router.dart includes this list.
/// (`/grupper` itself is the shell's tab: `GroupsScreen`.)
final List<RouteBase> groupsRoutes = [
  // Fixed segments BEFORE '/grupper/:slug'.
  GoRoute(
    path: '/grupper/mine',
    builder: (context, state) => const MyGroupsScreen(),
  ),
  GoRoute(
    path: '/grupper/opret',
    builder: (context, state) =>
        GroupCreateScreen(query: state.uri.queryParameters),
  ),
  GoRoute(
    path: '/grupper/:slug',
    builder: (context, state) =>
        GroupScreen(groupRef: _slug(state), initial: _initial(state)),
  ),
  GoRoute(
    path: '/grupper/:slug/om',
    builder: (context, state) =>
        GroupAboutScreen(slug: _slug(state), initial: _initial(state)),
  ),
  GoRoute(
    path: '/grupper/:slug/medlemmer',
    builder: (context, state) =>
        GroupMembersScreen(slug: _slug(state), initial: _initial(state)),
  ),
  GoRoute(
    path: '/grupper/:slug/medier',
    builder: (context, state) =>
        GroupMediaScreen(slug: _slug(state), initial: _initial(state)),
  ),
  GoRoute(
    path: '/grupper/:slug/dokumenter',
    builder: (context, state) =>
        GroupDocumentsScreen(slug: _slug(state), initial: _initial(state)),
  ),
  GoRoute(
    path: '/grupper/:slug/dokumenter/:id',
    builder: (context, state) => GroupDocumentScreen(
      slug: _slug(state),
      documentId: int.tryParse(state.pathParameters['id']!) ?? 0,
    ),
  ),
  GoRoute(
    path: '/grupper/:slug/undergrupper',
    builder: (context, state) =>
        GroupSubgroupsScreen(slug: _slug(state), initial: _initial(state)),
  ),
  GoRoute(
    path: '/grupper/:slug/emojis',
    builder: (context, state) =>
        GroupEmojisScreen(slug: _slug(state), initial: _initial(state)),
  ),
  GoRoute(
    path: '/grupper/:slug/inviter',
    builder: (context, state) => GroupInviteScreen(slug: _slug(state)),
  ),
  GoRoute(
    path: '/grupper/:slug/begivenheder',
    builder: (context, state) =>
        GroupEventsScreen(slug: _slug(state), initial: _initial(state)),
  ),
  GoRoute(
    path: '/kort/naal',
    builder: (context, state) =>
        PinPickerScreen(query: state.uri.queryParameters),
  ),
  GoRoute(
    path: '/kort/punkt',
    builder: (context, state) =>
        MapPointScreen(query: state.uri.queryParameters),
  ),
];

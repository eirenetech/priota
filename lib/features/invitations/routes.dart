import 'package:go_router/go_router.dart';

import 'package:priota/features/invitations/invite_screens.dart';
import 'package:priota/features/invitations/inviter_screens.dart';
import 'package:priota/features/invitations/personal_invite_screens.dart';

/// The `invitations` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `invitations` area; lib/app/router.dart includes this list.
///
/// `/invitationer/…` is public (a guest sees the preview and signs in or up
/// from it); `/inviter` is a member's own.
final List<RouteBase> invitationsRoutes = [
  // The fixed kinds before the personal invitation's bare token.
  GoRoute(
    path: '/invitationer/link/:token',
    builder: (context, state) =>
        InviteLinkScreen(token: state.pathParameters['token']!),
  ),
  GoRoute(
    path: '/invitationer/personlig/:token',
    builder: (context, state) =>
        PersonalInviteScreen(token: state.pathParameters['token']!),
  ),
  GoRoute(
    path: '/invitationer/messenger/:token',
    builder: (context, state) =>
        MessengerClaimScreen(token: state.pathParameters['token']!),
  ),
  GoRoute(
    path: '/invitationer/samtale/:token',
    builder: (context, state) =>
        ConversationInviteScreen(token: state.pathParameters['token']!),
  ),
  GoRoute(
    path: '/invitationer/:token',
    builder: (context, state) =>
        InviteScreen(token: state.pathParameters['token']!),
  ),
  GoRoute(
    path: '/inviter/nyt-link',
    builder: (context, state) => NewInviteLinkScreen(
      groupIds: (state.uri.queryParameters['grupper'] ?? '')
          .split(',')
          .where((id) => RegExp(r'^\d+$').hasMatch(id))
          .map(int.parse)
          .toList(),
    ),
  ),
  GoRoute(path: '/inviter', builder: (context, state) => const InviterScreen()),
];

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/home_shell.dart';
import 'package:priota/app/nav.dart' show homeTabPaths;
import 'package:priota/app/shell_back.dart';
import 'package:priota/app/studio/studio_shell.dart' show StudioPageFrame;
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/auth/routes.dart';
import 'package:priota/features/auth/session.dart' show safeRedirect;
import 'package:priota/features/events/routes.dart';
import 'package:priota/features/feed/feed_screen.dart';
import 'package:priota/features/feed/routes.dart';
import 'package:priota/features/group_admin/routes.dart';
import 'package:priota/features/groups/groups_screen.dart';
import 'package:priota/features/groups/routes.dart';
import 'package:priota/features/info/routes.dart';
import 'package:priota/features/invitations/routes.dart';
import 'package:priota/features/messages/conversations_screen.dart';
import 'package:priota/features/messages/routes.dart';
import 'package:priota/features/notifications/notifications_screen.dart';
import 'package:priota/features/notifications/routes.dart';
import 'package:priota/features/onboarding/routes.dart';
import 'package:priota/features/posts/routes.dart';
import 'package:priota/features/profile/routes.dart';
import 'package:priota/features/reports/routes.dart';
import 'package:priota/features/search/routes.dart';
import 'package:priota/features/settings/routes.dart';
import 'package:priota/modules/routes.dart';
import 'package:priota/theme/skin.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

bool isPublicPath(String path) => publicPathPrefixes.any(
  (p) =>
      path == p ||
      path.startsWith(p.endsWith('/') ? p : '$p/') ||
      path.startsWith(p),
);

/// The app's routes are the web's paths, so a Theta link (a notification's
/// `href`, a link in a post) opens the same page here: lib/app/links.dart.
///
/// The four tabs are the shell's branches; every other page is a top-level
/// route pushed over the tabs, defined in its area's `routes.dart`.
GoRouter buildRouter(AuthController auth) {
  final notificationReloads = ValueNotifier(0);

  void onTabSelected(int index) {
    if (homeTabPaths[index] == '/notifikationer') {
      notificationReloads.value++;
    }
  }

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/feed',
    refreshListenable: auth,
    redirect: (context, state) {
      final loggedIn = auth.status == AuthStatus.loggedIn;
      final path = state.uri.path;
      if (!loggedIn) {
        if (isPublicPath(path)) return null;
        return Uri(
          path: '/login',
          queryParameters: path == '/' || path == '/feed'
              ? null
              : {'next': state.uri.toString()},
        ).toString();
      }
      if (path == '/' || path == '/login' || path == '/login/log-ind') {
        final q = state.uri.queryParameters;
        return safeRedirect(q['next'] ?? q['redirect']);
      }
      return null;
    },
    routes: [
      // The web's front page: signed in it is the feed.
      GoRoute(path: '/', redirect: (context, state) => '/feed'),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            HomeShell(shell: shell, onTabSelected: onTabSelected),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/feed', builder: (c, s) => const FeedScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/grupper',
                builder: (c, s) => const GroupsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/beskeder',
                builder: (c, s) => const ConversationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notifikationer',
                builder: (c, s) => ValueListenableBuilder<int>(
                  valueListenable: notificationReloads,
                  builder: (context, request, child) =>
                      NotificationsScreen(reloadRequest: request),
                ),
              ),
            ],
          ),
        ],
      ),
      // Detail pages are pushed over the tabs and keep the desktop navigation.
      ShellRoute(
        observers: [ShellBackObserver()],
        builder: (context, state, child) {
          if (AppScope.of(context).status != AuthStatus.loggedIn) return child;
          void select(int index) {
            context.go(homeTabPaths[index]);
            onTabSelected(index);
          }

          return context.skin.isClassic
              ? ClassicDetailFrame(onSelect: select, child: child)
              : StudioPageFrame(onSelect: select, child: child);
        },
        routes: [
          ...authRoutes,
          ...onboardingRoutes,
          ...invitationsRoutes,
          ...feedRoutes,
          ...postsRoutes,
          // Group admin before groups: '/grupper/:slug/admin/…' is more specific.
          ...groupAdminRoutes,
          ...groupsRoutes,
          ...messagesRoutes,
          ...eventsRoutes,
          ...notificationsRoutes,
          ...settingsRoutes,
          ...modulesRoutes,
          ...profileRoutes,
          ...searchRoutes,
          ...reportsRoutes,
          ...infoRoutes,
        ],
      ),
    ],
  );
}

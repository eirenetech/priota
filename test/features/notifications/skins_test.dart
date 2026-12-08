// Notifications in the studio skins: the page heading, rows as panels, at
// phone and desktop widths, without exceptions or overflow.

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:priota/features/notifications/notifications_screen.dart';
import 'package:priota/theme/skin_widgets.dart';

import '../settings/harness.dart';

Map<String, dynamic> _notification(int id, {bool isRead = false}) => {
  'id': id,
  'notificationType': 'post_replied',
  'isRead': isRead,
  'createdAt': DateTime.now()
      .subtract(const Duration(minutes: 5))
      .toUtc()
      .toIso8601String(),
  'text': 'Anna Andersen kommenterede dit opslag i Naboerne',
  'href': '/opslag/42',
  'template': {'key': 'post_replied', 'params': {}},
  'actor': userJson(2, 'Anna Andersen'),
  'otherActors': [],
  'uniqueActorCount': 1,
  'groupedIds': [id],
  'notificationCount': 1,
  'unreadCount': isRead ? 0 : 1,
  'excerpt': 'Hej alle sammen, vi ses på søndag ved skovkanten',
  'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
  'groupCoverImageUrl': null,
  'postId': 42,
  'commentId': null,
  'can': {'markRead': true, 'delete': true, 'muteOptions': true},
  'reactionEmojis': [],
};

void main() {
  setUpHarness();

  for (final skin in [Skins.futuristic, Skins.cartoon, Skins.classic]) {
    for (final width in [400.0, 1280.0]) {
      testWidgets('${skin.id} at $width', (tester) async {
        final theta = FakeTheta(
          (req, path) => path == '/notifications'
              ? ok([
                  _notification(1),
                  _notification(2, isRead: true),
                ], page: pageInfo())
              : null,
        );
        await pumpRoutes(
          tester,
          theta,
          routes: [
            GoRoute(
              path: '/notifikationer',
              builder: (c, s) => const NotificationsScreen(),
            ),
          ],
          location: '/notifikationer',
          size: Size(width, 900),
          skin: skin,
        );
        expect(
          find.textContaining('kommenterede dit opslag'),
          findsNWidgets(2),
        );
        if (skin.isClassic) {
          expect(find.byType(SkinPanel), findsNothing);
          expect(find.byType(AppBar), findsOneWidget);
        } else {
          expect(find.byType(SkinPageHeading), findsOneWidget);
          expect(find.byType(SkinPanel), findsNWidgets(2));
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}

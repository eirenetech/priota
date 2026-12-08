// Profile, search and an info page in the studio skins: the page heading,
// panels, no exceptions or overflow at 400 and 1280 px.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:priota/features/info/routes.dart';
import 'package:priota/features/profile/routes.dart';
import 'package:priota/features/search/routes.dart';
import 'package:priota/theme/skin_widgets.dart';

import '../info/info_test.dart' show metaTheta;
import '../profile/profile_test.dart' show messagingJson, profileJson;
import '../search/search_test.dart'
    show commentHit, eventHit, groupHit, postHit, userHit;
import 'harness.dart';

void main() {
  setUpHarness();

  for (final skin in [Skins.futuristic, Skins.cartoon]) {
    for (final width in [400.0, 1280.0]) {
      final size = Size(width, 900);

      testWidgets('${skin.id} at $width: a profile', (tester) async {
        final theta = FakeTheta((req, path) {
          if (path == '/users/2') return ok(profileJson(2));
          if (path == '/users/2/messaging') {
            return ok(messagingJson(conversationId: 9));
          }
          return null;
        });
        await pumpRoutes(
          tester,
          theta,
          routes: profileRoutes,
          location: '/profil/2',
          size: size,
          skin: skin,
        );
        expect(find.text('Anna Andersen'), findsWidgets);
        expect(find.byType(SkinPanel), findsWidgets);
        expect(tester.takeException(), isNull);
      });

      testWidgets('${skin.id} at $width: search hits as panels', (
        tester,
      ) async {
        final theta = FakeTheta(
          (req, path) => path == '/search'
              ? ok([postHit, groupHit, eventHit, userHit, commentHit])
              : null,
        );
        await pumpRoutes(
          tester,
          theta,
          routes: searchRoutes,
          location: '/soeg?q=mad',
          size: size,
          skin: skin,
        );
        expect(find.byType(SkinPageHeading), findsOneWidget);
        expect(find.byType(SkinPanel), findsNWidgets(5));
        expect(tester.takeException(), isNull);
      });

      testWidgets('${skin.id} at $width: /om', (tester) async {
        await pumpRoutes(
          tester,
          metaTheta(),
          routes: infoRoutes,
          location: '/om',
          signedIn: false,
          size: size,
          skin: skin,
        );
        expect(find.byType(SkinPageHeading), findsOneWidget);
        expect(find.byType(SkinPanel), findsWidgets);
        expect(tester.takeException(), isNull);
      });
    }
  }
}

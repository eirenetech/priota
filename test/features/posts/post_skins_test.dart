// A post's page in the studio skins and Klassisk at a phone's and a
// desktop's width: the post and its comments on panels, the comment box on
// a panel, reaction chips in the skin.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:priota/features/posts/composer/comment_composer.dart';
import 'package:priota/features/posts/post_screen.dart';
import 'package:priota/features/posts/widgets/comment_thread.dart';
import 'package:priota/features/posts/widgets/post_view.dart';
import 'package:priota/theme/skin_widgets.dart';

import '../../ui/skin_harness.dart';
import '../groups/helpers.dart' show settle;
import 'posts_fixtures.dart';

FakeTheta theta() => FakeTheta({
  'GET /posts/42': (_) => jsonResponse(
    envelope({
      ...postJson(42, polls: [pollJson()]),
      'reactions': {
        'counts': [
          {'emoji': '👍', 'count': 3, 'mine': true},
          {'emoji': '🎉', 'count': 1, 'mine': false},
        ],
      },
    }),
  ),
  'GET /groups/naboer': (_) => jsonResponse(envelope(groupJson())),
  'GET /posts/42/comments': (_) => jsonResponse(
    envelope([
      commentJson(100, replyCount: 1),
      commentJson(102, text: 'En anden kommentar'),
    ], page: page0),
  ),
  'POST /posts/read': (_) => jsonResponse(envelope({'marked': 1})),
  'POST /notifications/read': (_) => jsonResponse(envelope({'count': 0})),
});

void main() {
  setUpAll(() async => initializeDateFormatting('da'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final skin in testedSkins) {
    for (final size in testedSizes) {
      testWidgets('post page renders in ${skinCase(skin, size)}', (
        tester,
      ) async {
        await pumpSkinned(
          tester,
          const PostScreen(postId: 42, slug: 'naboer'),
          skin: skin,
          size: size,
          client: theta().client,
        );
        await settle(tester);
        expect(tester.takeException(), isNull);
        expect(find.byType(PostView), findsOneWidget);
        expect(find.text('Fællesspisning fredag'), findsOneWidget);
        expect(find.byType(CommentComposer), findsOneWidget);
        final panelAround = find.ancestor(
          of: find.byType(PostView),
          matching: find.byType(SkinPanel),
        );
        final composerPanel = find.ancestor(
          of: find.byType(CommentComposer),
          matching: find.byType(SkinPanel),
        );
        if (skin.isClassic) {
          expect(panelAround, findsNothing);
          expect(composerPanel, findsNothing);
        } else {
          expect(panelAround, findsOneWidget);
          expect(composerPanel, findsOneWidget);
        }
        // The comments follow (on their own panel in the skins).
        await tester.drag(find.byType(ListView).first, const Offset(0, -600));
        await settle(tester);
        expect(tester.takeException(), isNull);
        expect(find.text('En kommentar'), findsOneWidget);
        expect(
          find.ancestor(
            of: find.byType(CommentThread),
            matching: find.byType(SkinPanel),
          ),
          skin.isClassic ? findsNothing : findsOneWidget,
        );
      });
    }
  }
}

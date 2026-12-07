import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:priota/l10n/theta/c_comments.dart';
import 'package:priota/l10n/theta/c_post.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'posts_fixtures.dart';

Map<String, Handler> _routes({
  Map<String, dynamic>? post,
  List<Map<String, dynamic>>? comments,
}) => {
  'GET /posts/42': (_) =>
      jsonResponse(envelope(post ?? postJson(42, polls: [pollJson()]))),
  'GET /groups/naboer': (_) => jsonResponse(envelope(groupJson())),
  'GET /posts/42/comments': (_) => jsonResponse(
    envelope(comments ?? [commentJson(100, replyCount: 1)], page: page0),
  ),
  'GET /posts/100/comments': (_) => jsonResponse(
    envelope([
      commentJson(101, parentId: 100, depth: 1, text: 'Et svar'),
    ], page: page0),
  ),
  'POST /posts/read': (_) => jsonResponse(envelope({'marked': 1})),
  'POST /notifications/read': (_) => jsonResponse(envelope({'count': 0})),
};

void main() {
  setUpAll(() async {
    await initializeDateFormatting('da');
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<FakeTheta> open(
    WidgetTester tester, {
    Map<String, Handler> extra = const {},
    String location = '/grupper/naboer/opslag/42',
    Map<String, dynamic>? post,
  }) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fake = FakeTheta({..._routes(post: post), ...extra});
    await tester.pumpWidget(postsApp(signedIn(fake), location));
    await tester.pumpAndSettle();
    return fake;
  }

  testWidgets('shows the post, its poll and its comments; marks it read', (
    tester,
  ) async {
    final fake = await open(tester);
    expect(find.text('Fællesspisning fredag'), findsOneWidget);
    expect(find.text('Hej alle sammen'), findsOneWidget);
    expect(find.text('Hvornår?'), findsOneWidget);
    expect(find.text('En kommentar'), findsOneWidget);
    expect(
      fake
          .calls('GET', '/posts/42/comments')
          .single
          .url
          .queryParameters['depth'],
      '1',
    );
    expect(fake.calls('POST', '/posts/read'), isNotEmpty);
    expect(fake.lastBody('POST', '/notifications/read'), {'postId': 42});

    // Replies load when the branch opens.
    await tester.tap(find.text(CCommentsMessages.da.gapReplies(1)));
    await tester.pumpAndSettle();
    expect(find.text('Et svar'), findsOneWidget);
    expect(fake.calls('GET', '/posts/100/comments'), hasLength(1));
  });

  testWidgets('votes in a poll', (tester) async {
    final fake = await open(
      tester,
      extra: {
        'PUT /posts/42/polls/5/vote': (_) =>
            jsonResponse(envelope(pollJson(myVotes: ['b2']))),
      },
    );
    await tester.tap(find.text('Lørdag'));
    await tester.pumpAndSettle();
    expect(fake.lastBody('PUT', '/posts/42/polls/5/vote'), {
      'optionDigests': ['b2'],
    });
    expect(find.text('50 %'), findsNWidgets(2));
  });

  testWidgets('a double tap on a reaction adds the viewer\'s own', (
    tester,
  ) async {
    final fake = await open(
      tester,
      extra: {
        'PUT /posts/42/reaction': (_) => jsonResponse(
          envelope({
            'postId': 42,
            'reactions': {
              'counts': [
                {'emoji': '👍', 'count': 3, 'url': null, 'mine': true},
              ],
              'mine': '👍',
            },
          }),
        ),
      },
    );
    final chip = find.text('👍').first;
    await tester.tap(chip);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(fake.lastBody('PUT', '/posts/42/reaction'), {'emoji': '👍'});
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('writes a comment', (tester) async {
    final fake = await open(
      tester,
      extra: {
        'POST /posts/42/comments': (_) =>
            jsonResponse(envelope(commentJson(102, text: 'Jeg kommer')), 201),
      },
    );
    await tester.enterText(
      find.widgetWithText(TextField, CPostMessages.da.writeCommentPlaceholder),
      'Jeg kommer',
    );
    await tester.pump();
    await tester.tap(find.byTooltip(CPostMessages.da.sendComment));
    await tester.pumpAndSettle();
    final req = fake.calls('POST', '/posts/42/comments').single;
    expect(req.headers['Idempotency-Key'], isNotEmpty);
    expect(fake.lastBody('POST', '/posts/42/comments'), {
      'bodyMarkdown': 'Jeg kommer',
    });
    expect(find.text('Jeg kommer'), findsOneWidget);
  });

  testWidgets('a reply goes to the comment', (tester) async {
    final fake = await open(
      tester,
      extra: {
        'POST /posts/100/comments': (_) => jsonResponse(
          envelope(commentJson(103, parentId: 100, depth: 1, text: 'Ja')),
          201,
        ),
      },
    );
    await tester.tap(find.text(CCommentsMessages.da.reply));
    await tester.pumpAndSettle();
    // The reply box opens with a mention of the author.
    final box = find.widgetWithText(
      TextField,
      CCommentsMessages.da.writeReplyPlaceholder,
    );
    expect(box, findsOneWidget);
    await tester.enterText(box, '@Bo Berg tak');
    await tester.pump();
    await tester.tap(find.byTooltip(CCommentsMessages.da.sendReply));
    await tester.pumpAndSettle();
    expect(
      fake.lastBody('POST', '/posts/100/comments')['bodyMarkdown'],
      '@[3] tak',
    );
  });

  testWidgets('pin from the "…" menu', (tester) async {
    final fake = await open(
      tester,
      extra: {
        'POST /posts/42/pin': (_) =>
            jsonResponse(envelope({...postJson(42), 'isPinned': true})),
      },
    );
    await tester.tap(
      find.byTooltip(CPostMessages.da.postActions('Anna Andersen')),
    );
    await tester.pumpAndSettle();
    await _tapInSheet(tester, CPostMessages.da.pin);
    await tester.pumpAndSettle();
    expect(fake.calls('POST', '/posts/42/pin'), hasLength(1));
  });

  testWidgets('delete from the "…" menu leaves the page', (tester) async {
    final fake = await open(
      tester,
      extra: {'DELETE /posts/42': (_) => jsonResponse(null, 204)},
    );
    await tester.tap(
      find.byTooltip(CPostMessages.da.postActions('Anna Andersen')),
    );
    await tester.pumpAndSettle();
    await _tapInSheet(tester, CommonMessages.da.delete);
    await tester.pumpAndSettle();
    // The confirmation dialog.
    await tester.tap(
      find.widgetWithText(FilledButton, CommonMessages.da.delete),
    );
    await tester.pumpAndSettle();
    expect(fake.calls('DELETE', '/posts/42'), hasLength(1));
    expect(find.text('group naboer'), findsOneWidget);
  });

  testWidgets('a post that is gone says so', (tester) async {
    await open(
      tester,
      extra: {'GET /posts/42': (_) => errorResponse(404, 'notFound')},
    );
    expect(find.text(GroupsMessages.da.postNotFound), findsOneWidget);
  });

  testWidgets('a bad id is not a post', (tester) async {
    await open(tester, location: '/opslag/7e2');
    expect(find.text(GroupsMessages.da.postNotFound), findsOneWidget);
  });

  testWidgets('a failed load offers to try again', (tester) async {
    await open(
      tester,
      extra: {'GET /posts/42': (_) => errorResponse(500, 'internal')},
    );
    expect(find.text(GroupsMessages.da.postLoadFailedHeading), findsOneWidget);
    expect(find.text(GroupsMessages.da.tryAgain), findsOneWidget);
  });

  testWidgets('no comment box without can.comment', (tester) async {
    await open(tester, post: postJson(42, can: const {'react': true}));
    expect(
      find.widgetWithText(TextField, CPostMessages.da.writeCommentPlaceholder),
      findsNothing,
    );
  });
}

Future<void> _tapInSheet(WidgetTester tester, String label) async {
  final item = find.text(label);
  await tester.scrollUntilVisible(
    item,
    80,
    scrollable: find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.tap(item);
}

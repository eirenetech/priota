import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:priota/l10n/theta/c_composer.dart';
import 'package:priota/l10n/theta/c_mentions.dart';
import 'package:priota/l10n/theta/c_polls.dart';
import 'package:priota/l10n/theta/c_post.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'posts_fixtures.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('da');
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<FakeTheta> open(
    WidgetTester tester,
    String location,
    Map<String, Handler> routes,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fake = FakeTheta(routes);
    await tester.pumpWidget(postsApp(signedIn(fake), location));
    await tester.pumpAndSettle();
    return fake;
  }

  Finder composerField() =>
      find.widgetWithText(TextField, CComposerMessages.da.whatToShare);

  group('/grupper/:slug/skriv', () {
    Map<String, Handler> routes({Map<String, bool>? can}) => {
      'GET /groups/naboer': (_) => jsonResponse(
        envelope(
          groupJson(
            can:
                can ??
                const {
                  'readContent': true,
                  'createPost': true,
                  'moderate': true,
                },
            allowAnonymousPosts: true,
          ),
        ),
      ),
      'GET /users': (_) => jsonResponse(
        envelope([user(3, 'Bo Berg'), user(4, 'Birthe Bak')], page: page0),
      ),
      'POST /groups/naboer/posts': (_) =>
          jsonResponse(envelope(postJson(99)), 201),
      'GET /posts/99': (_) => jsonResponse(envelope(postJson(99))),
      'GET /groups/7/emojis': (_) => jsonResponse(envelope([], page: page0)),
    };

    testWidgets('writes a post with a mention, anonymously, then opens it', (
      tester,
    ) async {
      final fake = await open(tester, '/grupper/naboer/skriv', routes());
      expect(find.text(GroupsMessages.da.writePostTitle), findsOneWidget);

      await tester.enterText(composerField(), 'Hej @bo');
      await tester.pumpAndSettle();
      // The mention list offers the group's people.
      expect(find.text('Bo Berg'), findsOneWidget);
      await tester.tap(find.text('Bo Berg'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(composerField()).controller!.text,
        'Hej @Bo Berg ',
      );

      await tester.tap(find.text(CComposerMessages.da.anonymous));
      await tester.pump();
      await tester.tap(find.text(CComposerMessages.da.publish));
      await tester.pumpAndSettle();

      final req = fake.calls('POST', '/groups/naboer/posts').single;
      expect(req.headers['Idempotency-Key'], isNotEmpty);
      final body = fake.lastBody('POST', '/groups/naboer/posts');
      expect(body['bodyMarkdown'], 'Hej @[3] ');
      expect(body['isAnonymous'], true);
      expect(body['title'], isNull);
      expect(body['attachments'], isEmpty);
      expect(body.containsKey('polls'), isFalse);
      // Lands on the new post.
      expect(fake.calls('GET', '/posts/99'), isNotEmpty);
    });

    testWidgets('@alle for moderators', (tester) async {
      await open(tester, '/grupper/naboer/skriv', routes());
      await tester.enterText(composerField(), '@alle');
      await tester.pumpAndSettle();
      expect(find.text(CMentionsMessages.da.notifyEveryone), findsOneWidget);
    });

    testWidgets('a poll goes into the post', (tester) async {
      final fake = await open(tester, '/grupper/naboer/skriv', routes());
      await tester.tap(find.byTooltip(CComposerMessages.da.poll));
      await tester.pumpAndSettle();
      final p = CPollsMessages.da;
      await tester.enterText(
        find.widgetWithText(TextField, p.questionLabel),
        'Hvornår?',
      );
      await tester.enterText(
        find.widgetWithText(TextField, p.option(1)),
        'Fre',
      );
      await tester.enterText(
        find.widgetWithText(TextField, p.option(2)),
        'Lør',
      );
      await tester.tap(find.text(p.addPoll));
      await tester.pumpAndSettle();
      await tester.tap(find.text(CComposerMessages.da.publish));
      await tester.pumpAndSettle();
      final body = fake.lastBody('POST', '/groups/naboer/posts');
      // An empty body takes the poll's question.
      expect(body['bodyMarkdown'], 'Hvornår?');
      expect(body['polls'], [
        {
          'name': 'Hvornår?',
          'type': 'regular',
          'votersVisible': true,
          'results': 'always',
          'closeAt': null,
          'options': ['Fre', 'Lør'],
        },
      ]);
    });

    testWidgets('the draft survives leaving the page', (tester) async {
      await open(tester, '/grupper/naboer/skriv', routes());
      await tester.enterText(composerField(), 'Halvfærdig tanke');
      await tester.pump(const Duration(seconds: 1));
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString('theta:draft:post:naboer'),
        contains('Halvfærdig'),
      );

      await tester.pumpWidget(const SizedBox());
      await open(tester, '/grupper/naboer/skriv', routes());
      expect(
        tester.widget<TextField>(composerField()).controller!.text,
        'Halvfærdig tanke',
      );
    });

    testWidgets('"Del i en gruppe" starts with the link', (tester) async {
      await open(tester, '/grupper/naboer/skriv?del=/opslag/42', routes());
      expect(
        tester.widget<TextField>(composerField()).controller!.text,
        endsWith('/opslag/42'),
      );
    });

    testWidgets('non-members cannot post', (tester) async {
      await open(
        tester,
        '/grupper/naboer/skriv',
        routes(can: const {'readContent': true, 'createPost': false}),
      );
      expect(find.text(GroupsMessages.da.onlyMembersCanPost), findsOneWidget);
      expect(composerField(), findsNothing);
    });

    testWidgets('closing with text asks first', (tester) async {
      await open(tester, '/grupper/naboer/skriv', routes());
      await tester.enterText(composerField(), 'Noget');
      await tester.pump();
      await tester.tap(find.byTooltip(CommonMessages.da.close));
      await tester.pumpAndSettle();
      expect(find.text(CComposerMessages.da.discardPostTitle), findsOneWidget);
      await tester.tap(find.text(CComposerMessages.da.discard));
      await tester.pumpAndSettle();
      expect(find.text('group naboer'), findsOneWidget);
    });
  });

  group('/grupper/:slug/opslag/:id/rediger', () {
    testWidgets('opens with names for mentions and saves the markdown', (
      tester,
    ) async {
      final fake = await open(tester, '/grupper/naboer/opslag/42/rediger', {
        'GET /posts/42': (_) =>
            jsonResponse(envelope(postJson(42, bodyMarkdown: 'Hej @[3]'))),
        'PATCH /posts/42': (_) => jsonResponse(envelope(postJson(42))),
      });
      expect(find.text(GroupsMessages.da.editPostTitle), findsOneWidget);
      final field = find.widgetWithText(
        TextField,
        CComposerMessages.da.writeYourPost,
      );
      expect(tester.widget<TextField>(field).controller!.text, 'Hej @Bo Berg');
      await tester.enterText(field, 'Hej @Bo Berg og alle');
      await tester.pump();
      await tester.tap(find.text(CommonMessages.da.save));
      await tester.pumpAndSettle();
      expect(fake.lastBody('PATCH', '/posts/42'), {
        'bodyMarkdown': 'Hej @[3] og alle',
        'attachments': [],
      });
    });

    testWidgets('someone else\'s post cannot be edited', (tester) async {
      await open(tester, '/grupper/naboer/opslag/42/rediger', {
        'GET /posts/42': (_) =>
            jsonResponse(envelope(postJson(42, can: const {'react': true}))),
      });
      expect(find.text(GroupsMessages.da.cannotEditPost), findsOneWidget);
    });
  });

  testWidgets('report a post to the moderators', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fake = FakeTheta({
      'GET /posts/42': (_) => jsonResponse(
        envelope(
          postJson(
            42,
            can: const {'react': true, 'comment': true, 'flag': true},
          ),
        ),
      ),
      'GET /groups/naboer': (_) => jsonResponse(envelope(groupJson())),
      'GET /groups/7/rules': (_) => jsonResponse(
        envelope([
          {'id': 8, 'position': 1, 'title': 'Ingen spam', 'body': null},
        ]),
      ),
      'POST /posts/42/flags': (_) => jsonResponse(envelope({'id': 1}), 201),
    });
    await tester.pumpWidget(
      postsApp(signedIn(fake), '/grupper/naboer/opslag/42'),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byTooltip(CPostMessages.da.postActions('Anna Andersen')),
    );
    await tester.pumpAndSettle();
    final report = find.text(CPostMessages.da.report);
    await tester.scrollUntilVisible(
      report,
      80,
      scrollable: find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(report);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, CPostMessages.da.whatIsTheProblem),
      'Reklame',
    );
    await tester.tap(find.text(CPostMessages.da.sendReport));
    await tester.pumpAndSettle();
    expect(fake.lastBody('POST', '/posts/42/flags'), {
      'reason': 'Reklame',
      'ruleId': null,
    });
    expect(
      fake.calls('POST', '/posts/42/flags').single.headers['Idempotency-Key'],
      isNotEmpty,
    );
  });
}

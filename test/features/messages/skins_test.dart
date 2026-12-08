// The inbox and a conversation in the studio skins: two panes from 720 px
// (the address follows the chosen row), one column with pushed
// conversations below, and Klassisk as before.

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/features/messages/conversation_screen.dart';
import 'package:priota/features/messages/conversations_screen.dart';
import 'package:priota/features/messages/routes.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/theme/skin_theme.dart';
import 'package:priota/theme/skin_widgets.dart';

import 'harness.dart';

Json _messages(List<Json> rows) =>
    envelope(rows, page: page(), meta: {'state': 's'});

const _messaging = {
  'canMessage': true,
  'reason': null,
  'conversationId': 5,
  'isRequest': false,
  'leftConversationId': null,
  'firstMessageIsRequest': false,
  'recipientReadOnly': false,
};

FakeTheta _fake() => FakeTheta({
  'GET /conversations': (_) => envelope([
    conversationJson(5, lastMessage: lastMessageJson('Ses i morgen?')),
    conversationJson(
      6,
      others: [user(3, 'Bo Berg')],
      unreadCount: 1,
      lastMessage: lastMessageJson('Tak for i går', author: user(3, 'Bo Berg')),
    ),
    conversationJson(
      7,
      others: [user(4, 'Carl Clausen')],
      isRequest: true,
      lastMessage: lastMessageJson('Hej'),
    ),
  ], page: page()),
  'GET /conversations/5': (_) => envelope(conversationJson(5)),
  'GET /conversations/6': (_) =>
      envelope(conversationJson(6, others: [user(3, 'Bo Berg')])),
  'GET /conversations/5/messages': (_) => _messages([
    messageJson(10, text: 'Kommer du med på søndag?'),
    messageJson(11, text: 'Ja, jeg tager kage med.', isMine: true),
    messageJson(
      12,
      kind: 'system',
      actionCode: 'user_rejoined',
      author: user(2, 'Anna Andersen'),
    ),
  ]),
  'GET /conversations/6/messages': (_) => _messages([
    messageJson(20, text: 'Tak for i går', author: user(3, 'Bo Berg')),
  ]),
  'GET /conversations/7': (_) => envelope(
    conversationJson(7, others: [user(4, 'Carl Clausen')], isRequest: true),
  ),
  'GET /conversations/7/messages': (_) => _messages([
    messageJson(
      30,
      text: 'Må jeg låne din trailer?',
      author: user(4, 'Carl Clausen'),
    ),
  ]),
  'POST /conversations/5/read': (_) => envelope({'unreadCount': 0}),
  'POST /conversations/6/read': (_) => envelope({'unreadCount': 0}),
  'GET /users/2/messaging': (_) => envelope(_messaging),
  'GET /users/3/messaging': (_) => envelope(_messaging),
  'GET /users/2/block': (_) => envelope({'blocked': false}),
  'GET /users/3/block': (_) => envelope({'blocked': false}),
});

Future<GoRouter> _pump(
  WidgetTester tester,
  FakeTheta fake,
  Skin skin,
  String location, {
  required double width,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/beskeder',
        builder: (c, s) =>
            const ConversationsScreen(pollInterval: Duration(hours: 1)),
      ),
      ...messagesRoutes,
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    AppScope(
      auth: authFor(fake),
      child: MaterialApp.router(
        routerConfig: router,
        theme: skinTheme(skin, brightness: Brightness.light),
        darkTheme: skinTheme(skin, brightness: Brightness.dark),
        themeMode: skin.fixedBrightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light,
        locale: const Locale('da'),
        supportedLocales: supportedLocales,
        localizationsDelegates: localizationsDelegates,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  setUpAll(setUpMessagesTests);
  setUp(resetPrefs);

  for (final skin in [Skins.futuristic, Skins.cartoon]) {
    group(skin.id, () {
      testWidgets('1280: inbox and conversation side by side', (tester) async {
        final fake = _fake();
        final router = await _pump(
          tester,
          fake,
          skin,
          '/beskeder',
          width: 1280,
        );
        expect(find.byType(SkinPageHeading), findsOneWidget);
        expect(find.text('Vælg en samtale for at læse den'), findsOneWidget);

        await tester.tap(find.text('Anna Andersen'));
        await tester.pumpAndSettle();
        expect(router.state.uri.toString(), '/beskeder/5');
        // The inbox stays on the left; the thread opens on the right.
        expect(find.text('Bo Berg'), findsOneWidget);
        expect(find.text('Kommer du med på søndag?'), findsOneWidget);
        expect(find.text('Ja, jeg tager kage med.'), findsOneWidget);
        expect(find.textContaining('kom tilbage'), findsOneWidget);
        expect(
          find.byWidgetPredicate((w) => w is ConversationScreen && w.embedded),
          findsOneWidget,
        );

        // Another row replaces the route: the address follows, the inbox
        // stays.
        await tester.tap(find.text('Bo Berg'));
        await tester.pumpAndSettle();
        expect(router.state.uri.toString(), '/beskeder/6');
        expect(find.text('Kommer du med på søndag?'), findsNothing);
        expect(find.text('Tak for i går'), findsWidgets);
        expect(find.byType(ConversationsScreen), findsOneWidget);

        // A request opens on the right too, with its answers.
        await tester.tap(find.text('Carl Clausen'));
        await tester.pumpAndSettle();
        expect(router.state.uri.toString(), '/beskeder/7');
        expect(find.text(DmsMessages.da.accept), findsOneWidget);
        expect(find.text('Må jeg låne din trailer?'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });

      testWidgets('1280: a link to a conversation opens in two panes', (
        tester,
      ) async {
        await _pump(tester, _fake(), skin, '/beskeder/5', width: 1280);
        expect(find.byType(ConversationsScreen), findsOneWidget);
        expect(find.text('Kommer du med på søndag?'), findsOneWidget);
        expect(find.text('Carl Clausen'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });

      testWidgets('740: two narrow panes still lay out', (tester) async {
        await _pump(tester, _fake(), skin, '/beskeder/5', width: 740);
        expect(find.byType(ConversationsScreen), findsOneWidget);
        expect(find.text('Kommer du med på søndag?'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });

      testWidgets('400: one column, the conversation pushed', (tester) async {
        final router = await _pump(
          tester,
          _fake(),
          skin,
          '/beskeder',
          width: 400,
        );
        expect(find.byType(SkinPageHeading), findsOneWidget);
        expect(find.byType(SkinPanel), findsWidgets);
        await tester.tap(find.text('Anna Andersen'));
        await tester.pumpAndSettle();
        expect(router.state.uri.toString(), '/beskeder/5');
        expect(find.byType(ConversationsScreen), findsNothing);
        expect(
          find.byWidgetPredicate((w) => w is ConversationScreen && !w.embedded),
          findsOneWidget,
        );
        expect(find.text('Ja, jeg tager kage med.'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });
    });
  }

  testWidgets('Klassisk at 1280 keeps one column and pushes', (tester) async {
    await _pump(tester, _fake(), Skins.classic, '/beskeder', width: 1280);
    expect(find.byType(SkinPanel), findsNothing);
    await tester.tap(find.text('Anna Andersen'));
    await tester.pumpAndSettle();
    expect(find.byType(ConversationsScreen), findsNothing);
    expect(find.text('Kommer du med på søndag?'), findsOneWidget);
    await unmount(tester);
  });
}

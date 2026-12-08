import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:priota/app/home_shell.dart';
import 'package:priota/app/nav.dart';
import 'package:priota/app/studio/studio_shell.dart';
import 'package:priota/theme/skin_widgets.dart';

import 'studio_harness.dart';

/// A tab with a counter, to see that tabs keep their state, and the app
/// bar's [ProfileButton] as the real tabs have it.
class _Tab extends StatefulWidget {
  const _Tab(this.name);

  final String name;

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.name), actions: const [ProfileButton()]),
    // Not a TextButton: a live skin switch animates a button's text style
    // between themes whose styles differ in `inherit` (requested fix in
    // lib/theme/skin_theme.dart, see docs/dev/status/skins-a.md).
    body: Center(
      child: GestureDetector(
        onTap: () => setState(() => _taps++),
        child: Text('${widget.name} $_taps'),
      ),
    ),
  );
}

GoRouter _router() => GoRouter(
  initialLocation: '/feed',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => HomeShell(shell: shell),
      branches: [
        for (final (path, name) in [
          ('/feed', 'tab-feed'),
          ('/grupper', 'tab-groups'),
          ('/beskeder', 'tab-messages'),
          ('/notifikationer', 'tab-notes'),
        ])
          StatefulShellBranch(
            routes: [GoRoute(path: path, builder: (c, s) => _Tab(name))],
          ),
      ],
    ),
  ],
  errorBuilder: (c, s) => Scaffold(body: Text('pushed:${s.uri}')),
);

void main() {
  setUpStudio();

  for (final skin in [Skins.futuristic, Skins.cartoon]) {
    for (final width in [400.0, 900.0, 1280.0]) {
      testWidgets('${skin.id} at $width px renders without overflow', (
        tester,
      ) async {
        final theta = StudioTheta();
        final router = _router();
        addTearDown(router.dispose);
        await pumpStudioApp(
          tester,
          auth: theta.auth(),
          skins: skinsFor(skin),
          router: router,
          size: Size(width, 800),
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(StudioShell), findsOneWidget);
        expect(find.text('tab-feed 0'), findsOneWidget);
        // The tabs' own search and avatar step aside for the shell's.
        expect(find.byIcon(Icons.search), findsOneWidget);
        expect(find.byType(AccountMenuButton), findsOneWidget);

        if (width < 720) {
          expect(find.byType(NavigationBar), findsOneWidget);
          expect(find.text('Gruppegenveje'), findsNothing);
          // Unread counts on the bottom tabs.
          expect(find.text('2'), findsOneWidget);
          expect(find.text('3'), findsOneWidget);
        } else if (width < 1080) {
          expect(find.byType(NavigationBar), findsNothing);
          expect(find.text('Gruppegenveje'), findsNothing);
          expect(find.byTooltip('Grupper'), findsOneWidget);
          expect(find.textContaining('Søg i grupper'), findsOneWidget);
          expect(theta.calls('/groups'), isEmpty);
        } else {
          expect(find.text('Gruppegenveje'), findsOneWidget);
          expect(find.text('Feed'), findsOneWidget);
          expect(find.text('Notifikationer'), findsOneWidget);
          expect(find.text('Begivenheder'), findsOneWidget);
          // The favourites, not the other group.
          expect(find.text('Byens værksted'), findsOneWidget);
          expect(find.text('Fællesspisning'), findsOneWidget);
          expect(find.text('Friluftsliv Aarhus'), findsNothing);
          expect(find.text('Alle mine grupper'), findsOneWidget);
          final req = theta.calls('/groups').single;
          expect(req.url.queryParameters['member'], 'me');
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('without favourites the first groups are the shortcuts', (
    tester,
  ) async {
    final theta = StudioTheta(
      groups: [for (var i = 1; i <= 7; i++) groupJson(i, 'g$i', 'Gruppe $i')],
    );
    final router = _router();
    addTearDown(router.dispose);
    await pumpStudioApp(
      tester,
      auth: theta.auth(),
      skins: skinsFor(Skins.futuristic),
      router: router,
    );
    expect(find.text('Gruppe 1'), findsOneWidget);
    expect(find.text('Gruppe 5'), findsOneWidget);
    expect(find.text('Gruppe 6'), findsNothing);
    // All of them were on the page: the count is known.
    expect(find.text('7'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('side menu, bell, shortcuts and search navigate', (tester) async {
    final theta = StudioTheta();
    final router = _router();
    addTearDown(router.dispose);
    await pumpStudioApp(
      tester,
      auth: theta.auth(),
      skins: skinsFor(Skins.cartoon),
      router: router,
    );

    // A tab keeps its state while another is shown.
    await tester.tap(find.text('tab-feed 0'));
    await tester.pump();
    await tester.tap(find.text('Grupper'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/grupper');
    expect(find.text('tab-groups 0'), findsOneWidget);
    await tester.tap(find.text('Feed'));
    await tester.pumpAndSettle();
    expect(find.text('tab-feed 1'), findsOneWidget);

    // The bell opens the notifications tab.
    await tester.tap(find.byTooltip('Notifikationer, 3 ulæste'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/notifikationer');

    // A group shortcut opens the group.
    await tester.tap(find.text('Byens værksted'));
    await tester.pumpAndSettle();
    expect(find.text('pushed:/grupper/vaerksted'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Alle mine grupper'));
    await tester.pumpAndSettle();
    expect(find.text('pushed:/grupper/mine'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Begivenheder'));
    await tester.pumpAndSettle();
    expect(find.text('pushed:/begivenheder'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    // The search field opens /soeg.
    await tester.tap(find.textContaining('Søg i grupper'));
    await tester.pumpAndSettle();
    expect(find.text('pushed:/soeg'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    // So do Ctrl+K and ⌘K.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.text('pushed:/soeg'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(find.text('pushed:/soeg'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the avatar opens the account menu with its entries', (
    tester,
  ) async {
    final theta = StudioTheta();
    final router = _router();
    addTearDown(router.dispose);
    await pumpStudioApp(
      tester,
      auth: theta.auth(),
      skins: skinsFor(Skins.futuristic),
      router: router,
    );
    await tester.tap(find.byType(AccountMenuButton));
    await tester.pumpAndSettle();
    expect(find.text('Sofie Holm'), findsOneWidget);
    for (final entry in [
      'Profil',
      'Indstillinger',
      'Udseende',
      'Giv feedback',
      'Om Theta',
      'Log ud',
    ]) {
      expect(find.text(entry), findsOneWidget, reason: entry);
    }
    await tester.tap(find.text('Udseende'));
    await tester.pumpAndSettle();
    expect(find.text('pushed:/indstillinger/udseende'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Klassisk keeps the old shell; a skin switch keeps the tabs', (
    tester,
  ) async {
    final theta = StudioTheta();
    final router = _router();
    addTearDown(router.dispose);
    final skins = skinsFor(Skins.classic);
    await pumpStudioApp(
      tester,
      auth: theta.auth(),
      skins: skins,
      router: router,
    );
    expect(find.byType(StudioShell), findsNothing);
    expect(find.byType(NavigationRail), findsOneWidget);
    // Each tab has its own search and avatar.
    expect(find.byType(ProfileButton), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(theta.calls('/groups'), isEmpty);

    // Ctrl+K opens search in Klassisk too.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.text('pushed:/soeg'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.textContaining('pushed:'), findsNothing);

    // Begivenheder waits under the rail's tabs.
    await tester.tap(find.text('Begivenheder'));
    await tester.pumpAndSettle();
    expect(find.text('pushed:/begivenheder'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    // The account menu is the bottom sheet, with Udseende as in the skins.
    await tester.tap(find.byType(AccountMenuButton));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Udseende'), findsOneWidget);
    expect(find.text('Log ud'), findsOneWidget);
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('tab-feed 0'));
    await tester.pump();

    // Live switch: the studio shell, with the same tab state.
    await skins.select(Skins.futuristic);
    await tester.pumpAndSettle();
    expect(find.byType(StudioShell), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('tab-feed 1'), findsOneWidget);

    await skins.select(Skins.classic);
    await tester.pumpAndSettle();
    expect(find.byType(StudioShell), findsNothing);
    expect(find.text('tab-feed 1'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final width in [900.0, 1280.0]) {
    testWidgets('Klassisk\'s rail at $width px has Begivenheder', (
      tester,
    ) async {
      final theta = StudioTheta();
      final router = _router();
      addTearDown(router.dispose);
      await pumpStudioApp(
        tester,
        auth: theta.auth(),
        skins: skinsFor(Skins.classic),
        router: router,
        size: Size(width, 800),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('Begivenheder'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('high contrast: solid bars, still no overflow', (tester) async {
    final theta = StudioTheta();
    final router = _router();
    addTearDown(router.dispose);
    await pumpStudioApp(
      tester,
      auth: theta.auth(),
      skins: skinsFor(Skins.futuristic),
      router: router,
      highContrast: true,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(GlassSurface), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}

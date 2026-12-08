// The shared skin pieces of lib/ui/: PagedListView's opt-in panels, list
// items, cards, the photo frame and the paper avatar. Klassisk must render
// exactly what it did.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/theme/skin_theme.dart';
import 'package:priota/theme/skin_widgets.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/paged_list.dart';
import 'package:priota/ui/skin_parts.dart';

Widget app(Skin skin, Widget child, {Size size = const Size(800, 900)}) =>
    MaterialApp(
      theme: skinTheme(skin, brightness: Brightness.light),
      darkTheme: skinTheme(skin, brightness: Brightness.dark),
      themeMode: skin.fixedBrightness == Brightness.dark
          ? ThemeMode.dark
          : ThemeMode.light,
      supportedLocales: supportedLocales,
      localizationsDelegates: localizationsDelegates,
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: Scaffold(body: skin.isClassic ? child : SkinDesk(child: child)),
      ),
    );

Future<Paged<String>> threeItems(String? _) async => Paged(['Et', 'To', 'Tre']);

void main() {
  group('PagedListView.skinPanels', () {
    for (final skin in [Skins.classic, Skins.futuristic, Skins.cartoon]) {
      testWidgets('${skin.id}: default keeps the dividers', (tester) async {
        await tester.pumpWidget(
          app(
            skin,
            PagedListView<String>(
              load: threeItems,
              itemBuilder: (_, s, _) => ListTile(title: Text(s)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(Divider), findsNWidgets(2));
        expect(find.byType(SkinPanel), findsNothing);
      });

      testWidgets('${skin.id}: skinPanels', (tester) async {
        await tester.pumpWidget(
          app(
            skin,
            PagedListView<String>(
              load: threeItems,
              skinPanels: true,
              itemBuilder: (_, s, _) => ListTile(title: Text(s)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (skin.isClassic) {
          // Klassisk: exactly as without the flag.
          expect(find.byType(Divider), findsNWidgets(2));
          expect(find.byType(SkinPanel), findsNothing);
        } else {
          expect(find.byType(Divider), findsNothing);
          expect(find.byType(SkinPanel), findsNWidgets(3));
        }
      });
    }
  });

  testWidgets('SkinListItem: divider in Klassisk, panel in skins', (
    tester,
  ) async {
    const item = SkinListItem(child: Text('Rækken'));
    await tester.pumpWidget(app(Skins.classic, const Column(children: [item])));
    await tester.pumpAndSettle();
    expect(find.byType(Divider), findsOneWidget);
    expect(find.byType(SkinPanel), findsNothing);
    await tester.pumpWidget(app(Skins.cartoon, const Column(children: [item])));
    await tester.pumpAndSettle();
    expect(find.byType(Divider), findsNothing);
    expect(find.byType(SkinPanel), findsOneWidget);
  });

  testWidgets('SkinCard: a Card in Klassisk, a panel in skins', (tester) async {
    const card = SkinCard(child: Text('Kortet'));
    await tester.pumpWidget(app(Skins.classic, card));
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsOneWidget);
    expect(find.byType(SkinPanel), findsNothing);
    await tester.pumpWidget(app(Skins.futuristic, card));
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNothing);
    expect(find.byType(SkinPanel), findsOneWidget);
  });

  testWidgets('SkinPhotoFrame: tape only on paper', (tester) async {
    const photo = SkinPhotoFrame(
      child: SizedBox(
        width: 300,
        height: 160,
        child: ColoredBox(color: Colors.teal),
      ),
    );
    await tester.pumpWidget(app(Skins.classic, const Center(child: photo)));
    await tester.pumpAndSettle();
    expect(find.byType(PaperTape), findsNothing);
    expect(find.byType(ClipRRect), findsNothing);
    await tester.pumpWidget(app(Skins.futuristic, const Center(child: photo)));
    await tester.pumpAndSettle();
    expect(find.byType(PaperTape), findsNothing);
    expect(find.byType(ClipRRect), findsOneWidget);
    await tester.pumpWidget(app(Skins.cartoon, const Center(child: photo)));
    await tester.pumpAndSettle();
    expect(find.byType(PaperTape), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('UserAvatar: an ink ring only in paper skins', (tester) async {
    Finder ring() => find.descendant(
      of: find.byType(UserAvatar),
      matching: find.byType(DecoratedBox),
    );
    const avatar = Center(child: UserAvatar(name: 'Maja Lind', size: 43));
    await tester.pumpWidget(app(Skins.classic, avatar));
    await tester.pumpAndSettle();
    expect(find.text('M'), findsOneWidget);
    expect(ring(), findsNothing);
    await tester.pumpWidget(app(Skins.futuristic, avatar));
    await tester.pumpAndSettle();
    expect(ring(), findsNothing);
    await tester.pumpWidget(app(Skins.cartoon, avatar));
    await tester.pumpAndSettle();
    expect(ring(), findsOneWidget);
  });

  testWidgets('SkinSortButton picks; SkinSectionTitle is empty in Klassisk', (
    tester,
  ) async {
    String? picked;
    final title = SkinSectionTitle(
      'Fra dine grupper',
      trailing: SkinSortButton<String>(
        value: 'a',
        tooltip: 'Sortér',
        items: const [('a', 'Nyeste'), ('b', 'Kommentarer')],
        onSelected: (v) => picked = v,
      ),
    );
    await tester.pumpWidget(app(Skins.classic, title));
    await tester.pumpAndSettle();
    expect(find.text('Fra dine grupper'), findsNothing);
    await tester.pumpWidget(
      app(Skins.futuristic, title, size: const Size(400, 800)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Fra dine grupper'), findsOneWidget);
    await tester.tap(find.text('Nyeste'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kommentarer').last);
    await tester.pumpAndSettle();
    expect(picked, 'b');
  });
}

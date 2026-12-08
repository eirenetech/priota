import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:priota/modules/modules.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('registry', () {
    test('experimental modules start off, others on', () async {
      final r = ModuleRegistry([
        FakeModule('plain'),
        FakeModule('lab', experimental: true),
      ], platform: TargetPlatform.linux);
      await r.load();
      expect(r.loaded, isTrue);
      expect(r.isEnabled(r.byId('plain')!), isTrue);
      expect(r.isEnabled(r.byId('lab')!), isFalse);
      expect(r.active.map((m) => m.id), ['plain']);
    });

    test('the choice is saved and read back', () async {
      final lab = FakeModule('lab', experimental: true);
      final r = ModuleRegistry([lab], platform: TargetPlatform.linux);
      await r.load();
      var notified = 0;
      r.addListener(() => notified++);
      await r.setEnabled(lab, true);
      expect(notified, 1);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('priota_module_lab'), isTrue);

      final again = ModuleRegistry([
        FakeModule('lab', experimental: true),
      ], platform: TargetPlatform.linux);
      await again.load();
      expect(again.isEnabled(again.byId('lab')!), isTrue);

      await again.setEnabled(again.byId('lab')!, false);
      expect(prefs.getBool('priota_module_lab'), isFalse);
      expect((again.byId('lab')! as FakeModule).deactivated, 1);
    });

    test('a saved "off" wins over the default', () async {
      SharedPreferences.setMockInitialValues({'priota_module_plain': false});
      final r = ModuleRegistry([
        FakeModule('plain'),
      ], platform: TargetPlatform.linux);
      await r.load();
      expect(r.isEnabled(r.modules.single), isFalse);
      expect(r.active, isEmpty);
    });

    test('a module is available only on its platforms and when it '
        'works here', () async {
      final r = ModuleRegistry([
        FakeModule('desktop'),
        FakeModule('broken', available: false),
      ], platform: TargetPlatform.android);
      await r.load();
      expect(r.isAvailable(r.byId('desktop')!), isFalse);
      expect(r.supportsPlatform(r.byId('desktop')!), isFalse);

      final linux = ModuleRegistry([
        FakeModule('desktop'),
        FakeModule('broken', available: false),
      ], platform: TargetPlatform.linux);
      expect(linux.isAvailable(linux.byId('desktop')!), isFalse);
      await linux.load();
      expect(linux.isAvailable(linux.byId('desktop')!), isTrue);
      expect(linux.isAvailable(linux.byId('broken')!), isFalse);
      expect(linux.active.map((m) => m.id), ['desktop']);
    });
  });

  group('slots', () {
    testWidgets('collect entries from active modules, in order', (
      tester,
    ) async {
      final r = ModuleRegistry([
        FakeModule('a'),
        FakeModule('off', experimental: true),
        FakeModule('elsewhere', platforms: const {TargetPlatform.iOS}),
        FakeModule('b'),
      ], platform: TargetPlatform.linux);
      await r.load();

      late BuildContext ctx;
      await tester.pumpWidget(
        ModuleScope(
          registry: r,
          child: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      );
      final host = TextEditingComposerHost(TextEditingController());
      expect(ModuleScope.postActionsOf(ctx, post()).map((a) => a.id), [
        'a.post',
        'b.post',
      ]);
      expect(ModuleScope.commentActionsOf(ctx, comment()).map((a) => a.id), [
        'a.comment',
        'b.comment',
      ]);
      expect(r.composerTools(ctx, host).map((a) => a.id), [
        'a.composer',
        'b.composer',
      ]);

      await r.setEnabled(r.byId('off')!, true);
      expect(
        ModuleScope.postActionsOf(ctx, post()).map((a) => a.id),
        contains('off.post'),
      );
    });

    testWidgets('without a scope there are no entries', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      );
      expect(ModuleScope.postActionsOf(ctx, post()), isEmpty);
      expect(ModuleScope.commentActionsOf(ctx, comment()), isEmpty);
    });

    testWidgets('composer tools render as buttons that see the editor', (
      tester,
    ) async {
      final r = ModuleRegistry([_Typist()], platform: TargetPlatform.linux);
      await r.load();
      final controller = TextEditingController(text: 'Hej verden');
      controller.selection = const TextSelection.collapsed(offset: 3);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ModuleScope(
              registry: r,
              child: ModuleComposerTools(
                host: TextEditingComposerHost(controller),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Skriv'));
      expect(controller.text, 'Hej med dig verden');
      expect(controller.selection.baseOffset, 'Hej med dig'.length);
    });
  });

  test('the composer host replaces a selection, or appends', () {
    final c = TextEditingController(text: 'abc');
    final host = TextEditingComposerHost(c);
    host.insertText('!');
    expect(c.text, 'abc!');
    c.selection = const TextSelection(baseOffset: 0, extentOffset: 1);
    host.insertText('A');
    expect(host.text, 'Abc!');
  });
}

/// A composer tool that inserts a fixed text.
class _Typist extends FakeModule {
  _Typist() : super('typist');

  @override
  List<ModuleAction> composerTools(BuildContext context, ComposerHost host) => [
    ModuleAction(
      id: 'typist.type',
      label: 'Skriv',
      icon: Icons.keyboard,
      onSelected: (_) => host.insertText(' med dig'),
    ),
  ];
}

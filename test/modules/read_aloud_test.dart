import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/modules/modules.dart';
import 'package:priota/modules/read_aloud/plain_text.dart';
import 'package:priota/modules/read_aloud/read_aloud_module.dart';
import 'package:priota/modules/read_aloud/speech.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('commands', () {
    Future<SpeechCommand?> command(
      TargetPlatform platform,
      Set<String> installed,
      AppLocale locale, {
      String voices = '',
    }) => Speaker(
      runner: FakeRunner(installed: installed, sayVoices: voices),
      platform: platform,
    ).commandFor('Hej', locale);

    test('Linux: spd-say in the UI language, Greenlandic as Danish', () async {
      const spd = {'spd-say', 'espeak-ng'};
      expect(
        await command(TargetPlatform.linux, spd, AppLocale.da),
        const SpeechCommand('spd-say', ['-w', '-l', 'da', 'Hej']),
      );
      expect(
        await command(TargetPlatform.linux, spd, AppLocale.en),
        const SpeechCommand('spd-say', ['-w', '-l', 'en', 'Hej']),
      );
      expect(
        await command(TargetPlatform.linux, spd, AppLocale.kl),
        const SpeechCommand('spd-say', ['-w', '-l', 'da', 'Hej']),
      );
    });

    test('Linux without speech-dispatcher: espeak-ng', () async {
      expect(
        await command(TargetPlatform.linux, {'espeak-ng'}, AppLocale.da),
        const SpeechCommand('espeak-ng', ['-v', 'da', 'Hej']),
      );
      expect(
        await command(TargetPlatform.linux, {'espeak-ng'}, AppLocale.en),
        const SpeechCommand('espeak-ng', ['-v', 'en', 'Hej']),
      );
    });

    test('Linux with neither: nothing', () async {
      expect(await command(TargetPlatform.linux, {}, AppLocale.da), isNull);
    });

    test('macOS: say with a voice of the language', () async {
      expect(
        await command(
          TargetPlatform.macOS,
          {'say'},
          AppLocale.da,
          voices: sayVoicesOutput,
        ),
        const SpeechCommand('say', ['-v', 'Sara', 'Hej']),
      );
      expect(
        await command(
          TargetPlatform.macOS,
          {'say'},
          AppLocale.kl,
          voices: sayVoicesOutput,
        ),
        const SpeechCommand('say', ['-v', 'Sara', 'Hej']),
      );
      expect(
        await command(
          TargetPlatform.macOS,
          {'say'},
          AppLocale.en,
          voices: sayVoicesOutput,
        ),
        const SpeechCommand('say', ['-v', 'Daniel', 'Hej']),
      );
      // No voice of the language: the system's default voice.
      expect(
        await command(TargetPlatform.macOS, {'say'}, AppLocale.da),
        const SpeechCommand('say', ['Hej']),
      );
    });

    test('phones: no engine, and nothing is run', () async {
      for (final p in [TargetPlatform.android, TargetPlatform.iOS]) {
        final runner = FakeRunner(installed: {'say', 'spd-say'});
        final s = Speaker(runner: runner, platform: p);
        expect(await s.detect(), isNull);
        expect(runner.runs, isEmpty);
      }
    });
  });

  group('voices', () {
    test('say -v ? is parsed, names without the brackets', () {
      final v = parseMacVoices(sayVoicesOutput);
      expect(v, contains(const MacVoice('Sara', 'da_DK')));
      expect(v, contains(const MacVoice('Albert', 'en_US')));
      expect(v.where((x) => x.name == 'Daniel'), hasLength(1));
    });

    test('a Danish voice other than Sara is taken when Sara is missing', () {
      final v = parseMacVoices(
        'Eddy (Dansk (Danmark)) da_DK    # Hej!\n'
        'Bells               en_US    # Hello!\n',
      );
      expect(pickMacVoice(v, 'da'), 'Eddy');
      // Never a novelty voice for English.
      expect(pickMacVoice(v, 'en'), isNull);
    });
  });

  test('text is cut to size and loses a leading dash', () {
    expect(prepareSpeechText('  -- -rm  hej '), 'rm  hej');
    final long = List.filled(kMaxSpeechChars, 'ord').join(' ');
    final t = prepareSpeechText(long);
    expect(t.length, lessThanOrEqualTo(kMaxSpeechChars));
    expect(t.endsWith('ord'), isTrue);
  });

  group('speaking', () {
    test('speak, stop (spd-say also cancels), and the end', () async {
      final runner = FakeRunner(installed: {'spd-say'});
      final s = Speaker(runner: runner, platform: TargetPlatform.linux);
      expect(await s.speak('post:1', 'Hej', AppLocale.da), isTrue);
      expect(s.speakingKey, 'post:1');
      expect(runner.starts.single, ['spd-say', '-w', '-l', 'da', 'Hej']);

      await s.stop();
      expect(s.speaking, isFalse);
      expect(runner.kills, [0]);
      expect(runner.runs.last, ['spd-say', '-C']);

      // A new text stops the one being read.
      await s.speak('post:1', 'En', AppLocale.da);
      await s.speak('comment:2', 'To', AppLocale.en);
      expect(runner.kills, [0, 1]);
      expect(s.speakingKey, 'comment:2');

      // The program ends by itself.
      runner.finish(2);
      await Future<void>.delayed(Duration.zero);
      expect(s.speaking, isFalse);
    });

    test('nothing to read, or no engine: does not start', () async {
      final runner = FakeRunner();
      final s = Speaker(runner: runner, platform: TargetPlatform.linux);
      expect(await s.speak('post:1', 'Hej', AppLocale.da), isFalse);
      final ok = Speaker(
        runner: FakeRunner(installed: {'espeak-ng'}),
        platform: TargetPlatform.linux,
      );
      expect(await ok.speak('post:1', '  ', AppLocale.da), isFalse);
      expect(runner.starts, isEmpty);
    });
  });

  group('plain text', () {
    test('blocks become lines', () {
      final text = blocksToPlainText([
        {
          'type': 'heading',
          'level': 2,
          'content': [
            {'type': 'text', 'text': 'Høst'},
          ],
        },
        {
          'type': 'paragraph',
          'content': [
            {'type': 'text', 'text': 'Kom og '},
            {
              'type': 'strong',
              'content': [
                {'type': 'text', 'text': 'hjælp'},
              ],
            },
            {'type': 'text', 'text': ', '},
            {'type': 'mention', 'name': 'Anna'},
            {'type': 'emoji', 'shortcode': 'tada'},
          ],
        },
        {
          'type': 'list',
          'items': [
            [paragraph('æbler')],
            [paragraph('pærer')],
          ],
        },
        {'type': 'image', 'src': 'x.png', 'alt': 'En kurv'},
        {'type': 'rule'},
      ]);
      expect(text, 'Høst\n\nKom og hjælp, Anna\n\næbler\npærer\n\nEn kurv');
    });

    test('a post: title and body; else the excerpt', () {
      expect(
        postSpeechText(post(title: 'Høst', blocks: [paragraph('Kom')])),
        'Høst\n\nKom',
      );
      expect(postSpeechText(post(excerpt: 'Kort')), 'Kort');
    });

    test('a comment: blocks, else its HTML; nothing when removed', () {
      expect(commentSpeechText(comment(blocks: [paragraph('Ja!')])), 'Ja!');
      expect(
        commentSpeechText(comment(html: '<p>Ja &amp; nej</p>')),
        'Ja & nej',
      );
      expect(
        commentSpeechText(
          Comment.fromJson({
            'id': 1,
            'state': 'removed',
            'bodyHtml': '<p>x</p>',
            'createdAt': '2026-12-01T10:00:00Z',
          }),
        ),
        '',
      );
    });
  });

  group('module', () {
    testWidgets('a post menu offers "Læs op", then "Stop oplæsning"', (
      tester,
    ) async {
      final runner = FakeRunner(installed: {'spd-say'});
      final module = ReadAloudModule(
        runner: runner,
        platform: TargetPlatform.linux,
      );
      final r = ModuleRegistry([module], platform: TargetPlatform.linux);
      await tester.runAsync(r.load);
      expect(r.isAvailable(module), isTrue);
      expect(r.isEnabled(module), isFalse, reason: 'experimental');

      late BuildContext ctx;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('da'),
          supportedLocales: supportedLocales,
          localizationsDelegates: localizationsDelegates,
          home: Scaffold(
            body: ModuleScope(
              registry: r,
              child: Builder(
                builder: (c) {
                  ctx = c;
                  return const SizedBox();
                },
              ),
            ),
          ),
        ),
      );
      final p = post(id: 5, title: 'Høst', blocks: [paragraph('Kom')]);
      expect(ModuleScope.postActionsOf(ctx, p), isEmpty);

      await r.setEnabled(module, true);
      final actions = ModuleScope.postActionsOf(ctx, p);
      expect(actions.map((a) => a.label), ['Læs op']);

      await tester.runAsync(() async => actions.single.onSelected(ctx));
      await tester.pump();
      expect(runner.starts.single, [
        'spd-say',
        '-w',
        '-l',
        'da',
        'Høst\n\nKom',
      ]);
      expect(find.text('Læser op …'), findsOneWidget);
      expect(ModuleScope.postActionsOf(ctx, p).map((a) => a.label), [
        'Stop oplæsning',
      ]);
      // Another post can be read instead, or the reading stopped.
      expect(
        ModuleScope.postActionsOf(
          ctx,
          post(id: 6, excerpt: 'x'),
        ).map((a) => a.label),
        ['Læs op', 'Stop oplæsning'],
      );
      // Switching the module off stops it.
      await tester.runAsync(() => r.setEnabled(module, false));
      expect(module.speaker.speaking, isFalse);
      expect(runner.kills, [0]);
    });

    test('availability follows the engine; notes per platform', () async {
      final none = ReadAloudModule(
        runner: FakeRunner(),
        platform: TargetPlatform.linux,
      );
      expect(await none.checkAvailable(), isFalse);
      final mac = ReadAloudModule(
        runner: FakeRunner(installed: {'say'}),
        platform: TargetPlatform.macOS,
      );
      expect(await mac.checkAvailable(), isTrue);
      expect(mac.experimental, isTrue);
      expect(mac.platforms, {TargetPlatform.linux, TargetPlatform.macOS});
    });
  });
}

import 'dart:async';
import 'dart:io' show ProcessResult;

import 'package:material_ui/material_ui.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/modules/module.dart';
import 'package:priota/modules/read_aloud/process_runner.dart';

/// A runner that never starts a program: `which` answers from [installed],
/// `say -v ?` with [sayVoices], and started programs wait for [finish].
class FakeRunner implements ProcessRunner {
  FakeRunner({this.installed = const {}, this.sayVoices = ''});

  final Set<String> installed;
  final String sayVoices;

  final runs = <List<String>>[];
  final starts = <List<String>>[];
  final kills = <int>[];
  final _running = <Completer<int>>[];

  @override
  Future<ProcessResult> run(String executable, List<String> arguments) async {
    runs.add([executable, ...arguments]);
    if (executable == 'which') {
      final ok = installed.contains(arguments.single);
      return ProcessResult(1, ok ? 0 : 1, ok ? '/usr/bin/x' : '', '');
    }
    if (executable == 'say' && arguments.join(' ') == '-v ?') {
      return ProcessResult(1, 0, sayVoices, '');
    }
    return ProcessResult(1, 0, '', '');
  }

  @override
  Future<RunningProcess> start(
    String executable,
    List<String> arguments,
  ) async {
    starts.add([executable, ...arguments]);
    final index = _running.length;
    final done = Completer<int>();
    _running.add(done);
    return RunningProcess(
      exitCode: done.future,
      kill: () {
        kills.add(index);
        if (!done.isCompleted) done.complete(-15);
      },
    );
  }

  /// The [index]th started program ends by itself.
  void finish(int index) {
    if (!_running[index].isCompleted) _running[index].complete(0);
  }
}

/// `say -v '?'` as macOS 15 prints it (shortened).
const sayVoicesOutput = '''
Albert              en_US    # Hello! My name is Albert.
Bells               en_US    # Hello! My name is Bells.
Daniel (Engelsk (Storbritannien)) en_GB    # Hello! My name is Daniel.
Daniel (Engelsk (Storbritannien)) en_GB    # Hello! My name is Daniel.
Eddy (Dansk (Danmark)) da_DK    # Hej! Jeg hedder Eddy.
Sara (Dansk (Danmark)) da_DK    # Hej! Jeg hedder Sara.
Samantha (Engelsk (USA)) en_US    # Hello! My name is Samantha.
''';

PostCard post({
  int id = 1,
  String? title,
  List<Json>? blocks,
  String excerpt = '',
}) => PostCard.fromJson({
  'id': id,
  'group': {'id': 3, 'slug': 'haven', 'name': 'Haven'},
  'title': ?title,
  'bodyBlocks': ?blocks,
  'excerpt': excerpt,
  'createdAt': '2026-12-01T10:00:00Z',
});

Comment comment({int id = 7, List<Json>? blocks, String html = ''}) =>
    Comment.fromJson({
      'id': id,
      'bodyBlocks': ?blocks,
      'bodyHtml': html,
      'createdAt': '2026-12-01T10:00:00Z',
    });

Json paragraph(String text) => {
  'type': 'paragraph',
  'content': [
    {'type': 'text', 'text': text},
  ],
};

/// A module that contributes one entry to every slot.
class FakeModule extends PriotaModule {
  FakeModule(
    this.id, {
    this.experimental = false,
    this.platforms = const {TargetPlatform.linux, TargetPlatform.macOS},
    this.available = true,
  });

  @override
  final String id;
  @override
  final bool experimental;
  @override
  final Set<TargetPlatform> platforms;
  final bool available;
  int deactivated = 0;

  @override
  String name(BuildContext context) => 'Modul $id';

  @override
  String description(BuildContext context) => 'Beskrivelse af $id';

  @override
  IconData get icon => Icons.extension_outlined;

  @override
  Future<bool> checkAvailable() async => available;

  ModuleAction _action(String slot) => ModuleAction(
    id: '$id.$slot',
    label: '$id $slot',
    icon: Icons.star_outline,
    onSelected: (_) {},
  );

  @override
  List<ModuleAction> postActions(BuildContext context, PostCard post) => [
    _action('post'),
  ];

  @override
  List<ModuleAction> commentActions(BuildContext context, Comment comment) => [
    _action('comment'),
  ];

  @override
  List<ModuleAction> composerTools(BuildContext context, ComposerHost host) => [
    _action('composer'),
  ];

  @override
  void deactivate() => deactivated++;
}

// The system's speech synthesis, through its command-line programs:
//
//   Linux  spd-say -w -l <lang> <text>   (speech-dispatcher; stop: spd-say -C)
//          espeak-ng -v <lang> <text>    (when speech-dispatcher is missing)
//   macOS  say [-v <voice>] <text>       (a voice of the language, from say -v '?')
//
// Started with Process.start (no shell), stopped by ending the program.

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:priota/l10n/l10n.dart';
import 'package:priota/modules/read_aloud/process_runner.dart';

enum SpeechEngine {
  spdSay('spd-say', 'speech-dispatcher'),
  espeakNg('espeak-ng', 'eSpeak NG'),
  macSay('say', 'macOS');

  const SpeechEngine(this.executable, this.displayName);

  final String executable;
  final String displayName;
}

/// A program and its arguments.
@immutable
class SpeechCommand {
  const SpeechCommand(this.executable, this.arguments);

  final String executable;
  final List<String> arguments;

  @override
  bool operator ==(Object other) =>
      other is SpeechCommand &&
      other.executable == executable &&
      listEquals(other.arguments, arguments);

  @override
  int get hashCode => Object.hash(executable, Object.hashAll(arguments));

  @override
  String toString() => '$executable ${arguments.join(' ')}';
}

/// The language to speak in for a UI language: Greenlandic has no voice in
/// these engines, so it is read in Danish.
String speechLanguage(AppLocale locale) => switch (locale) {
  AppLocale.en => 'en',
  AppLocale.da || AppLocale.kl => 'da',
};

/// The longest text handed to a program (a command line has a limit too).
const kMaxSpeechChars = 20000;

/// [text] made safe to pass as the last argument: no leading dash (it would
/// read as an option) and not longer than [kMaxSpeechChars], cut at a word.
String prepareSpeechText(String text) {
  var t = text.trim().replaceFirst(RegExp(r'^[-\s]+'), '');
  if (t.length > kMaxSpeechChars) {
    t = t.substring(0, kMaxSpeechChars);
    final cut = t.lastIndexOf(RegExp(r'\s'));
    if (cut > kMaxSpeechChars ~/ 2) t = t.substring(0, cut);
  }
  return t;
}

/// The command that speaks [text] in [language] (`da`, `en`); [voice] is
/// the macOS voice, if one was found.
SpeechCommand speakCommand(
  SpeechEngine engine,
  String language,
  String text, {
  String? voice,
}) => switch (engine) {
  // -w: wait until spoken, so the program's end means the speech's end.
  SpeechEngine.spdSay => SpeechCommand('spd-say', ['-w', '-l', language, text]),
  SpeechEngine.espeakNg => SpeechCommand('espeak-ng', ['-v', language, text]),
  SpeechEngine.macSay => SpeechCommand('say', [
    if (voice != null) ...['-v', voice],
    text,
  ]),
};

/// What stops speech besides ending the program: speech-dispatcher keeps
/// speaking a message after its client is gone.
SpeechCommand? stopCommand(SpeechEngine engine) => switch (engine) {
  SpeechEngine.spdSay => const SpeechCommand('spd-say', ['-C']),
  _ => null,
};

/// A voice from `say -v '?'`.
@immutable
class MacVoice {
  const MacVoice(this.name, this.locale);

  /// The name to pass to `say -v` ("Sara").
  final String name;

  /// `da_DK`, `en_GB`, …
  final String locale;

  @override
  bool operator ==(Object other) =>
      other is MacVoice && other.name == name && other.locale == locale;

  @override
  int get hashCode => Object.hash(name, locale);

  @override
  String toString() => '$name ($locale)';
}

/// Parses `say -v '?'`: lines like
/// `Sara (Dansk (Danmark)) da_DK    # Hej! Jeg hedder Sara.` or
/// `Albert              en_US    # Hello! My name is Albert.`
List<MacVoice> parseMacVoices(String output) {
  final line = RegExp(r'^(.+?)\s+([a-z]{2,3}_[A-Za-z0-9]+)\s+#');
  final out = <MacVoice>[];
  for (final l in output.split('\n')) {
    final m = line.firstMatch(l.trim());
    if (m == null) continue;
    // "Sara (Dansk (Danmark))": `say -v` wants the name before the brackets.
    final full = m.group(1)!.trim();
    final paren = full.indexOf(' (');
    final v = MacVoice(paren > 0 ? full.substring(0, paren) : full, m[2]!);
    if (!out.contains(v)) out.add(v);
  }
  return out;
}

/// Well-known voices, in order of preference. English avoids the novelty
/// voices (Bells, Bubbles…) that are also `en_US`.
const _preferredVoices = {
  'da': ['Sara', 'Magnus'],
  'en': ['Daniel', 'Samantha', 'Karen', 'Moira', 'Serena', 'Alex'],
};

/// The voice to use for [language] among [voices]: a preferred one, else
/// the first of the language (for English only a British one); null leaves
/// the system's default voice.
String? pickMacVoice(List<MacVoice> voices, String language) {
  final ofLanguage = voices
      .where((v) => v.locale.startsWith('${language}_'))
      .toList();
  for (final name in _preferredVoices[language] ?? const <String>[]) {
    if (ofLanguage.any((v) => v.name == name)) return name;
  }
  if (language == 'en') {
    return ofLanguage.where((v) => v.locale == 'en_GB').firstOrNull?.name;
  }
  return ofLanguage.firstOrNull?.name;
}

/// Speaks one text at a time and knows what it is speaking.
class Speaker extends ChangeNotifier {
  Speaker({ProcessRunner? runner, this._platform})
    : runner = runner ?? const SystemProcessRunner();

  final ProcessRunner runner;
  final TargetPlatform? _platform;

  TargetPlatform get platform => _platform ?? defaultTargetPlatform;

  Future<SpeechEngine?>? _engine;
  SpeechEngine? _found;
  List<MacVoice>? _voices;

  RunningProcess? _process;
  String? _speakingKey;

  /// What is being read (`post:12`, `comment:7`), or null.
  String? get speakingKey => _speakingKey;
  bool get speaking => _speakingKey != null;

  /// The engine found by [detect] (null before, or when there is none).
  SpeechEngine? get engine => _found;

  /// Finds the engine on this machine, once: `which` for each candidate.
  Future<SpeechEngine?> detect() => _engine ??= _detect();

  Future<SpeechEngine?> _detect() async {
    final candidates = switch (platform) {
      TargetPlatform.linux => [SpeechEngine.spdSay, SpeechEngine.espeakNg],
      TargetPlatform.macOS => [SpeechEngine.macSay],
      _ => const <SpeechEngine>[],
    };
    for (final e in candidates) {
      try {
        final r = await runner.run('which', [e.executable]);
        if (r.exitCode == 0) return _found = e;
      } catch (_) {
        // No `which`, or it failed: try the next.
      }
    }
    return null;
  }

  /// The macOS voice for [language] (`da`, `en`), from `say -v '?'`.
  Future<String?> voiceFor(String language) async {
    if (await detect() != SpeechEngine.macSay) return null;
    if (_voices == null) {
      try {
        final r = await runner.run('say', ['-v', '?']);
        _voices = r.exitCode == 0 ? parseMacVoices('${r.stdout}') : const [];
      } catch (_) {
        _voices = const [];
      }
    }
    return pickMacVoice(_voices!, language);
  }

  /// The command that would speak [text] in [locale]'s language.
  Future<SpeechCommand?> commandFor(String text, AppLocale locale) async {
    final e = await detect();
    if (e == null) return null;
    final lang = speechLanguage(locale);
    return speakCommand(e, lang, text, voice: await voiceFor(lang));
  }

  /// Reads [text] aloud as [key], after stopping what was being read.
  /// False when it could not start.
  Future<bool> speak(String key, String text, AppLocale locale) async {
    await stop();
    final t = prepareSpeechText(text);
    if (t.isEmpty) return false;
    final cmd = await commandFor(t, locale);
    if (cmd == null) return false;
    final RunningProcess p;
    try {
      p = await runner.start(cmd.executable, cmd.arguments);
    } catch (_) {
      return false;
    }
    _process = p;
    _speakingKey = key;
    notifyListeners();
    unawaited(
      p.exitCode.then((_) => _finished(p), onError: (_) => _finished(p)),
    );
    return true;
  }

  void _finished(RunningProcess p) {
    if (_process != p) return;
    _process = null;
    _speakingKey = null;
    notifyListeners();
  }

  /// Stops reading (nothing when silent).
  Future<void> stop() async {
    final p = _process;
    if (p == null) return;
    _process = null;
    _speakingKey = null;
    try {
      p.kill();
    } catch (_) {}
    final extra = _found == null ? null : stopCommand(_found!);
    if (extra != null) {
      try {
        await runner.run(extra.executable, extra.arguments);
      } catch (_) {}
    }
    notifyListeners();
  }

  @override
  void dispose() {
    final p = _process;
    _process = null;
    if (p != null) {
      try {
        p.kill();
      } catch (_) {}
    }
    super.dispose();
  }
}

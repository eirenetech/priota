import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/l10n/app/modules.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/modules/module.dart';
import 'package:priota/modules/read_aloud/plain_text.dart';
import 'package:priota/modules/read_aloud/process_runner.dart';
import 'package:priota/modules/read_aloud/speech.dart';
import 'package:priota/ui/dialogs.dart';

/// "Læs op" for posts and comments with the computer's own speech
/// synthesis (speech.dart). Experimental; Linux and macOS only for now.
class ReadAloudModule extends PriotaModule {
  ReadAloudModule({ProcessRunner? runner, TargetPlatform? platform})
    : speaker = Speaker(runner: runner, platform: platform);

  static const moduleId = 'read_aloud';

  final Speaker speaker;

  @override
  String get id => moduleId;

  @override
  String name(BuildContext context) =>
      ModulesMessages.of(context).readAloudName;

  @override
  String description(BuildContext context) =>
      ModulesMessages.of(context).readAloudDescription;

  @override
  IconData get icon => Icons.record_voice_over_outlined;

  @override
  bool get experimental => true;

  @override
  Set<TargetPlatform> get platforms => const {
    TargetPlatform.linux,
    TargetPlatform.macOS,
  };

  @override
  Future<bool> checkAvailable() async => await speaker.detect() != null;

  @override
  String? availabilityNote(
    BuildContext context, {
    required TargetPlatform platform,
    required bool available,
  }) {
    final m = ModulesMessages.of(context);
    return switch (platform) {
      TargetPlatform.linux when !available => m.readAloudInstallLinux,
      TargetPlatform.macOS when !available => m.readAloudMissingMac,
      TargetPlatform.linux || TargetPlatform.macOS => null,
      _ => m.readAloudNotOnPhones,
    };
  }

  @override
  List<ModuleAction> postActions(BuildContext context, PostCard post) =>
      _actions(context, 'post:${post.id}', postSpeechText(post));

  @override
  List<ModuleAction> commentActions(BuildContext context, Comment comment) =>
      _actions(context, 'comment:${comment.id}', commentSpeechText(comment));

  /// "Læs op" (when there is text and it is not being read already), and
  /// "Stop oplæsning" while anything is being read.
  List<ModuleAction> _actions(BuildContext context, String key, String text) {
    final m = ModulesMessages.of(context);
    final locale = appLocaleOf(context);
    return [
      if (text.trim().isNotEmpty && speaker.speakingKey != key)
        ModuleAction(
          id: '$moduleId.speak',
          label: m.readAloud,
          icon: Icons.volume_up_outlined,
          onSelected: (ctx) => _speak(ctx, key, text, locale),
        ),
      if (speaker.speaking)
        ModuleAction(
          id: '$moduleId.stop',
          label: m.stopReading,
          icon: Icons.stop_circle_outlined,
          onSelected: (_) => speaker.stop(),
        ),
    ];
  }

  Future<void> _speak(
    BuildContext context,
    String key,
    String text,
    AppLocale locale,
  ) async {
    final m = ModulesMessages.forLocale(locale);
    final ok = await speaker.speak(key, text, locale);
    if (!context.mounted) return;
    if (!ok) {
      showToast(context, m.readAloudFailed);
      return;
    }
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(m.readingNow),
          action: SnackBarAction(label: m.stop, onPressed: speaker.stop),
        ),
      );
  }

  @override
  Widget? settingsTile(BuildContext context) =>
      _ReadAloudSettings(speaker: speaker);

  @override
  void deactivate() => speaker.stop();
}

/// Which engine (and voice) reads, and a button to hear it.
class _ReadAloudSettings extends StatefulWidget {
  const _ReadAloudSettings({required this.speaker});

  final Speaker speaker;

  @override
  State<_ReadAloudSettings> createState() => _ReadAloudSettingsState();
}

class _ReadAloudSettingsState extends State<_ReadAloudSettings> {
  static const _sampleKey = 'settings:sample';

  Future<(SpeechEngine?, String?)>? _info;
  AppLocale? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = appLocaleOf(context);
    if (locale != _locale) {
      _locale = locale;
      _info = _load(locale);
    }
  }

  Future<(SpeechEngine?, String?)> _load(AppLocale locale) async {
    final s = widget.speaker;
    final e = await s.detect();
    return (e, await s.voiceFor(speechLanguage(locale)));
  }

  @override
  Widget build(BuildContext context) {
    final m = ModulesMessages.of(context);
    final s = widget.speaker;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return FutureBuilder<(SpeechEngine?, String?)>(
      future: _info,
      builder: (context, snap) {
        final (engine, voice) = snap.data ?? (null, null);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (engine != null)
              Text(
                voice == null
                    ? m.readAloudEngine(engine.displayName)
                    : m.readAloudEngineWithVoice(engine.displayName, voice),
                style: TextStyle(color: muted),
              ),
            const SizedBox(height: 8),
            ListenableBuilder(
              listenable: s,
              builder: (context, _) => s.speakingKey == _sampleKey
                  ? OutlinedButton.icon(
                      onPressed: s.stop,
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: Text(m.stopReading),
                    )
                  : OutlinedButton.icon(
                      onPressed: engine == null
                          ? null
                          : () async {
                              final ok = await s.speak(
                                _sampleKey,
                                m.readAloudSample,
                                appLocaleOf(context),
                              );
                              if (!ok && context.mounted) {
                                showToast(context, m.readAloudFailed);
                              }
                            },
                      icon: const Icon(Icons.volume_up_outlined),
                      label: Text(m.readAloudTry),
                    ),
            ),
          ],
        );
      },
    );
  }
}

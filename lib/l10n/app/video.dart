// Priota-only texts for video playback on Linux, where GStreamer may lack a
// plugin (lib/ui/gstreamer_help.dart). Theta has no such thing.
//
// Each text is one getter: `_t(da, en)` or `_t(da, en, kl)`. Without `kl`
// the Danish text is shown in Greenlandic, as Theta does for unreviewed keys.

import 'package:flutter/widgets.dart';

import '../l10n.dart';

class VideoAppMessages {
  const VideoAppMessages._(this.locale);

  final AppLocale locale;

  static const da = VideoAppMessages._(AppLocale.da);
  static const en = VideoAppMessages._(AppLocale.en);
  static const kl = VideoAppMessages._(AppLocale.kl);

  static VideoAppMessages forLocale(AppLocale locale) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static VideoAppMessages of(BuildContext context) =>
      forLocale(appLocaleOf(context));

  String _t(String da, String en, [String? kl]) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl ?? da,
  };

  String get missingTitle => _t(
    'Der mangler noget for at afspille video',
    'Something is missing to play video',
  );
  String get missingIntro => _t(
    'Priota afspiller video med GStreamer, som følger med Linux. Den kan '
        'ikke afspille denne video, før et par pakker er installeret.',
    'Priota plays video with GStreamer, which comes with Linux. It cannot '
        'play this video until a few packages are installed.',
  );
  String missingParts(String parts) =>
      _t('Der mangler: $parts.', 'Missing: $parts.');
  String get runCommand => _t(
    'Kør denne kommando i en terminal, og tryk så "Prøv igen":',
    'Run this command in a terminal, then press "Try again":',
  );
  String get installWithPackageManager => _t(
    'Installér GStreamers plugins "good", "bad" og "libav" (eller en '
        'H.264-dekoder) med din pakkehåndtering, og tryk så "Prøv igen".',
    'Install GStreamer\'s "good", "bad" and "libav" plugins (or an H.264 '
        'decoder) with your package manager, then press "Try again".',
  );
  String get copy => _t('Kopiér kommandoen', 'Copy the command');
  String get copied => _t('Kopieret', 'Copied');
  String get retryAfterInstall => _t('Prøv igen', 'Try again');
  String get openInBrowser => _t('Åbn i browseren', 'Open in the browser');
}

// What to install when a video cannot play on Linux because GStreamer lacks
// a plugin (see lib/ui/linux_video_player.dart): the command for the
// reader's distribution, read from /etc/os-release.

import 'dart:convert' show LineSplitter;
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:priota/l10n/app/video.dart';

/// The fields of an os-release file (`ID=ubuntu`, `ID_LIKE="ubuntu debian"`).
Map<String, String> parseOsRelease(String text) => {
  for (final line in const LineSplitter().convert(text))
    if (RegExp(r'^([A-Z_]+)=(.*)$').firstMatch(line.trim()) case final m?)
      m.group(1)!: m.group(2)!.replaceAll(RegExp(r'''^["']|["']$'''), ''),
};

/// The command that installs GStreamer's video plugins on the distribution
/// [osRelease] describes; null when Priota does not know its package names.
String? gstreamerInstallCommand(String osRelease) {
  final f = parseOsRelease(osRelease);
  final ids = {
    ...?f['ID']?.toLowerCase().split(RegExp(r'\s+')),
    ...?f['ID_LIKE']?.toLowerCase().split(RegExp(r'\s+')),
  };
  if (ids.contains('debian') || ids.contains('ubuntu')) {
    return 'sudo apt install gstreamer1.0-plugins-good '
        'gstreamer1.0-plugins-bad gstreamer1.0-libav';
  }
  if (ids.contains('fedora')) {
    return 'sudo dnf install gstreamer1-plugins-good '
        'gstreamer1-plugins-bad-free gstreamer1-plugin-openh264';
  }
  if (ids.contains('arch')) {
    return 'sudo pacman -S --needed gst-plugins-good gst-plugins-bad '
        'gst-libav';
  }
  return null;
}

/// Reads the distribution's os-release; replaced in tests.
@visibleForTesting
Future<String> Function() readOsRelease = () async {
  for (final path in const ['/etc/os-release', '/usr/lib/os-release']) {
    final file = File(path);
    if (await file.exists()) return file.readAsString();
  }
  return '';
};

/// Shown on the black video page instead of "cannot play": what is
/// missing, the command to install it (with a copy button), "Prøv igen"
/// once it is installed, and the browser as a way out.
class GStreamerHelp extends StatefulWidget {
  const GStreamerHelp({
    super.key,
    required this.missing,
    required this.onRetry,
    required this.onOpenElsewhere,
  });

  /// The missing plugins as GStreamer names them; may be empty.
  final List<String> missing;
  final VoidCallback onRetry;
  final VoidCallback onOpenElsewhere;

  @override
  State<GStreamerHelp> createState() => _GStreamerHelpState();
}

class _GStreamerHelpState extends State<GStreamerHelp> {
  String? _command;
  bool _read = false;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    readOsRelease()
        .then(gstreamerInstallCommand, onError: (Object _) => null)
        .then((c) {
          if (mounted) {
            setState(() {
              _command = c;
              _read = true;
            });
          }
        });
  }

  Future<void> _copy() async {
    final c = _command;
    if (c == null) return;
    await Clipboard.setData(ClipboardData(text: c));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final t = VideoAppMessages.of(context);
    const white = TextStyle(color: Colors.white);
    const dim = TextStyle(color: Color(0xffc7c7d1));
    final command = _command;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.extension_off_outlined, color: Colors.white),
            const SizedBox(height: 12),
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(
                t.missingTitle,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: Colors.white),
              ),
            ),
            const SizedBox(height: 8),
            Text(t.missingIntro, style: dim),
            if (widget.missing.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(t.missingParts(widget.missing.join(', ')), style: dim),
            ],
            const SizedBox(height: 16),
            if (!_read)
              const SizedBox.shrink()
            else if (command != null) ...[
              Text(t.runCommand, style: white),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                decoration: BoxDecoration(
                  color: const Color(0xff1d1d24),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xff3a3a46)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        command,
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'monospace',
                          fontSize: 13,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: _copied ? t.copied : t.copy,
                      color: Colors.white,
                      icon: Icon(_copied ? Icons.check : Icons.copy),
                      onPressed: _copy,
                    ),
                  ],
                ),
              ),
            ] else
              Text(t.installWithPackageManager, style: white),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: widget.onRetry,
                  icon: const Icon(Icons.refresh),
                  label: Text(t.retryAfterInstall),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xff6b6b78)),
                  ),
                  onPressed: widget.onOpenElsewhere,
                  icon: const Icon(Icons.open_in_new),
                  label: Text(t.openInBrowser),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show PlatformException;
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import 'package:priota/core/config.dart';
import 'package:priota/l10n/app/posts.dart';
import 'package:priota/l10n/theta/c_audio.dart';
import 'package:priota/l10n/theta/c_video.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/ui/gstreamer_help.dart';
import 'package:priota/ui/linux_video_player.dart';
import 'package:priota/ui/rich_content.dart' show openLink;

Future<void> playVideo(
  BuildContext context, {
  String? url,
  String? hlsUrl,
}) async {
  final origin = Uri.parse(kThetaUrl);
  final sources = <Uri, VideoFormat?>{};
  for (final (raw, format) in [(url, null), (hlsUrl, VideoFormat.hls)]) {
    if (raw == null || raw.trim().isEmpty) continue;
    final ref = Uri.tryParse(raw);
    if (ref == null) continue;
    final uri = origin.resolveUri(ref);
    if (uri.scheme == 'https' || uri.scheme == 'http') {
      sources.putIfAbsent(uri, () => format);
    }
  }
  if (sources.isEmpty) return;
  if (!kIsWeb && Platform.isWindows) {
    await openLink(sources.keys.first.toString());
    return;
  }
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _VideoPage(sources: sources),
    ),
  );
}

class _VideoPage extends StatefulWidget {
  const _VideoPage({required this.sources});

  final Map<Uri, VideoFormat?> sources;

  @override
  State<_VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<_VideoPage> {
  VideoPlayerController? _controller;
  bool _loading = true;
  bool _closing = false;

  /// Set when GStreamer (Linux) lacked a plugin for a source: the missing
  /// plugins' names, possibly none. The page then says what to install.
  List<String>? _missing;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    for (final source in widget.sources.entries) {
      // Theta's attachment URLs are public or signed. The player can follow
      // CDN redirects and playlist links without the account's credentials.
      final controller = VideoPlayerController.networkUrl(
        source.key,
        formatHint: source.value,
      );
      _controller = controller;
      try {
        await controller.initialize().timeout(const Duration(seconds: 15));
      } catch (e) {
        if (isMissingGStreamer(e)) {
          final details = (e as PlatformException).details;
          _missing = {
            ...?_missing,
            if (details is List)
              for (final d in details)
                if (d is String) d,
          }.toList();
        }
        if (!mounted || _closing) return;
        _controller = null;
        unawaited(controller.dispose());
        continue;
      }

      if (!mounted || _closing) return;
      setState(() => _loading = false);
      // Browsers can require a second, explicit press after loading.
      unawaited(controller.play().catchError((Object _) {}));
      return;
    }
    if (mounted) setState(() => _loading = false);
  }

  void _retry() {
    unawaited(_controller?.dispose());
    setState(() {
      _controller = null;
      _loading = true;
      _missing = null;
    });
    _load();
  }

  /// After installing plugins: GStreamer looks for them, then a new try.
  Future<void> _retryAfterInstall() async {
    setState(() => _loading = true);
    await rescanGStreamer();
    if (mounted) _retry();
  }

  @override
  void dispose() {
    unawaited(_controller?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return PopScope<void>(
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) return;
        _closing = true;
        unawaited(_controller?.pause());
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              tooltip: PostsAppMessages.of(context).openExternally,
              icon: const Icon(Icons.open_in_new),
              onPressed: () => openLink(widget.sources.keys.first.toString()),
            ),
          ],
        ),
        body: Center(
          child: _loading
              ? const CircularProgressIndicator()
              : controller == null && _missing != null
              ? GStreamerHelp(
                  missing: _missing!,
                  onRetry: _retryAfterInstall,
                  onOpenElsewhere: () =>
                      openLink(widget.sources.keys.first.toString()),
                )
              : controller == null
              ? _failure(context)
              : ValueListenableBuilder(
                  valueListenable: controller,
                  builder: (context, value, _) {
                    if (value.hasError) return _failure(context);
                    final audio = CAudioMessages.of(context);
                    void toggle() => value.isPlaying
                        ? controller.pause()
                        : controller.play();
                    return AspectRatio(
                      aspectRatio: value.aspectRatio,
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: toggle,
                            child: VideoPlayer(controller),
                          ),
                          if (!value.isPlaying)
                            Center(
                              child: IconButton.filledTonal(
                                tooltip: audio.play,
                                onPressed: toggle,
                                icon: const Icon(Icons.play_arrow),
                              ),
                            ),
                          if (value.isBuffering)
                            const Center(child: CircularProgressIndicator()),
                          VideoProgressIndicator(
                            controller,
                            allowScrubbing: true,
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }

  Widget _failure(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        CVideoMessages.of(context).cantPlay,
        style: const TextStyle(color: Colors.white),
      ),
      TextButton(
        onPressed: _retry,
        child: Text(CommonMessages.of(context).tryAgain),
      ),
    ],
  );
}

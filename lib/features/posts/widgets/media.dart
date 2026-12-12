import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:priota/core/config.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/l10n/theta/c_attachments.dart';
import 'package:priota/l10n/theta/c_audio.dart';
import 'package:priota/l10n/theta/c_image.dart';
import 'package:priota/l10n/theta/c_video.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/rich_content.dart' show openLink;
import 'package:priota/ui/skin_parts.dart';
import 'package:priota/ui/video_playback.dart';

/// Images and videos of a post or comment, in a grid; a tap opens the
/// lightbox. Audio and files are [AttachedFiles].
class MediaGrid extends StatelessWidget {
  const MediaGrid({
    super.key,
    required this.attachments,
    this.onRemoveFailedVideo,
    this.removeFailedLabel,
  });

  final List<PostAttachment> attachments;

  /// The button on a failed video: "Fjern videoen" or "Slet opslaget".
  final VoidCallback? onRemoveFailedVideo;
  final String? removeFailedLabel;

  @override
  Widget build(BuildContext context) {
    final media = attachments.where((a) => a.isMedia).toList();
    if (media.isEmpty) return const SizedBox.shrink();
    final shown = media.where((a) => a.isReady).toList();
    final children = <Widget>[];
    for (final a in media.where((a) => !a.isReady)) {
      children.add(
        _PendingVideo(
          attachment: a,
          onRemove: onRemoveFailedVideo,
          removeLabel: removeFailedLabel,
        ),
      );
    }
    if (shown.isNotEmpty) children.add(_grid(context, shown));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  Widget _grid(BuildContext context, List<PostAttachment> shown) {
    final m = CImageMessages.of(context);
    Widget tile(int i, {String? overlay}) {
      final a = shown[i];
      return Semantics(
        button: true,
        label: a.isVideo
            ? m.playVideo(i + 1, shown.length)
            : a.altText ?? m.showImage(i + 1, shown.length),
        child: GestureDetector(
          onTap: a.isVideo && shown.length == 1
              ? () => playVideo(context, url: a.url, hlsUrl: a.hlsUrl)
              : () => openLightbox(context, shown, i),
          child: Stack(
            fit: StackFit.expand,
            children: [
              NetImage(
                a.isVideo ? a.posterUrl : (a.thumb ?? a.display),
                semanticLabel: a.altText,
              ),
              if (a.isVideo)
                const Center(
                  child: Icon(
                    Icons.play_circle_fill,
                    size: 44,
                    color: Colors.white70,
                  ),
                ),
              if (overlay != null)
                ColoredBox(
                  color: Colors.black45,
                  child: Center(
                    child: Text(
                      overlay,
                      style: const TextStyle(color: Colors.white, fontSize: 22),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    final radius = BorderRadius.circular(8);
    if (shown.length == 1) {
      final a = shown.first;
      final ratio = (a.width != null && a.height != null && a.height! > 0)
          ? (a.width! / a.height!).clamp(0.6, 2.0)
          : 4 / 3;
      return SkinPhotoFrame(
        classicRadius: radius,
        child: AspectRatio(aspectRatio: ratio, child: tile(0)),
      );
    }
    final count = shown.length > 4 ? 4 : shown.length;
    return SkinPhotoFrame(
      classicRadius: radius,
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 0; i < count; i++)
            tile(
              i,
              overlay: i == 3 && shown.length > 4
                  ? '+${shown.length - 4}'
                  : null,
            ),
        ],
      ),
    );
  }
}

class _PendingVideo extends StatelessWidget {
  const _PendingVideo({
    required this.attachment,
    this.onRemove,
    this.removeLabel,
  });

  final PostAttachment attachment;
  final VoidCallback? onRemove;
  final String? removeLabel;

  @override
  Widget build(BuildContext context) {
    final m = CVideoMessages.of(context);
    final failed = attachment.status == 'failed';
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(failed ? Icons.error_outline : Icons.hourglass_top),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              failed
                  ? '${attachment.filename} · ${m.processingFailed}'
                  : m.processing,
            ),
          ),
          if (failed && onRemove != null && removeLabel != null)
            TextButton(onPressed: onRemove, child: Text(removeLabel!)),
        ],
      ),
    );
  }
}

/// Audio players and file rows.
class AttachedFiles extends StatelessWidget {
  const AttachedFiles({super.key, required this.attachments});

  final List<PostAttachment> attachments;

  @override
  Widget build(BuildContext context) {
    final rows = attachments.where((a) => !a.isMedia).toList();
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final a in rows)
          if (a.isAudio && a.url != null)
            AudioTile(attachment: a)
          else
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: const Icon(Icons.insert_drive_file_outlined),
              title: Text(
                a.filename,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: a.status == 'processing'
                  ? Text(CAttachmentsMessages.of(context).processing)
                  : null,
              onTap: a.url == null ? null : () => openLink(a.url!),
            ),
      ],
    );
  }
}

/// An audio attachment: play/pause, position and speed (1, 1.5, 2, 0.5).
class AudioTile extends StatefulWidget {
  const AudioTile({super.key, required this.attachment});

  final PostAttachment attachment;

  @override
  State<AudioTile> createState() => _AudioTileState();
}

class _AudioTileState extends State<AudioTile> {
  static const _speeds = [1.0, 1.5, 2.0, 0.5];

  // Made on the first play, so a list of posts opens no audio sessions.
  AudioPlayer? _player;
  PlayerState _state = PlayerState.stopped;
  Duration _position = Duration.zero;
  Duration? _duration;
  int _speed = 0;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    final s = widget.attachment.durationSeconds;
    if (s != null) _duration = Duration(seconds: s);
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  AudioPlayer _ensure() {
    final p = _player;
    if (p != null) return p;
    final player = AudioPlayer();
    player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _state = s);
    });
    player.onPositionChanged.listen((d) {
      if (mounted) setState(() => _position = d);
    });
    player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    return _player = player;
  }

  Future<void> _toggle() async {
    final p = _ensure();
    try {
      if (_state == PlayerState.playing) {
        await p.pause();
      } else if (_state == PlayerState.paused) {
        await p.resume();
      } else {
        await p.play(UrlSource(resolveUrl(widget.attachment.url)!));
        await p.setPlaybackRate(_speeds[_speed]);
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final m = CAudioMessages.of(context);
    final a = widget.attachment;
    if (a.unplayable || _failed) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.audiotrack_outlined),
        title: Text(a.filename),
        subtitle: Text(m.unplayable),
        onTap: a.url == null ? null : () => openLink(a.url!),
      );
    }
    final playing = _state == PlayerState.playing;
    final total = _duration ?? Duration.zero;
    final max = total.inMilliseconds.toDouble();
    return Row(
      children: [
        IconButton(
          tooltip: playing ? m.pause : m.play,
          icon: Icon(playing ? Icons.pause : Icons.play_arrow),
          onPressed: _toggle,
        ),
        Expanded(
          child: Slider(
            semanticFormatterCallback: (_) => m.position,
            value: max <= 0
                ? 0
                : _position.inMilliseconds.toDouble().clamp(0, max),
            max: max <= 0 ? 1 : max,
            onChanged: _player == null || max <= 0
                ? null
                : (v) => _player!.seek(Duration(milliseconds: v.round())),
          ),
        ),
        Text('${_fmt(_position)} / ${_fmt(total)}'),
        TextButton(
          onPressed: () {
            setState(() => _speed = (_speed + 1) % _speeds.length);
            _player?.setPlaybackRate(_speeds[_speed]);
          },
          child: Text(
            '${_speeds[_speed]}×',
            semanticsLabel: m.speed(_speeds[_speed].toString()),
          ),
        ),
      ],
    );
  }
}

/// The full-screen viewer (Theta's `ImageLightbox`): pages through images
/// and videos with arrows, keys and swipes; Escape closes.
Future<void> openLightbox(
  BuildContext context,
  List<PostAttachment> media,
  int index,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => _Lightbox(media: media, initial: index),
  ),
);

class _Lightbox extends StatefulWidget {
  const _Lightbox({required this.media, required this.initial});

  final List<PostAttachment> media;
  final int initial;

  @override
  State<_Lightbox> createState() => _LightboxState();
}

class _LightboxState extends State<_Lightbox> {
  late final _controller = PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int delta) {
    final next = _index + delta;
    if (next < 0 || next >= widget.media.length) return;
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = CImageMessages.of(context);
    final total = widget.media.length;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _go(-1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _go(1),
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.maybePop(context),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            leading: IconButton(
              tooltip: m.closeViewer,
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.maybePop(context),
            ),
            title: total > 1 ? Text(m.position(_index + 1, total)) : null,
          ),
          body: Stack(
            children: [
              PageView.builder(
                controller: _controller,
                itemCount: total,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final a = widget.media[i];
                  if (a.isVideo) {
                    return Center(
                      child: GestureDetector(
                        onTap: () =>
                            playVideo(context, url: a.url, hlsUrl: a.hlsUrl),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            NetImage(
                              a.posterUrl,
                              fit: BoxFit.contain,
                              semanticLabel: a.altText,
                            ),
                            Icon(
                              Icons.play_circle_fill,
                              size: 72,
                              color: Colors.white70,
                              semanticLabel: m.playVideo(i + 1, total),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return InteractiveViewer(
                    child: Center(
                      child: NetImage(
                        a.display,
                        fit: BoxFit.contain,
                        semanticLabel: a.altText,
                      ),
                    ),
                  );
                },
              ),
              if (total > 1 && _index > 0)
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    tooltip: m.previous,
                    color: Colors.white,
                    icon: const Icon(Icons.chevron_left, size: 40),
                    onPressed: () => _go(-1),
                  ),
                ),
              if (total > 1 && _index < total - 1)
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: m.next,
                    color: Colors.white,
                    icon: const Icon(Icons.chevron_right, size: 40),
                    onPressed: () => _go(1),
                  ),
                ),
              if (widget.media[_index].altText != null)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    color: Colors.black54,
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      widget.media[_index].altText!,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

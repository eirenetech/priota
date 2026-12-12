import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

void registerLinuxVideoPlayer() {
  if (!kIsWeb && Platform.isLinux) {
    VideoPlayerPlatform.instance = _LinuxVideoPlayer();
  }
}

/// The error code when GStreamer lacks a plugin for a video: its
/// `details` are the missing plugins' names, as GStreamer describes them.
const kMissingPluginsCode = 'missingPlugins';

/// The error code when GStreamer itself (or its base plugins) is missing.
const kGStreamerMissingCode = 'gstreamerMissing';

/// Whether [error] means GStreamer needs more installed.
bool isMissingGStreamer(Object? error) =>
    error is PlatformException &&
    (error.code == kMissingPluginsCode || error.code == kGStreamerMissingCode);

/// Makes GStreamer look for its plugins again, after the reader installed
/// some. Does nothing off Linux.
Future<void> rescanGStreamer() async {
  if (kIsWeb || !Platform.isLinux) return;
  try {
    await const MethodChannel('priota/linux_video')
        .invokeMethod<void>('rescan');
  } on PlatformException {
    // An older runner: a restart finds them.
  } on MissingPluginException {
    // Not the app's runner (tests).
  }
}

class _LinuxVideoPlayer extends VideoPlayerPlatform {
  static const _channel = MethodChannel('priota/linux_video');

  @override
  Future<void> init() => _channel.invokeMethod<void>('init');

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) =>
      _channel.invokeMethod<int>('create', options.dataSource.uri);

  Future<void> _command(String method, int id, [Object? value]) =>
      _channel.invokeMethod<void>(method, {'id': id, 'value': value});

  @override
  Future<void> dispose(int playerId) => _command('dispose', playerId);

  @override
  Future<void> play(int playerId) => _command('play', playerId);

  @override
  Future<void> pause(int playerId) => _command('pause', playerId);

  @override
  Future<void> seekTo(int playerId, Duration position) =>
      _command('seek', playerId, position.inMilliseconds);

  @override
  Future<void> setLooping(int playerId, bool looping) =>
      _command('loop', playerId, looping);

  @override
  Future<void> setVolume(int playerId, double volume) =>
      _command('volume', playerId, volume);

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) =>
      _command('rate', playerId, speed);

  @override
  Future<Duration> getPosition(int playerId) async {
    final milliseconds = await _channel.invokeMethod<int>('position', {
      'id': playerId,
    });
    return Duration(milliseconds: milliseconds ?? 0);
  }

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      Texture(textureId: options.playerId);

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) {
    var initialized = false;
    var buffering = false;
    var ended = false;
    var failed = false;
    // Cancel the polling stream when the controller closes, including while
    // nothing about playback is changing.
    final updates =
        Stream<void>.periodic(
          const Duration(milliseconds: 150),
          (_) {},
        ).asyncMap((_) async {
          if (failed) return const <VideoEvent>[];
          final status = await _channel.invokeMapMethod<String, Object?>(
            'status',
            {'id': playerId},
          );
          if (status == null) return const <VideoEvent>[];
          if (status['failed'] == true) {
            failed = true;
            final missing = [
              for (final m in (status['missing'] as List?) ?? const [])
                if (m is String) m,
            ];
            if (status['missingPlugin'] == true || missing.isNotEmpty) {
              throw PlatformException(
                code: kMissingPluginsCode,
                message: 'GStreamer lacks a plugin for the video.',
                details: missing,
              );
            }
            throw PlatformException(
              code: 'videoUnavailable',
              message: 'GStreamer could not play the video.',
            );
          }

          final events = <VideoEvent>[];
          final width = status['width'] as int;
          final height = status['height'] as int;
          if (!initialized && width > 0 && height > 0) {
            initialized = true;
            events.add(
              VideoEvent(
                eventType: VideoEventType.initialized,
                size: Size(width.toDouble(), height.toDouble()),
                duration: Duration(milliseconds: status['duration'] as int),
              ),
            );
          }
          final isBuffering = status['buffering'] == true;
          if (buffering != isBuffering) {
            buffering = isBuffering;
            events.add(
              VideoEvent(
                eventType: buffering
                    ? VideoEventType.bufferingStart
                    : VideoEventType.bufferingEnd,
              ),
            );
          }
          final isEnded = status['ended'] == true;
          if (isEnded && !ended) {
            events.add(VideoEvent(eventType: VideoEventType.completed));
          }
          ended = isEnded;
          return events;
        });
    return updates.expand((events) => events);
  }
}

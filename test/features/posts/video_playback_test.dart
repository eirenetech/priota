import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/widgets/media.dart';
import 'package:priota/ui/linux_video_player.dart';
import 'package:priota/ui/post_parts.dart';

import '../../ui/skin_harness.dart';
import 'posts_fixtures.dart';

class _VideoPlatform extends VideoPlayerPlatform {
  final sources = <DataSource>[];
  final players = <int, StreamController<VideoEvent>>{};
  final played = <int>[];

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    sources.add(options.dataSource);
    final id = sources.length;
    players[id] = StreamController<VideoEvent>.broadcast();
    return id;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => players[playerId]!.stream;

  @override
  Future<void> dispose(int playerId) async => players.remove(playerId)?.close();

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> pause(int playerId) async {}

  @override
  Future<void> play(int playerId) async => played.add(playerId);

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      Texture(textureId: options.playerId);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _VideoPlatform video;
  setUp(() {
    final original = VideoPlayerPlatform.instance;
    video = _VideoPlatform();
    VideoPlayerPlatform.instance = video;
    addTearDown(() => VideoPlayerPlatform.instance = original);
  });

  final attachment = {
    'id': 42,
    'kind': 'video',
    'status': 'ready',
    'url': '/api/v1/media/42/full',
    'hlsUrl': 'https://media.example.org/stream',
  };
  final initialized = VideoEvent(
    eventType: VideoEventType.initialized,
    duration: const Duration(seconds: 15),
    size: const Size(480, 854),
  );

  testWidgets('a video opens directly from a post and tries HLS if needed', (
    tester,
  ) async {
    await pumpSkinned(
      tester,
      Scaffold(
        body: ListView(
          children: [
            MediaGrid(attachments: [PostAttachment(attachment)]),
          ],
        ),
      ),
      skin: testedSkins.first,
      client: FakeTheta({}).client,
    );
    await tester.tap(find.byIcon(Icons.play_circle_fill));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(video.sources.single.uri, endsWith('/api/v1/media/42/full'));
    expect(video.sources.single.httpHeaders, isEmpty);
    video.players[1]!.addError(
      PlatformException(code: 'videoUnavailable', message: 'Cannot play MP4'),
    );
    await tester.pump();

    expect(video.sources.last.uri, 'https://media.example.org/stream');
    expect(video.sources.last.formatHint, VideoFormat.hls);
    video.players[2]!.add(initialized);
    await tester.pump();
    expect(find.byType(VideoPlayer), findsOneWidget);
    expect(video.played, [2]);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(VideoPlayer), findsNothing);
  });

  testWidgets('post preview can open a video with only a streaming URL', (
    tester,
  ) async {
    await pumpSkinned(
      tester,
      Scaffold(
        body: AttachmentsView(
          attachments: [
            Attachment.fromJson({
              ...attachment,
              'url': null,
              'filename': 'Clip',
            }),
          ],
        ),
      ),
      skin: testedSkins.first,
      client: FakeTheta({}).client,
    );
    await tester.tap(find.text('Clip'));
    await tester.pump();
    expect(video.sources.single.uri, 'https://media.example.org/stream');
    video.players[1]!.add(initialized);
    await tester.pumpAndSettle();
    expect(find.byType(VideoPlayer), findsOneWidget);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
  });

  test('Linux releases a paused video with no new playback events', () async {
    const channel = MethodChannel('priota/linux_video');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var statusReads = 0;
    var disposed = false;
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'create':
          return 1;
        case 'status':
          statusReads++;
          return {
            'width': 480,
            'height': 854,
            'duration': 15000,
            'failed': false,
            'buffering': false,
            'ended': false,
          };
        case 'dispose':
          disposed = true;
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    registerLinuxVideoPlayer();
    final controller = VideoPlayerController.networkUrl(
      Uri.parse('https://media.example.org/clip.mp4'),
    );
    await controller.initialize().timeout(const Duration(seconds: 2));
    expect(controller.value.isInitialized, isTrue);

    await controller.dispose().timeout(const Duration(seconds: 2));
    final readsAtClose = statusReads;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(disposed, isTrue);
    expect(statusReads, readsAtClose);
  }, skip: !Platform.isLinux);
}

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
import 'package:priota/ui/gstreamer_help.dart';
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

  group('GStreamer lacks a plugin (Linux)', () {
    const ubuntu =
        'NAME="Ubuntu"\nID=ubuntu\nID_LIKE=debian\nVERSION_ID="24.04"\n';

    test('the install command follows the distribution', () {
      expect(gstreamerInstallCommand(ubuntu), startsWith('sudo apt install'));
      expect(
        gstreamerInstallCommand('ID=linuxmint\nID_LIKE="ubuntu debian"\n'),
        contains('gstreamer1.0-libav'),
      );
      expect(gstreamerInstallCommand('ID=debian\n'), contains('apt'));
      expect(
        gstreamerInstallCommand('ID=pop\nID_LIKE="ubuntu debian"'),
        contains('apt'),
      );
      expect(
        gstreamerInstallCommand('ID=fedora\nVERSION_ID=41\n'),
        'sudo dnf install gstreamer1-plugins-good '
        'gstreamer1-plugins-bad-free gstreamer1-plugin-openh264',
      );
      expect(gstreamerInstallCommand("ID='arch'\n"), contains('pacman'));
      expect(
        gstreamerInstallCommand('ID=manjaro\nID_LIKE=arch\n'),
        contains('gst-libav'),
      );
      expect(
        gstreamerInstallCommand(
          'ID="opensuse-tumbleweed"\nID_LIKE="opensuse suse"',
        ),
        isNull,
      );
      expect(gstreamerInstallCommand(''), isNull);
    });

    Future<void> openVideo(WidgetTester tester) async {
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
    }

    void missing(int player, List<String> parts) =>
        video.players[player]!.addError(
          PlatformException(
            code: kMissingPluginsCode,
            message: 'GStreamer lacks a plugin for the video.',
            details: parts,
          ),
        );

    testWidgets('says what is missing and how to install it', (tester) async {
      final original = readOsRelease;
      readOsRelease = () async => ubuntu;
      addTearDown(() => readOsRelease = original);
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      // On Linux "Prøv igen" asks the runner to rescan GStreamer's plugins.
      const linuxVideo = MethodChannel('priota/linux_video');
      final rescans = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        linuxVideo,
        (call) async {
          rescans.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          linuxVideo,
          null,
        ),
      );

      await openVideo(tester);
      missing(1, ['H.264 (High Profile) decoder']);
      await tester.pump();
      // HLS needs the same decoder.
      missing(2, [
        'H.264 (High Profile) decoder',
        'MPEG-2 Transport Stream demuxer',
      ]);
      await tester.pumpAndSettle();

      expect(
        find.text('Der mangler noget for at afspille video'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Der mangler: H.264 (High Profile) decoder, '
          'MPEG-2 Transport Stream demuxer.',
        ),
        findsOneWidget,
      );
      final command = gstreamerInstallCommand(ubuntu)!;
      expect(find.text(command), findsOneWidget);
      await tester.tap(find.byTooltip('Kopiér kommandoen'));
      await tester.pump();
      expect(copied, command);
      expect(find.text('Åbn i browseren'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Installed: "Prøv igen" starts over, and this time it plays.
      await tester.tap(find.text('Prøv igen'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(video.sources, hasLength(3));
      expect(rescans, Platform.isLinux ? ['rescan'] : isEmpty);
      video.players[3]!.add(initialized);
      await tester.pump();
      expect(find.byType(VideoPlayer), findsOneWidget);
      expect(
        find.text('Der mangler noget for at afspille video'),
        findsNothing,
      );

      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
    });

    testWidgets('an unknown distribution gets the packages by name', (
      tester,
    ) async {
      final original = readOsRelease;
      readOsRelease = () async => 'ID=gentoo\n';
      addTearDown(() => readOsRelease = original);
      await openVideo(tester);
      missing(1, const []);
      await tester.pump();
      missing(2, const []);
      await tester.pumpAndSettle();
      expect(
        find.text('Der mangler noget for at afspille video'),
        findsOneWidget,
      );
      expect(find.textContaining('med din pakkehåndtering'), findsOneWidget);
      expect(find.byTooltip('Kopiér kommandoen'), findsNothing);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
    });

    testWidgets('other failures still say only that it cannot play', (
      tester,
    ) async {
      await openVideo(tester);
      video.players[1]!.addError(
        PlatformException(code: 'videoUnavailable', message: 'x'),
      );
      await tester.pump();
      video.players[2]!.addError(
        PlatformException(code: 'videoUnavailable', message: 'x'),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Der mangler noget for at afspille video'),
        findsNothing,
      );
      expect(find.byType(GStreamerHelp), findsNothing);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
    });

    test('the Linux player reports missing plugins', () async {
      const channel = MethodChannel('priota/linux_video');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'create':
            return 1;
          case 'status':
            return {
              'width': 0,
              'height': 0,
              'duration': 0,
              'failed': true,
              'missingPlugin': true,
              'missing': ['H.264 (High Profile) decoder'],
              'buffering': false,
              'ended': false,
            };
        }
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      registerLinuxVideoPlayer();
      final controller = VideoPlayerController.networkUrl(
        Uri.parse('https://media.example.org/clip.mp4'),
      );
      Object? error;
      try {
        await controller.initialize().timeout(const Duration(seconds: 2));
      } catch (e) {
        error = e;
      }
      expect(isMissingGStreamer(error), isTrue);
      expect((error! as PlatformException).details, [
        'H.264 (High Profile) decoder',
      ]);
      await controller.dispose();
    }, skip: !Platform.isLinux);
  });
}

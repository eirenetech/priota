import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/settings/privacy_api.dart';
import 'package:priota/features/settings/privacy_models.dart';
import 'package:priota/features/settings/privacy_screen.dart';

import 'harness.dart';

Map<String, dynamic> blockJson(int id, String name) => {
  'user': userJson(id, name),
  'createdAt': '2026-11-01T10:00:00.000Z',
};

Map<String, dynamic> exportJson(
  int id,
  String status, {
  String? expiresAt = '2099-01-01T00:00:00.000Z',
}) => {
  'id': id,
  'status': status,
  'filesize': 5 * 1024 * 1024,
  'requestedAt': '2026-12-01T10:00:00.000Z',
  'completedAt': status == 'ready' ? '2026-12-01T10:05:00.000Z' : null,
  'expiresAt': status == 'ready' ? expiresAt : null,
};

void main() {
  setUpHarness();

  group('PrivacyApi', () {
    test('blocks: GET /me/blocks, paged and parsed', () async {
      final theta = FakeTheta(
        (req, path) => path == '/me/blocks'
            ? ok([
                blockJson(5, 'Bo Blok'),
              ], page: pageInfo(next: 'c2', hasMore: true))
            : null,
      );
      final page = await theta.api().blocks();
      expect(page.items.single.user.id, 5);
      expect(page.items.single.user.name, 'Bo Blok');
      expect(page.items.single.createdAt, isNotNull);
      expect(page.nextCursor, 'c2');
      expect(
        theta.last('/me/blocks', 'GET').url.queryParameters['limit'],
        '50',
      );
    });

    test('unblockUser: DELETE /me/blocks/{userId}', () async {
      final theta = FakeTheta(
        (req, path) => path == '/me/blocks/5' && req.method == 'DELETE'
            ? http.Response('', 204)
            : null,
      );
      await theta.api().unblockUser(5);
      expect(theta.calls('/me/blocks/5', 'DELETE'), hasLength(1));
    });

    test('setDmSharedGroupsOnly: PATCH /me', () async {
      final theta = FakeTheta(
        (req, path) => path == '/me' && req.method == 'PATCH'
            ? ok(meJson(extra: {'dmSharedGroupsOnly': true}))
            : null,
      );
      final me = await theta.api().setDmSharedGroupsOnly(true);
      expect(FakeTheta.body(theta.last('/me', 'PATCH')), {
        'dmSharedGroupsOnly': true,
      });
      expect(me?['dmSharedGroupsOnly'], true);
    });

    test('dataExports and requestDataExport', () async {
      final theta = FakeTheta((req, path) {
        if (path != '/me/data-exports') return null;
        if (req.method == 'POST') {
          return jsonResponse(envelope(exportJson(9, 'pending')), 201);
        }
        return ok([exportJson(8, 'ready'), exportJson(7, 'failed')]);
      });
      final api = theta.api();
      final list = await api.dataExports();
      expect(list.map((e) => e.id), [8, 7]);
      expect(list.first.isDownloadable(DateTime(2026)), isTrue);
      expect(list.last.isFailed, isTrue);

      final created = await api.requestDataExport(
        const DataExportInclude(videos: false, files: false),
      );
      expect(created.isPending, isTrue);
      expect(FakeTheta.body(theta.last('/me/data-exports', 'POST')), {
        'include': {
          'images': true,
          'videos': false,
          'files': false,
          'videoOriginals': false,
        },
      });
    });

    test('downloadDataExport streams the zip with the token', () async {
      late http.BaseRequest seen;
      final client = MockClient((req) async {
        seen = req;
        return http.Response.bytes([1, 2, 3], 200);
      });
      final api = ApiClient()..token = 'tok';
      final dir = await Directory.systemTemp.createTemp('priota');
      addTearDown(() => dir.delete(recursive: true));
      final file = await api.downloadDataExport(
        8,
        File('${dir.path}/x.zip'),
        client: client,
      );
      expect(seen.url.path, '/api/v1/me/data-exports/8/download');
      expect(seen.headers['Authorization'], 'Bearer tok');
      expect(await file.readAsBytes(), [1, 2, 3]);
    });

    test('downloadDataExport: an error status throws', () async {
      final client = MockClient((req) async => http.Response('', 410));
      final dir = await Directory.systemTemp.createTemp('priota');
      addTearDown(() => dir.delete(recursive: true));
      expect(
        () => ApiClient().downloadDataExport(
          8,
          File('${dir.path}/x.zip'),
          client: client,
        ),
        throwsA(isA<ApiException>()),
      );
    });
  });

  testWidgets('privacy fits a 400 px window', (tester) async {
    final theta = FakeTheta((req, path) {
      if (path == '/me/blocks') {
        return ok([blockJson(5, 'Bo Blok')], page: pageInfo());
      }
      if (path == '/me/data-exports') return ok([exportJson(8, 'ready')]);
      return null;
    }, me: meJson(extra: {'dmSharedGroupsOnly': false}));
    await pumpRoutes(
      tester,
      theta,
      routes: [GoRoute(path: '/p', builder: (c, s) => const PrivacyScreen())],
      location: '/p',
      size: const Size(400, 800),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Bo Blok'), findsOneWidget);
  });

  group('PrivacyScreen', () {
    FakeTheta theta0({
      List<Map<String, dynamic>>? exports,
      int postStatus = 201,
    }) => FakeTheta((req, path) {
      if (path == '/me/blocks' && req.method == 'GET') {
        return ok([blockJson(5, 'Bo Blok')], page: pageInfo());
      }
      if (path == '/me/blocks/5') return http.Response('', 204);
      if (path == '/me' && req.method == 'PATCH') {
        return ok(meJson(extra: {'dmSharedGroupsOnly': true}));
      }
      if (path == '/me/data-exports') {
        if (req.method == 'POST') {
          return postStatus == 409
              ? apiError('conflict', 'Allerede bestilt', 409)
              : jsonResponse(envelope(exportJson(9, 'pending')), 201);
        }
        return ok(exports ?? []);
      }
      return null;
    }, me: meJson(extra: {'dmSharedGroupsOnly': false}));

    testWidgets('who can message, blocked people, unblock', (tester) async {
      final theta = theta0();
      await pumpScreen(tester, theta, const PrivacyScreen());

      expect(find.text('Hvem kan skrive til dig'), findsOneWidget);
      expect(find.text('Bo Blok'), findsOneWidget);

      await tester.tap(find.text('Kun folk jeg deler en gruppe med'));
      await tester.pumpAndSettle();
      expect(FakeTheta.body(theta.last('/me', 'PATCH')), {
        'dmSharedGroupsOnly': true,
      });

      await tester.ensureVisible(find.text('Fjern blokering'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fjern blokering'));
      await tester.pumpAndSettle();
      expect(theta.calls('/me/blocks/5', 'DELETE'), hasLength(1));
      expect(find.text('Bo Blok'), findsNothing);
      expect(find.text('Du har ikke blokeret nogen.'), findsOneWidget);
    });

    testWidgets('data export: ready file and ordering a new one', (
      tester,
    ) async {
      final theta = theta0(exports: [exportJson(8, 'ready')]);
      await pumpScreen(tester, theta, const PrivacyScreen());

      expect(find.text('Hent zip-fil'), findsOneWidget);
      await tester.ensureVisible(find.text('Videoer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Videoer'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Bestil ny'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bestil ny'));
      await tester.pumpAndSettle();

      final body = FakeTheta.body(theta.last('/me/data-exports', 'POST'));
      expect(body['include'], {
        'images': true,
        'videos': false,
        'files': true,
        'videoOriginals': false,
      });
      // The new export is pending: no choices, the "we are building" line.
      expect(find.textContaining('Vi samler dine data'), findsOneWidget);
      expect(find.text('Bestil ny'), findsNothing);
    });

    testWidgets('data export: an export already ordered says so', (
      tester,
    ) async {
      final theta = theta0(postStatus: 409);
      await pumpScreen(tester, theta, const PrivacyScreen());
      await tester.ensureVisible(find.text('Bestil eksport'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bestil eksport'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Du har allerede bestilt en eksport. Du får en mail, når den er klar.',
        ),
        findsOneWidget,
      );
    });
  });
}

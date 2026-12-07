import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/features/groups/group_media_screen.dart';

import 'helpers.dart';

Map<String, dynamic> mediaJson(
  int id, {
  String kind = 'image',
  String status = 'ready',
  String? url = '',
  String? postTitle = 'Sommerfest',
}) => {
  'id': id,
  'uploadId': 200 + id,
  'kind': kind,
  'position': 0,
  'status': status,
  'url': url,
  'renditions': kind == 'image'
      ? {'thumb': '', 'grid': '', 'display': ''}
      : null,
  'posterUrl': null,
  'filename': kind == 'video' ? 'film.mp4' : 'billede.jpg',
  'altText': null,
  'postId': 40 + id,
  'postTitle': postTitle,
  'createdAt': '2026-11-02T10:00:00.000Z',
  'author': id == 3 ? null : userJson(2, 'Anna Andersen'),
};

void main() {
  setUp(setUpTestEnv);

  http.Response? group(http.Request req, String path) {
    if (path == '/groups/naboer' && req.method == 'GET') {
      return ok(groupJson(status: 'active'));
    }
    return null;
  }

  testWidgets('tiles for ready images and videos; the rest left out', (
    tester,
  ) async {
    final log = <http.Request>[];
    await pumpScreen(
      tester,
      const GroupMediaScreen(slug: 'naboer'),
      client: fakeApi(log, (req, path) {
        if (path == '/groups/naboer/attachments') {
          return list([
            mediaJson(1),
            mediaJson(2, kind: 'video'),
            mediaJson(3),
            mediaJson(4, status: 'processing'),
            mediaJson(5, kind: 'file'),
            mediaJson(6, url: null),
          ], next: 'c2');
        }
        return group(req, path);
      }),
    );
    await settle(tester);

    final req = log.firstWhere(
      (r) => apiPath(r) == '/groups/naboer/attachments',
    );
    expect(req.url.queryParameters.containsKey('kind'), isFalse);

    // Two with an author, one anonymous.
    expect(find.text('Anna Andersen'), findsNWidgets(2));
    expect(find.text('Anonym'), findsOneWidget);
    expect(find.byIcon(Icons.play_circle_fill), findsOneWidget);

    // More pages: the button asks with the cursor.
    await tester.tap(find.text('Vis flere'));
    await settle(tester);
    expect(
      log.any(
        (r) =>
            apiPath(r) == '/groups/naboer/attachments' &&
            r.url.queryParameters['cursor'] == 'c2',
      ),
      isTrue,
    );
  });

  testWidgets('the lightbox goes to the post', (tester) async {
    final log = <http.Request>[];
    final pushed = <String>[];
    await pumpScreen(
      tester,
      const GroupMediaScreen(slug: 'naboer'),
      pushed: pushed,
      client: fakeApi(log, (req, path) {
        if (path == '/groups/naboer/attachments') return list([mediaJson(1)]);
        return group(req, path);
      }),
    );
    await settle(tester);
    await tester.tap(
      find
          .descendant(of: find.byType(GridView), matching: find.byType(InkWell))
          .first,
    );
    await settle(tester);
    expect(find.text('Sommerfest'), findsOneWidget);
    await tester.tap(find.text('Gå til opslag'));
    await settle(tester);
    expect(pushed, contains('/grupper/naboer/opslag/41'));
  });

  testWidgets('empty gallery', (tester) async {
    final log = <http.Request>[];
    await pumpScreen(
      tester,
      const GroupMediaScreen(slug: 'naboer'),
      client: fakeApi(log, group),
    );
    await settle(tester);
    expect(find.textContaining('Ingen'), findsWidgets);
    expect(find.byIcon(Icons.play_circle_fill), findsNothing);
  });
}

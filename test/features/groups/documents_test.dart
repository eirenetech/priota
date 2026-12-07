import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/groups/documents_api.dart';
import 'package:priota/features/groups/group_documents_screen.dart';

import 'helpers.dart';

Map<String, dynamic> docJson(
  int id, {
  String title = 'Referat.pdf',
  bool canDelete = false,
  Map<String, dynamic>? folder,
  Map<String, dynamic>? group,
}) => {
  'id': id,
  'title': title,
  'uploadId': 100 + id,
  'filename': title,
  'extension': 'pdf',
  'filesize': 2621440,
  'url': 'https://files.example/$id.pdf',
  'uploadedBy': userJson(2, 'Anna Andersen'),
  'folder': folder,
  'createdAt': '2026-11-02T10:00:00.000Z',
  'can': {'delete': canDelete},
  'group': ?group,
};

void main() {
  setUp(setUpTestEnv);

  group('DocumentsApi', () {
    late List<http.Request> log;
    late ApiClient api;

    setUp(() {
      log = [];
      api = ApiClient(
        httpClient: fakeApi(log, (req, path) {
          if (path == '/groups/7/documents/folders' && req.method == 'GET') {
            return ok([
              {'id': 3, 'name': 'Referater', 'documentCount': 2},
            ]);
          }
          if (path == '/groups/7/documents' && req.method == 'GET') {
            return list([docJson(1)], next: 'c2');
          }
          if (path == '/documents/1' && req.method == 'GET') {
            return ok(
              docJson(1, group: {'id': 7, 'slug': 'naboer', 'name': 'N'}),
            );
          }
          if (path == '/groups/7/documents' && req.method == 'POST') {
            return ok(docJson(2));
          }
          if (path == '/groups/7/documents/folders' && req.method == 'POST') {
            return ok({'id': 4, 'name': 'Ny', 'documentCount': 0});
          }
          if (path == '/groups/naboer/attachments') {
            return list([
              {
                'id': 1,
                'kind': 'image',
                'status': 'ready',
                'url': '',
                'renditions': null,
                'filename': 'a.jpg',
                'postId': 5,
                'createdAt': '2026-11-02T10:00:00.000Z',
                'author': null,
              },
            ]);
          }
          return null;
        }),
      )..token = 't';
    });

    test('folders', () async {
      final folders = await api.fetchDocumentFolders(7);
      expect(folders.single.name, 'Referater');
      expect(folders.single.documentCount, 2);
    });

    test('documents at the root send an empty folderId', () async {
      final page = await api.fetchDocuments(7, folderId: '');
      expect(page.items.single.title, 'Referat.pdf');
      expect(page.nextCursor, 'c2');
      final q = log.single.url.queryParameters;
      expect(q['folderId'], '');
      expect(q['limit'], '100');
      expect(q.containsKey('q'), isFalse);
    });

    test('a search leaves folderId out', () async {
      await api.fetchDocuments(7, q: 'referat', cursor: 'c2');
      final q = log.single.url.queryParameters;
      expect(q['q'], 'referat');
      expect(q['cursor'], 'c2');
      expect(q.containsKey('folderId'), isFalse);
    });

    test('one document', () async {
      final d = await api.fetchDocument(1);
      expect(d.group?.slug, 'naboer');
      expect(d.uploadedBy?.name, 'Anna Andersen');
    });

    test('create a document', () async {
      await api.createDocument(7, uploadId: 55, title: 'x.pdf', folderId: 3);
      final r = log.single;
      expect(r.method, 'POST');
      expect(jsonDecode(r.body), {
        'uploadId': 55,
        'title': 'x.pdf',
        'folderId': 3,
      });
    });

    test('create at the root sends folderId null', () async {
      await api.createDocument(7, uploadId: 55, title: 'x.pdf');
      expect(jsonDecode(log.single.body)['folderId'], isNull);
      expect(
        (jsonDecode(log.single.body) as Map).containsKey('folderId'),
        isTrue,
      );
    });

    test('patch sends only the changed keys', () async {
      await api.patchDocument(1, {'folderId': null});
      expect(log.single.method, 'PATCH');
      expect(apiPath(log.single), '/documents/1');
      expect(jsonDecode(log.single.body), {'folderId': null});
    });

    test('delete a document', () async {
      await api.deleteDocument(1);
      expect(log.single.method, 'DELETE');
      expect(apiPath(log.single), '/documents/1');
    });

    test('folders: create, rename, delete', () async {
      final f = await api.createDocumentFolder(7, 'Ny');
      expect(f?.id, 4);
      await api.renameDocumentFolder(7, 4, 'Nyt navn');
      await api.deleteDocumentFolder(7, 4);
      expect(log.map((r) => '${r.method} ${apiPath(r)}'), [
        'POST /groups/7/documents/folders',
        'PATCH /groups/7/documents/folders/4',
        'DELETE /groups/7/documents/folders/4',
      ]);
      expect(jsonDecode(log[0].body), {'name': 'Ny'});
      expect(jsonDecode(log[1].body), {'name': 'Nyt navn'});
    });

    test('media: no kind parameter', () async {
      final page = await api.fetchGroupMedia('naboer');
      expect(page.items.single.postId, 5);
      expect(log.single.url.queryParameters.containsKey('kind'), isFalse);
    });
  });

  group('documents page', () {
    http.Response? docsHandler(
      http.Request req,
      String path, {
      Map<String, bool>? can,
      int documentCount = 2,
      bool empty = false,
      bool canDelete = false,
    }) {
      if (path == '/groups/naboer' && req.method == 'GET') {
        return ok(
          groupJson(
            status: 'active',
            documentCount: documentCount,
            can: can ?? groupCan(),
          ),
        );
      }
      if (path == '/groups/7/documents/folders') {
        return ok(
          empty
              ? []
              : [
                  {'id': 3, 'name': 'Referater', 'documentCount': 1},
                ],
        );
      }
      if (path == '/groups/7/documents') {
        if (empty) return list(const []);
        final folderId = req.url.queryParameters['folderId'];
        if (folderId == '3') {
          return list([
            docJson(
              9,
              title: 'Mappefil.pdf',
              folder: {'id': 3, 'name': 'Referater'},
            ),
          ]);
        }
        if (req.url.queryParameters['q'] == 'intet') return list(const []);
        return list([docJson(1, canDelete: canDelete)]);
      }
      return null;
    }

    testWidgets('a member: folders, loose files, no upload rights', (
      tester,
    ) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupDocumentsScreen(slug: 'naboer'),
        client: fakeApi(log, (r, p) => docsHandler(r, p)),
      );
      await settle(tester);

      expect(find.text('Referater'), findsOneWidget);
      expect(find.text('Referat.pdf'), findsOneWidget);
      expect(find.text('PDF'), findsOneWidget);
      // 2.5 MB in Danish.
      expect(find.textContaining('2,5 MB'), findsOneWidget);
      // No upload, no new folder.
      expect(find.byIcon(Icons.upload_file), findsNothing);
      expect(find.byIcon(Icons.create_new_folder_outlined), findsNothing);

      final first = log.firstWhere((r) => apiPath(r) == '/groups/7/documents');
      expect(first.url.queryParameters['folderId'], '');

      // Without can.delete the row's menu has only the link.
      await tester.tap(find.byIcon(Icons.more_vert).last);
      await settle(tester);
      expect(find.text('Kopiér link'), findsOneWidget);
      expect(find.text('Omdøb'), findsNothing);
    });

    testWidgets('open a folder: its files, a breadcrumb back', (tester) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupDocumentsScreen(slug: 'naboer'),
        client: fakeApi(log, (r, p) => docsHandler(r, p)),
      );
      await settle(tester);
      await tester.tap(find.text('Referater'));
      await settle(tester);
      expect(find.text('Mappefil.pdf'), findsOneWidget);
      expect(
        log.any(
          (r) =>
              apiPath(r) == '/groups/7/documents' &&
              r.url.queryParameters['folderId'] == '3',
        ),
        isTrue,
      );
      // The breadcrumb's way back.
      expect(find.text('← Alle dokumenter'), findsOneWidget);
    });

    testWidgets('upload and moderation rights show their buttons', (
      tester,
    ) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupDocumentsScreen(slug: 'naboer'),
        client: fakeApi(
          log,
          (r, p) => docsHandler(
            r,
            p,
            can: groupCan(upload: true, moderate: true),
            canDelete: true,
          ),
        ),
      );
      await settle(tester);
      expect(find.byIcon(Icons.upload_file), findsOneWidget);
      expect(find.byIcon(Icons.create_new_folder_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.more_vert).last);
      await settle(tester);
      expect(find.text('Omdøb'), findsOneWidget);
    });

    testWidgets('delete a document after confirming', (tester) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupDocumentsScreen(slug: 'naboer'),
        client: fakeApi(log, (r, p) => docsHandler(r, p, canDelete: true)),
      );
      await settle(tester);
      await tester.tap(find.byIcon(Icons.more_vert).last);
      await settle(tester);
      await tester.tap(find.text('Slet').last);
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Slet'));
      await settle(tester);
      expect(
        log.any((r) => r.method == 'DELETE' && apiPath(r) == '/documents/1'),
        isTrue,
      );
    });

    testWidgets('empty shelf: no documents yet', (tester) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupDocumentsScreen(slug: 'naboer'),
        client: fakeApi(
          log,
          (r, p) => docsHandler(r, p, empty: true, documentCount: 0),
        ),
      );
      await settle(tester);
      expect(find.textContaining('Ingen dokumenter'), findsOneWidget);
    });

    testWidgets('search: all folders, q sent, no match text', (tester) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupDocumentsScreen(slug: 'naboer'),
        client: fakeApi(log, (r, p) => docsHandler(r, p)),
      );
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'intet');
      await tester.pump(const Duration(milliseconds: 400));
      await settle(tester);
      final search = log.lastWhere((r) => apiPath(r) == '/groups/7/documents');
      expect(search.url.queryParameters['q'], 'intet');
      expect(search.url.queryParameters.containsKey('folderId'), isFalse);
      // Folders hide while searching.
      expect(find.text('Referater'), findsNothing);
    });
  });

  group('document page', () {
    testWidgets('shows the document', (tester) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupDocumentScreen(slug: 'naboer', documentId: 1),
        client: fakeApi(log, (req, path) {
          if (path == '/documents/1') {
            return ok(
              docJson(
                1,
                group: {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
              ),
            );
          }
          return null;
        }),
      );
      await settle(tester);
      expect(find.text('Referat.pdf'), findsWidgets);
      expect(find.text('Åbn filen'), findsOneWidget);
    });

    testWidgets('not found: the text, no retry', (tester) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupDocumentScreen(slug: 'naboer', documentId: 2),
        client: fakeApi(log, (req, path) {
          if (path == '/documents/2') return apiError('notFound', 404);
          return null;
        }),
      );
      await settle(tester);
      expect(find.textContaining('findes ikke'), findsOneWidget);
      expect(find.text('Prøv igen'), findsNothing);
    });

    testWidgets("another group's slug: moves to the right address", (
      tester,
    ) async {
      final log = <http.Request>[];
      final pushed = <String>[];
      await pumpScreen(
        tester,
        const GroupDocumentScreen(slug: 'forkert', documentId: 1),
        pushed: pushed,
        client: fakeApi(log, (req, path) {
          if (path == '/documents/1') {
            return ok(
              docJson(
                1,
                group: {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
              ),
            );
          }
          return null;
        }),
      );
      await settle(tester);
      expect(pushed, contains('/grupper/naboer/dokumenter/1'));
    });
  });
}

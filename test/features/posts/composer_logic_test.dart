import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/features/posts/composer/attachments_controller.dart';
import 'package:priota/features/posts/composer/composer_controller.dart';
import 'package:priota/features/posts/composer/drafts.dart';
import 'package:priota/features/posts/composer/formatting_bar.dart';
import 'package:priota/features/posts/composer/poll_builder.dart';
import 'package:priota/features/posts/composer/tus.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/routes.dart';
import 'package:priota/features/posts/text_utils.dart';
import 'package:priota/features/posts/widgets/link_preview_card.dart';
import 'package:priota/l10n/theta/c_polls.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'posts_fixtures.dart';

void main() {
  group('ComposerController', () {
    test('mentions are sent as @[id]', () {
      final c = ComposerController(text: 'Hej @Bo');
      c.insertMention('Bo Berg', '@[3]', 4, 7);
      expect(c.text, 'Hej @Bo Berg ');
      c.value = TextEditingValue(text: '${c.text}og @Bo Berg-fan @Bo Bergsen');
      expect(c.rawMarkdown, 'Hej @[3] og @[3]-fan @Bo Bergsen');
    });

    test('longer names win over shorter ones', () {
      final c = ComposerController();
      c.insertMention('Anna', '@[1]', 0, 0);
      c.insertMention('Anna Andersen', '@[2]', c.text.length, c.text.length);
      expect(c.text, '@Anna @Anna Andersen ');
      expect(c.rawMarkdown, '@[1] @[2] ');
    });

    test('setRaw shows names and round-trips', () {
      final c = ComposerController();
      c.setRaw('Hej @[3] og @[4|Ane] og @[alle]', names: {'3': 'Bo Berg'});
      expect(c.text, 'Hej @Bo Berg og @Ane og @alle');
      expect(c.rawMarkdown, 'Hej @[3] og @[4|Ane] og @[alle]');
    });

    test('wrap selection and prefix line', () {
      final c = ComposerController(text: 'hej verden');
      c.selection = const TextSelection(baseOffset: 4, extentOffset: 10);
      c.wrapSelection('**', '**');
      expect(c.text, 'hej **verden**');
      c.selection = const TextSelection.collapsed(offset: 2);
      c.prefixLine('- ');
      expect(c.text, '- hej **verden**');
    });

    test('triggerAt finds @ and : after whitespace only', () {
      TextEditingValue v(String t) => TextEditingValue(
        text: t,
        selection: TextSelection.collapsed(offset: t.length),
      );
      expect(triggerAt(v('Hej @bo'))!.query, 'bo');
      expect(triggerAt(v('Hej @bo'))!.start, 4);
      expect(triggerAt(v('mail@bo')), isNull);
      expect(triggerAt(v('Hej :ka'))!.char, ':');
      expect(triggerAt(v('kl. 10:30')), isNull);
      expect(triggerAt(v('Hej @')), isNull);
    });
  });

  test('links: first URL in text and in rendered html', () {
    expect(findFirstUrl('Se https://ok.dk/a). og mere'), 'https://ok.dk/a');
    expect(findFirstUrl('(https://ok.dk/x_(y))'), 'https://ok.dk/x_(y)');
    expect(findFirstUrl('http://localhost:3000'), isNull);
    expect(
      firstLinkInHtml(
        '<p><a class="mention" href="/profil/3">@Bo</a> '
        '<a href="https://ok.dk?a=1&amp;b=2">her</a></p>',
      ),
      'https://ok.dk?a=1&b=2',
    );
    expect(sameLinkTarget('https://www.ok.dk/', 'http://ok.dk'), isTrue);
  });

  test('html helpers', () {
    expect(htmlToPlainText('<p>Hej &amp; dav</p><p>To</p>'), 'Hej & dav\nTo');
    expect(
      mentionNamesFromHtml(
        '<a class="mention" data-user-id="3" href="/profil/3">@Bo Berg</a>',
      ),
      {'3': 'Bo Berg'},
    );
  });

  test('normaliseLink', () {
    expect(normaliseLink('ok.dk'), 'https://ok.dk');
    expect(normaliseLink('a@b.dk'), 'mailto:a@b.dk');
    expect(normaliseLink('https://x.dk'), 'https://x.dk');
    expect(normaliseLink('javascript:alert(1)'), isNull);
  });

  test('pollIssue', () {
    final m = CPollsMessages.da;
    expect(
      pollIssue(m, question: 'Q', options: ['a', 'b'], results: 'always'),
      isNull,
    );
    expect(
      pollIssue(m, question: '', options: ['a', 'b'], results: 'always'),
      '',
    );
    expect(
      pollIssue(m, question: 'Q', options: ['a', 'a '], results: 'always'),
      m.duplicateOptions,
    );
    expect(
      pollIssue(m, question: 'Q', options: ['a', 'b'], results: 'on_close'),
      m.issueCloseAtRequired,
    );
    expect(
      pollIssue(
        m,
        question: 'Q',
        options: ['a', 'b'],
        results: 'always',
        closeAt: DateTime(2020),
      ),
      m.issueCloseAtPast,
    );
  });

  test('route helpers', () {
    expect(parsePostId('42'), 42);
    expect(parsePostId('7e2'), isNull);
    expect(parsePostId('007'), isNull);
    expect(commentIdsFromFragment('kommentar-9,7'), {9, 7});
    expect(commentIdsFromFragment('top'), isEmpty);
  });

  test('drafts survive and belong to one user', () async {
    SharedPreferences.setMockInitialValues({});
    await Drafts.claim(1);
    final c = ComposerController();
    c.insertMention('Bo Berg', '@[3]', 0, 0);
    await Drafts.save(Drafts.postKey('naboer'), c);
    final d = await Drafts.load('post:naboer');
    expect(d!.text, '@Bo Berg ');
    expect(d.mentions.single.token, '@[3]');
    final restored = ComposerController()..restore(d.text, d.mentions);
    expect(restored.rawMarkdown, '@[3] ');
    await Drafts.claim(2);
    expect(await Drafts.load('post:naboer'), isNull);
  });

  group('TUS', () {
    VideoTicket ticket() => VideoTicket.fromJson({
      'upload': {'id': 77, 'filename': 'a.mp4', 'status': 'processing'},
      'tus': {
        'endpoint': 'https://video.example/tus/',
        'expires': 9999999999,
        'headers': {'AuthorizationSignature': 'sig'},
      },
    });

    test('creates, then PATCHes in chunks with offsets', () async {
      final data = Uint8List.fromList(List.generate(10, (i) => i));
      final log = <http.Request>[];
      final client = MockClient((req) async {
        log.add(req);
        if (req.method == 'POST') {
          expect(req.headers['Upload-Length'], '10');
          expect(req.headers['Tus-Resumable'], '1.0.0');
          expect(req.headers['AuthorizationSignature'], 'sig');
          expect(
            req.headers['Upload-Metadata'],
            'filetype ${base64.encode(utf8.encode('video/mp4'))},'
            'title ${base64.encode(utf8.encode('a.mp4'))}',
          );
          return http.Response('', 201, headers: {'location': 'up/1'});
        }
        final from = int.parse(req.headers['Upload-Offset']!);
        expect(req.url.toString(), 'https://video.example/tus/up/1');
        expect(req.headers['Content-Type'], 'application/offset+octet-stream');
        return http.Response(
          '',
          204,
          headers: {'upload-offset': '${from + req.bodyBytes.length}'},
        );
      });
      final progress = <double>[];
      await TusUpload(
        ticket: ticket(),
        read: (o, n) async => data.sublist(o, o + n),
        size: 10,
        filename: 'a.mp4',
        contentType: 'video/mp4',
        client: client,
        chunkSize: 4,
      ).start(onProgress: progress.add);
      expect(log.map((r) => r.method), ['POST', 'PATCH', 'PATCH', 'PATCH']);
      expect(log.skip(1).map((r) => r.headers['Upload-Offset']), [
        '0',
        '4',
        '8',
      ]);
      expect(progress.last, 1.0);
    });

    test('a failed PATCH resumes from the server offset (HEAD)', () async {
      final data = Uint8List(8);
      final log = <String>[];
      var failed = false;
      final client = MockClient((req) async {
        log.add('${req.method} ${req.headers['Upload-Offset'] ?? ''}');
        if (req.method == 'POST') {
          return http.Response('', 201, headers: {'location': '/tus/x'});
        }
        if (req.method == 'HEAD') {
          return http.Response('', 200, headers: {'upload-offset': '4'});
        }
        final from = int.parse(req.headers['Upload-Offset']!);
        if (from == 4 && !failed) {
          failed = true;
          return http.Response('', 502);
        }
        return http.Response(
          '',
          204,
          headers: {'upload-offset': '${from + req.bodyBytes.length}'},
        );
      });
      await TusUpload(
        ticket: ticket(),
        read: (o, n) async => data.sublist(o, o + n),
        size: 8,
        filename: 'a.mp4',
        contentType: 'video/mp4',
        client: client,
        chunkSize: 4,
        retryDelays: const [Duration.zero],
      ).start();
      expect(log, ['POST ', 'PATCH 0', 'PATCH 4', 'HEAD ', 'PATCH 4']);
    });

    test('sha1 of a file read in pieces', () async {
      final data = Uint8List.fromList(utf8.encode('hej verden'));
      expect(
        await sha1OfFile((o, n) async => data.sublist(o, o + n), data.length),
        sha1.convert(data).toString(),
      );
    });
  });

  group('AttachmentsController', () {
    setUp(resetUploadLimits);
    test('an image goes through POST /uploads', () async {
      final fake = FakeTheta({
        'GET /meta': (_) => jsonResponse(envelope({'uploads': _limits()})),
      });
      final uploads = <http.BaseRequest>[];
      final uploadClient = MockClient((req) async {
        uploads.add(req);
        return jsonResponse(
          envelope({
            'id': 501,
            'filename': 'kat.png',
            'contentType': 'image/png',
            'filesize': 4,
            'url': '/u/501',
            'status': 'ready',
          }),
          201,
        );
      });
      await http.runWithClient(() async {
        final c = AttachmentsController(
          api: fake.api(),
          scope: const GroupUploadScope(7),
        );
        await c.addBytes('kat.png', _png);
        while (c.isUploading) {
          await Future<void>.delayed(Duration.zero);
        }
        expect(c.items.single.uploadId, 501);
        expect(c.items.single.kind, 'image');
        c.setAltText(c.items.single, 'En kat');
        expect(c.inputs.single.toJson(), {
          'uploadId': 501,
          'altText': 'En kat',
        });
      }, () => uploadClient);
      expect(uploads.single.url.path, '/api/v1/uploads');
      expect(uploads.single.headers['Idempotency-Key'], isNotEmpty);
    });

    test('a video goes through a TUS ticket when meta says so', () async {
      final fake = FakeTheta({
        'GET /meta': (_) => jsonResponse(envelope({'uploads': _limits()})),
        'POST /uploads/video': (_) => jsonResponse(
          envelope({
            'upload': {
              'id': 600,
              'filename': 'film.mp4',
              'status': 'processing',
            },
            'tus': {
              'endpoint': 'https://video.example/tus',
              'expires': 9999999999,
              'headers': {},
            },
          }),
          201,
        ),
      });
      final tus = MockClient((req) async {
        if (req.method == 'POST') {
          return http.Response('', 201, headers: {'location': '/tus/1'});
        }
        return http.Response('', 204, headers: {'upload-offset': '12'});
      });
      final c = AttachmentsController(
        api: fake.api(),
        scope: const GroupUploadScope(7),
        tusClient: tus,
      );
      await c.addBytes('film.mp4', Uint8List(12));
      while (c.isUploading) {
        await Future<void>.delayed(Duration.zero);
      }
      expect(c.items.single.kind, 'video');
      expect(c.items.single.uploadId, 600);
      expect(c.items.single.status, 'processing');
      expect(fake.lastBody('POST', '/uploads/video')['filesize'], 12);
    });

    test('too large is refused before upload', () async {
      final fake = FakeTheta({
        'GET /meta': (_) => jsonResponse(
          envelope({
            'uploads': {..._limits(), 'maxAttachmentSizeKb': 1},
          }),
        ),
      });
      final c = AttachmentsController(
        api: fake.api(),
        scope: const GroupUploadScope(7),
      );
      await c.addBytes('stor.pdf', Uint8List(4096));
      expect(c.items, isEmpty);
      expect(c.error, isA<TooLarge>());
    });
  });
}

Map<String, Object> _limits() => {
  'maxImageSizeKb': 10240,
  'maxVideoSizeKb': 512000,
  'maxAttachmentSizeKb': 20480,
  'maxImageMegapixels': 40,
  'authorizedExtensions': ['jpg', 'png', 'pdf', 'mp4'],
  'videoExtensions': ['mp4'],
  'videoHost': 'bunny',
  'videoTus': true,
};

final _png = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
  0, 0, 0, 0,
]);

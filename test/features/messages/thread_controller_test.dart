import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/messages/thread_controller.dart';

import 'harness.dart';

/// A thread on the fake server: messages by id; reads answer as the API
/// does (ascending, `?before=`, `?after=`, unanchored = newest [limit]).
class FakeThread {
  FakeThread(Iterable<int> ids) {
    for (final id in ids) {
      rows[id] = messageJson(id, text: 'm$id');
    }
  }

  final rows = <int, Json>{};
  String state = 's0';
  final asked = <Map<String, String>>[];

  Object? answer(http.Request req) {
    final q = req.url.queryParameters;
    asked.add(q);
    final limit = int.parse(q['limit'] ?? '50');
    final ids = rows.keys.toList()..sort();
    if (q['ifChanged'] != null && q['ifChanged'] == state) {
      return envelope(null, meta: {'unchanged': true, 'state': state});
    }
    List<int> slice;
    bool hasMore = false;
    if (q['before'] != null) {
      final before = int.parse(q['before']!);
      final older = ids.where((i) => i < before).toList();
      slice = older.length > limit
          ? older.sublist(older.length - limit)
          : older;
    } else if (q['after'] != null) {
      final after = int.parse(q['after']!);
      final newer = ids.where((i) => i > after).toList();
      hasMore = newer.length > limit;
      slice = hasMore ? newer.sublist(0, limit) : newer;
    } else {
      slice = ids.length > limit ? ids.sublist(ids.length - limit) : ids;
    }
    final hasOlder = slice.isNotEmpty && ids.first < slice.first;
    return envelope(
      [for (final i in slice) rows[i]],
      page: page(prev: hasOlder ? 'p${slice.first}' : null, hasMore: hasMore),
      meta: {'state': state},
    );
  }
}

void main() {
  late FakeThread thread;
  late FakeTheta fake;
  late ThreadController c;

  void setUpThread(Iterable<int> ids, {int limit = 5}) {
    thread = FakeThread(ids);
    fake = FakeTheta({'GET /conversations/5/messages': thread.answer});
    c = ThreadController(
      api: ApiClient(httpClient: fake.client)..token = 't',
      conversationId: 5,
      limit: limit,
    );
  }

  List<int> ids() => c.messages.map((m) => m.id).toList();

  test('the first read is the newest page, unanchored', () async {
    setUpThread([1, 2, 3, 4, 5, 6, 7, 8]);
    await c.load();
    expect(thread.asked.first.containsKey('after'), isFalse);
    expect(thread.asked.first.containsKey('before'), isFalse);
    expect(ids(), [4, 5, 6, 7, 8]);
    expect(c.hasOlder, isTrue);
    expect(c.loading, isFalse);
  });

  test('?before= pages older, merged ascending without duplicates', () async {
    setUpThread([1, 2, 3, 4, 5, 6, 7, 8]);
    await c.load();
    await c.loadOlder();
    expect(thread.asked.last['before'], '4');
    expect(ids(), [1, 2, 3, 4, 5, 6, 7, 8]);
    expect(c.hasOlder, isFalse);
  });

  test('a poll re-reads ?after=<anchor> and merges new messages', () async {
    setUpThread([1, 2, 3, 4, 5, 6, 7, 8]);
    await c.load();
    thread.rows[9] = messageJson(9, text: 'ny');
    thread.state = 's1';
    await c.poll();
    // The newest stretch again, from just before its first message, asked
    // only if changed since the token of the last read.
    final reread = thread.asked[1];
    expect(reread['after'], '3');
    expect(reread['ifChanged'], 's0');
    // It came back full (more past it), so the poll followed on.
    expect(thread.asked[2]['after'], '8');
    expect(ids().last, 9);
    expect(ids().toSet().length, ids().length);
  });

  test(
    'a poll catches up ?after=<last id> while the server has more',
    () async {
      setUpThread([1, 2, 3, 4, 5]);
      await c.load();
      for (var i = 6; i <= 17; i++) {
        thread.rows[i] = messageJson(i);
      }
      thread.state = 's2';
      await c.poll();
      final afters = thread.asked
          .where((q) => q.containsKey('after'))
          .map((q) => q['after'])
          .toList();
      // The stretch from its anchor (0), then on from the newest held.
      expect(afters.first, '0');
      expect(afters, containsAllInOrder(['0', '5', '10', '15']));
      expect(ids(), List.generate(17, (i) => i + 1));
    },
  );

  test('an unchanged poll changes nothing and keeps the token', () async {
    setUpThread([1, 2, 3]);
    await c.load();
    var notified = 0;
    c.addListener(() => notified++);
    // The segment's state came from the first read ('s0'); the server is
    // still at 's0', so ?ifChanged= matches.
    await c.poll();
    expect(thread.asked.last['ifChanged'], 's0');
    expect(notified, 0);
    expect(ids(), [1, 2, 3]);
  });

  test(
    'an edit or deletion in the newest stretch shows after a poll',
    () async {
      setUpThread([1, 2, 3, 4]);
      await c.load();
      thread.rows.remove(3);
      thread.rows[2] = messageJson(2, text: 'rettet');
      thread.state = 's9';
      await c.poll();
      expect(ids(), [1, 2, 4]);
      expect(c.messages.first.id, 1);
      expect(c.messages[1].bodyMarkdown, 'rettet');
    },
  );

  test(
    'openAround reads a few before the message, then on from there',
    () async {
      setUpThread(List.generate(40, (i) => i + 1), limit: 10);
      await c.openAround(15);
      expect(thread.asked[0]['before'], '16');
      expect(thread.asked[0]['limit'], '20');
      // 20 before 16 is 1..15; the anchor is the id before the first.
      expect(thread.asked[1]['after'], '0');
      expect(c.readAround, 15);
      expect(c.away, isTrue);
      expect(ids(), List.generate(10, (i) => i + 1));
      await c.loadNewer();
      expect(thread.asked.last['after'], '10');
      expect(ids().last, 20);
    },
  );

  test('local changes: sent, reactions, replaced, removed', () async {
    setUpThread([1, 2]);
    await c.load();
    c.addSent(Message.fromJson(messageJson(3, isMine: true)));
    expect(ids(), [1, 2, 3]);
    c.patchReactions(2, [
      {'emoji': '❤️', 'count': 1, 'mine': true, 'url': null},
    ]);
    expect(c.messages[1].reactions.counts.single.mine, isTrue);
    c.replaceMessage(Message.fromJson(messageJson(1, text: 'ny tekst')));
    expect(c.messages.first.bodyMarkdown, 'ny tekst');
    c.removeMessage(2);
    expect(ids(), [1, 3]);
  });

  test(
    'a stale poll keeps a sent message until the server confirms it',
    () async {
      setUpThread([]);
      await c.load();
      c.addSent(
        Message.fromJson(messageJson(3, isMine: true, text: 'Just sent')),
      );
      thread.state = 'stale';
      await c.poll();
      expect(ids(), [3]);

      thread.rows[3] = messageJson(3, isMine: true, text: 'On the server');
      thread.state = 'visible';
      await c.poll();
      expect(ids(), [3]);
      expect(c.messages.single.bodyMarkdown, 'On the server');

      thread.rows.remove(3);
      thread.state = 'removed';
      await c.poll();
      expect(ids(), isEmpty);
    },
  );

  test('a new system line asks for the roster again', () async {
    setUpThread([1, 2]);
    thread.rows[2] = messageJson(2, kind: 'system', actionCode: 'user_left');
    var asked = 0;
    await c.load();
    c.onRosterChanged = () => asked++;
    thread.rows[3] = messageJson(3, kind: 'system', actionCode: 'invited_user');
    thread.state = 's3';
    await c.poll();
    expect(asked, 1);
  });

  test('a failed first read is the error', () async {
    fake = FakeTheta({
      'GET /conversations/5/messages': (_) =>
          errorResponse(404, 'notFound', 'Samtalen findes ikke'),
    });
    c = ThreadController(
      api: ApiClient(httpClient: fake.client),
      conversationId: 5,
    );
    await c.load();
    expect(c.error, isA<ApiException>());
    expect(c.loading, isFalse);
  });
}

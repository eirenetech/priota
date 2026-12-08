import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/messages/messages_api.dart';
import 'package:priota/features/messages/models.dart';

/// One stretch of the thread read in one go: every message after [anchor]
/// up to where the read stopped. Re-reading `?after=<anchor>` replaces it
/// whole, so an edit, a deletion or a reaction inside it shows up.
class _Segment {
  _Segment({
    required this.anchor,
    required this.items,
    this.state,
    this.prevCursor,
    this.hasMore = false,
  });

  /// The id just before the first message; null for an unanchored read.
  int? anchor;
  List<Message> items;
  String? state;
  String? prevCursor;
  bool hasMore;
}

/// The messages of one conversation, as upstream's `useConversationThread`
/// (next-app/lib/hooks/useConversation.ts): ascending by id; the first read
/// gets the newest page, [loadOlder] pages `?before=` the oldest held, and
/// [poll] re-reads the newest stretch `?after=` its anchor (with
/// `?ifChanged=`), then follows on `?after=` the newest id held while the
/// server says there is more. An `?after=` read cannot skip a message, however
/// long the gap.
///
/// [openAround] reads around one message (a search hit, `?besked=`); the
/// thread is then [away] from the newest until [loadNewer] reaches it.
class ThreadController extends ChangeNotifier {
  ThreadController({
    required this.api,
    required this.conversationId,
    this.limit = 50,
    this.fallbackPoll = const Duration(seconds: 3),
    this.recoverInitialRead = false,
  });

  static const _aroundBefore = 20;
  static const _maxCatchUpPages = 20;
  static const _sentVisibilityGrace = Duration(seconds: 10);

  final ApiClient api;
  final int conversationId;
  final int limit;
  final Duration fallbackPoll;
  final bool recoverInitialRead;

  final _segments = <_Segment>[];
  final _recentlySent = <int, ({Message message, DateTime expires})>{};
  List<Message> _messages = const [];
  int _sweep = 0;
  bool _disposed = false;
  bool _pollingEnabled = false;
  Timer? _timer;
  int? _pollAfterMs;

  bool loading = true;
  bool loadingOlder = false;
  bool loadingNewer = false;
  Object? error;
  Object? olderError;

  bool get canRetryRead {
    final failure = error;
    return failure == null ||
        failure is ApiException &&
            (failure.isNetwork ||
                failure.status == 404 ||
                failure.code == 'notFound' ||
                failure.status >= 500);
  }

  /// Read around a message that is not among the newest.
  bool away = false;

  /// The message [openAround] was asked for, once its read is done.
  int? readAround;

  /// Called when a system line newer than any seen arrives: the roster or
  /// the name changed, so the conversation should be read again.
  VoidCallback? onRosterChanged;

  int? _newestSystemSeen;

  List<Message> get messages => _messages;

  bool get hasOlder =>
      _segments.isNotEmpty && _segments.first.prevCursor != null;

  int? get newestId => _messages.isEmpty ? null : _messages.last.id;

  Duration get pollInterval => _pollAfterMs != null && _pollAfterMs! > 0
      ? Duration(milliseconds: _pollAfterMs!)
      : fallbackPoll;

  /// Polls at the server's pace until [stop] or dispose.
  void start() {
    _pollingEnabled = true;
    _schedule();
  }

  void stop() {
    _pollingEnabled = false;
    _timer?.cancel();
    _timer = null;
  }

  void _schedule() {
    if (_disposed || !_pollingEnabled) return;
    _timer?.cancel();
    _timer = Timer(pollInterval, () async {
      await poll();
      _schedule();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }

  void _publish() {
    final byId = <int, Message>{};
    for (final s in _segments) {
      for (final m in s.items) {
        byId[m.id] = m;
      }
    }
    final now = DateTime.now();
    _recentlySent.removeWhere(
      (id, sent) => byId.containsKey(id) || !now.isBefore(sent.expires),
    );
    for (final sent in _recentlySent.values) {
      byId[sent.message.id] = sent.message;
    }
    _messages = byId.values.toList()..sort((a, b) => a.id.compareTo(b.id));
    _noticeSystem();
    if (!_disposed) notifyListeners();
  }

  void _noticeSystem() {
    int? newest;
    for (var i = _messages.length - 1; i >= 0; i--) {
      if (_messages[i].kind == 'system') {
        newest = _messages[i].id;
        break;
      }
    }
    if (newest == null) return;
    final previous = _newestSystemSeen;
    _newestSystemSeen = newest;
    if (previous != null && newest > previous) onRosterChanged?.call();
  }

  _Segment _segmentOf(MessagesPage page, {int? anchor, int? fallbackAnchor}) {
    final first = page.items.isEmpty ? null : page.items.first;
    return _Segment(
      anchor: anchor ?? (first == null ? fallbackAnchor : first.id - 1),
      items: page.items,
      state: page.state,
      prevCursor: page.prevCursor,
      hasMore: page.hasMore,
    );
  }

  /// The first read: the newest page.
  Future<void> load() async {
    loading = true;
    error = null;
    if (!_disposed) notifyListeners();
    try {
      final page = await api.messagePage(conversationId, limit: limit);
      _pollAfterMs = page.pollAfterMs;
      _segments
        ..clear()
        ..add(_segmentOf(page));
      away = false;
      await _catchUp();
      loading = false;
      _publish();
    } catch (e) {
      loading = false;
      error = e;
      if (!_disposed) notifyListeners();
    }
  }

  /// Reads around [messageId]: a few before it, then on from there.
  Future<void> openAround(int messageId) async {
    loading = true;
    error = null;
    if (!_disposed) notifyListeners();
    try {
      final before = await api.messagePage(
        conversationId,
        before: messageId + 1,
        limit: _aroundBefore,
      );
      final anchor = before.items.isEmpty
          ? messageId - 1
          : before.items.first.id - 1;
      final page = await api.messagePage(
        conversationId,
        after: anchor,
        limit: limit,
      );
      _pollAfterMs = page.pollAfterMs;
      _segments
        ..clear()
        ..add(
          _Segment(
            anchor: anchor,
            items: page.items,
            state: page.state,
            prevCursor: before.prevCursor,
            hasMore: page.hasMore,
          ),
        );
      away = page.hasMore;
      readAround = messageId;
      loading = false;
      _publish();
    } catch (e) {
      loading = false;
      error = e;
      if (!_disposed) notifyListeners();
    }
  }

  /// Follows on from the newest held while the server has more.
  Future<bool> _catchUp() async {
    var changed = false;
    for (var i = 0; i < _maxCatchUpPages; i++) {
      final tail = _segments.isEmpty ? null : _segments.last;
      if (tail == null || !tail.hasMore) break;
      final from = tail.items.isNotEmpty ? tail.items.last.id : tail.anchor;
      if (from == null) break;
      final page = await api.messagePage(
        conversationId,
        after: from,
        limit: limit,
      );
      _pollAfterMs = page.pollAfterMs;
      if (page.unchanged) break;
      if (page.items.isEmpty) {
        tail.hasMore = false;
        break;
      }
      _segments.add(_segmentOf(page, anchor: from));
      changed = true;
    }
    return changed;
  }

  /// Re-reads one segment `?after=` its anchor; true when it changed.
  Future<bool> _refresh(int index) async {
    final segment = _segments[index];
    final page = await api.messagePage(
      conversationId,
      after: segment.anchor,
      limit: limit,
      ifChanged: segment.state,
    );
    _pollAfterMs = page.pollAfterMs;
    if (page.unchanged) {
      if (page.state != null) segment.state = page.state;
      return false;
    }
    final at = _segments.indexOf(segment);
    if (at == -1) return false;
    final empty = page.items.isEmpty;
    _segments[at] = _Segment(
      anchor: segment.anchor ?? (empty ? null : page.items.first.id - 1),
      items: page.items,
      state: page.state,
      prevCursor: empty ? segment.prevCursor : page.prevCursor,
      hasMore: page.hasMore,
    );
    return true;
  }

  bool _polling = false;

  /// One poll: the newest stretch again, anything after it, and one older
  /// stretch in turn (so an edit or deletion further up shows too).
  Future<void> poll() async {
    if (_polling || loading || _disposed) return;
    if (_segments.isEmpty) {
      if (recoverInitialRead && canRetryRead) await load();
      return;
    }
    _polling = true;
    try {
      var changed = await _refresh(_segments.length - 1);
      if (!away && await _catchUp()) changed = true;
      final older = _segments.length - 1;
      if (older > 0) {
        final index = _sweep % older;
        _sweep = index + 1;
        if (await _refresh(index)) changed = true;
      }
      final recovered = error != null;
      error = null;
      if (changed || recovered || _recentlySent.isNotEmpty) _publish();
    } on ApiException {
      // Try again on the next tick.
    } finally {
      _polling = false;
    }
  }

  /// Older messages, `?before=` the oldest held.
  Future<void> loadOlder() async {
    if (loadingOlder || !hasOlder || _messages.isEmpty) return;
    loadingOlder = true;
    olderError = null;
    if (!_disposed) notifyListeners();
    try {
      final front = _segments.first;
      final page = await api.messagePage(
        conversationId,
        before: _messages.first.id,
        limit: limit,
      );
      if (page.items.isEmpty) {
        front.prevCursor = null;
      } else {
        _segments.insert(
          0,
          _Segment(
            anchor: page.items.first.id - 1,
            items: page.items,
            state: null,
            prevCursor: page.prevCursor,
          ),
        );
        _sweep = 0;
      }
      loadingOlder = false;
      _publish();
    } catch (e) {
      loadingOlder = false;
      olderError = e;
      if (!_disposed) notifyListeners();
    }
  }

  /// Newer messages while [away].
  Future<void> loadNewer() async {
    if (!away || loadingNewer || _segments.isEmpty) return;
    final tail = _segments.last;
    final from = tail.items.isNotEmpty ? tail.items.last.id : tail.anchor;
    if (from == null) return;
    loadingNewer = true;
    if (!_disposed) notifyListeners();
    try {
      final page = await api.messagePage(
        conversationId,
        after: from,
        limit: limit,
      );
      if (page.items.isNotEmpty) _segments.add(_segmentOf(page, anchor: from));
      away = page.items.isNotEmpty && page.hasMore;
      loadingNewer = false;
      _publish();
    } catch (_) {
      loadingNewer = false;
      if (!_disposed) notifyListeners();
    }
  }

  /// Back to the newest (before a send while [away]).
  Future<void> toNewest() async {
    if (!away) return;
    readAround = null;
    await load();
  }

  /// Uses the send response until the message appears in a thread read.
  void addSent(Message m) {
    _recentlySent[m.id] = (
      message: m,
      expires: DateTime.now().add(_sentVisibilityGrace),
    );
    if (_segments.isNotEmpty) _segments.last.state = null;
    _publish();
  }

  void _patch(int id, Message? Function(Message) change) {
    final sent = _recentlySent.remove(id);
    final updated = sent == null ? null : change(sent.message);
    if (sent != null && updated != null) {
      _recentlySent[id] = (message: updated, expires: sent.expires);
    }
    var hit = sent != null;
    for (final s in _segments) {
      if (!s.items.any((m) => m.id == id)) continue;
      hit = true;
      s.items = [
        for (final m in s.items)
          if (m.id != id) m else ?change(m),
      ];
      s.state = null;
    }
    if (hit) _publish();
  }

  void replaceMessage(Message updated) => _patch(updated.id, (_) => updated);

  void removeMessage(int id) => _patch(id, (_) => null);

  void patchReactions(int id, List<Json> reactions) =>
      _patch(id, (m) => m.withReactions(reactions));
}

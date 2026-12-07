import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/messages/models.dart';

/// The message kinds Priota draws beyond `regular` and `system`.
const _cards = {'kinds': 'post_card'};

/// One read of `GET /conversations/{id}/messages`, with what the envelope's
/// `meta` says about polling it.
class MessagesPage {
  MessagesPage({
    required this.items,
    this.prevCursor,
    this.nextCursor,
    this.hasMore = false,
    this.state,
    this.unchanged = false,
    this.pollAfterMs,
  });

  /// Ascending by id, in every arm.
  final List<Message> items;

  /// Non-null exactly when older messages exist.
  final String? prevCursor;
  final String? nextCursor;

  /// More newer messages past this page (`?after=` reads).
  final bool hasMore;

  /// The token for the next `?ifChanged=`.
  final String? state;

  /// `?ifChanged=` matched: nothing to replace.
  final bool unchanged;
  final int? pollAfterMs;
}

/// `POST /conversations/{id}/messages` answers the message, and whether
/// sending it accepted a request (`meta.sideEffects.conversationAccepted`).
class SentMessage {
  SentMessage(this.message, {required this.accepted});

  final Message message;
  final bool accepted;
}

/// The calls of the messages area (Beskeder), as on
/// next-app/lib/api/messages.ts upstream.
extension MessagesApi on ApiClient {
  // ---- inbox ----

  /// The inbox and requests together. [query] matches names, never text.
  Future<Paged<Conversation>> inbox({
    String? cursor,
    bool unreadOnly = false,
    String? query,
    String? state,
    int limit = 30,
  }) async {
    final res = await get(
      '/conversations',
      query: {
        ..._cards,
        'cursor': cursor,
        'limit': limit,
        if (unreadOnly) 'unreadOnly': 'true',
        if (query != null && query.isNotEmpty) 'q': query,
        'state': state,
      },
    );
    return Paged.fromResponse(res, Conversation.fromJson);
  }

  /// The words in the messages themselves (OSO-815). A page may be empty
  /// and still have more: the server looks through a stretch per ask.
  Future<Paged<MessageSearchHit>> searchMessages(
    String q, {
    String? cursor,
  }) async {
    final res = await get(
      '/conversations/search',
      query: {'q': q, 'cursor': cursor},
    );
    return Paged.fromResponse(res, MessageSearchHit.fromJson);
  }

  // ---- one conversation ----

  Future<Conversation> conversation(int id) async {
    final res = await get('/conversations/$id', query: _cards);
    return Conversation.fromJson(res.data as Json);
  }

  /// A stable range: unanchored is the newest [limit]; [before] pages toward
  /// older, [after] toward newer, [cursor] is the opaque form of both.
  Future<MessagesPage> messagePage(
    int conversationId, {
    int? before,
    int? after,
    String? cursor,
    int limit = 50,
    String? ifChanged,
  }) async {
    final res = await get(
      '/conversations/$conversationId/messages',
      query: {
        ..._cards,
        'before': before,
        'after': after,
        'cursor': cursor,
        'limit': limit,
        'ifChanged': ifChanged,
      },
    );
    final unchanged = res.meta['unchanged'] == true || res.data == null;
    final page = Paged.fromResponse(res, Message.fromJson);
    return MessagesPage(
      items: page.items,
      prevCursor: page.prevCursor,
      nextCursor: page.nextCursor,
      hasMore: page.hasMore,
      state: res.meta['state'] as String?,
      unchanged: unchanged,
      pollAfterMs: (res.meta['pollAfterMs'] as num?)?.toInt(),
    );
  }

  /// Send. Requires an `Idempotency-Key`: pass the same [idempotencyKey] for
  /// a retry of the same send.
  Future<SentMessage> postMessage(
    int conversationId, {
    required String bodyMarkdown,
    int? replyToMessageId,
    List<Json> attachments = const [],
    String? idempotencyKey,
  }) async {
    final res = await post(
      '/conversations/$conversationId/messages',
      body: {
        'bodyMarkdown': bodyMarkdown,
        'replyToMessageId': ?replyToMessageId,
        if (attachments.isNotEmpty) 'attachments': attachments,
      },
      headers: {'Idempotency-Key': idempotencyKey ?? const Uuid().v4()},
    );
    final effects = res.meta['sideEffects'];
    return SentMessage(
      Message.fromJson(res.data as Json),
      accepted: effects is Map && effects['conversationAccepted'] == true,
    );
  }

  /// Start a conversation. Requires an `Idempotency-Key`.
  Future<Conversation> startConversation({
    required List<int> recipientUserIds,
    String? bodyMarkdown,
    String? name,
    bool startAsGroup = false,
    String? idempotencyKey,
  }) async {
    final res = await post(
      '/conversations',
      body: {
        'recipientUserIds': recipientUserIds,
        'bodyMarkdown': ?bodyMarkdown,
        'name': ?name,
        if (startAsGroup) 'startAsGroup': true,
      },
      headers: {'Idempotency-Key': idempotencyKey ?? const Uuid().v4()},
    );
    return Conversation.fromJson(res.data as Json);
  }

  /// The read marker only moves forward; answers the new unread count.
  Future<int> markRead(int conversationId, int? throughMessageId) async {
    final res = await post(
      '/conversations/$conversationId/read',
      body: {'throughMessageId': ?throughMessageId},
    );
    return ((res.data as Json?)?['unreadCount'] as num?)?.toInt() ?? 0;
  }

  /// Back to just before the newest message somebody else wrote.
  Future<int> markUnread(int conversationId) async {
    final res = await post('/conversations/$conversationId/unread');
    return ((res.data as Json?)?['unreadCount'] as num?)?.toInt() ?? 0;
  }

  /// [hours] from now; null mutes until turned back on.
  Future<void> mute(int conversationId, {int? hours}) => patch(
    '/conversations/$conversationId/participation',
    body: hours == null
        ? {'muted': true}
        : {
            'muted': true,
            'mutedUntil': DateTime.now()
                .toUtc()
                .add(Duration(hours: hours))
                .toIso8601String(),
          },
  );

  Future<void> unmute(int conversationId) => patch(
    '/conversations/$conversationId/participation',
    body: {'muted': false},
  );

  Future<void> setPostCardPush(int conversationId, bool on) => patch(
    '/conversations/$conversationId/participation',
    body: {'postCardPush': on},
  );

  /// A group's name, or null to go back to the participants' names.
  Future<Conversation> renameConversation(int id, String? name) async {
    final res = await patch('/conversations/$id', body: {'name': name});
    return Conversation.fromJson(res.data as Json);
  }

  Future<Conversation> addParticipants(int id, List<int> userIds) async {
    final res = await post(
      '/conversations/$id/participants',
      body: {'userIds': userIds},
    );
    return Conversation.fromJson(res.data as Json);
  }

  Future<Conversation> removeParticipant(int id, int userId) async {
    final res = await delete('/conversations/$id/participants/$userId');
    return Conversation.fromJson(res.data as Json);
  }

  Future<Conversation> leaveConversation(int id) async {
    final res = await post('/conversations/$id/leave');
    return Conversation.fromJson(res.data as Json);
  }

  Future<Conversation> rejoinConversation(int id) async {
    final res = await post('/conversations/$id/rejoin');
    return Conversation.fromJson(res.data as Json);
  }

  Future<Conversation> acceptRequest(int id) async {
    final res = await post('/conversations/$id/accept');
    return Conversation.fromJson(res.data as Json);
  }

  /// Nothing is sent to the sender.
  Future<Conversation> declineRequest(int id) async {
    final res = await post('/conversations/$id/decline');
    return Conversation.fromJson(res.data as Json);
  }

  /// The viewer's conversation with exactly these other people.
  Future<ConversationsWith> conversationsWith(List<int> userIds) async {
    final res = await get(
      '/conversations/with',
      query: {'userIds': userIds.join(',')},
    );
    return ConversationsWith.fromJson(res.data as Json);
  }

  // ---- one message ----

  Future<Message> editMessage(int messageId, String bodyMarkdown) async {
    final res = await patch(
      '/messages/$messageId',
      body: {'bodyMarkdown': bodyMarkdown},
    );
    return Message.fromJson(res.data as Json);
  }

  Future<void> deleteMessage(int messageId) => delete('/messages/$messageId');

  /// An upsert, never a toggle; answers the whole pill list.
  Future<List<Json>> addReaction(int messageId, String emoji) async {
    final res = await put(
      '/messages/$messageId/reactions/${Uri.encodeComponent(emoji)}',
    );
    return _reactions(res);
  }

  Future<List<Json>> removeReaction(int messageId, String emoji) async {
    final res = await delete(
      '/messages/$messageId/reactions/${Uri.encodeComponent(emoji)}',
    );
    return _reactions(res);
  }

  List<Json> _reactions(ApiResponse res) {
    final list = (res.data as Json?)?['reactions'];
    return list is List ? list.whereType<Json>().toList() : const [];
  }

  Future<Paged<Reactor>> reactors(int messageId, {String? cursor}) async {
    final res = await get(
      '/messages/$messageId/reactions',
      query: {'cursor': cursor, 'limit': 100},
    );
    return Paged.fromResponse(res, Reactor.fromJson);
  }

  // ---- reports and blocks ----

  Future<ReportTargets> reportTargets(int conversationId, {int? userId}) async {
    final res = await get(
      '/conversations/$conversationId/report-targets',
      query: {'userId': userId},
    );
    return ReportTargets.fromJson(res.data as Json);
  }

  Future<DmReportResult> reportSender(
    int conversationId, {
    required int userId,
    int? groupId,
    String? reason,
    String? category,
    bool block = false,
  }) async {
    final res = await post(
      '/conversations/$conversationId/reports',
      body: {
        'userId': userId,
        'groupId': groupId,
        'reason': ?reason,
        'category': ?category,
        'block': block,
      },
    );
    return DmReportResult.fromJson(res.data as Json);
  }

  Future<Paged<BlockedUser>> blocks({String? cursor, int limit = 100}) async {
    final res = await get(
      '/me/blocks',
      query: {'cursor': cursor, 'limit': limit},
    );
    return Paged.fromResponse(res, BlockedUser.fromJson);
  }

  /// Whether [userId] is among the blocked (reads at most a few pages).
  Future<bool> isBlocked(int userId) async {
    String? cursor;
    for (var i = 0; i < 10; i++) {
      final page = await blocks(cursor: cursor);
      if (page.items.any((b) => b.user.id == userId)) return true;
      if (!page.hasMore || page.nextCursor == null) return false;
      cursor = page.nextCursor;
    }
    return false;
  }

  /// Blocking declines every live 1:1 with them.
  Future<void> blockUser(int userId) => put('/me/blocks/$userId');

  Future<void> unblockUser(int userId) => delete('/me/blocks/$userId');

  // ---- people ----

  /// People I may write to (`messageableBy=me` is the DM policy).
  Future<Paged<UserSearchResult>> searchRecipients(
    String q, {
    String? inGroup,
    bool includeSelf = false,
    int limit = 100,
  }) async {
    final res = await get(
      '/users',
      query: {
        'q': q,
        'messageableBy': 'me',
        'inGroup': inGroup,
        if (includeSelf) 'includeSelf': 'true',
        'limit': limit,
      },
    );
    return Paged.fromResponse(res, UserSearchResult.fromJson);
  }

  /// A group's members I may write to.
  Future<Paged<UserSearchResult>> groupRecipients(
    String group, {
    int limit = 100,
  }) async {
    final res = await get(
      '/users',
      query: {'inGroup': group, 'messageableBy': 'me', 'limit': limit},
    );
    return Paged.fromResponse(res, UserSearchResult.fromJson);
  }

  Future<UserSummary> userSummary(int id) async {
    final res = await get('/users/$id');
    return UserSummary.fromJson(res.data as Json);
  }

  Future<UserMessaging> userMessaging(int userId) async {
    final res = await get('/users/$userId/messaging');
    return UserMessaging.fromJson(res.data as Json);
  }

  Future<PostParticipants> postParticipants(int postId) async {
    final res = await get('/posts/$postId/participants');
    return PostParticipants.fromJson(res.data as Json);
  }

  // ---- invite links ----

  /// The live link and its URL; null when there is none. [make] creates one
  /// (or, with [replace], a new one in its place) first.
  Future<ShownInviteLink?> inviteLink(
    int conversationId, {
    bool make = false,
    bool replace = false,
  }) async {
    final Json? link;
    if (make) {
      final res = await post(
        '/conversations/$conversationId/invite-link',
        body: {'replace': replace},
      );
      link = res.data as Json?;
    } else {
      final res = await get('/conversations/$conversationId/invite-link');
      link = res.data as Json?;
    }
    if (link == null) return null;
    final urlRes = await post(
      '/conversations/$conversationId/invite-link/link',
    );
    return ShownInviteLink(
      url: ((urlRes.data as Json?)?['url'] as String?) ?? '',
      joinCount: (link['joinCount'] as num?)?.toInt() ?? 0,
    );
  }

  /// A link already gone counts as revoked.
  Future<void> revokeInviteLink(int conversationId) async {
    try {
      await delete('/conversations/$conversationId/invite-link');
    } on ApiException catch (e) {
      if (e.code != 'notFound' && e.status != 404) rethrow;
    }
  }

  // ---- group chat ----

  Future<GroupChat> groupChat(String ref) async {
    final res = await get('/groups/${Uri.encodeComponent(ref)}/chat');
    return GroupChat.fromJson(res.data as Json);
  }

  /// Turn it on. Idempotent.
  Future<GroupChat> createGroupChat(String ref) async {
    final res = await put('/groups/${Uri.encodeComponent(ref)}/chat');
    return GroupChat.fromJson(res.data as Json);
  }
}

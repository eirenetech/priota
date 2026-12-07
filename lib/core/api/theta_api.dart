import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';

/// Typed calls for the endpoints the screens use.
extension ThetaApi on ApiClient {
  // Feed and posts

  Future<Paged<PostCard>> feed({String? cursor, String sort = 'newest'}) async {
    final res = await get(
      '/feed',
      query: {'cursor': cursor, 'sort': sort, 'limit': 20},
    );
    return Paged.fromResponse(res, (j) => PostCard.fromJson(j['post'] as Json));
  }

  Future<PostCard> getPost(int id) async {
    final res = await get('/posts/$id');
    return PostCard.fromJson(res.data as Json);
  }

  /// The whole thread, depth-first; indent by [Comment.depth].
  Future<Paged<Comment>> comments(int postId, {String? cursor}) async {
    final res = await get(
      '/posts/$postId/comments',
      query: {'cursor': cursor, 'limit': 100},
    );
    return Paged.fromResponse(res, Comment.fromJson);
  }

  /// [parentId] is the post for a top-level comment, or a comment to reply to.
  Future<Comment> addComment(int parentId, String markdown) async {
    final res = await post(
      '/posts/$parentId/comments',
      body: {'bodyMarkdown': markdown},
    );
    return Comment.fromJson(res.data as Json);
  }

  /// Comments are posts too, so this works for both.
  Future<ReactionSummary> toggleReaction(
    int postId,
    String emoji, {
    required bool mine,
  }) async {
    final res = mine
        ? await delete('/posts/$postId/reaction', query: {'emoji': emoji})
        : await put('/posts/$postId/reaction', body: {'emoji': emoji});
    return ReactionSummary.fromJson((res.data as Json)['reactions']);
  }

  Future<void> markPostRead(int postId) async {
    await post(
      '/posts/read',
      body: {
        'marks': [
          {'id': postId, 'seenAt': DateTime.now().toUtc().toIso8601String()},
        ],
      },
    );
  }

  // Groups

  Future<Paged<Group>> groups({
    String? cursor,
    bool mine = true,
    String? query,
  }) async {
    final res = await get(
      '/groups',
      query: {
        'cursor': cursor,
        'limit': 30,
        if (mine) 'member': 'me' else 'sort': 'recent_activity',
        if (query != null && query.isNotEmpty) 'q': query,
      },
    );
    return Paged.fromResponse(res, Group.fromJson);
  }

  Future<Group> group(String ref) async {
    final res = await get('/groups/${Uri.encodeComponent(ref)}');
    return Group.fromJson(res.data as Json);
  }

  Future<Paged<PostCard>> groupPosts(String ref, {String? cursor}) async {
    final res = await get(
      '/groups/${Uri.encodeComponent(ref)}/posts',
      query: {'cursor': cursor, 'limit': 20},
    );
    return Paged.fromResponse(res, PostCard.fromJson);
  }

  Future<void> joinGroup(String ref) =>
      put('/groups/${Uri.encodeComponent(ref)}/membership');

  Future<void> leaveGroup(String ref) =>
      delete('/groups/${Uri.encodeComponent(ref)}/membership');

  // Conversations

  Future<Paged<Conversation>> conversations({String? cursor}) async {
    final res = await get(
      '/conversations',
      query: {'cursor': cursor, 'limit': 30, 'kinds': 'post_card'},
    );
    return Paged.fromResponse(res, Conversation.fromJson);
  }

  /// Rows come back ascending by id. Unanchored gives the newest [limit];
  /// [before] pages toward older, [after] toward newer (for polling).
  Future<Paged<Message>> messages(
    int conversationId, {
    int? before,
    int? after,
    int limit = 30,
  }) async {
    final res = await get(
      '/conversations/$conversationId/messages',
      query: {
        'kinds': 'post_card',
        'limit': limit,
        'before': before,
        'after': after,
      },
    );
    return Paged.fromResponse(res, Message.fromJson);
  }

  Future<Message> sendMessage(int conversationId, String markdown) async {
    final res = await post(
      '/conversations/$conversationId/messages',
      body: {'bodyMarkdown': markdown},
    );
    return Message.fromJson(res.data as Json);
  }

  Future<void> markConversationRead(
    int conversationId,
    int throughMessageId,
  ) async {
    await post(
      '/conversations/$conversationId/read',
      body: {'throughMessageId': throughMessageId},
    );
  }

  Future<void> acceptConversation(int id) => post('/conversations/$id/accept');

  Future<void> declineConversation(int id) =>
      post('/conversations/$id/decline');

  // Notifications

  Future<Paged<AppNotification>> notifications({String? cursor}) async {
    final res = await get(
      '/notifications',
      query: {'cursor': cursor, 'limit': 30},
    );
    return Paged.fromResponse(res, AppNotification.fromJson);
  }

  Future<void> markNotificationsRead(List<int> ids) =>
      post('/notifications/read', body: {'ids': ids});

  Future<void> markAllNotificationsRead() =>
      post('/notifications/read', body: {'all': true});
}

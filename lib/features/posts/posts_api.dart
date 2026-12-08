import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/features/posts/models.dart';

/// A fresh `Idempotency-Key` header. Make one per user action and reuse it
/// when that action is retried.
Map<String, String> idempotencyHeader([String? key]) => {
  'Idempotency-Key': key ?? const Uuid().v4(),
};

/// One attachment row in a create/update body.
class AttachmentInput {
  const AttachmentInput(this.uploadId, {this.altText, this.altTextSet = false});

  final int uploadId;
  final String? altText;

  /// Send `altText` only when the member touched it (absent = keep as is).
  final bool altTextSet;

  Map<String, Object?> toJson() => {
    'uploadId': uploadId,
    if (altTextSet) 'altText': altText,
  };
}

/// A poll as the composer sends it (`PollDefinitionInput`).
class PollInput {
  const PollInput({
    required this.name,
    required this.options,
    this.multiple = false,
    this.anonymous = false,
    this.results = 'always',
    this.closeAt,
  });

  final String name;
  final List<String> options;
  final bool multiple;
  final bool anonymous;
  final String results;
  final DateTime? closeAt;

  Map<String, Object?> toJson() => {
    'name': name,
    'type': multiple ? 'multiple' : 'regular',
    'votersVisible': !anonymous,
    'results': results,
    'closeAt': closeAt?.toUtc().toIso8601String(),
    'options': options,
  };
}

/// The calls the posts area makes (.upstream/theta/backend/openapi.json).
extension PostsApi on ApiClient {
  // ---- Posts ----

  Future<PostCard> fetchPost(int id) async {
    final res = await get('/posts/$id');
    if (res.data is! Json) {
      throw ApiException(404, 'notFound', '');
    }
    return PostCard.fromJson(res.data as Json);
  }

  /// `POST /groups/{ref}/posts`. [idempotencyKey] is required by the API.
  Future<PostCard> createPost(
    String groupRef, {
    required String bodyMarkdown,
    String? title,
    List<AttachmentInput> attachments = const [],
    List<PollInput> polls = const [],
    bool isAnonymous = false,
    String? dismissedLinkPreviewUrl,
    required String idempotencyKey,
  }) async {
    final res = await post(
      '/groups/${Uri.encodeComponent(groupRef)}/posts',
      body: {
        'bodyMarkdown': bodyMarkdown,
        'title': (title == null || title.trim().isEmpty) ? null : title.trim(),
        'attachments': [for (final a in attachments) a.toJson()],
        if (polls.isNotEmpty) 'polls': [for (final p in polls) p.toJson()],
        'isAnonymous': isAnonymous,
        'dismissedLinkPreviewUrl': dismissedLinkPreviewUrl,
      },
      headers: idempotencyHeader(idempotencyKey),
    );
    return PostCard.fromJson(res.data as Json);
  }

  /// `PATCH /posts/{id}`: a post or a comment. Omitted fields are kept;
  /// [attachments] replaces the whole ordered list.
  Future<Json> updatePost(
    int id, {
    String? bodyMarkdown,
    List<AttachmentInput>? attachments,
    String? dismissedLinkPreviewUrl,
  }) async {
    final res = await patch(
      '/posts/$id',
      body: {
        'bodyMarkdown': ?bodyMarkdown,
        if (attachments != null)
          'attachments': [for (final a in attachments) a.toJson()],
        'dismissedLinkPreviewUrl': ?dismissedLinkPreviewUrl,
      },
    );
    return res.data is Json ? res.data as Json : const {};
  }

  /// `DELETE /posts/{id}`; a moderator may cite [ruleId].
  Future<void> deletePost(int id, {int? ruleId}) =>
      delete('/posts/$id', query: {'ruleId': ruleId});

  Future<Json> hidePost(int id, {int? ruleId}) async {
    final res = await post(
      '/posts/$id/hide',
      body: {'reason': null, 'ruleId': ruleId},
    );
    return res.data is Json ? res.data as Json : const {};
  }

  Future<Json> unhidePost(int id) async {
    final res = await post('/posts/$id/unhide', body: {'reason': null});
    return res.data is Json ? res.data as Json : const {};
  }

  Future<PostCard> pinPost(int id) => _postReturningPost('/posts/$id/pin');
  Future<PostCard> unpinPost(int id) => _postReturningPost('/posts/$id/unpin');
  Future<PostCard> makePostPublic(int id) =>
      _postReturningPost('/posts/$id/make-public');
  Future<PostCard> makePostPrivate(int id) =>
      _postReturningPost('/posts/$id/make-private');
  Future<PostCard> shareInChat(int id) =>
      _postReturningPost('/posts/$id/share-in-chat');

  Future<PostCard> _postReturningPost(String path) async {
    final res = await post(path, headers: idempotencyHeader());
    return PostCard.fromJson(res.data as Json);
  }

  Future<void> mutePost(int id) => put('/posts/$id/mute');
  Future<void> unmutePost(int id) => delete('/posts/$id/mute');

  /// `POST /posts/{id}/flags`: report to the group's moderators.
  Future<void> flagPost(
    int id, {
    String? reason,
    int? ruleId,
    String? idempotencyKey,
  }) => post(
    '/posts/$id/flags',
    body: {
      'reason': (reason == null || reason.trim().isEmpty)
          ? null
          : reason.trim(),
      'ruleId': ruleId,
    },
    headers: idempotencyHeader(idempotencyKey),
  );

  /// `POST /posts/{id}/reports`: report illegal content to Theta.
  Future<void> reportIllegal(
    int id, {
    required String category,
    String? text,
    String? idempotencyKey,
  }) => post(
    '/posts/$id/reports',
    body: {
      'category': category,
      'text': (text == null || text.trim().isEmpty) ? null : text.trim(),
    },
    headers: idempotencyHeader(idempotencyKey),
  );

  Future<Paged<Reactor>> whoReacted(
    int id, {
    String? emoji,
    String? cursor,
  }) async {
    final res = await get(
      '/posts/$id/reactions',
      query: {'emoji': emoji, 'cursor': cursor, 'limit': 50},
    );
    return Paged.fromResponse(res, Reactor.fromJson);
  }

  /// Add or remove one of the viewer's reactions (a unicode emoji or a bare
  /// custom shortcode).
  Future<ReactionSummary> setReaction(
    int id,
    String emoji, {
    required bool add,
  }) async {
    final res = add
        ? await put('/posts/$id/reaction', body: {'emoji': emoji})
        : await delete('/posts/$id/reaction', query: {'emoji': emoji});
    return ReactionSummary.fromJson(
      res.data is Json ? (res.data as Json)['reactions'] : null,
    );
  }

  Future<PostParticipants> postParticipants(int id) async {
    final res = await get('/posts/$id/participants');
    return PostParticipants.fromJson(res.data as Json);
  }

  /// `POST /posts/read`. [seenAt] is a server timestamp (the newest of the
  /// post and its comments), never the device clock.
  Future<void> markRead(int id, DateTime seenAt) => post(
    '/posts/read',
    body: {
      'marks': [
        {'id': id, 'seenAt': seenAt.toUtc().toIso8601String()},
      ],
    },
  );

  /// Opening a post reads its notifications.
  Future<void> markPostNotificationsRead(int postId) =>
      post('/notifications/read', body: {'postId': postId});

  Future<PollData> votePoll(
    int postId,
    int pollId,
    List<String> optionDigests,
  ) async {
    final res = await put(
      '/posts/$postId/polls/$pollId/vote',
      body: {'optionDigests': optionDigests},
    );
    return PollData.fromJson(res.data as Json);
  }

  Future<PollData> removePollVote(int postId, int pollId) async {
    final res = await delete('/posts/$postId/polls/$pollId/vote');
    return PollData.fromJson(res.data as Json);
  }

  Future<CardActionResult> appCardAction(int postId, String actionId) async {
    final res = await post(
      '/posts/$postId/card/actions/${Uri.encodeComponent(actionId)}',
      headers: idempotencyHeader(),
    );
    return CardActionResult.fromJson(res.data as Json);
  }

  // ---- Comments ----

  /// `GET /posts/{id}/comments`. With [directOnly] (`depth=1`) only the
  /// direct replies to [id]; otherwise the whole subtree, depth-first.
  Future<Paged<Comment>> fetchComments(
    int id, {
    bool directOnly = false,
    String? cursor,
    int limit = 100,
  }) async {
    final res = await get(
      '/posts/$id/comments',
      query: {if (directOnly) 'depth': '1', 'cursor': cursor, 'limit': limit},
    );
    return Paged.fromResponse(res, Comment.fromJson);
  }

  /// `POST /posts/{parent}/comments`: [parentId] is the post for a top-level
  /// comment, or the comment being replied to.
  Future<Comment> createComment(
    int parentId, {
    required String bodyMarkdown,
    List<AttachmentInput> attachments = const [],
    bool isAnonymous = false,
    String? dismissedLinkPreviewUrl,
    String? idempotencyKey,
  }) async {
    final res = await post(
      '/posts/$parentId/comments',
      body: {
        'bodyMarkdown': bodyMarkdown,
        if (attachments.isNotEmpty)
          'attachments': [for (final a in attachments) a.toJson()],
        if (isAnonymous) 'isAnonymous': true,
        'dismissedLinkPreviewUrl': ?dismissedLinkPreviewUrl,
      },
      headers: idempotencyHeader(idempotencyKey),
    );
    return Comment.fromJson(res.data as Json);
  }

  // ---- Groups (what the post page and composer need) ----

  Future<List<CustomEmoji>> groupEmojis(String groupRef) async {
    final res = await get(
      '/groups/${Uri.encodeComponent(groupRef)}/emojis',
      query: {'limit': 100},
    );
    return Paged.fromResponse(res, CustomEmoji.fromJson).items;
  }

  Future<List<GroupRule>> groupRules(String groupRef) async {
    final res = await get('/groups/${Uri.encodeComponent(groupRef)}/rules');
    return Paged.fromResponse(res, GroupRule.fromJson).items
      ..sort((a, b) => a.position.compareTo(b.position));
  }

  Future<List<DocumentFolder>> documentFolders(String groupRef) async {
    final res = await get(
      '/groups/${Uri.encodeComponent(groupRef)}/documents/folders',
    );
    return Paged.fromResponse(res, DocumentFolder.fromJson).items;
  }

  Future<void> addToDocuments(String groupRef, int uploadId, int? folderId) =>
      post(
        '/groups/${Uri.encodeComponent(groupRef)}/documents',
        body: {'uploadId': uploadId, 'folderId': folderId},
        headers: idempotencyHeader(),
      );

  /// `GET /users?inGroup=`: people to @mention in a group.
  Future<Paged<MentionCandidate>> mentionCandidates(
    String groupRef, {
    String? query,
  }) async {
    final res = await get(
      '/users',
      query: {
        'inGroup': groupRef,
        'limit': 100,
        if (query != null && query.isNotEmpty) 'q': query,
      },
    );
    return Paged.fromResponse(res, MentionCandidate.fromJson);
  }

  // ---- Misc ----

  Future<LinkPreviewData?> linkPreview(String url) async {
    try {
      final res = await get('/link-previews', query: {'url': url});
      return res.data is Json ? LinkPreviewData(res.data as Json) : null;
    } on ApiException catch (e) {
      if (e.code == 'notFound') return null;
      rethrow;
    }
  }

  Future<UploadLimits?> uploadLimits() async {
    final res = await get('/meta');
    final data = res.data;
    if (data is Json && data['uploads'] is Json) {
      return UploadLimits.fromJson(data['uploads'] as Json);
    }
    return null;
  }

  /// `POST /uploads/video`: a ticket to send the file over TUS.
  Future<VideoTicket> videoUploadTicket({
    required String filename,
    required String sha1,
    required int filesize,
    required UploadScope scope,
    String? idempotencyKey,
  }) async {
    final res = await post(
      '/uploads/video',
      body: {
        'filename': filename,
        'sha1': sha1,
        'filesize': filesize,
        'scope': scope.toJson(),
      },
      headers: idempotencyHeader(idempotencyKey),
    );
    return VideoTicket.fromJson(res.data as Json);
  }
}

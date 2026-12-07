import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/groups/models.dart';

String _ref(String ref) => Uri.encodeComponent(ref);

/// The group page's calls: the group, its posts, membership, follow,
/// favourite, notifications, rules, report, members. Explore, documents,
/// emojis etc. have their own files.
extension GroupsApi on ApiClient {
  Future<Group> fetchGroup(String ref) async {
    final res = await get('/groups/${_ref(ref)}');
    return Group.fromJson(res.data as Json);
  }

  /// `GET /groups`, any filter: `sort` (`recommended`, `largest`, `newest`,
  /// `personal`, …), `member` (`me`, `invited`, `following`), `parent`,
  /// `location`, `hasPoint`, `public`.
  Future<Paged<Group>> listGroups({
    String? cursor,
    String? q,
    String? sort,
    String? member,
    String? parent,
    String? location,
    bool? hasPoint,
    bool publicOnly = false,
    int? limit,
  }) async {
    final res = await get(
      '/groups',
      query: {
        'cursor': cursor,
        if (q != null && q.isNotEmpty) 'q': q,
        'sort': sort,
        'member': member,
        'parent': parent,
        'location': location,
        if (hasPoint != null) 'hasPoint': '$hasPoint',
        if (publicOnly) 'public': 'true',
        'limit': limit,
      },
    );
    return Paged.fromResponse(res, Group.fromJson);
  }

  /// My groups in my order (`sort=personal`), every page.
  Future<List<Group>> fetchMyGroups() async {
    final all = <Group>[];
    String? cursor;
    do {
      final page = await listGroups(
        member: 'me',
        sort: 'personal',
        limit: 100,
        cursor: cursor,
      );
      all.addAll(page.items);
      cursor = page.hasMore ? page.nextCursor : null;
    } while (cursor != null);
    return all;
  }

  /// `sort`: `newest`, `recent_comments` or `popular`.
  Future<Paged<PostCard>> fetchGroupPosts(
    String ref, {
    String? cursor,
    String sort = 'newest',
  }) async {
    final res = await get(
      '/groups/${_ref(ref)}/posts',
      query: {'cursor': cursor, 'sort': sort, 'limit': 20},
    );
    return Paged.fromResponse(res, PostCard.fromJson);
  }

  /// Joins, or applies when the group approves members. Returns the new
  /// membership status (`active` joined, `pending` requested).
  Future<String?> joinGroupWith(
    String ref, {
    Map<String, String>? applicationAnswers,
  }) async {
    final res = await put(
      '/groups/${_ref(ref)}/membership',
      body: {
        if (applicationAnswers != null && applicationAnswers.isNotEmpty)
          'applicationAnswers': applicationAnswers,
      },
    );
    final data = res.data;
    return data is Json ? data['status'] as String? : null;
  }

  /// Leaves, or withdraws a pending application.
  Future<void> leaveOrWithdraw(String ref) =>
      delete('/groups/${_ref(ref)}/membership');

  Future<LeavePreview> fetchLeavePreview(String ref) async {
    final res = await get('/groups/${_ref(ref)}/membership/leave-preview');
    return LeavePreview.fromJson(
      res.data is Json ? res.data as Json : const {},
    );
  }

  /// `PATCH /groups/{ref}/membership`: `isFavourite`, `hasVisited`,
  /// `notifyOnFlags`, `welcomeDismissed`.
  Future<void> patchMembership(String ref, Json body) =>
      patch('/groups/${_ref(ref)}/membership', body: body);

  Future<void> setFavourite(String ref, bool value) =>
      patchMembership(ref, {'isFavourite': value});

  Future<void> markGroupVisited(String ref) =>
      patchMembership(ref, {'hasVisited': true});

  Future<void> followGroup(String ref) => put('/groups/${_ref(ref)}/follow');

  Future<void> unfollowGroup(String ref) =>
      delete('/groups/${_ref(ref)}/follow');

  Future<void> markFollowVisited(String ref) =>
      patch('/groups/${_ref(ref)}/follow', body: {'hasVisited': true});

  /// Every rule, in order.
  Future<List<GroupRule>> fetchRules(String ref) async {
    final all = <GroupRule>[];
    String? cursor;
    do {
      final res = await get(
        '/groups/${_ref(ref)}/rules',
        query: {'cursor': cursor},
      );
      final page = Paged.fromResponse(res, GroupRule.fromJson);
      all.addAll(page.items);
      cursor = page.hasMore ? page.nextCursor : null;
    } while (cursor != null);
    return all;
  }

  /// `reason`: `spam`, `hateful`, `impersonation` or `other`. A 409
  /// `conflict` means the viewer already reported the group.
  Future<void> reportGroup(int groupId, String reason, String? text) => post(
    '/groups/$groupId/reports',
    body: {
      'reason': reason,
      'text': (text == null || text.trim().isEmpty) ? null : text.trim(),
    },
  );

  Future<GroupNotificationState> fetchGroupNotifications(int groupId) async {
    final res = await get('/me/notification-preferences');
    return GroupNotificationState.fromPrefs(
      res.data is Json ? res.data as Json : const {},
      groupId,
    );
  }

  Future<Json?> putGroupNotifications(String ref, Json body) async {
    final res = await put(
      '/me/notification-preferences/groups/${_ref(ref)}',
      body: body,
    );
    return res.data is Json ? res.data as Json : null;
  }

  Future<void> resetGroupNotifications(String ref) =>
      delete('/me/notification-preferences/groups/${_ref(ref)}');

  /// `GET /groups/{ref}/members`.
  Future<Paged<MemberRow>> fetchMembers(
    String ref, {
    String? cursor,
    String? status,
    String? role,
    String? q,
    bool includeInherited = false,
    String? bots,
    String? sort,
    int? limit,
  }) async {
    final res = await get(
      '/groups/${_ref(ref)}/members',
      query: {
        'cursor': cursor,
        'status': status,
        'role': role,
        if (q != null && q.isNotEmpty) 'q': q,
        if (includeInherited) 'includeInherited': 'true',
        'bots': bots,
        'sort': sort,
        'limit': limit,
      },
    );
    return Paged.fromResponse(res, MemberRow.fromJson);
  }

  /// The group chat's conversation id, or null.
  Future<int?> fetchGroupChatId(String ref) async {
    final res = await get('/groups/${_ref(ref)}/chat');
    final d = res.data;
    return d is Json && d['conversationId'] is num
        ? (d['conversationId'] as num).toInt()
        : null;
  }
}

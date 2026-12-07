import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/config.dart';
import 'package:priota/features/group_admin/models.dart';

String _ref(String ref) => Uri.encodeComponent(ref);

/// The group administration endpoints (`/groups/{ref}/…`, `/flags/…`,
/// `/invites/…`). [ref] is a group's slug or id.
extension GroupAdminApi on ApiClient {
  // The group document and its settings

  Future<Group> adminGroup(String ref) async {
    final res = await get('/groups/${_ref(ref)}');
    return Group.fromJson(res.data as Json);
  }

  /// `PATCH /groups/{ref}`: an absent key is untouched, `null` clears.
  Future<Group> updateGroup(String ref, Json body) async {
    final res = await patch('/groups/${_ref(ref)}', body: body);
    return Group.fromJson(res.data as Json);
  }

  Future<void> deleteGroup(String ref) async {
    await delete('/groups/${_ref(ref)}');
  }

  /// `GET /groups?parent=` (direct sub-groups) or `?ancestor=` (the tree).
  Future<Paged<Group>> groupsUnder(
    String ref, {
    bool wholeTree = false,
    String? cursor,
    String? sort,
  }) async {
    final res = await get(
      '/groups',
      query: {
        if (wholeTree) 'ancestor': ref else 'parent': ref,
        'sort': ?sort,
        'cursor': ?cursor,
      },
    );
    return Paged.fromResponse(res, Group.fromJson);
  }

  /// `POST /groups`: a sub-group of [parentId] with the who-pair chosen.
  Future<Group> createSubGroup({
    required int parentId,
    required String name,
    String? description,
    required String audience,
    required String privacyLevel,
    String? idempotencyKey,
  }) async {
    final res = await post(
      '/groups',
      body: {
        'name': name,
        'description': (description == null || description.isEmpty)
            ? null
            : description,
        'parentGroupId': parentId,
        'audience': audience,
        'privacyLevel': privacyLevel,
      },
      headers: {'Idempotency-Key': idempotencyKey ?? const Uuid().v4()},
    );
    return Group.fromJson(res.data as Json);
  }

  Future<GroupStats> groupStats(String ref) async {
    final res = await get('/groups/${_ref(ref)}/stats');
    return GroupStats.fromJson(res.data as Json);
  }

  // Members

  Future<Paged<Membership>> groupMembers(
    String ref, {
    String? status,
    String? query,
    String? bots,
    String? cursor,
    int? limit,
  }) async {
    final res = await get(
      '/groups/${_ref(ref)}/members',
      query: {
        'status': ?status,
        if (query != null && query.isNotEmpty) 'q': query,
        'bots': ?bots,
        'cursor': ?cursor,
        'limit': ?limit,
      },
    );
    return Paged.fromResponse(res, Membership.fromJson);
  }

  Future<Membership> getMembership(String ref, int userId) async {
    final res = await get('/groups/${_ref(ref)}/members/$userId');
    return Membership.fromJson(res.data as Json);
  }

  Future<Membership> approveMember(String ref, int userId) async {
    final res = await post('/groups/${_ref(ref)}/members/$userId/approve');
    return Membership.fromJson(res.data as Json);
  }

  Future<Membership> rejectMember(
    String ref,
    int userId, {
    String? reason,
  }) async {
    final res = await post(
      '/groups/${_ref(ref)}/members/$userId/reject',
      body: {'reason': reason},
    );
    return Membership.fromJson(res.data as Json);
  }

  /// [untilDays] null bans for good; a number suspends for that many days.
  Future<Membership> banMember(
    String ref,
    int userId, {
    required String reason,
    int? untilDays,
  }) async {
    final res = await post(
      '/groups/${_ref(ref)}/members/$userId/ban',
      body: {'reason': reason, 'untilDays': untilDays},
    );
    return Membership.fromJson(res.data as Json);
  }

  Future<Membership> expelMember(
    String ref,
    int userId, {
    required String reason,
  }) async {
    final res = await post(
      '/groups/${_ref(ref)}/members/$userId/expel',
      body: {'reason': reason},
    );
    return Membership.fromJson(res.data as Json);
  }

  Future<void> liftSuspension(String ref, int userId) async {
    await delete('/groups/${_ref(ref)}/members/$userId/suspension');
  }

  Future<Membership> changeMemberRole(
    String ref,
    int userId,
    String role,
  ) async {
    final res = await patch(
      '/groups/${_ref(ref)}/members/$userId',
      body: {'role': role},
    );
    return Membership.fromJson(res.data as Json);
  }

  /// The names of the sub-groups the person also leaves.
  Future<List<String>> removalPreview(String ref, int userId) async {
    final res = await get(
      '/groups/${_ref(ref)}/members/$userId/removal-preview',
    );
    final data = res.data is Json
        ? res.data as Json
        : const <String, dynamic>{};
    return [
      for (final g in (data['alsoLeaves'] as List?) ?? const [])
        if (g is Json && g['name'] is String) g['name'] as String,
    ];
  }

  /// `PATCH /groups/{ref}/membership`: the viewer's own flag notifications.
  Future<Membership> setNotifyOnFlags(String ref, bool enabled) async {
    final res = await patch(
      '/groups/${_ref(ref)}/membership',
      body: {'notifyOnFlags': enabled},
    );
    return Membership.fromJson(res.data as Json);
  }

  /// `GET /groups/{ref}/members/export`: the member list as CSV text. The
  /// envelope does not apply (the body is CSV), so this goes around [send];
  /// [client] is for tests.
  Future<Uint8List> exportMembersCsv(String ref, {http.Client? client}) async {
    final c = client ?? http.Client();
    final res = await c.get(
      uri('/groups/${_ref(ref)}/members/export'),
      headers: {
        'Accept': 'text/csv',
        'X-Theta-Client': kClientId,
        'User-Agent': kUserAgent,
        if (locale != null) 'Cookie': 'theta_locale=$locale',
        ...imageHeaders,
      },
    );
    if (client == null) c.close();
    if (res.statusCode >= 400) {
      Object? err;
      try {
        err = (jsonDecode(utf8.decode(res.bodyBytes)) as Map)['error'];
      } catch (_) {}
      throw ApiException(
        res.statusCode,
        (err is Map ? err['code'] as String? : null) ?? 'http${res.statusCode}',
        (err is Map ? err['message'] as String? : null) ??
            'HTTP ${res.statusCode}',
      );
    }
    return res.bodyBytes;
  }

  // Moderation: flags, banned words, DM reports, rules

  Future<Paged<Flag>> groupFlags(
    String ref,
    String status, {
    String? cursor,
  }) async {
    final res = await get(
      '/groups/${_ref(ref)}/flags',
      query: {'status': status, 'cursor': cursor},
    );
    return Paged.fromResponse(res, Flag.fromJson);
  }

  /// [verdict] is `dismiss`, `hide-post` or `delete-post`.
  Future<Flag> flagVerdict(
    int flagId,
    String verdict, {
    String? note,
    int? ruleId,
  }) async {
    final res = await post(
      '/flags/$flagId/$verdict',
      body: {
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        if (verdict != 'dismiss' && ruleId != null) 'ruleId': ruleId,
      },
    );
    return Flag.fromJson(res.data as Json);
  }

  Future<Paged<BannedWord>> bannedWords(String ref, {String? cursor}) async {
    final res = await get(
      '/groups/${_ref(ref)}/banned-words',
      query: {'cursor': cursor},
    );
    return Paged.fromResponse(res, BannedWord.fromJson);
  }

  Future<BannedWord> addBannedWord(String ref, String word) async {
    final res = await post(
      '/groups/${_ref(ref)}/banned-words',
      body: {'word': word},
    );
    return BannedWord.fromJson(res.data as Json);
  }

  Future<void> removeBannedWord(String ref, int id) async {
    await delete('/groups/${_ref(ref)}/banned-words/$id');
  }

  Future<Paged<DmReport>> dmReports(
    String ref,
    String status, {
    String? cursor,
  }) async {
    final res = await get(
      '/groups/${_ref(ref)}/dm-reports',
      query: {'status': status, 'cursor': cursor},
    );
    return Paged.fromResponse(res, DmReport.fromJson);
  }

  /// [status] is `handled` or `dismissed`.
  Future<DmReport> resolveDmReport(
    String ref,
    int id,
    String status, {
    String? note,
  }) async {
    final res = await patch(
      '/groups/${_ref(ref)}/dm-reports/$id',
      body: {
        'status': status,
        if (note != null && note.isNotEmpty) 'note': note,
      },
    );
    return DmReport.fromJson(res.data as Json);
  }

  Future<List<GroupRule>> groupRules(String ref) async {
    final res = await get('/groups/${_ref(ref)}/rules', query: {'limit': 50});
    return Paged.fromResponse(res, GroupRule.fromJson).items;
  }

  Future<GroupRule> createRule(String ref, String title, String? body) async {
    final res = await post(
      '/groups/${_ref(ref)}/rules',
      body: {'title': title, 'body': body},
    );
    return GroupRule.fromJson(res.data as Json);
  }

  Future<GroupRule> updateRule(String ref, int id, Json changes) async {
    final res = await patch('/groups/${_ref(ref)}/rules/$id', body: changes);
    return GroupRule.fromJson(res.data as Json);
  }

  Future<void> deleteRule(String ref, int id) async {
    await delete('/groups/${_ref(ref)}/rules/$id');
  }

  // Group chat

  Future<GroupChat> groupChat(String ref, {bool count = false}) async {
    final res = await get(
      '/groups/${_ref(ref)}/chat',
      query: {if (count) 'count': 'true'},
    );
    return GroupChat.fromJson(res.data as Json);
  }

  Future<GroupChat> createGroupChat(String ref) async {
    final res = await put('/groups/${_ref(ref)}/chat');
    return GroupChat.fromJson(res.data as Json);
  }

  Future<GroupChat> deleteGroupChat(String ref) async {
    final res = await delete('/groups/${_ref(ref)}/chat');
    return res.data is Json
        ? GroupChat.fromJson(res.data as Json)
        : GroupChat();
  }

  // Bot

  Future<GroupBot> groupBot(String ref) async {
    final res = await get('/groups/${_ref(ref)}/bot');
    return GroupBot.fromJson(res.data as Json);
  }

  Future<GroupBot> createGroupBot(
    String ref,
    String name,
    String persona,
  ) async {
    final res = await post(
      '/groups/${_ref(ref)}/bot',
      body: {'name': name, 'persona': persona},
    );
    return GroupBot.fromJson(res.data as Json);
  }

  Future<GroupBot> updateGroupBot(String ref, Json changes) async {
    final res = await patch('/groups/${_ref(ref)}/bot', body: changes);
    return GroupBot.fromJson(res.data as Json);
  }

  Future<GroupBot> setGroupBotEnabled(String ref, bool enabled) async {
    final res = await post(
      '/groups/${_ref(ref)}/bot/${enabled ? 'enable' : 'disable'}',
    );
    return GroupBot.fromJson(res.data as Json);
  }

  Future<List<GroupBotTrace>> groupBotTraces(String ref) async {
    final res = await get('/groups/${_ref(ref)}/bot/traces');
    final data = res.data;
    return data is List
        ? data.whereType<Json>().map(GroupBotTrace.fromJson).toList()
        : [];
  }

  // Invitations

  Future<Paged<Invite>> groupInvites(String ref, {String? cursor}) async {
    final res = await get(
      '/groups/${_ref(ref)}/invites',
      query: {'cursor': cursor},
    );
    return Paged.fromResponse(res, Invite.fromJson);
  }

  /// By [email] or by [userId]; requires an `Idempotency-Key`.
  Future<Invite> createInvite(
    String ref, {
    String? email,
    int? userId,
    String? idempotencyKey,
  }) async {
    final res = await post(
      '/groups/${_ref(ref)}/invites',
      body: {'email': ?email, 'userId': ?userId},
      headers: {'Idempotency-Key': idempotencyKey ?? const Uuid().v4()},
    );
    return Invite.fromJson(res.data as Json);
  }

  Future<void> resendInvite(int id) async {
    await post('/invites/$id/resend');
  }

  Future<String> inviteUrl(int id) async {
    final res = await post('/invites/$id/link');
    return (res.data as Json)['url'] as String? ?? '';
  }

  Future<void> revokeInvite(int id) async {
    await delete('/invites/$id');
  }

  Future<GroupInviteLink?> groupInviteLink(String ref) async {
    final res = await get('/groups/${_ref(ref)}/invite-link');
    return res.data is Json ? GroupInviteLink.fromJson(res.data as Json) : null;
  }

  Future<GroupInviteLink> createGroupInviteLink(String ref) async {
    final res = await post('/groups/${_ref(ref)}/invite-link');
    return GroupInviteLink.fromJson(res.data as Json);
  }

  Future<String> groupInviteLinkUrl(int linkId) async {
    final res = await post('/invite-links/$linkId/link');
    return (res.data as Json)['url'] as String? ?? '';
  }

  Future<void> revokeGroupInviteLink(int linkId) async {
    await delete('/invite-links/$linkId');
  }

  /// `GET /users?sharedGroupsOnly=true`: people one may invite by name.
  Future<List<UserSummary>> searchInvitees(String q) async {
    final res = await get(
      '/users',
      query: {
        'q': q,
        'messageableBy': 'me',
        'sharedGroupsOnly': 'true',
        'limit': 20,
      },
    );
    return Paged.fromResponse(res, UserSummary.fromJson).items;
  }

  // Broadcasts

  Future<Broadcast> createBroadcast(
    String ref, {
    String? title,
    required String bodyMarkdown,
    required List<int> targetGroupIds,
    required String idempotencyKey,
  }) async {
    final res = await post(
      '/groups/${_ref(ref)}/broadcasts',
      body: {
        'title': title,
        'bodyMarkdown': bodyMarkdown,
        'targetGroupIds': targetGroupIds,
      },
      headers: {'Idempotency-Key': idempotencyKey},
    );
    return Broadcast.fromJson(res.data as Json);
  }

  Future<Polled<Broadcast>> broadcastProgress(
    String ref,
    int id, {
    String? ifChanged,
  }) async {
    final res = await get(
      '/groups/${_ref(ref)}/broadcasts/$id',
      query: {'ifChanged': ifChanged},
    );
    final meta = res.meta;
    final pollAfter = meta['pollAfterMs'];
    if (meta['unchanged'] == true) {
      return Polled(
        unchanged: true,
        state: meta['state'] as String?,
        pollAfterMs: pollAfter is num ? pollAfter.toInt() : null,
      );
    }
    return Polled(
      unchanged: false,
      data: res.data is Json ? Broadcast.fromJson(res.data as Json) : null,
      state: meta['state'] as String?,
      pollAfterMs: pollAfter is num ? pollAfter.toInt() : null,
    );
  }

  Future<Paged<Broadcast>> broadcasts(String ref, {String? cursor}) async {
    final res = await get(
      '/groups/${_ref(ref)}/broadcasts',
      query: {'cursor': cursor},
    );
    return Paged.fromResponse(res, Broadcast.fromJson);
  }

  // Visibility and placement

  Future<AudiencePreview> audiencePreview(String ref, String audience) async {
    final res = await get(
      '/groups/${_ref(ref)}/audience-preview',
      query: {'audience': audience},
    );
    return AudiencePreview.fromJson(res.data as Json);
  }

  /// Groups this one may move under; each carries `unavailableReason`.
  Future<List<Group>> moveTargets(String ref, String q) async {
    final res = await get(
      '/groups/${_ref(ref)}/move-targets',
      query: {if (q.isNotEmpty) 'q': q},
    );
    final data = res.data;
    return data is List
        ? data.whereType<Json>().map(Group.fromJson).toList()
        : [];
  }

  Future<MovePreview> movePreview(
    String ref, {
    int? parentGroupId,
    String? privacyLevel,
  }) async {
    final res = await get(
      '/groups/${_ref(ref)}/move-preview',
      query: {'parentGroupId': ?parentGroupId, 'privacyLevel': ?privacyLevel},
    );
    return MovePreview.fromJson(res.data as Json);
  }

  /// [parentGroupId] null makes the group standalone.
  Future<Group> moveGroup(
    String ref, {
    required int? parentGroupId,
    String? privacyLevel,
  }) async {
    final res = await post(
      '/groups/${_ref(ref)}/move',
      body: {'parentGroupId': parentGroupId, 'privacyLevel': ?privacyLevel},
    );
    return Group.fromJson(res.data as Json);
  }

  // Messenger import (an experiment)

  /// The latest import, or null for none. A `notFound` error means the
  /// experiment is off for the group.
  Future<MessengerImport?> messengerImport(String ref) async {
    final res = await get('/groups/${_ref(ref)}/messenger-import');
    return res.data is Json ? MessengerImport.fromJson(res.data as Json) : null;
  }

  Future<MessengerImport?> deleteMessengerImport(int id) async {
    final res = await delete('/messenger-imports/$id');
    return res.data is Json ? MessengerImport.fromJson(res.data as Json) : null;
  }
}

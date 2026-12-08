import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/events/models.dart';

/// `one` or `following`: which dates of a series an edit or a cancel touches.
typedef SeriesScope = String;

/// The events area's calls (.upstream/theta/backend/openapi.json, "Begivenheder").
extension EventsApi on ApiClient {
  /// `GET /events`: the list, a group's, the calendar's window or the past.
  Future<Paged<ThetaEvent>> events({
    String? group,
    DateTime? from,
    DateTime? to,
    bool past = false,
    bool attending = false,
    String? cursor,
    int? limit,
  }) async {
    final res = await get(
      '/events',
      query: {
        'group': group,
        'from': from?.toUtc().toIso8601String(),
        'to': to?.toUtc().toIso8601String(),
        if (past) 'past': 'true',
        if (attending) 'attending': 'me',
        'limit': limit,
        'cursor': cursor,
      },
    );
    return Paged.fromResponse(res, ThetaEvent.fromJson);
  }

  /// The whole window, every page: the calendar draws all of a month.
  Future<List<ThetaEvent>> eventWindow(DateTime from, DateTime to) async {
    final all = <ThetaEvent>[];
    String? cursor;
    do {
      final page = await events(from: from, to: to, cursor: cursor, limit: 100);
      all.addAll(page.items);
      cursor = page.hasMore ? page.nextCursor : null;
    } while (cursor != null);
    return all;
  }

  Future<ThetaEvent> event(int id) async {
    final res = await get('/events/$id');
    return ThetaEvent.fromJson(res.data as Json);
  }

  /// The groups behind an event the viewer may not see (its 404 page).
  Future<List<GroupSummary>> eventHostGroups(int id) async {
    final res = await get('/events/$id/host-groups');
    final data = res.data;
    return data is List
        ? data.whereType<Json>().map(GroupSummary.fromJson).toList()
        : const [];
  }

  /// `POST /events`, with the caller's [idempotencyKey] (one per press).
  Future<ThetaEvent> createEvent(
    Json body, {
    required String idempotencyKey,
  }) async {
    final res = await post(
      '/events',
      body: body,
      headers: {'Idempotency-Key': idempotencyKey},
    );
    return ThetaEvent.fromJson(res.data as Json);
  }

  /// `PATCH /events/{id}`: an absent key is untouched, `null` clears.
  Future<ThetaEvent> updateEvent(
    int id,
    Json patch, {
    SeriesScope? scope,
  }) async {
    final res = await send(
      'PATCH',
      '/events/$id',
      query: {'scope': scope},
      body: patch,
    );
    return ThetaEvent.fromJson(res.data as Json);
  }

  /// `DELETE /events/{id}`: cancels the event (or the series' dates).
  Future<void> deleteEvent(int id, {SeriesScope? scope}) =>
      delete('/events/$id', query: {'scope': scope});

  /// `PUT /events/{id}/rsvp`, or `DELETE` when [status] is null (withdraw).
  Future<RsvpState> setRsvp(
    int id,
    String? status, {
    bool joinGroup = false,
  }) async {
    final res = status == null
        ? await delete('/events/$id/rsvp')
        : await put(
            '/events/$id/rsvp',
            body: {'status': status, if (joinGroup) 'joinGroup': true},
          );
    return RsvpState.fromJson(res.data);
  }

  Future<Paged<EventRsvp>> eventRsvps(
    int id, {
    String? status,
    String? cursor,
  }) async {
    final res = await get(
      '/events/$id/rsvps',
      query: {'status': status, 'cursor': cursor},
    );
    return Paged.fromResponse(res, EventRsvp.fromJson);
  }

  /// The discussion: `EventPostCard`s, which parse as [PostCard].
  Future<Paged<PostCard>> eventPosts(int id, {String? cursor}) async {
    final res = await get('/events/$id/posts', query: {'cursor': cursor});
    return Paged.fromResponse(res, PostCard.fromJson);
  }

  Future<PostCard> eventPost(int id, int postId) async {
    final res = await get('/events/$id/posts/$postId');
    return PostCard.fromJson(res.data as Json);
  }

  /// `POST /events/{id}/posts`; [attachments] are `{uploadId, kind?}`.
  Future<PostCard> createEventPost(
    int id,
    String markdown, {
    List<Json> attachments = const [],
    required String idempotencyKey,
  }) async {
    final res = await post(
      '/events/$id/posts',
      body: {
        'bodyMarkdown': markdown,
        if (attachments.isNotEmpty) 'attachments': attachments,
      },
      headers: {'Idempotency-Key': idempotencyKey},
    );
    return PostCard.fromJson(res.data as Json);
  }

  /// Opening an event reads its notifications.
  Future<void> markEventNotificationsRead(int id) =>
      post('/notifications/read', body: {'eventId': id});

  /// Takes a person off an event with no group, or ([removed] false) undoes it.
  Future<void> setEventRemoval(int id, int userId, {required bool removed}) =>
      removed
      ? put('/events/$id/removals/$userId')
      : delete('/events/$id/removals/$userId');

  Future<List<EventRemoval>> eventRemovals(int id) async {
    final res = await get('/events/$id/removals');
    final data = res.data;
    return data is List
        ? data.whereType<Json>().map(EventRemoval.fromJson).toList()
        : const [];
  }

  Future<List<UserSummary>> eventMentionCandidates(int id) async {
    final res = await get('/events/$id/mention-candidates');
    final data = res.data;
    return data is List
        ? data.whereType<Json>().map(UserSummary.fromJson).toList()
        : const [];
  }

  Future<void> setEventEditor(int id, int userId, {required bool editor}) =>
      editor
      ? put('/events/$id/editors/$userId')
      : delete('/events/$id/editors/$userId');

  Future<void> setEventMuted(int id, {required bool muted}) =>
      muted ? put('/events/$id/mute') : delete('/events/$id/mute');

  /// The anonymous sign-up form (202, empty: the rest goes by mail).
  Future<void> eventSignup(
    int id, {
    required String email,
    required String firstName,
    required String lastName,
    bool joinGroup = false,
    String? note,
  }) => post(
    '/events/$id/signups',
    body: {
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'joinGroup': joinGroup,
      'note': ?note,
    },
  );

  Future<AttendanceRequestState> requestAttendance(
    int id, {
    String? note,
    bool joinGroup = false,
  }) async {
    final res = await put(
      '/events/$id/attendance-request',
      body: {'note': note, if (joinGroup) 'joinGroup': true},
    );
    return AttendanceRequestState.fromJson(res.data);
  }

  Future<AttendanceRequestState> withdrawAttendanceRequest(int id) async {
    final res = await delete('/events/$id/attendance-request');
    return AttendanceRequestState.fromJson(res.data);
  }

  Future<InviteeList> eventInvitees(int id) async {
    final res = await get('/events/$id/invitees');
    return InviteeList.fromJson(res.data);
  }

  /// Replaces the whole invitation list; the answer carries the tallies.
  Future<InviteeList> replaceInvitees(
    int id,
    List<String> emails, {
    SeriesScope? scope,
  }) async {
    final res = await send(
      'PUT',
      '/events/$id/invitees',
      query: {'scope': scope},
      body: {'emails': emails},
    );
    return InviteeList.fromJson(res.data);
  }

  Future<Paged<AttendanceRequest>> attendanceRequests(
    int id, {
    String status = 'pending',
    String? cursor,
  }) async {
    final res = await get(
      '/events/$id/attendance-requests',
      query: {'status': status, 'cursor': cursor},
    );
    return Paged.fromResponse(res, AttendanceRequest.fromJson);
  }

  /// [decision] is `approve` or `decline`.
  Future<AttendanceDecisionResult> decideAttendance(
    int id, {
    required List<int> userIds,
    required String decision,
    String? message,
  }) async {
    final res = await post(
      '/events/$id/attendance-requests/decisions',
      body: {
        'userIds': userIds,
        'decision': decision,
        if (message != null && message.trim().isNotEmpty)
          'message': message.trim(),
      },
    );
    return AttendanceDecisionResult.fromJson(res.data);
  }

  /// Address search for the pin (at most 8 hits; under 2 characters is []).
  Future<List<PlaceHit>> searchPlaces(String q) async {
    final res = await get('/places/search', query: {'q': q});
    final data = res.data;
    return [
      if (data is List)
        for (final j in data.whereType<Json>()) ?PlaceHit.maybe(j),
    ];
  }

  /// Members of a group matching [q] (`GET /users?inGroup=`), for editors.
  Future<List<UserSummary>> searchGroupMembers(String q, int groupId) async {
    final res = await get(
      '/users',
      query: {'inGroup': '$groupId', if (q.isNotEmpty) 'q': q, 'limit': 100},
    );
    final data = res.data;
    return data is List
        ? data.whereType<Json>().map(UserSummary.fromJson).toList()
        : const [];
  }

  /// Every group the viewer is a member of (all pages): the composer's list.
  Future<List<Group>> myEventGroups() async {
    final all = <Group>[];
    String? cursor;
    do {
      final res = await get(
        '/groups',
        query: {'member': 'me', 'limit': 100, 'cursor': cursor},
      );
      final page = Paged.fromResponse(res, Group.fromJson);
      all.addAll(page.items);
      cursor = page.hasMore ? page.nextCursor : null;
    } while (cursor != null);
    return all;
  }
}

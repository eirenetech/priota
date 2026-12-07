import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/events/models.dart';

import 'event_fixtures.dart';

Map<String, dynamic> body(http.Request r) =>
    jsonDecode(r.body) as Map<String, dynamic>;

void main() {
  test('GET /events: filters, cursor and parsing', () async {
    final fake = FakeTheta({
      'GET /events': (r) => jsonResponse(
        envelope([
          eventJson(
            9,
            series: {
              'id': 3,
              'repeat': 'weekly',
              'lastStartsAt': '2027-06-01T17:00:00.000Z',
              'laterCount': 4,
            },
          ),
        ], page: pageOf(next: 'c2')),
      ),
    });
    final page = await fake.api().events(
      past: true,
      cursor: 'c1',
      group: 'naboer',
    );
    final q = fake.log.single.url.queryParameters;
    expect(q['past'], 'true');
    expect(q['cursor'], 'c1');
    expect(q['group'], 'naboer');
    expect(page.nextCursor, 'c2');
    expect(page.hasMore, isTrue);
    final e = page.items.single;
    expect(e.id, 9);
    expect(e.title, 'Fællesspisning');
    expect(e.rsvpSummary.goingCount, 2);
    expect(e.groups.single.slug, 'naboer');
    expect(e.series?.repeat, 'weekly');
    expect(e.series?.laterCount, 4);
    expect(e.cap('rsvp'), isTrue);
    expect(e.cap('edit'), isFalse);
    expect(e.createdBy?.name, 'Anna Andersen');
  });

  test('eventWindow walks every page of the month', () async {
    var n = 0;
    final fake = FakeTheta({
      'GET /events': (r) {
        n++;
        return jsonResponse(
          envelope([eventJson(n)], page: pageOf(next: n < 3 ? 'p$n' : null)),
        );
      },
    });
    final all = await fake.api().eventWindow(
      DateTime(2027, 3, 1),
      DateTime(2027, 4, 1),
    );
    expect(all.map((e) => e.id), [1, 2, 3]);
    final q = fake.log.first.url.queryParameters;
    expect(q['limit'], '100');
    expect(q['from'], DateTime(2027, 3, 1).toUtc().toIso8601String());
    expect(fake.log[1].url.queryParameters['cursor'], 'p1');
  });

  test('GET /events/{id} and its host groups', () async {
    final fake = FakeTheta({
      'GET /events/9': (r) =>
          jsonResponse(envelope(eventJson(9, myRsvp: 'going'))),
      'GET /events/9/host-groups': (r) => jsonResponse(
        envelope([
          {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
        ]),
      ),
    });
    final e = await fake.api().event(9);
    expect(e.myRsvp, Rsvp.going);
    final hosts = await fake.api().eventHostGroups(9);
    expect(hosts.single.name, 'Naboerne');
  });

  test('POST /events sends the Idempotency-Key and the body', () async {
    final fake = FakeTheta({
      'POST /events': (r) => jsonResponse(envelope(eventJson(10)), 201),
    });
    final e = await fake.api().createEvent({
      'title': 'Ny',
      'startsAt': '2027-01-01T10:00:00.000Z',
      'groupIds': [7],
    }, idempotencyKey: 'k-1');
    final req = fake.log.single;
    expect(req.headers['Idempotency-Key'], 'k-1');
    expect(body(req)['groupIds'], [7]);
    expect(e.id, 10);
  });

  test('PATCH and DELETE carry the series scope', () async {
    final fake = FakeTheta({
      'PATCH /events/9': (r) =>
          jsonResponse(envelope(eventJson(9, title: 'Ret'))),
      'DELETE /events/9': (r) => jsonResponse(null, 204),
    });
    final e = await fake.api().updateEvent(9, {
      'title': 'Ret',
    }, scope: 'following');
    expect(e.title, 'Ret');
    expect(fake.log[0].url.queryParameters['scope'], 'following');
    expect(body(fake.log[0]), {'title': 'Ret'});
    await fake.api().deleteEvent(9, scope: 'one');
    expect(fake.log[1].method, 'DELETE');
    expect(fake.log[1].url.queryParameters['scope'], 'one');
    await fake.api().deleteEvent(9);
    expect(fake.log[2].url.queryParameters.containsKey('scope'), isFalse);
  });

  test('RSVP: PUT with joinGroup, DELETE to withdraw', () async {
    final state = {
      'rsvpSummary': {
        'goingCount': 3,
        'interestedCount': 0,
        'notGoingCount': 0,
      },
      'myRsvp': 'going',
    };
    final fake = FakeTheta({
      'PUT /events/9/rsvp': (r) => jsonResponse(envelope(state)),
      'DELETE /events/9/rsvp': (r) =>
          jsonResponse(envelope({...state, 'myRsvp': null})),
    });
    final s = await fake.api().setRsvp(9, Rsvp.going, joinGroup: true);
    expect(body(fake.log[0]), {'status': 'going', 'joinGroup': true});
    expect(s.myRsvp, Rsvp.going);
    expect(s.rsvpSummary.goingCount, 3);
    final w = await fake.api().setRsvp(9, null);
    expect(fake.log[1].method, 'DELETE');
    expect(w.myRsvp, isNull);
  });

  test('RSVP refused at capacity is an ApiException with its code', () async {
    final fake = FakeTheta({
      'PUT /events/9/rsvp': (r) => errorResponse(409, 'eventAtCapacity'),
    });
    expect(
      () => fake.api().setRsvp(9, Rsvp.going),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', 'eventAtCapacity'),
      ),
    );
  });

  test('GET /events/{id}/rsvps by status', () async {
    final fake = FakeTheta({
      'GET /events/9/rsvps': (r) => jsonResponse(
        envelope([
          {
            'user': user(5, 'Bo'),
            'status': 'interested',
            'createdAt': '2026-12-01T10:00:00.000Z',
          },
        ], page: pageOf()),
      ),
    });
    final p = await fake.api().eventRsvps(9, status: Rsvp.interested);
    expect(fake.log.single.url.queryParameters['status'], 'interested');
    expect(p.items.single.user.name, 'Bo');
    expect(p.items.single.status, Rsvp.interested);
  });

  test('discussion: list, one post, and a new post with a key', () async {
    Map<String, dynamic> post(int id) => {
      'id': id,
      'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
      'author': user(2, 'Anna'),
      'isAnonymous': false,
      'title': null,
      'bodyHtml': '<p>Hej</p>',
      'bodyBlocks': null,
      'excerpt': 'Hej',
      'attachments': [],
      'polls': [],
      'createdAt': '2026-12-01T10:00:00.000Z',
      'replyCount': 0,
      'reactions': {'counts': []},
      'comments': [],
      'can': {'react': true},
      'permalink': '/begivenheder/9#opslag-$id',
    };
    final fake = FakeTheta({
      'GET /events/9/posts': (r) =>
          jsonResponse(envelope([post(1)], page: pageOf())),
      'GET /events/9/posts/1': (r) => jsonResponse(envelope(post(1))),
      'POST /events/9/posts': (r) => jsonResponse(envelope(post(2)), 201),
    });
    final api = fake.api();
    expect((await api.eventPosts(9)).items.single.excerpt, 'Hej');
    expect((await api.eventPost(9, 1)).id, 1);
    final created = await api.createEventPost(
      9,
      'Hej',
      attachments: [
        {'uploadId': 4, 'kind': 'image'},
      ],
      idempotencyKey: 'k',
    );
    expect(created.id, 2);
    final req = fake.calls('POST', '/events/9/posts').single;
    expect(req.headers['Idempotency-Key'], 'k');
    expect(body(req), {
      'bodyMarkdown': 'Hej',
      'attachments': [
        {'uploadId': 4, 'kind': 'image'},
      ],
    });
  });

  test('removals, editors and mute use PUT and DELETE', () async {
    final fake = FakeTheta({
      'GET /events/9/removals': (r) => jsonResponse(
        envelope([
          {'user': user(5, 'Bo'), 'removedAt': '2026-12-01T10:00:00.000Z'},
        ]),
      ),
    });
    final api = fake.api();
    await api.setEventRemoval(9, 5, removed: true);
    await api.setEventRemoval(9, 5, removed: false);
    await api.setEventEditor(9, 6, editor: true);
    await api.setEventEditor(9, 6, editor: false);
    await api.setEventMuted(9, muted: true);
    await api.setEventMuted(9, muted: false);
    expect(
      fake.log.map(
        (r) => '${r.method} ${r.url.path.replaceFirst('/api/v1', '')}',
      ),
      [
        'PUT /events/9/removals/5',
        'DELETE /events/9/removals/5',
        'PUT /events/9/editors/6',
        'DELETE /events/9/editors/6',
        'PUT /events/9/mute',
        'DELETE /events/9/mute',
      ],
    );
    await api.markEventNotificationsRead(9);
    expect(fake.log.last.url.path, endsWith('/notifications/read'));
    expect(body(fake.log.last), {'eventId': 9});
    final removed = await api.eventRemovals(9);
    expect(removed.single.user.name, 'Bo');
  });

  test('anonymous sign-up posts the form', () async {
    final fake = FakeTheta({
      'POST /events/9/signups': (r) => jsonResponse(envelope(null), 202),
    });
    await fake.api().eventSignup(
      9,
      email: 'a@b.dk',
      firstName: 'A',
      lastName: 'B',
      joinGroup: true,
    );
    expect(body(fake.log.single), {
      'email': 'a@b.dk',
      'firstName': 'A',
      'lastName': 'B',
      'joinGroup': true,
    });
  });

  test('attendance request: ask, withdraw', () async {
    final state = {
      'myAttendanceRequest': {
        'status': 'pending',
        'note': 'Må jeg?',
        'responseMessage': null,
        'createdAt': '2026-12-01T10:00:00.000Z',
        'decidedAt': null,
      },
      'rsvpSummary': {
        'goingCount': 1,
        'interestedCount': 0,
        'notGoingCount': 0,
      },
      'myRsvp': null,
    };
    final fake = FakeTheta({
      'PUT /events/9/attendance-request': (r) => jsonResponse(envelope(state)),
      'DELETE /events/9/attendance-request': (r) =>
          jsonResponse(envelope({...state, 'myAttendanceRequest': null})),
    });
    final s = await fake.api().requestAttendance(9, note: 'Må jeg?');
    expect(body(fake.log[0]), {'note': 'Må jeg?'});
    expect(s.myAttendanceRequest?.status, 'pending');
    final w = await fake.api().withdrawAttendanceRequest(9);
    expect(w.myAttendanceRequest, isNull);
  });

  test('organisers: requests, decisions, invitees', () async {
    final fake = FakeTheta({
      'GET /events/9/attendance-requests': (r) => jsonResponse(
        envelope([
          {
            'user': user(5, 'Bo'),
            'status': 'pending',
            'note': 'Hej',
            'responseMessage': null,
            'createdAt': '2026-12-01T10:00:00.000Z',
            'decidedAt': null,
            'mitIdVerifiedAt': '2026-01-01T10:00:00.000Z',
            'thetaVerifiedAt': null,
            'memberSince': '2025-01-01T10:00:00.000Z',
            'sharedGroups': {
              'groups': [
                {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
              ],
              'total': 3,
            },
            'can': {'message': true},
          },
        ], page: pageOf()),
      ),
      'POST /events/9/attendance-requests/decisions': (r) => jsonResponse(
        envelope({
          'approved': 1,
          'declined': 0,
          'rsvpSummary': {
            'goingCount': 3,
            'interestedCount': 0,
            'notGoingCount': 0,
          },
          'pendingRequestCount': 0,
        }),
      ),
      'GET /events/9/invitees': (r) => jsonResponse(
        envelope({
          'invitees': [
            {'email': 'a@b.dk', 'status': 'attending'},
          ],
          'counts': {
            'total': 1,
            'attending': 1,
            'declined': 0,
            'notResponded': 0,
          },
        }),
      ),
      'PUT /events/9/invitees': (r) => jsonResponse(
        envelope({
          'invitees': [],
          'counts': {
            'total': 0,
            'attending': 0,
            'declined': 0,
            'notResponded': 0,
          },
          'added': 0,
          'removed': 1,
          'autoApproved': 0,
        }),
      ),
    });
    final api = fake.api();
    final reqs = await api.attendanceRequests(9, status: 'pending');
    expect(fake.log[0].url.queryParameters['status'], 'pending');
    final r = reqs.items.single;
    expect(r.user.name, 'Bo');
    expect(r.sharedGroups.single.name, 'Naboerne');
    expect(r.sharedGroupsTotal, 3);
    expect(r.can['message'], isTrue);

    final d = await api.decideAttendance(
      9,
      userIds: [5],
      decision: 'decline',
      message: '  Desværre  ',
    );
    expect(body(fake.log[1]), {
      'userIds': [5],
      'decision': 'decline',
      'message': 'Desværre',
    });
    expect(d.approved, 1);

    final list = await api.eventInvitees(9);
    expect(list.attending, 1);
    expect(list.invitees.single.email, 'a@b.dk');
    final replaced = await api.replaceInvitees(9, [], scope: 'following');
    expect(body(fake.log[3]), {'emails': []});
    expect(fake.log[3].url.queryParameters['scope'], 'following');
    expect(replaced.removed, 1);
  });

  test('place search, members search and my groups', () async {
    final fake = FakeTheta({
      'GET /places/search': (r) => jsonResponse(
        envelope([
          {
            'label': 'Folkets Hus, Aarhus',
            'point': {'lat': 56.15, 'lng': 10.2},
          },
          {'label': 'broken'},
        ]),
      ),
      'GET /users': (r) =>
          jsonResponse(envelope([user(5, 'Bo')], page: pageOf())),
      'GET /groups': (r) =>
          jsonResponse(envelope([groupJson(7, 'Naboerne')], page: pageOf())),
    });
    final api = fake.api();
    final hits = await api.searchPlaces('Folkets');
    expect(fake.log[0].url.queryParameters['q'], 'Folkets');
    expect(hits.single.label, 'Folkets Hus, Aarhus');
    expect(hits.single.point.lat, 56.15);
    final users = await api.searchGroupMembers('Bo', 7);
    expect(fake.log[1].url.queryParameters['inGroup'], '7');
    expect(users.single.name, 'Bo');
    final groups = await api.myEventGroups();
    expect(fake.log[2].url.queryParameters['member'], 'me');
    expect(groups.single.membershipRole, 'admin');
  });

  test('ThetaEvent.withRsvp splices the server state in', () {
    final e = ThetaEvent.fromJson(eventJson(9, capacity: 3, going: 2));
    expect(e.isFull, isFalse);
    final after = e.withRsvp(
      const RsvpState(rsvpSummary: RsvpSummary(goingCount: 3), myRsvp: 'going'),
    );
    expect(after.myRsvp, 'going');
    expect(after.isFull, isTrue);
    expect(after.title, e.title);
  });
}

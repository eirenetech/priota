import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';

import 'harness.dart';

/// One request answered with [body]; returns the request and the client.
({ApiClient api, List<http.Request> seen}) answer(
  Object body, {
  int status = 200,
  Map<String, String>? headers,
}) {
  final seen = <http.Request>[];
  final api = ApiClient(
    httpClient: MockClient((req) async {
      seen.add(req);
      if (headers != null) {
        return http.Response.bytes(
          utf8.encode(body is String ? body : jsonEncode(body)),
          status,
          headers: headers,
        );
      }
      return json(body, status);
    }),
  )..token = 'tok';
  return (api: api, seen: seen);
}

String pathOf(http.Request r) => r.url.path.replaceFirst('/api/v1', '');
Map<String, dynamic> bodyOf(http.Request r) =>
    jsonDecode(r.body) as Map<String, dynamic>;

void main() {
  group('group document', () {
    test('GET /groups/{ref} parses the admin fields', () async {
      final c = answer(
        envelope(
          groupJson(
            depth: 2,
            subGroupCount: 3,
            audience: 'members_only',
            ancestors: [
              {'id': 1, 'slug': 'top', 'name': 'Top', 'depth': 1},
            ],
          ),
        ),
      );
      final g = await c.api.adminGroup('naboer');
      expect(c.seen.single.method, 'GET');
      expect(pathOf(c.seen.single), '/groups/naboer');
      expect(g.can['administer'], isTrue);
      expect(g.depth, 2);
      expect(g.isSubGroup, isTrue);
      expect(g.subGroupCount, 3);
      expect(g.audience, 'members_only');
      expect(g.hiddenTabs, ['medier']);
      expect(g.pendingCounts!.requests, 2);
      expect(g.directParent!.name, 'Top');
      expect(g.sidebarCards, hasLength(2));
      expect(g.baseLocation, 'postnummer:8000');
    });

    test('PATCH /groups/{ref} sends only the changes; null clears', () async {
      final c = answer(envelope(groupJson(name: 'Nyt navn')));
      final g = await c.api.updateGroup('naboer', {
        'name': 'Nyt navn',
        'coverImageUploadId': null,
      });
      expect(c.seen.single.method, 'PATCH');
      expect(pathOf(c.seen.single), '/groups/naboer');
      expect(bodyOf(c.seen.single), {
        'name': 'Nyt navn',
        'coverImageUploadId': null,
      });
      expect(g.name, 'Nyt navn');
    });

    test('DELETE /groups/{ref}', () async {
      final c = answer('', status: 204, headers: {});
      await c.api.deleteGroup('naboer');
      expect(c.seen.single.method, 'DELETE');
      expect(pathOf(c.seen.single), '/groups/naboer');
    });

    test('GET /groups?parent= and ?ancestor=', () async {
      final c = answer(
        envelope([groupJson(id: 8, slug: 'sub')], page: page(next: 'n2')),
      );
      final p = await c.api.groupsUnder('naboer', sort: 'newest');
      expect(c.seen.single.url.queryParameters, {
        'parent': 'naboer',
        'sort': 'newest',
      });
      expect(p.items.single.slug, 'sub');
      expect(p.hasMore, isTrue);
      await c.api.groupsUnder('naboer', wholeTree: true, cursor: 'n2');
      expect(c.seen.last.url.queryParameters, {
        'ancestor': 'naboer',
        'cursor': 'n2',
      });
    });

    test('POST /groups makes a sub-group with an Idempotency-Key', () async {
      final c = answer(envelope(groupJson(id: 9, slug: 'ny')), status: 201);
      final g = await c.api.createSubGroup(
        parentId: 7,
        name: 'Ny',
        description: '',
        audience: 'members_only',
        privacyLevel: 'public_group',
        idempotencyKey: 'k1',
      );
      expect(c.seen.single.method, 'POST');
      expect(pathOf(c.seen.single), '/groups');
      expect(c.seen.single.headers['Idempotency-Key'], 'k1');
      expect(bodyOf(c.seen.single), {
        'name': 'Ny',
        'description': null,
        'parentGroupId': 7,
        'audience': 'members_only',
        'privacyLevel': 'public_group',
      });
      expect(g.id, 9);
    });

    test('GET /groups/{ref}/stats', () async {
      final c = answer(
        envelope({
          'groupId': 7,
          'isParent': true,
          'groupCount': 3,
          'currentMembers': 40,
          'activeMembers': 10,
          'postCount': 5,
          'commentCount': 6,
          'members': [
            {'date': '2026-01-01', 'members': 30},
          ],
          'activity': [
            {'date': '2026-01-01', 'posts': 2, 'comments': 4},
          ],
          'subGroups': [
            {
              'group': {'id': 8, 'slug': 'sub', 'name': 'Sub'},
              'members': 4,
              'postCount': 1,
            },
          ],
        }),
      );
      final s = await c.api.groupStats('naboer');
      expect(pathOf(c.seen.single), '/groups/naboer/stats');
      expect(s.isParent, isTrue);
      expect(s.members.single.members, 30);
      expect(s.activity.single.comments, 4);
      expect(s.subGroups.single.group.name, 'Sub');
    });
  });

  group('members', () {
    test('GET /groups/{ref}/members with filters', () async {
      final c = answer(
        envelope([
          membershipJson(
            2,
            'Anna',
            status: 'pending',
            answers: {'Hvorfor?': 'Fordi'},
          ),
        ], page: page()),
      );
      final p = await c.api.groupMembers(
        'naboer',
        status: 'all',
        bots: 'include',
        query: 'an',
      );
      expect(pathOf(c.seen.single), '/groups/naboer/members');
      expect(c.seen.single.url.queryParameters, {
        'status': 'all',
        'q': 'an',
        'bots': 'include',
      });
      final m = p.items.single;
      expect(m.user.name, 'Anna');
      expect(m.status, 'pending');
      expect(m.applicationAnswers, {'Hvorfor?': 'Fordi'});
      expect(m.can['approve'], isTrue);
    });

    test('approve, reject, ban, expel, lift, change role', () async {
      final c = answer(envelope(membershipJson(2, 'Anna')));
      await c.api.approveMember('naboer', 2);
      expect(
        (c.seen.last.method, pathOf(c.seen.last)),
        ('POST', '/groups/naboer/members/2/approve'),
      );
      await c.api.rejectMember('naboer', 2);
      expect(pathOf(c.seen.last), '/groups/naboer/members/2/reject');
      expect(bodyOf(c.seen.last), {'reason': null});
      await c.api.banMember('naboer', 2, reason: 'Spam', untilDays: 14);
      expect(pathOf(c.seen.last), '/groups/naboer/members/2/ban');
      expect(bodyOf(c.seen.last), {'reason': 'Spam', 'untilDays': 14});
      await c.api.banMember('naboer', 2, reason: 'Spam');
      expect(bodyOf(c.seen.last), {'reason': 'Spam', 'untilDays': null});
      await c.api.expelMember('naboer', 2, reason: 'Nej');
      expect(pathOf(c.seen.last), '/groups/naboer/members/2/expel');
      expect(bodyOf(c.seen.last), {'reason': 'Nej'});
      await c.api.liftSuspension('naboer', 2);
      expect(
        (c.seen.last.method, pathOf(c.seen.last)),
        ('DELETE', '/groups/naboer/members/2/suspension'),
      );
      await c.api.changeMemberRole('naboer', 2, 'moderator');
      expect(
        (c.seen.last.method, pathOf(c.seen.last)),
        ('PATCH', '/groups/naboer/members/2'),
      );
      expect(bodyOf(c.seen.last), {'role': 'moderator'});
    });

    test('GET removal-preview and the own membership', () async {
      final c = answer(
        envelope({
          'alsoLeaves': [
            {'id': 8, 'slug': 'sub', 'name': 'Sub'},
          ],
        }),
      );
      expect(await c.api.removalPreview('naboer', 2), ['Sub']);
      expect(pathOf(c.seen.last), '/groups/naboer/members/2/removal-preview');

      final d = answer(envelope(membershipJson(1, 'Mig')));
      final m = await d.api.getMembership('naboer', 1);
      expect(pathOf(d.seen.last), '/groups/naboer/members/1');
      expect(m.notifyOnFlags, isTrue);
      await d.api.setNotifyOnFlags('naboer', false);
      expect(
        (d.seen.last.method, pathOf(d.seen.last)),
        ('PATCH', '/groups/naboer/membership'),
      );
      expect(bodyOf(d.seen.last), {'notifyOnFlags': false});
    });

    test('lastAdmin comes back as an ApiException with its code', () async {
      final c = answer({
        'error': {
          'code': 'lastAdmin',
          'message': 'Gruppen skal have en administrator',
        },
      }, status: 409);
      await expectLater(
        c.api.changeMemberRole('naboer', 1, 'member'),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'lastAdmin')),
      );
    });

    test('GET members/export returns the CSV bytes, with the token', () async {
      final seen = <http.Request>[];
      final client = MockClient((req) async {
        seen.add(req);
        return http.Response(
          'name,email\nAnna,a@x.dk\n',
          200,
          headers: {'content-type': 'text/csv'},
        );
      });
      final api = ApiClient(httpClient: client)..token = 'tok';
      final bytes = await api.exportMembersCsv('naboer', client: client);
      expect(pathOf(seen.single), '/groups/naboer/members/export');
      expect(seen.single.headers['Authorization'], 'Bearer tok');
      expect(utf8.decode(bytes), startsWith('name,email'));
    });
  });

  group('moderation', () {
    final flag = {
      'id': 5,
      'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
      'status': 'pending',
      'reason': 'Spam',
      'reportedBy': user(3, 'Bo'),
      'isAutomatic': false,
      'reviewedBy': null,
      'reviewNote': null,
      'reviewedAt': null,
      'createdAt': '2026-12-01T10:00:00.000Z',
      'content': null,
      'reportedCopy': {
        'because': 'deleted',
        'title': null,
        'bodyHtml': '<p>Køb nu</p>',
      },
      'rule': null,
      'reportedRule': {'id': 1, 'position': 1, 'title': 'Ingen spam'},
      'can': {'dismiss': true, 'hidePost': true, 'deletePost': true},
    };

    test('GET /groups/{ref}/flags by status', () async {
      final c = answer(envelope([flag], page: page()));
      final p = await c.api.groupFlags('naboer', 'pending');
      expect(pathOf(c.seen.single), '/groups/naboer/flags');
      expect(c.seen.single.url.queryParameters, {'status': 'pending'});
      expect(p.items.single.reportedRule!.title, 'Ingen spam');
      expect(p.items.single.reportedCopy!['because'], 'deleted');
    });

    test('verdicts: dismiss, hide-post, delete-post', () async {
      final c = answer(envelope(flag));
      await c.api.flagVerdict(5, 'dismiss', note: ' ok ', ruleId: 1);
      expect(pathOf(c.seen.last), '/flags/5/dismiss');
      expect(bodyOf(c.seen.last), {'note': 'ok'});
      await c.api.flagVerdict(5, 'hide-post', ruleId: 1);
      expect(pathOf(c.seen.last), '/flags/5/hide-post');
      expect(bodyOf(c.seen.last), {'ruleId': 1});
      await c.api.flagVerdict(5, 'delete-post');
      expect(pathOf(c.seen.last), '/flags/5/delete-post');
      expect(bodyOf(c.seen.last), <String, dynamic>{});
    });

    test('banned words: list, add, remove', () async {
      final c = answer(
        envelope([
          {
            'id': 1,
            'word': 'spam',
            'createdAt': '2026-01-01T00:00:00.000Z',
            'can': {'delete': true},
          },
        ], page: page()),
      );
      final p = await c.api.bannedWords('naboer');
      expect(pathOf(c.seen.last), '/groups/naboer/banned-words');
      expect(p.items.single.word, 'spam');
      final d = answer(
        envelope({
          'id': 2,
          'word': 'snyd',
          'createdAt': '2026-01-01T00:00:00.000Z',
          'can': {'delete': true},
        }),
        status: 201,
      );
      final w = await d.api.addBannedWord('naboer', 'snyd');
      expect(bodyOf(d.seen.last), {'word': 'snyd'});
      expect(w.id, 2);
      final e = answer('', status: 204, headers: {});
      await e.api.removeBannedWord('naboer', 2);
      expect(
        (e.seen.last.method, pathOf(e.seen.last)),
        ('DELETE', '/groups/naboer/banned-words/2'),
      );
    });

    test('DM reports: list and resolve', () async {
      final report = {
        'id': 4,
        'status': 'pending',
        'createdAt': '2026-12-01T10:00:00.000Z',
        'reason': 'Chikane',
        'reportedUser': user(5, 'Ulla'),
        'reportedBy': user(6, 'Per'),
        'messages': [
          {
            'createdAt': '2026-12-01T09:00:00.000Z',
            'text': 'Hej',
            'pictureDescriptions': ['Et billede'],
          },
        ],
        'messageCount': 1,
        'handledBy': null,
        'handledAt': null,
        'note': null,
        'can': {'resolve': true},
      };
      final c = answer(envelope([report], page: page()));
      final p = await c.api.dmReports('naboer', 'pending');
      expect(pathOf(c.seen.last), '/groups/naboer/dm-reports');
      expect(c.seen.last.url.queryParameters, {'status': 'pending'});
      expect(p.items.single.messages.single.pictureDescriptions, [
        'Et billede',
      ]);
      final d = answer(envelope(report));
      await d.api.resolveDmReport('naboer', 4, 'handled', note: 'Talt med dem');
      expect(
        (d.seen.last.method, pathOf(d.seen.last)),
        ('PATCH', '/groups/naboer/dm-reports/4'),
      );
      expect(bodyOf(d.seen.last), {
        'status': 'handled',
        'note': 'Talt med dem',
      });
    });

    test('rules: list, add, edit, move, delete', () async {
      final rule = {
        'id': 1,
        'position': 1,
        'title': 'Vær flink',
        'body': null,
        'createdAt': '2026-01-01T00:00:00.000Z',
        'can': {},
      };
      final c = answer(envelope([rule], page: page()));
      final rules = await c.api.groupRules('naboer');
      expect(pathOf(c.seen.last), '/groups/naboer/rules');
      expect(rules.single.title, 'Vær flink');
      final d = answer(envelope(rule), status: 201);
      await d.api.createRule('naboer', 'Ny', null);
      final c2 = d;
      expect(
        (c2.seen.last.method, pathOf(c2.seen.last)),
        ('POST', '/groups/naboer/rules'),
      );
      expect(bodyOf(c2.seen.last), {'title': 'Ny', 'body': null});
      await c2.api.updateRule('naboer', 1, {'position': 2});
      expect(
        (c2.seen.last.method, pathOf(c2.seen.last)),
        ('PATCH', '/groups/naboer/rules/1'),
      );
      expect(bodyOf(c2.seen.last), {'position': 2});
      await c2.api.deleteRule('naboer', 1);
      expect(
        (c2.seen.last.method, pathOf(c2.seen.last)),
        ('DELETE', '/groups/naboer/rules/1'),
      );
    });
  });

  group('chat and bot', () {
    test('group chat: read, count, create, delete', () async {
      final c = answer(
        envelope({
          'conversationId': 31,
          'messageCount': 4,
          'can': {'create': true},
        }),
      );
      final chat = await c.api.groupChat('naboer', count: true);
      expect(c.seen.last.url.queryParameters, {'count': 'true'});
      expect(chat.exists, isTrue);
      expect(chat.messageCount, 4);
      await c.api.createGroupChat('naboer');
      expect(
        (c.seen.last.method, pathOf(c.seen.last)),
        ('PUT', '/groups/naboer/chat'),
      );
      await c.api.deleteGroupChat('naboer');
      expect(
        (c.seen.last.method, pathOf(c.seen.last)),
        ('DELETE', '/groups/naboer/chat'),
      );
    });

    test('bot: read, create, edit, enable, disable, traces', () async {
      final bot = {
        'configured': true,
        'enabled': false,
        'user': user(9, 'Botto', bot: true),
        'persona': 'Venlig',
        'tools': [
          {'name': 'search', 'label': 'Søg', 'description': 'Søger'},
        ],
      };
      final c = answer(envelope(bot));
      final b = await c.api.groupBot('naboer');
      expect(b.tools.single.label, 'Søg');
      await c.api.createGroupBot('naboer', 'Botto', 'Venlig');
      expect(
        (c.seen.last.method, pathOf(c.seen.last)),
        ('POST', '/groups/naboer/bot'),
      );
      expect(bodyOf(c.seen.last), {'name': 'Botto', 'persona': 'Venlig'});
      await c.api.updateGroupBot('naboer', {'persona': 'Sød'});
      expect(
        (c.seen.last.method, pathOf(c.seen.last)),
        ('PATCH', '/groups/naboer/bot'),
      );
      await c.api.setGroupBotEnabled('naboer', true);
      expect(pathOf(c.seen.last), '/groups/naboer/bot/enable');
      await c.api.setGroupBotEnabled('naboer', false);
      expect(pathOf(c.seen.last), '/groups/naboer/bot/disable');
      final d = answer(
        envelope([
          {
            'id': 1,
            'kind': 'feed',
            'succeeded': true,
            'createdAt': '2026-12-01T10:00:00.000Z',
            'transcript': [],
          },
        ]),
      );
      final traces = await d.api.groupBotTraces('naboer');
      expect(pathOf(d.seen.last), '/groups/naboer/bot/traces');
      expect(traces.single.succeeded, isTrue);
    });
  });

  group('invitations', () {
    test('invites: list, create (idempotent), resend, link, revoke', () async {
      final invite = {
        'id': 3,
        'groupId': 7,
        'email': 'a@x.dk',
        'user': null,
        'invitedBy': user(1, 'Mig'),
        'createdAt': '2026-12-01T10:00:00.000Z',
        'lastSentAt': '2026-12-01T10:00:00.000Z',
        'alsoJoins': [
          {'id': 1, 'slug': 'top', 'name': 'Top'},
        ],
      };
      final c = answer(envelope([invite], page: page()));
      final p = await c.api.groupInvites('naboer');
      expect(pathOf(c.seen.last), '/groups/naboer/invites');
      expect(p.items.single.email, 'a@x.dk');
      final d = answer(envelope(invite), status: 201);
      final created = await d.api.createInvite(
        'naboer',
        email: 'a@x.dk',
        idempotencyKey: 'k',
      );
      expect(d.seen.last.headers['Idempotency-Key'], 'k');
      expect(bodyOf(d.seen.last), {'email': 'a@x.dk'});
      expect(created.alsoJoins, ['Top']);
      await d.api.createInvite('naboer', userId: 4);
      expect(bodyOf(d.seen.last), {'userId': 4});
      expect(d.seen.last.headers['Idempotency-Key'], isNotEmpty);

      final e = answer(envelope({'url': 'https://theta.dk/i/abc'}));
      expect(await e.api.inviteUrl(3), 'https://theta.dk/i/abc');
      expect(
        (e.seen.last.method, pathOf(e.seen.last)),
        ('POST', '/invites/3/link'),
      );
      await e.api.resendInvite(3);
      expect(pathOf(e.seen.last), '/invites/3/resend');
      await e.api.revokeInvite(3);
      expect(
        (e.seen.last.method, pathOf(e.seen.last)),
        ('DELETE', '/invites/3'),
      );
    });

    test('the open link: read (none), create, url, revoke', () async {
      final c = answer(envelope(null));
      expect(await c.api.groupInviteLink('naboer'), isNull);
      expect(pathOf(c.seen.last), '/groups/naboer/invite-link');
      final link = {
        'id': 2,
        'groupId': 7,
        'createdBy': null,
        'createdAt': '2026-12-01T10:00:00.000Z',
        'joinCount': 5,
        'alsoJoins': [],
      };
      final d = answer(envelope(link), status: 201);
      final made = await d.api.createGroupInviteLink('naboer');
      expect(
        (d.seen.last.method, pathOf(d.seen.last)),
        ('POST', '/groups/naboer/invite-link'),
      );
      expect(made.joinCount, 5);
      final e = answer(envelope({'url': 'https://theta.dk/l/x'}));
      expect(await e.api.groupInviteLinkUrl(2), 'https://theta.dk/l/x');
      expect(pathOf(e.seen.last), '/invite-links/2/link');
      await e.api.revokeGroupInviteLink(2);
      expect(
        (e.seen.last.method, pathOf(e.seen.last)),
        ('DELETE', '/invite-links/2'),
      );
    });

    test('people to invite: GET /users?sharedGroupsOnly=true', () async {
      final c = answer(envelope([user(4, 'Kim')], page: page()));
      final hits = await c.api.searchInvitees('ki');
      expect(c.seen.last.url.queryParameters['sharedGroupsOnly'], 'true');
      expect(c.seen.last.url.queryParameters['q'], 'ki');
      expect(hits.single.name, 'Kim');
    });
  });

  group('broadcasts, placement, messenger', () {
    final broadcast = {
      'id': 11,
      'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
      'title': null,
      'bodyMarkdown': 'Hej alle\nmere',
      'status': 'processing',
      'targetCount': 4,
      'createdCount': 1,
      'sentBy': user(1, 'Mig'),
      'createdAt': '2026-12-01T10:00:00.000Z',
    };

    test('POST broadcasts with an Idempotency-Key; history', () async {
      final c = answer(envelope(broadcast), status: 202);
      final b = await c.api.createBroadcast(
        'naboer',
        bodyMarkdown: 'Hej',
        targetGroupIds: [8, 9],
        idempotencyKey: 'k',
      );
      expect(
        (c.seen.last.method, pathOf(c.seen.last)),
        ('POST', '/groups/naboer/broadcasts'),
      );
      expect(c.seen.last.headers['Idempotency-Key'], 'k');
      expect(bodyOf(c.seen.last), {
        'title': null,
        'bodyMarkdown': 'Hej',
        'targetGroupIds': [8, 9],
      });
      expect(b.isRunning, isTrue);
      final d = answer(envelope([broadcast], page: page()));
      final p = await d.api.broadcasts('naboer');
      expect(pathOf(d.seen.last), '/groups/naboer/broadcasts');
      expect(p.items.single.createdCount, 1);
    });

    test('progress is pollable: ifChanged, unchanged, pollAfterMs', () async {
      final c = answer(
        envelope(broadcast, meta: {'state': 's1', 'pollAfterMs': 1000}),
      );
      final r = await c.api.broadcastProgress('naboer', 11);
      expect(pathOf(c.seen.last), '/groups/naboer/broadcasts/11');
      expect(r.unchanged, isFalse);
      expect(r.state, 's1');
      expect(r.pollAfterMs, 1000);
      final d = answer(
        envelope(null, meta: {'state': 's1', 'unchanged': true}),
      );
      final r2 = await d.api.broadcastProgress('naboer', 11, ifChanged: 's1');
      expect(d.seen.last.url.queryParameters, {'ifChanged': 's1'});
      expect(r2.unchanged, isTrue);
      expect(r2.pollAfterMs, isNull);
    });

    test('audience preview, move targets, move preview, move', () async {
      final c = answer(
        envelope({
          'removed': [
            {'user': user(4, 'Kim'), 'status': 'active'},
          ],
          'removedCount': 3,
          'descendantRemovedCount': 0,
          'withdrawnInviteCount': 1,
          'actorRemoved': false,
        }),
      );
      final ap = await c.api.audiencePreview('naboer', 'members_only');
      expect(c.seen.last.url.queryParameters, {'audience': 'members_only'});
      expect(ap.isEmpty, isFalse);
      expect(ap.removed.single.user.name, 'Kim');

      final d = answer(
        envelope([
          groupJson(
            id: 1,
            slug: 'top',
            extra: {'unavailableReason': 'tooDeep'},
          ),
        ]),
      );
      final targets = await d.api.moveTargets('naboer', 'to');
      expect(pathOf(d.seen.last), '/groups/naboer/move-targets');
      expect(d.seen.last.url.queryParameters, {'q': 'to'});
      expect(targets.single.raw['unavailableReason'], 'tooDeep');

      final e = answer(
        envelope({
          'audience': 'open',
          'removedCount': 0,
          'actorRemoved': false,
        }),
      );
      await e.api.movePreview('naboer', parentGroupId: 1);
      expect(e.seen.last.url.queryParameters, {'parentGroupId': '1'});
      await e.api.movePreview('naboer', privacyLevel: 'private_group');
      expect(e.seen.last.url.queryParameters, {
        'privacyLevel': 'private_group',
      });

      final f = answer(envelope(groupJson()));
      await f.api.moveGroup(
        'naboer',
        parentGroupId: null,
        privacyLevel: 'public_group',
      );
      expect(
        (f.seen.last.method, pathOf(f.seen.last)),
        ('POST', '/groups/naboer/move'),
      );
      expect(bodyOf(f.seen.last), {
        'parentGroupId': null,
        'privacyLevel': 'public_group',
      });
    });

    test('messenger import: latest, discard', () async {
      final imp = {
        'id': 3,
        'conversationId': 31,
        'status': 'done',
        'source': 'facebook',
        'threadKey': 'x',
        'title': 'Naboer på Messenger',
        'messageCount': 120,
        'receivedCount': 120,
        'importedCount': 118,
        'uploadedPaths': [],
        'mediaBytes': 0,
        'maxMediaBytes': 0,
        'processingCount': 0,
        'fileCount': 0,
        'uploadedFileCount': 0,
        'error': null,
        'authors': [
          {
            'id': 1,
            'name': 'Anna M',
            'user': null,
            'messageCount': 4,
            'claimedAt': null,
            'hasClaimLink': false,
          },
        ],
        'createdAt': '2026-12-01T10:00:00.000Z',
        'committedAt': '2026-12-01T11:00:00.000Z',
        'expiresAt': '2026-12-08T10:00:00.000Z',
        'can': {'commit': false, 'discard': false, 'undo': true},
      };
      final c = answer(envelope(imp));
      final m = await c.api.messengerImport('naboer');
      expect(pathOf(c.seen.last), '/groups/naboer/messenger-import');
      expect(m!.importedCount, 118);
      expect(m.authors.single.name, 'Anna M');
      await c.api.deleteMessengerImport(3);
      expect(
        (c.seen.last.method, pathOf(c.seen.last)),
        ('DELETE', '/messenger-imports/3'),
      );
    });
  });
}

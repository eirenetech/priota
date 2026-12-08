import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:priota/features/group_admin/bot_screen.dart';
import 'package:priota/features/group_admin/broadcast_screen.dart';
import 'package:priota/features/group_admin/group_chat_screen.dart';
import 'package:priota/features/group_admin/invitations_screen.dart';
import 'package:priota/features/group_admin/members_screen.dart';
import 'package:priota/features/group_admin/moderation_screen.dart';
import 'package:priota/features/group_admin/requests_screen.dart';
import 'package:priota/features/group_admin/settings_screen.dart';
import 'package:priota/features/group_admin/tabs_screen.dart';
import 'package:priota/features/group_admin/messenger_screen.dart';
import 'package:priota/features/group_admin/overview_screen.dart';
import 'package:priota/features/group_admin/spam_screen.dart';
import 'package:priota/features/group_admin/stats_screen.dart';
import 'package:priota/features/group_admin/subgroups_screen.dart';
import 'package:priota/l10n/app/group_admin.dart';
import 'package:priota/l10n/theta/c_dms.dart';
import 'package:priota/l10n/theta/groups_admin.dart';
import 'package:priota/l10n/theta/groups_admin2.dart';
import 'package:priota/theme/skin.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'harness.dart';

Handler ok(Object body, [int status = 200]) =>
    (_) => json(body, status);

/// Every other page renders from mock data at a desktop and a phone width.
void main() {
  setUpAll(() async {
    await initializeDateFormatting('da');
    await initializeDateFormatting('en_GB');
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final ga = GroupsAdminMessages.da;
  final ga2 = GroupsAdmin2Messages.da;
  final parent = groupJson(subGroupCount: 2);

  final handlers = <String, Handler>{
    'GET /groups/naboer': ok(envelope(parent)),
    'GET /groups/naboer/members': ok(
      envelope([membershipJson(2, 'Anna')], page: page()),
    ),
    'GET /groups/naboer/dm-reports': ok(
      envelope([
        {
          'id': 4,
          'status': 'pending',
          'createdAt': '2026-12-01T10:00:00.000Z',
          'reason': 'Chikane',
          'reportedUser': user(5, 'Ulla'),
          'reportedBy': user(6, 'Per'),
          'messages': [
            {
              'createdAt': '2026-12-01T09:00:00.000Z',
              'text': 'Grim besked',
              'pictureDescriptions': [],
            },
          ],
          'messageCount': 1,
          'handledBy': null,
          'handledAt': null,
          'note': null,
          'can': {'resolve': true},
        },
      ], page: page()),
    ),
    'GET /groups/naboer/bot': ok(
      envelope({
        'configured': true,
        'enabled': true,
        'user': user(9, 'Botto', bot: true),
        'persona': 'Venlig',
        'tools': [
          {'name': 'search', 'label': 'Søg', 'description': 'Søger i opslag'},
        ],
      }),
    ),
    'GET /groups/naboer/chat': ok(
      envelope({
        'conversationId': 31,
        'messageCount': null,
        'can': {'create': true},
      }),
    ),
    'GET /groups/naboer/invite-link': ok(
      envelope({
        'id': 2,
        'groupId': 7,
        'createdBy': null,
        'createdAt': '2026-12-01T10:00:00.000Z',
        'joinCount': 5,
        'alsoJoins': [],
      }),
    ),
    'POST /invite-links/2/link': ok(
      envelope({'url': 'https://theta.dk/l/abc'}),
    ),
    'GET /groups/naboer/invites': ok(
      envelope([
        {
          'id': 3,
          'groupId': 7,
          'email': 'kim@example.org',
          'user': null,
          'invitedBy': null,
          'createdAt': '2026-12-01T10:00:00.000Z',
          'lastSentAt': '2026-12-01T10:00:00.000Z',
        },
      ], page: page()),
    ),
    'GET /groups': ok(
      envelope([
        groupJson(
          id: 8,
          slug: 'sub',
          name: 'Sub',
          depth: 2,
          extra: {'baseLocation': 'postnummer:8000'},
        ),
      ], page: page()),
    ),
    'GET /groups/naboer/broadcasts': ok(
      envelope([
        {
          'id': 11,
          'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
          'title': 'Sommerfest',
          'bodyMarkdown': 'Kom alle',
          'status': 'completed',
          'targetCount': 2,
          'createdCount': 2,
          'sentBy': user(1, 'Test Testesen'),
          'createdAt': '2026-12-01T10:00:00.000Z',
        },
      ], page: page()),
    ),
    'GET /groups/naboer/stats': ok(
      envelope({
        'groupId': 7,
        'isParent': true,
        'groupCount': 2,
        'currentMembers': 40,
        'activeMembers': 10,
        'postCount': 5,
        'commentCount': 6,
        'members': [
          {'date': '2026-01-01', 'members': 30},
          {'date': '2026-02-01', 'members': 40},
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
    ),
    'GET /groups/naboer/messenger-import': ok(envelope(null)),
    'GET /groups/naboer/flags': ok(envelope([], page: page())),
    'GET /groups/naboer/rules': ok(envelope([], page: page())),
    'GET /groups/naboer/banned-words': ok(envelope([], page: page())),
  };

  // Klassisk, and the studio skins (glass, paper).
  for (final (skin, size) in [
    for (final s in const <Skin?>[null, Skins.futuristic, Skins.cartoon])
      for (final z in const [Size(1200, 1400), Size(400, 900)]) (s, z),
  ]) {
    final w = skin == null
        ? '${size.width.toInt()}'
        : '${size.width.toInt()} ${skin.id}';

    testWidgets('spam (DM reports) at $w px', (tester) async {
      final fake = FakeTheta(handlers);
      await pumpAdmin(
        tester,
        fake,
        const SpamScreen(slug: 'naboer'),
        size: size,
        skin: skin,
      );
      expect(find.text(ga.spamReports), findsOneWidget);
      expect(find.text('Grim besked'), findsOneWidget);
      expect(find.text(CDmsMessages.da.markHandled), findsOneWidget);
    });

    testWidgets('bot at $w px', (tester) async {
      final fake = FakeTheta(handlers);
      await pumpAdmin(
        tester,
        fake,
        const BotScreen(slug: 'naboer'),
        size: size,
        skin: skin,
      );
      expect(find.text(ga2.botOn), findsOneWidget);
      expect(find.text('Søg'), findsOneWidget);
    });

    testWidgets('group chat at $w px', (tester) async {
      final fake = FakeTheta(handlers);
      await pumpAdmin(
        tester,
        fake,
        const GroupChatScreen(slug: 'naboer'),
        size: size,
        skin: skin,
      );
      expect(find.text(ga.sharePostsInChat), findsOneWidget);
    });

    testWidgets('invitations at $w px', (tester) async {
      final fake = FakeTheta(handlers);
      await pumpAdmin(
        tester,
        fake,
        const InvitationsScreen(slug: 'naboer'),
        size: size,
        skin: skin,
      );
      expect(find.text('https://theta.dk/l/abc'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('kim@example.org'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('kim@example.org'), findsOneWidget);
      // A public group has no "who may invite".
      expect(find.text(ga2.whoCanInvite), findsNothing);
    });

    testWidgets('broadcast at $w px', (tester) async {
      final fake = FakeTheta(handlers);
      await pumpAdmin(
        tester,
        fake,
        const BroadcastScreen(slug: 'naboer'),
        size: size,
        skin: skin,
      );
      expect(
        fake.calls('GET', '/groups').single.url.queryParameters['ancestor'],
        'naboer',
      );
      expect(find.text(ga2.message), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Sommerfest'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Sommerfest'), findsOneWidget);
    });

    testWidgets('stats at $w px', (tester) async {
      final fake = FakeTheta(handlers);
      await pumpAdmin(
        tester,
        fake,
        const StatsScreen(slug: 'naboer'),
        size: size,
        skin: skin,
      );
      expect(find.text(ga.membersOverTime), findsOneWidget);
      expect(find.text('40'), findsOneWidget);
    });

    testWidgets('subgroups at $w px', (tester) async {
      final fake = FakeTheta(handlers);
      await pumpAdmin(
        tester,
        fake,
        const SubGroupsScreen(slug: 'naboer'),
        size: size,
        skin: skin,
      );
      expect(fake.calls('GET', '/groups').single.url.queryParameters, {
        'parent': 'naboer',
        'sort': 'newest',
      });
      expect(find.text('Sub'), findsOneWidget);
    });

    testWidgets('messenger at $w px', (tester) async {
      final fake = FakeTheta(handlers);
      await pumpAdmin(
        tester,
        fake,
        const MessengerScreen(slug: 'naboer'),
        size: size,
        skin: skin,
      );
      expect(
        find.text(GroupAdminAppMessages.da.messengerOpenChat),
        findsOneWidget,
      );
      expect(
        find.text(GroupAdminAppMessages.da.messengerWizardOnWeb),
        findsOneWidget,
      );
    });

    testWidgets('settings, moderation, tabs, requests at $w px', (
      tester,
    ) async {
      final fake = FakeTheta(handlers);
      for (final page in const [
        SettingsScreen(slug: 'naboer'),
        ModerationScreen(slug: 'naboer'),
        TabsScreen(slug: 'naboer'),
        RequestsScreen(slug: 'naboer'),
      ]) {
        await pumpAdmin(tester, fake, page, size: size);
        expect(tester.takeException(), isNull);
      }
      expect(find.text('Anna'), findsOneWidget);
    });

    testWidgets('overview and members at $w px', (tester) async {
      final fake = FakeTheta(handlers);
      await pumpAdmin(
        tester,
        fake,
        const AdminOverviewScreen(slug: 'naboer'),
        size: size,
        skin: skin,
      );
      expect(tester.takeException(), isNull);
      await pumpAdmin(
        tester,
        fake,
        const MembersScreen(slug: 'naboer'),
        size: size,
        skin: skin,
      );
      expect(find.text('Anna'), findsOneWidget);
    });
  }

  testWidgets('broadcast is not for a group without sub-groups', (
    tester,
  ) async {
    final fake = FakeTheta({'GET /groups/naboer': ok(envelope(groupJson()))});
    await pumpAdmin(tester, fake, const BroadcastScreen(slug: 'naboer'));
    expect(find.text(GroupAdminAppMessages.da.noAccess), findsOneWidget);
  });

  testWidgets('messenger outside the experiment says it is not on', (
    tester,
  ) async {
    final fake = FakeTheta({
      'GET /groups/naboer': ok(envelope(groupJson())),
      'GET /groups/naboer/chat': ok(
        envelope({
          'conversationId': null,
          'messageCount': null,
          'can': {'create': true},
        }),
      ),
    });
    await pumpAdmin(tester, fake, const MessengerScreen(slug: 'naboer'));
    expect(
      find.text(GroupAdminAppMessages.da.messengerNotAvailable),
      findsOneWidget,
    );
  });
}

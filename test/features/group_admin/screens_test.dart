import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:priota/features/group_admin/broadcast_screen.dart';
import 'package:priota/features/group_admin/members_screen.dart';
import 'package:priota/features/group_admin/moderation_screen.dart';
import 'package:priota/features/group_admin/overview_screen.dart';
import 'package:priota/features/group_admin/requests_screen.dart';
import 'package:priota/features/group_admin/settings_screen.dart';
import 'package:priota/features/group_admin/settings_parts.dart';
import 'package:priota/features/group_admin/tabs_screen.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/l10n/app/group_admin.dart';
import 'package:priota/l10n/theta/c_admin.dart';
import 'package:priota/l10n/theta/c_group_admin.dart';
import 'package:priota/l10n/theta/c_moderation.dart';
import 'package:priota/l10n/theta/c_wordlist.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/groups_admin.dart';
import 'package:priota/l10n/theta/groups_admin2.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'harness.dart';

final ga = GroupsAdminMessages.da;
final ga2 = GroupsAdmin2Messages.da;
final cga = CGroupAdminMessages.da;

Handler ok(Object body, [int status = 200]) =>
    (_) => json(body, status);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('da');
    await initializeDateFormatting('en_GB');
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('overview', () {
    testWidgets('an admin sees every section, with the waiting counts', (
      tester,
    ) async {
      final fake = FakeTheta({
        'GET /groups/naboer': ok(envelope(groupJson(subGroupCount: 2))),
        // The bot experiment is on; Messenger is not (404 by default).
        'GET /groups/naboer/bot': ok(
          envelope({
            'configured': false,
            'enabled': false,
            'user': null,
            'persona': null,
            'tools': [],
          }),
        ),
      });
      await pumpAdmin(tester, fake, const AdminOverviewScreen(slug: 'naboer'));

      expect(find.text(cga.administration), findsOneWidget);
      expect(find.text(cga.navRequests), findsOneWidget);
      expect(find.text(cga.navMembers), findsOneWidget);
      expect(find.text(cga.navInvitations), findsOneWidget);
      expect(find.text(cga.navModeration), findsOneWidget);
      expect(find.text(cga.navBroadcast), findsOneWidget);
      expect(find.text(cga.navSettings), findsOneWidget);
      expect(find.text(cga.navSubgroups), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(cga.navBot),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(cga.navStats), findsOneWidget);
      expect(find.text(cga.navBot), findsOneWidget);
      expect(find.text(cga.navMessenger), findsNothing);
      // Two requests and one flag waiting; spam at 0 shows no badge.
      expect(find.text('2'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('a moderator sees only Medlemmer and Indhold', (tester) async {
      final fake = FakeTheta({
        'GET /groups/naboer': ok(
          envelope(
            groupJson(
              can: groupCan(
                administer: false,
                createSubGroup: false,
                move: false,
              ),
            ),
          ),
        ),
      });
      await pumpAdmin(tester, fake, const AdminOverviewScreen(slug: 'naboer'));
      expect(find.text(cga.navRequests), findsOneWidget);
      expect(find.text(cga.navMembers), findsOneWidget);
      expect(find.text(cga.navModeration), findsOneWidget);
      expect(find.text(cga.navSpam), findsOneWidget);
      expect(find.text(cga.navInvitations), findsNothing);
      expect(find.text(cga.navSettings), findsNothing);
      expect(find.text(cga.navStats), findsNothing);
      // An administrator-only experiment is not even asked about.
      expect(fake.calls('GET', '/groups/naboer/bot'), isEmpty);
    });

    testWidgets('a member who cannot moderate is told so, from the URL alone', (
      tester,
    ) async {
      final fake = FakeTheta({
        'GET /groups/naboer': ok(
          envelope(
            groupJson(can: groupCan(moderate: false, administer: false)),
          ),
        ),
      });
      await pumpAdmin(tester, fake, const AdminOverviewScreen(slug: 'naboer'));
      expect(find.text(GroupAdminAppMessages.da.noAccess), findsOneWidget);
      expect(find.text(GroupAdminAppMessages.da.goToGroup), findsOneWidget);
      expect(find.text(cga.navRequests), findsNothing);
    });

    testWidgets('a group that cannot be loaded shows the error and retry', (
      tester,
    ) async {
      final fake = FakeTheta({});
      await pumpAdmin(tester, fake, const AdminOverviewScreen(slug: 'naboer'));
      expect(find.text('Ikke fundet'), findsOneWidget);
      expect(find.text(CommonMessages.da.tryAgain), findsOneWidget);
    });
  });

  group('requests', () {
    testWidgets('approve one request; answers are shown', (tester) async {
      var pending = [
        membershipJson(
          2,
          'Anna',
          status: 'pending',
          answers: {'Hvor bor du?': 'Vejen 1'},
        ),
        membershipJson(3, 'Bo', status: 'pending'),
      ];
      final fake = FakeTheta({
        'GET /groups/naboer': ok(envelope(groupJson())),
        'GET /groups/naboer/members': (_) =>
            json(envelope(pending, page: page())),
        'POST /groups/naboer/members/2/approve': (_) {
          pending = [pending.last];
          return json(envelope(membershipJson(2, 'Anna')));
        },
      });
      await pumpAdmin(tester, fake, const RequestsScreen(slug: 'naboer'));
      expect(find.text('Anna'), findsOneWidget);
      expect(find.text('Hvor bor du?'), findsOneWidget);
      expect(find.text('Vejen 1'), findsOneWidget);
      expect(find.text(CAdminMessages.da.approveAll), findsOneWidget);

      await tester.tap(
        find.widgetWithText(FilledButton, CAdminMessages.da.approve).first,
      );
      await tester.pumpAndSettle();
      expect(
        fake.calls('POST', '/groups/naboer/members/2/approve'),
        hasLength(1),
      );
      expect(find.text('Anna'), findsNothing);
      expect(find.text('Bo'), findsOneWidget);
    });

    testWidgets('an empty queue says so', (tester) async {
      final fake = FakeTheta({
        'GET /groups/naboer': ok(envelope(groupJson())),
        'GET /groups/naboer/members': ok(envelope([], page: page())),
      });
      await pumpAdmin(tester, fake, const RequestsScreen(slug: 'naboer'));
      expect(find.text(CAdminMessages.da.noPendingRequests), findsOneWidget);
    });
  });

  group('members', () {
    Map<String, Handler> handlers({Handler? patchRole}) => {
      'GET /groups/naboer': ok(envelope(groupJson())),
      'GET /groups/naboer/members': ok(
        envelope([
          membershipJson(1, 'Test Testesen', role: 'admin'),
          membershipJson(2, 'Anna'),
          membershipJson(3, 'Bo', status: 'pending'),
          membershipJson(
            4,
            'Carl',
            status: 'banned',
            can: {'liftSuspension': true},
          ),
          membershipJson(9, 'Botto', bot: true),
        ], page: page()),
      ),
      'PATCH /groups/naboer/members/2': ?patchRole,
      'GET /groups/naboer/members/2/removal-preview': ok(
        envelope({
          'alsoLeaves': [
            {'id': 8, 'slug': 'sub', 'name': 'Sub'},
          ],
        }),
      ),
      'POST /groups/naboer/members/2/expel': ok(
        envelope(membershipJson(2, 'Anna', status: 'expelled')),
      ),
    };

    testWidgets('sections, roles, badges and the export button', (
      tester,
    ) async {
      final fake = FakeTheta(handlers());
      await pumpAdmin(tester, fake, const MembersScreen(slug: 'naboer'));
      final req = fake.calls('GET', '/groups/naboer/members').first;
      expect(req.url.queryParameters, {'status': 'all', 'bots': 'include'});

      expect(find.text(ga2.activeMembers.toUpperCase()), findsOneWidget);
      expect(find.text(ga2.sectionWaiting.toUpperCase()), findsOneWidget);
      expect(find.text(ga2.sectionRemoved.toUpperCase()), findsOneWidget);
      expect(find.text('Anna'), findsOneWidget);
      expect(find.text(ga2.statusPending), findsOneWidget);
      expect(find.text(ga2.statusBanned), findsOneWidget);
      expect(find.text(ga2.bot), findsOneWidget);
      expect(find.text(ga2.exportCsv), findsOneWidget);
      // Two rows with a role picker (Test and Anna).
      expect(find.byType(DropdownButton<String>), findsNWidgets(2));
    });

    testWidgets('changing a role PATCHes it; lastAdmin is shown', (
      tester,
    ) async {
      final fake = FakeTheta(
        handlers(
          patchRole: (_) =>
              apiError('lastAdmin', 409, 'Gruppen skal have en administrator'),
        ),
      );
      await pumpAdmin(tester, fake, const MembersScreen(slug: 'naboer'));
      await tester.tap(find.byType(DropdownButton<String>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(ga2.roleModerator).last);
      await tester.pumpAndSettle();
      expect(fake.lastBody('PATCH', '/groups/naboer/members/2'), {
        'role': 'moderator',
      });
      expect(find.text('Gruppen skal have en administrator'), findsOneWidget);
    });

    testWidgets('expel asks for a reason and shows the removal preview', (
      tester,
    ) async {
      final fake = FakeTheta(handlers());
      await pumpAdmin(tester, fake, const MembersScreen(slug: 'naboer'));
      await tester.tap(find.byTooltip(ga2.actionsFor('Anna')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ga2.expel));
      await tester.pumpAndSettle();

      expect(find.text(ga2.expelMember), findsOneWidget);
      expect(
        fake.calls('GET', '/groups/naboer/members/2/removal-preview'),
        hasLength(1),
      );
      final confirm = find.widgetWithText(FilledButton, ga2.expel);
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

      await tester.enterText(
        find.widgetWithText(TextField, ga2.reason),
        'Spam',
      );
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(fake.lastBody('POST', '/groups/naboer/members/2/expel'), {
        'reason': 'Spam',
      });
    });

    testWidgets('?search= fills the box and is sent as q', (tester) async {
      final fake = FakeTheta(handlers());
      await pumpAdmin(
        tester,
        fake,
        const MembersScreen(slug: 'naboer', search: 'Ulla'),
      );
      expect(find.widgetWithText(TextField, 'Ulla'), findsOneWidget);
      expect(
        fake
            .calls('GET', '/groups/naboer/members')
            .first
            .url
            .queryParameters['q'],
        'Ulla',
      );
    });
  });

  group('moderation', () {
    final flag = {
      'id': 5,
      'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
      'status': 'pending',
      'reason': 'Det er spam',
      'reportedBy': user(3, 'Bo'),
      'isAutomatic': false,
      'reviewedBy': null,
      'reviewNote': null,
      'reviewedAt': null,
      'createdAt': '2026-12-01T10:00:00.000Z',
      'content': {
        'state': 'post',
        'container': {'type': 'group'},
        'post': {
          'id': 42,
          'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
          'author': user(2, 'Anna'),
          'title': 'Køb billigt',
          'bodyHtml': '<p>Klik <b>her</b></p>',
          'attachments': [],
          'isHidden': false,
        },
      },
      'reportedCopy': null,
      'rule': null,
      'reportedRule': null,
      'can': {'dismiss': true, 'hidePost': true, 'deletePost': true},
    };

    Map<String, Handler> handlers() => {
      'GET /groups/naboer': ok(envelope(groupJson())),
      'GET /groups/naboer/members/1': ok(
        envelope(membershipJson(1, 'Test Testesen', role: 'admin')),
      ),
      'GET /groups/naboer/flags': ok(envelope([flag], page: page())),
      'GET /groups/naboer/rules': ok(
        envelope([
          {
            'id': 1,
            'position': 1,
            'title': 'Ingen spam',
            'body': null,
            'createdAt': '2026-01-01T00:00:00.000Z',
            'can': {},
          },
        ], page: page()),
      ),
      'GET /groups/naboer/banned-words': ok(
        envelope([
          {
            'id': 1,
            'word': 'viagra',
            'createdAt': '2026-01-01T00:00:00.000Z',
            'can': {'delete': true},
          },
        ], page: page()),
      ),
      'POST /groups/naboer/banned-words': (_) => apiError('conflict', 409),
      'POST /flags/5/hide-post': ok(
        envelope({...flag, 'status': 'post_hidden'}),
      ),
      'POST /flags/5/delete-post': ok(
        envelope({...flag, 'status': 'post_deleted'}),
      ),
      'PATCH /groups/naboer': ok(
        envelope(groupJson(extra: {'moderationMode': 'approval_mode'})),
      ),
    };

    testWidgets('mode, notify switch, the queue and the word list', (
      tester,
    ) async {
      final fake = FakeTheta(handlers());
      await pumpAdmin(tester, fake, const ModerationScreen(slug: 'naboer'));
      final cm = CModerationMessages.da;
      expect(find.text(ga.moderationMode), findsOneWidget);
      expect(find.text(ga.notifyOnFlags), findsOneWidget);
      expect(
        fake.calls('GET', '/groups/naboer/flags').first.url.queryParameters,
        {'status': 'pending'},
      );
      expect(find.text('Køb billigt'), findsOneWidget);
      expect(find.text('Klik her'), findsOneWidget);
      expect(find.text('Anna'), findsOneWidget);
      expect(find.text(cm.keep), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('viagra'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(ga.wordlist), findsOneWidget);
    });

    testWidgets('hide cites a rule; delete confirms first', (tester) async {
      final fake = FakeTheta(handlers());
      await pumpAdmin(tester, fake, const ModerationScreen(slug: 'naboer'));
      final tc = CommonMessages.da;

      await tester.ensureVisible(find.byType(DropdownButtonFormField<int?>));
      await tester.tap(find.byType(DropdownButtonFormField<int?>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1. Ingen spam').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OutlinedButton, tc.hide_));
      await tester.pumpAndSettle();
      expect(fake.lastBody('POST', '/flags/5/hide-post'), {'ruleId': 1});

      await tester.ensureVisible(find.widgetWithText(FilledButton, tc.delete));
      await tester.tap(find.widgetWithText(FilledButton, tc.delete));
      await tester.pumpAndSettle();
      expect(find.text(CModerationMessages.da.deletePostTitle), findsOneWidget);
      expect(fake.calls('POST', '/flags/5/delete-post'), isEmpty);
      await tester.tap(find.widgetWithText(FilledButton, tc.delete).last);
      await tester.pumpAndSettle();
      expect(fake.calls('POST', '/flags/5/delete-post'), hasLength(1));
    });

    testWidgets('switching the mode confirms, then PATCHes', (tester) async {
      final fake = FakeTheta(handlers());
      await pumpAdmin(tester, fake, const ModerationScreen(slug: 'naboer'));
      await tester.tap(find.widgetWithText(ChoiceChip, ga.approvalMode));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, ga.switchTo));
      await tester.pumpAndSettle();
      expect(fake.lastBody('PATCH', '/groups/naboer'), {
        'moderationMode': 'approval_mode',
      });
    });

    testWidgets('a word already on the list says so', (tester) async {
      final fake = FakeTheta(handlers());
      await pumpAdmin(tester, fake, const ModerationScreen(slug: 'naboer'));
      final tw = CWordlistMessages.da;
      final field = find.widgetWithText(TextField, tw.addWordLabel);
      await tester.scrollUntilVisible(
        field,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(field, 'viagra');
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, CommonMessages.da.add),
      );
      await tester.pumpAndSettle();
      expect(fake.lastBody('POST', '/groups/naboer/banned-words'), {
        'word': 'viagra',
      });
      expect(find.text(tw.alreadyListed), findsOneWidget);
    });
  });

  group('settings', () {
    Map<String, Handler> handlers({Map<String, dynamic>? group}) => {
      'GET /groups/naboer': ok(envelope(group ?? groupJson())),
      'GET /groups/naboer/rules': ok(envelope([], page: page())),
      'PATCH /groups/naboer': (req) =>
          json(envelope(groupJson(name: 'Nye naboer'))),
    };

    testWidgets('renders the sections and saves only what changed', (
      tester,
    ) async {
      final fake = FakeTheta(handlers());
      await pumpAdmin(tester, fake, const SettingsScreen(slug: 'naboer'));
      expect(find.text(ga.sectionGroupInfo), findsOneWidget);
      expect(find.text(ga.sectionVisibility), findsOneWidget);
      expect(find.text(ga.privacyPublic), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Naboerne'), findsOneWidget);
      expect(find.text('Links'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Naboerne'),
        'Nye naboer',
      );
      final save = find.widgetWithText(FilledButton, ga.saveSettings);
      await tester.scrollUntilVisible(
        save,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(fake.lastBody('PATCH', '/groups/naboer'), {'name': 'Nye naboer'});
      expect(find.text(ga.settingsSaved), findsOneWidget);
    });

    testWidgets('privacy changes after the warning; a switch saves at once', (
      tester,
    ) async {
      final fake = FakeTheta(handlers());
      await pumpAdmin(tester, fake, const SettingsScreen(slug: 'naboer'));
      await tester.tap(find.widgetWithText(ChoiceChip, ga.privacySecret));
      await tester.pumpAndSettle();
      expect(find.text(ga.privacyWarningSecret), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, ga.changePrivacy));
      await tester.pumpAndSettle();
      expect(fake.lastBody('PATCH', '/groups/naboer'), {
        'privacyLevel': 'secret_group',
      });

      final anon = find.widgetWithText(SwitchListTile, ga.allowAnonymous);
      await tester.scrollUntilVisible(
        anon,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(anon);
      await tester.pumpAndSettle();
      expect(fake.lastBody('PATCH', '/groups/naboer'), {
        'allowAnonymousPosts': true,
      });
    });

    testWidgets('deleting the group asks for its name', (tester) async {
      final fake = FakeTheta({
        ...handlers(),
        'DELETE /groups/naboer': (_) => json({}, 204),
      });
      await pumpAdmin(tester, fake, const SettingsScreen(slug: 'naboer'));
      final open = find.widgetWithText(OutlinedButton, ga.deleteGroup);
      await tester.scrollUntilVisible(
        open,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(open);
      await tester.pumpAndSettle();
      final confirm = find.widgetWithText(FilledButton, ga.deleteGroup);
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      await tester.enterText(
        find.widgetWithText(TextField, ga.typeNameToConfirm),
        'Naboerne',
      );
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
    });

    testWidgets('a sub-group: members-only lists who would be removed', (
      tester,
    ) async {
      final sub = groupJson(
        depth: 2,
        audience: 'open',
        ancestors: [
          {'id': 1, 'slug': 'top', 'name': 'Top', 'depth': 1},
        ],
      );
      var confirmed = false;
      final fake = FakeTheta({
        ...handlers(group: sub),
        'PATCH /groups/naboer': (req) {
          if (req.body.contains('confirmRemovals')) {
            confirmed = true;
            return json(envelope({...sub, 'audience': 'members_only'}));
          }
          return apiError(
            'audienceChangeRemovesMembers',
            409,
            'Fjerner medlemmer',
          );
        },
        'GET /groups/naboer/audience-preview': ok(
          envelope({
            'removed': [
              {'user': user(4, 'Kim'), 'status': 'active'},
            ],
            'removedCount': 1,
            'descendantRemovedCount': 0,
            'withdrawnInviteCount': 0,
            'actorRemoved': false,
          }),
        ),
      });
      await pumpAdmin(tester, fake, const SettingsScreen(slug: 'naboer'));
      // From "everyone" to "members of the parent".
      final members = find.byKey(const ValueKey('who-members'));
      await tester.ensureVisible(members);
      await tester.tap(members);
      await tester.pumpAndSettle();
      expect(
        fake
            .calls('GET', '/groups/naboer/audience-preview')
            .single
            .url
            .queryParameters,
        {'audience': 'members_only'},
      );
      expect(find.text('• Kim'), findsOneWidget);
      await tester.tap(find.byType(FilledButton).last);
      await tester.pumpAndSettle();
      expect(confirmed, isTrue);
      expect(fake.lastBody('PATCH', '/groups/naboer'), {
        'audience': 'members_only',
        'confirmRemovals': true,
      });
    });
  });

  group('tabs', () {
    testWidgets('a tab switch saves hiddenTabs', (tester) async {
      final fake = FakeTheta({
        'GET /groups/naboer': ok(envelope(groupJson())),
        'PATCH /groups/naboer': ok(
          envelope(groupJson(extra: {'hiddenTabs': []})),
        ),
      });
      await pumpAdmin(tester, fake, const TabsScreen(slug: 'naboer'));
      await tester.tap(find.widgetWithText(SwitchListTile, ga.tabGallery));
      await tester.pumpAndSettle();
      expect(fake.lastBody('PATCH', '/groups/naboer'), {'hiddenTabs': []});
    });
  });

  group('logic', () {
    test('filterTargets by size and postcode', () {
      final groups = [
        Group.fromJson(
          groupJson(
            id: 1,
            extra: {'memberCount': 5, 'baseLocation': 'postnummer:8000'},
          ),
        ),
        Group.fromJson(
          groupJson(
            id: 2,
            extra: {'memberCount': 50, 'baseLocation': 'postnummer:2100'},
          ),
        ),
        Group.fromJson(
          groupJson(id: 3, extra: {'memberCount': 50, 'baseLocation': null}),
        ),
      ];
      expect(filterTargets(groups, '', '').map((g) => g.id), [1, 2, 3]);
      expect(filterTargets(groups, '10', '').map((g) => g.id), [2, 3]);
      expect(filterTargets(groups, '', '80, 21').map((g) => g.id), [1, 2]);
      expect(firstLine('\n  Hej\nmere'), 'Hej');
    });

    test('whoPatch: only what differs, and approval off going public', () {
      final g = Group.fromJson(
        groupJson(
          privacyLevel: 'private_group',
          audience: 'open',
          extra: {'requiresApproval': true},
        ),
      );
      expect(whoPatch(g, 'everyoneApproval'), isEmpty);
      expect(whoPatch(g, 'membersApproval'), {'audience': 'members_only'});
      expect(whoPatch(g, 'everyone'), {
        'privacyLevel': 'public_group',
        'requiresApproval': false,
      });
    });

    test('adminWaitingFor counts only the queues the viewer may open', () {
      final admin = Group.fromJson(groupJson());
      expect(adminWaitingFor(admin), 3);
      final none = Group.fromJson(
        groupJson(can: groupCan(moderate: false, administer: false)),
      );
      expect(adminWaitingFor(none), 0);
    });

    test('withListCards keeps list cards in place', () {
      final saved = [
        {'kind': 'text', 'title': 'A', 'body': 'a'},
        {'kind': 'subgroups', 'title': 'Under'},
        {'kind': 'text', 'title': 'B', 'body': 'b'},
      ];
      expect(
        withListCards(saved, [
          {'title': 'X', 'body': 'x'},
        ]),
        [
          {'title': 'X', 'body': 'x'},
          {'kind': 'subgroups', 'title': 'Under'},
        ],
      );
    });
  });
}

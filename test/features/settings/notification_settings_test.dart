import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/features/settings/notification_settings_api.dart';
import 'package:priota/features/settings/notification_settings_models.dart';
import 'package:priota/features/settings/notification_settings_screen.dart';

import 'harness.dart';

Map<String, dynamic> overrideJson(
  int groupId,
  String name, {
  Map<String, dynamic> fields = const {},
}) => {
  'groupId': groupId,
  'group': {'id': groupId, 'slug': 'g$groupId', 'name': name},
  'muted': false,
  'pushOverride': null,
  'emailOverride': null,
  'postsOverride': null,
  'commentsOverride': null,
  'eventsOverride': null,
  'digestOverride': null,
  'aboutMeOverride': null,
  'can': {'update': true, 'remove': true},
  ...fields,
};

Map<String, dynamic> prefsJson({
  Map<String, dynamic> extra = const {},
  List<Map<String, dynamic>>? overrides,
}) => {
  for (final c in [
    'Activity',
    'Reactions',
    'Mentions',
    'Groups',
    'Events',
    'Moderation',
    'Messages',
    'Posts',
    'Invites',
  ]) ...{
    'push$c': true,
    'email$c': c == 'Messages',
    if (c != 'Messages') 'inApp$c': true,
  },
  'emailNews': false,
  'dailyDigest': true,
  'digestHour': 8,
  'quietHoursStart': null,
  'quietHoursEnd': null,
  'timezone': 'Europe/Copenhagen',
  'groupOverrides':
      overrides ??
      [
        overrideJson(
          7,
          'Naboerne',
          fields: {
            'postsOverride': false,
            'commentsOverride': false,
            'aboutMeOverride': false,
          },
        ),
      ],
  'can': {'update': true},
  ...extra,
};

Map<String, dynamic> deviceJson(String id, String kind, {String? platform}) => {
  'id': id,
  'kind': kind,
  'endpoint': null,
  'deviceToken': null,
  'userAgent': kind == 'web' ? 'Firefox på Linux' : null,
  'platform': platform,
  'errorCount': 0,
  'createdAt': '2026-11-01T10:00:00.000Z',
  'updatedAt': '2026-11-01T10:00:00.000Z',
  'can': {'delete': true},
};

Map<String, dynamic> groupJson(int id, String name) => {
  'id': id,
  'slug': 'g$id',
  'name': name,
  'privacyLevel': 'public_group',
  'memberCount': 3,
};

FakeTheta notifTheta({Map<String, dynamic>? prefs}) {
  var current = prefs ?? prefsJson();
  return FakeTheta((req, path) {
    if (path == '/me/notification-preferences' && req.method == 'GET') {
      return ok(current);
    }
    if (path == '/me/notification-preferences' && req.method == 'PATCH') {
      current = {...current, ...FakeTheta.body(req)};
      return ok(current);
    }
    if (path == '/me/notification-preferences/unsubscribe') {
      current = {
        ...current,
        for (final k in current.keys)
          if (k.startsWith('email')) k: false,
        'dailyDigest': false,
      };
      return ok(current);
    }
    if (path.startsWith('/me/notification-preferences/groups/')) {
      final id = int.parse(path.split('/').last);
      if (req.method == 'DELETE') return jsonResponse(null, 204);
      return ok(overrideJson(id, 'Haven', fields: FakeTheta.body(req)));
    }
    if (path == '/me/push-subscriptions' && req.method == 'GET') {
      return ok([
        deviceJson('a1', 'web'),
        deviceJson('b2', 'expo', platform: 'ios'),
      ], page: pageInfo());
    }
    if (path.startsWith('/me/push-subscriptions/')) {
      return jsonResponse(null, 204);
    }
    if (path == '/groups') {
      return ok([
        groupJson(7, 'Naboerne'),
        groupJson(9, 'Haven'),
      ], page: pageInfo());
    }
    return null;
  });
}

Future<void> pumpPage(
  WidgetTester tester,
  FakeTheta theta, {
  Size size = const Size(800, 4000),
}) => pumpRoutes(
  tester,
  theta,
  routes: [
    GoRoute(
      path: '/indstillinger/notifikationer',
      builder: (c, s) => const NotificationSettingsScreen(),
    ),
  ],
  location: '/indstillinger/notifikationer',
  size: size,
);

void main() {
  setUpHarness();

  group('API', () {
    test('GET and PATCH preferences', () async {
      final theta = notifTheta();
      final api = theta.api();
      final prefs = await api.notificationPreferences();
      expect(prefs.flag('pushActivity'), isTrue);
      expect(prefs.flag('emailActivity'), isFalse);
      expect(prefs.digestHour, 8);
      expect(prefs.quietHoursStart, isNull);
      expect(prefs.groupOverrides.single.group?.name, 'Naboerne');
      expect(prefs.groupOverrides.single.draft.aboutMeOverride, isFalse);

      final next = await api.updateNotificationPreferences({
        'quietHoursStart': 22,
        'quietHoursEnd': 7,
      });
      final req = theta.last('/me/notification-preferences', 'PATCH');
      expect(FakeTheta.body(req), {'quietHoursStart': 22, 'quietHoursEnd': 7});
      expect(next.quietHoursStart, 22);
    });

    test('turn off all e-mails posts to unsubscribe', () async {
      final theta = notifTheta();
      final prefs = await theta.api().turnOffAllEmails();
      expect(
        theta.calls('/me/notification-preferences/unsubscribe', 'POST'),
        hasLength(1),
      );
      expect(prefs.flag('emailMessages'), isFalse);
      expect(prefs.dailyDigest, isFalse);
    });

    test('group override: whole-row PUT and DELETE', () async {
      final theta = notifTheta();
      final api = theta.api();
      final row = await api.setGroupOverride(
        9,
        const GroupOverrideDraft(postsOverride: true, emailOverride: false),
      );
      final req = theta.last('/me/notification-preferences/groups/9', 'PUT');
      expect(FakeTheta.body(req), {
        'muted': false,
        'postsOverride': true,
        'commentsOverride': null,
        'eventsOverride': null,
        'digestOverride': null,
        'aboutMeOverride': null,
        'pushOverride': null,
        'emailOverride': false,
      });
      expect(row.groupId, 9);
      expect(row.draft.postsOverride, isTrue);

      await api.deleteGroupOverride(9);
      expect(
        theta.calls('/me/notification-preferences/groups/9', 'DELETE'),
        hasLength(1),
      );
    });

    test('push devices: list and delete', () async {
      final theta = notifTheta();
      final api = theta.api();
      final devices = await api.pushDevices();
      expect(devices.map((d) => d.id), ['a1', 'b2']);
      expect(devices[1].kind, 'expo');
      expect(devices[1].platform, 'ios');
      expect(devices[0].canDelete, isTrue);
      await api.deletePushDevice('a1');
      expect(theta.calls('/me/push-subscriptions/a1', 'DELETE'), hasLength(1));
    });

    test('my groups for the dialog', () async {
      final theta = notifTheta();
      final groups = await theta.api().allMyGroups();
      expect(groups.map((g) => g.name), ['Naboerne', 'Haven']);
      expect(theta.last('/groups').url.queryParameters['member'], 'me');
    });
  });

  group('override rules (GroupNotificationSettings)', () {
    const defaults = AccountDefaults(
      posts: false,
      comments: false,
      events: false,
      digest: true,
    );

    test('a fresh row inherits and says nothing', () {
      const d = GroupOverrideDraft.inheritEverything;
      expect(d.saysNothing, isTrue);
      expect(d.summary(defaults), GroupSummaryKind.me);
      expect(d.resolve(defaults)[OverrideSwitch.aboutMe], isTrue);
    });

    test('"når det angår mig" writes null for on, false for off', () {
      const d = GroupOverrideDraft.inheritEverything;
      final off = d.withSwitch(OverrideSwitch.aboutMe, false);
      expect(off.aboutMeOverride, isFalse);
      expect(off.summary(defaults), GroupSummaryKind.muted);
      expect(
        off.withSwitch(OverrideSwitch.aboutMe, true).aboutMeOverride,
        isNull,
      );
    });

    test('a muted row is rewritten in switch terms on the first tap', () {
      const d = GroupOverrideDraft(muted: true, pushOverride: true);
      final next = d.withSwitch(OverrideSwitch.posts, true);
      expect(next.muted, isFalse);
      expect(next.postsOverride, isTrue);
      expect(next.commentsOverride, isFalse);
      expect(next.digestOverride, isFalse);
      expect(next.aboutMeOverride, isFalse);
      expect(next.pushOverride, isTrue);
      expect(next.summary(defaults), GroupSummaryKind.custom);
    });

    test('account defaults: posts from any channel, events off', () {
      final prefs = NotificationPreferences.fromJson(prefsJson());
      final d = AccountDefaults.of(prefs);
      expect(d.posts, isTrue);
      expect(d.comments, isTrue);
      expect(d.events, isFalse);
      expect(d.digest, isTrue);
    });
  });

  group('page', () {
    testWidgets('renders the grid, cards, overrides and devices', (
      tester,
    ) async {
      final theta = notifTheta();
      await pumpPage(tester, theta);

      expect(find.text('Aktivitet på dine opslag'), findsOneWidget);
      expect(find.text('Beskeder'), findsOneWidget);
      expect(find.byTooltip('Push for aktivitet'), findsOneWidget);
      expect(find.text('Nyheder om Theta'), findsOneWidget);
      expect(find.text('Stilletimer'), findsOneWidget);
      expect(find.text('Daglig opsummering'), findsOneWidget);
      // The override row: the group and its summary (all off = "Lydløs").
      expect(find.text('Naboerne'), findsOneWidget);
      expect(find.text('Lydløs'), findsOneWidget);
      // Devices.
      expect(find.text('Browser'), findsOneWidget);
      expect(find.text('Theta-appen på iPhone'), findsOneWidget);
    });

    testWidgets('fits a 400 px window and a wide one with the menu', (
      tester,
    ) async {
      await pumpPage(tester, notifTheta(), size: const Size(400, 6000));
      expect(find.byTooltip('Push for aktivitet'), findsOneWidget);
      await pumpPage(tester, notifTheta(), size: const Size(1200, 4000));
      expect(find.byTooltip('Push for aktivitet'), findsOneWidget);
    });

    testWidgets('a switch writes only its field', (tester) async {
      final theta = notifTheta();
      await pumpPage(tester, theta);
      await tester.tap(find.byTooltip('Email for omtaler'));
      await tester.pumpAndSettle();
      final req = theta.last('/me/notification-preferences', 'PATCH');
      expect(FakeTheta.body(req), {'emailMentions': true});
      final sw = tester.widget<Switch>(
        find.descendant(
          of: find.byTooltip('Email for omtaler'),
          matching: find.byType(Switch),
        ),
      );
      expect(sw.value, isTrue);
    });

    testWidgets('quiet hours on writes 22–7 and shows the pickers', (
      tester,
    ) async {
      final theta = notifTheta();
      await pumpPage(tester, theta);
      await tester.tap(find.text('Aktivér stilletimer'));
      await tester.pumpAndSettle();
      expect(
        FakeTheta.body(theta.last('/me/notification-preferences', 'PATCH')),
        {'quietHoursStart': 22, 'quietHoursEnd': 7},
      );
      expect(find.text('Fra'), findsOneWidget);
      expect(find.text('Til'), findsOneWidget);
    });

    testWidgets('turn off all e-mails says so', (tester) async {
      final theta = notifTheta();
      await pumpPage(tester, theta);
      await tester.tap(find.text('Slå alle emails fra'));
      await tester.pumpAndSettle();
      expect(find.text('Alle emails er slået fra.'), findsOneWidget);
    });

    testWidgets('remove an override and a device', (tester) async {
      final theta = notifTheta();
      await pumpPage(tester, theta);
      await tester.tap(find.byTooltip('Fjern enhed').first);
      await tester.pumpAndSettle();
      expect(theta.calls('/me/push-subscriptions/a1', 'DELETE'), hasLength(1));
      expect(find.text('Browser'), findsNothing);

      // "Fjern indstilling for Naboerne" (a function message).
      final remove = find.byWidgetPredicate(
        (w) => w is IconButton && (w.tooltip?.contains('Naboerne') ?? false),
      );
      await tester.tap(remove.first);
      await tester.pumpAndSettle();
      expect(
        theta.calls('/me/notification-preferences/groups/7', 'DELETE'),
        hasLength(1),
      );
      expect(find.text('Naboerne'), findsNothing);
    });

    testWidgets('the group dialog saves a whole row', (tester) async {
      final theta = notifTheta(prefs: prefsJson(overrides: []));
      await pumpPage(tester, theta);
      await tester.tap(find.text('+ Redigér gruppespecifik indstilling'));
      await tester.pumpAndSettle();
      expect(find.text('Gruppespecifik indstilling'), findsOneWidget);
      // Nothing chosen yet: nothing to save.
      expect(find.textContaining('der er ikke noget at gemme'), findsOneWidget);

      await tester.tap(find.text('Når det angår mig'));
      await tester.pumpAndSettle();
      expect(
        find.text('Gruppen er lydløs. Du får ingen notifikationer herfra.'),
        findsNothing,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Gem'));
      await tester.pumpAndSettle();
      final req = theta.last('/me/notification-preferences/groups/7', 'PUT');
      expect(FakeTheta.body(req)['aboutMeOverride'], isFalse);
      expect(FakeTheta.body(req)['postsOverride'], isNull);
      // The saved row is listed.
      expect(find.text('Haven'), findsOneWidget);
    });

    testWidgets('a failed load offers a retry', (tester) async {
      final theta = FakeTheta(
        (req, path) => path == '/me/notification-preferences'
            ? apiError('internal', 'Serverfejl', 500)
            : null,
      );
      await pumpPage(tester, theta);
      expect(find.text('Serverfejl'), findsOneWidget);
      expect(find.text('Prøv igen'), findsOneWidget);
    });
  });
}

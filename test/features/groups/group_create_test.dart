import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/features/groups/group_create_parts.dart';
import 'package:priota/features/groups/group_create_screen.dart';
import 'package:priota/l10n/theta/group_create.dart';
import 'package:priota/l10n/theta/verification_gate.dart';

import 'helpers.dart';

const t = GroupCreateMessages.da;

http.Request? _post(List<http.Request> log) {
  for (final r in log) {
    if (r.method == 'POST' && apiPath(r) == '/groups') return r;
  }
  return null;
}

MockHandler created({String slug = 'strik'}) => (req, path) {
  if (req.method == 'POST' && path == '/groups') {
    return ok(groupJson(slug: slug, name: 'Strikkeklubben'));
  }
  if (req.method == 'GET' && path == '/groups/42') {
    return ok(groupJson(id: 42, slug: 'naboer', name: 'Naboerne'));
  }
  return null;
};

typedef MockHandler = Handler;

Future<void> _submit(WidgetTester tester) async {
  final button = find.byKey(const Key('create-submit'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await settle(tester);
}

void main() {
  setUp(setUpTestEnv);

  test('createGroupBody: defaults for a private group', () {
    final a = CreateAnswers()..name.text = ' Strikkeklubben ';
    expect(createGroupBody(a), {
      'name': 'Strikkeklubben',
      'description': null,
      'privacyLevel': 'private_group',
      'requiresApproval': true,
      'coverImageUploadId': null,
      'parentGroupId': null,
      'baseLocation': null,
      'hiddenTabs': ['dokumenter', 'undergrupper'],
    });
  });

  test('createGroupBody: options only when set', () {
    final a = CreateAnswers()
      ..name.text = 'X'
      ..privacyLevel = 'public_group'
      ..chat = true
      ..emojis = false
      ..hiddenTabs = {}
      ..point = null
      ..baseLocation = 'kommune:0101';
    a.rules.add(RuleRow(title: 'Vær flink'));
    a.questions.add(TextEditingController(text: 'Hvorfor?'));
    final body = createGroupBody(a);
    expect(body['requiresApproval'], false);
    expect(body['chat'], true);
    expect(body['customEmojisEnabled'], false);
    expect(body.containsKey('hiddenTabs'), isFalse);
    expect(body['baseLocation'], 'kommune:0101');
    expect(body['rules'], [
      {'title': 'Vær flink', 'body': null},
    ]);
    // Questions only while the group approves members.
    expect(body.containsKey('applicationQuestions'), isFalse);
    expect(body.containsKey('audience'), isFalse);
  });

  test('sub-group rows move the Undergrupper tab', () {
    final a = CreateAnswers()..name.text = 'X';
    a.subGroups.add(TextEditingController(text: 'Bestyrelsen'));
    a.subGroupsChanged();
    expect(a.hiddenTabs.contains('undergrupper'), isFalse);
    final body = createGroupBody(a);
    expect(body['subGroups'], [
      {
        'name': 'Bestyrelsen',
        'privacyLevel': 'private_group',
        'audience': 'members_only',
      },
    ]);
    a.subGroups.first.clear();
    a.subGroupsChanged();
    expect(a.hiddenTabs.contains('undergrupper'), isTrue);
  });

  testWidgets('start choice, then the quick form sends the minimal body', (
    tester,
  ) async {
    final log = <http.Request>[];
    final pushed = <String>[];
    await pumpScreen(
      tester,
      const GroupCreateScreen(),
      client: fakeApi(log, created()),
      pushed: pushed,
    );
    expect(find.text(t.startQuestion), findsOneWidget);
    await tester.tap(find.byKey(const Key('start-form')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const Key('create-name')),
      'Strikkeklubben',
    );
    await _submit(tester);

    final req = _post(log)!;
    expect(jsonDecode(req.body), {
      'name': 'Strikkeklubben',
      'description': null,
      'privacyLevel': 'private_group',
      'requiresApproval': true,
      'coverImageUploadId': null,
      'parentGroupId': null,
      'baseLocation': null,
      'hiddenTabs': ['dokumenter', 'undergrupper'],
    });
    expect(pushed, contains('/grupper/strik'));
  });

  testWidgets('no name: a warning and no request', (tester) async {
    final log = <http.Request>[];
    await pumpScreen(
      tester,
      const GroupCreateScreen(query: {'start': 'hurtig'}),
      client: fakeApi(log, created()),
    );
    await _submit(tester);
    expect(_post(log), isNull);
    expect(find.text(t.nameMissingTitle), findsOneWidget);
    expect(find.text(t.groupNameMissing), findsOneWidget);
  });

  testWidgets('questions are locked until the group approves members', (
    tester,
  ) async {
    final log = <http.Request>[];
    await pumpScreen(
      tester,
      const GroupCreateScreen(query: {'start': 'hurtig'}),
      client: fakeApi(log, created()),
    );
    await tester.tap(find.text(t.privacyPublic));
    await settle(tester);
    await tester.tap(find.byKey(const Key('create-more')));
    await settle(tester);
    expect(find.text(t.questionsLocked), findsOneWidget);
    expect(find.text(t.addQuestion), findsNothing);
  });

  testWidgets('sub-group mode: parent, who-choice, audience', (tester) async {
    final log = <http.Request>[];
    await pumpScreen(
      tester,
      const GroupCreateScreen(
        query: {'parent_group_id': '42', 'parent_name': 'Naboer'},
      ),
      client: fakeApi(log, created()),
    );
    await settle(tester);
    expect(find.text(t.createSubGroup), findsWidgets);
    expect(find.text(t.startQuestion), findsNothing);
    expect(log.any((r) => apiPath(r) == '/groups/42'), isTrue);
    await tester.enterText(find.byKey(const Key('create-name')), 'Børn');
    await _submit(tester);
    final body = jsonDecode(_post(log)!.body) as Map;
    expect(body['parentGroupId'], 42);
    expect(body['audience'], 'members_only');
    expect(body['privacyLevel'], 'public_group');
    expect(body['requiresApproval'], false);
    expect(body.containsKey('subGroups'), isFalse);
  });

  testWidgets('sub-group mode: everyone with approval', (tester) async {
    final log = <http.Request>[];
    await pumpScreen(
      tester,
      const GroupCreateScreen(query: {'parent_group_id': '42'}),
      client: fakeApi(log, created()),
    );
    await settle(tester);
    await tester.enterText(find.byKey(const Key('create-name')), 'Alle');
    final who = find.byKey(const Key('who-everyoneApproval'));
    await tester.ensureVisible(who);
    await tester.tap(who);
    await settle(tester);
    await _submit(tester);
    final body = jsonDecode(_post(log)!.body) as Map;
    expect(body['audience'], 'open');
    expect(body['privacyLevel'], 'private_group');
    expect(body['requiresApproval'], true);
  });

  testWidgets('verification wall: no form', (tester) async {
    final log = <http.Request>[];
    await pumpScreen(
      tester,
      const GroupCreateScreen(),
      client: fakeApi(log, created()),
      me: {
        ...meJson(),
        'verification': {'isVerified': false, 'enforced': true},
      },
    );
    expect(
      find.text(VerificationGateMessages.da.enforcedTitle),
      findsOneWidget,
    );
    expect(find.text(t.startQuestion), findsNothing);
    expect(find.byKey(const Key('create-name')), findsNothing);
  });

  testWidgets('the server\'s refusal is shown', (tester) async {
    final log = <http.Request>[];
    await pumpScreen(
      tester,
      const GroupCreateScreen(query: {'start': 'hurtig'}),
      client: fakeApi(log, (req, path) {
        if (req.method == 'POST' && path == '/groups') {
          return apiError(
            'groupTooDeep',
            422,
            'Grupper kan højst ligge i 3 niveauer.',
          );
        }
        return null;
      }),
    );
    await tester.enterText(find.byKey(const Key('create-name')), 'Dyb');
    await _submit(tester);
    expect(find.text('Grupper kan højst ligge i 3 niveauer.'), findsOneWidget);
  });

  testWidgets('wizard: a kind preset, review, create, invite step', (
    tester,
  ) async {
    final log = <http.Request>[];
    await pumpScreen(
      tester,
      const GroupCreateScreen(query: {'start': 'trin'}),
      client: fakeApi(log, created()),
    );
    await tester.tap(find.byKey(const Key('kind-lokal')));
    await settle(tester);
    Future<void> next() async {
      final b = find.byKey(const Key('wizard-next'));
      await tester.ensureVisible(b);
      await tester.tap(b);
      await settle(tester);
    }

    await next(); // name
    await tester.enterText(find.byKey(const Key('create-name')), 'Vejen');
    for (var i = 0; i < 5; i++) {
      await next(); // privacy, location, features, rules, review
    }
    await _submit(tester);
    final body = jsonDecode(_post(log)!.body) as Map;
    expect(body['name'], 'Vejen');
    expect(body['privacyLevel'], 'public_group');
    expect(body['requiresApproval'], true);
    expect(body['hiddenTabs'], ['medier', 'undergrupper']);
    expect(find.text(t.goToGroup), findsOneWidget);
    expect(find.text(t.inviteLinkLabel), findsOneWidget);
  });
}

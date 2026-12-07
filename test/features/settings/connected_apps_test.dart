import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/features/settings/connected_apps_screen.dart';
import 'package:priota/features/settings/privacy_api.dart';

import 'harness.dart';

Map<String, dynamic> consentJson(
  String slug,
  String name, {
  bool disabled = false,
}) => {
  'app': {
    'slug': slug,
    'name': name,
    'logoUrl': null,
    'description': 'Foreningens medlemssystem',
    'disabled': disabled,
  },
  'scopes': ['profile', 'email', 'posts'],
  'grantedAt': '2026-10-01T10:00:00.000Z',
};

void main() {
  setUpHarness();

  test('connectedApps: GET /me/connected-apps, parsed', () async {
    final theta = FakeTheta(
      (req, path) => path == '/me/connected-apps'
          ? ok([consentJson('dn', 'DN Medlem', disabled: true)])
          : null,
    );
    final apps = await theta.api().connectedApps();
    expect(apps.single.slug, 'dn');
    expect(apps.single.name, 'DN Medlem');
    expect(apps.single.disabled, isTrue);
    expect(apps.single.scopes, ['profile', 'email', 'posts']);
    expect(apps.single.grantedAt, isNotNull);
  });

  test('revokeConnectedApp: DELETE /me/connected-apps/{slug}', () async {
    final theta = FakeTheta(
      (req, path) =>
          path == '/me/connected-apps/dn' ? http.Response('', 204) : null,
    );
    await theta.api().revokeConnectedApp('dn');
    expect(theta.calls('/me/connected-apps/dn', 'DELETE'), hasLength(1));
  });

  testWidgets('lists apps with their access; removing asks first', (
    tester,
  ) async {
    final theta = FakeTheta((req, path) {
      if (path == '/me/connected-apps' && req.method == 'GET') {
        return ok([consentJson('dn', 'DN Medlem', disabled: true)]);
      }
      if (path == '/me/connected-apps/dn') return http.Response('', 204);
      return null;
    });
    await pumpScreen(tester, theta, const ConnectedAppsScreen());

    expect(find.text('DN Medlem'), findsOneWidget);
    expect(find.text('Deaktiveret'), findsOneWidget);
    expect(find.text('Din e-mailadresse'), findsOneWidget);
    expect(
      find.text('Skrive opslag og kommentarer i dit navn'),
      findsOneWidget,
    );
    // The menu beside the page offers "Forbundne apps" (the probe found it).
    expect(find.text('Forbundne apps'), findsWidgets);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Fjern adgang'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Fjern adgang'));
    await tester.pumpAndSettle();

    expect(theta.calls('/me/connected-apps/dn', 'DELETE'), hasLength(1));
    expect(find.text('DN Medlem'), findsNothing);
    expect(
      find.text('Du har ikke forbundet nogen apps endnu.'),
      findsOneWidget,
    );
  });

  testWidgets('a failed load says so and retries', (tester) async {
    var fail = true;
    final theta = FakeTheta((req, path) {
      if (path != '/me/connected-apps') return null;
      if (fail) return apiError('internal', 'Fejl', 500);
      return ok([]);
    });
    await pumpScreen(tester, theta, const ConnectedAppsScreen());
    expect(find.text('Dine forbundne apps kunne ikke hentes.'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Prøv igen'));
    await tester.pumpAndSettle();
    expect(
      find.text('Du har ikke forbundet nogen apps endnu.'),
      findsOneWidget,
    );
  });
}

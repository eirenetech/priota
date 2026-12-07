import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'harness.dart';

void main() {
  setUpHarness();
  testWidgets('harness pumps a route and an unknown push', (tester) async {
    final theta = FakeTheta((req, path) => null);
    await pumpRoutes(
      tester,
      theta,
      routes: [
        GoRoute(
          path: '/a',
          builder: (c, s) => TextButton(
            onPressed: () => c.push('/x/1'),
            child: const Text('go'),
          ),
        ),
      ],
      location: '/a',
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('pushed:/x/1'), findsOneWidget);
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/common.dart';

void main() {
  test(
    'klCase picks the ending by the last sound, numbers as read in Danish',
    () {
      expect(klCase('Naboerne', '-mut', '-imut'), 'Naboerne-mut');
      expect(klCase('Kor', '-mut', '-imut'), 'Kor-imut');
      expect(klCase('Gruppe 3', '-mut', '-imut'), 'Gruppe 3-mut'); // "tre"
      expect(klCase('Gruppe 7', '-mut', '-imut'), 'Gruppe 7-imut'); // "syv"
      expect(daGenitive('Anders'), "Anders'");
      expect(daGenitive('Anna'), 'Annas');
    },
  );

  test(
    'each locale has its own texts; an unreviewed Greenlandic text is Danish',
    () {
      expect(CommonMessages.forLocale(AppLocale.da).cancel, 'Annullér');
      expect(CommonMessages.forLocale(AppLocale.en).cancel, 'Cancel');
      expect(
        CommonMessages.forLocale(AppLocale.kl).cancel,
        isNot(contains(RegExp('[æøå]'))),
      );
    },
  );

  testWidgets('Flutter\'s own widgets work in Greenlandic (Danish fallback)', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('kl'),
        supportedLocales: supportedLocales,
        localizationsDelegates: localizationsDelegates,
        home: Builder(
          builder: (context) {
            return Scaffold(body: Text(CommonMessages.of(context).save));
          },
        ),
      ),
    );
    expect(find.byType(Scaffold), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(
      MaterialLocalizations.of(tester.element(find.byType(Scaffold)))
          .okButtonLabel,
      'OK',
    );
  });
}

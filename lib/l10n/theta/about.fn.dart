// HAND-WRITTEN Dart ports of the function messages in about.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'about.dart';

/// `CategoryCounts` (next-app/lib/changelogCategories.ts): lines per category.
typedef AboutCategoryCounts = ({num tilfoejet, num aendret, num fikset});

typedef AboutLastUpdatedFn = String Function(String when);
typedef AboutQuestionCountFn = String Function(num n);
typedef AboutUpdatedFn = String Function(String when);
typedef AboutHelpBulbFn = RichMsg Function(RichSpan bulb);
typedef AboutDayHeadingFn = String Function(num day, String month, num year);

/// [c] is a changelog category: `tilfoejet`, `aendret` or `fikset`.
typedef AboutCategoryFn = String Function(String c);
typedef AboutTallyFn = String Function(AboutCategoryCounts counts);
typedef AboutShowOlderFn = String Function(num days);
typedef AboutBuiltAtFn = String Function(String when);

const _categories = ['tilfoejet', 'aendret', 'fikset'];

num _count(AboutCategoryCounts c, String key) => switch (key) {
  'tilfoejet' => c.tilfoejet,
  'aendret' => c.aendret,
  _ => c.fikset,
};

/// `joinList` (next-app/lib/joinList.ts).
String _joinList(List<String> items, String and) {
  if (items.length <= 1) return items.isEmpty ? '' : items[0];
  return '${items.sublist(0, items.length - 1).join(', ')} $and ${items.last}';
}

/// kl `unknown`, which `builtAt` turns into its own sentence.
const _klUnknown = 'ilisimaneqanngitsoq';

// ---- about.lastUpdated ----
String _daLastUpdated(String when) => 'Senest opdateret $when';
String _enLastUpdated(String when) => 'Last updated $when';
String _klLastUpdated(String when) => 'Kingullermik nutarterneqarpoq $when';

// ---- about.questionCount ----
String _daQuestionCount(num n) => '$n spørgsmål';
String _enQuestionCount(num n) => '$n ${n == 1 ? 'question' : 'questions'}';
String _klQuestionCount(num n) => 'apeqqutit $n';

// ---- about.updated ----
String _daUpdated(String when) => 'opdateret $when';
String _enUpdated(String when) => 'updated $when';
String _klUpdated(String when) => '$when nutarterneqarpoq';

// ---- about.helpBulb ----
RichMsg _daHelpBulb(RichSpan bulb) => RichMsg([
  const RichSpan.text('Er der noget, der ikke virker? Tryk på lampen '),
  bulb,
  const RichSpan.text(
    ' øverst til højre, og skriv, hvad der gik galt. Så lander det direkte hos holdet, der bygger Theta.',
  ),
]);
RichMsg _enHelpBulb(RichSpan bulb) => RichMsg([
  const RichSpan.text('Is something not working? Tap the lamp '),
  bulb,
  const RichSpan.text(
    ' in the top right and tell us what went wrong. It goes straight to the team building Theta.',
  ),
]);
RichMsg _klHelpBulb(RichSpan bulb) => RichMsg([
  const RichSpan.text('Suna sulinngilaa? Qulaani talerpiatungaani qullertaq '),
  bulb,
  const RichSpan.text(
    ' tooruk, sulilu suna kukkunersoq allaguk. Taava Theta-mik sanaartortunut toqqaannartumik apuussaaq.',
  ),
]);

// ---- about.dayHeading ----
String _daDayHeading(num day, String month, num year) => '$day. $month $year';
String _enDayHeading(num day, String month, num year) => '$day $month $year';
String _klDayHeading(num day, String month, num year) => '$day. $month $year';

// ---- about.category ----
String _daCategory(String c) =>
    const {
      'tilfoejet': 'Tilføjet',
      'aendret': 'Ændret',
      'fikset': 'Fikset',
    }[c] ??
    c;
String _enCategory(String c) =>
    const {'tilfoejet': 'Added', 'aendret': 'Changed', 'fikset': 'Fixed'}[c] ??
    c;
String _klCategory(String c) =>
    const {
      'tilfoejet': 'Ilanngussat',
      'aendret': 'Allanngortitat',
      'fikset': 'Aaqqitat',
    }[c] ??
    c;

// ---- about.tally ----
// da is `tallySentence` (next-app/lib/changelogCategories.ts).
String _daTally(AboutCategoryCounts counts) {
  const label = {
    'tilfoejet': 'tilføjet',
    'aendret': 'ændret',
    'fikset': 'fikset',
  };
  final parts = [
    for (final c in _categories)
      if (_count(counts, c) > 0) '${_count(counts, c)} ting ${label[c]}',
  ];
  return _joinList(parts, 'og');
}

String _enTally(AboutCategoryCounts counts) {
  const word = {'tilfoejet': 'added', 'aendret': 'changed', 'fikset': 'fixed'};
  final parts = [
    for (final c in _categories)
      if (_count(counts, c) > 0) '${_count(counts, c)} ${word[c]}',
  ];
  return _joinList(parts, 'and');
}

String _klTally(AboutCategoryCounts counts) {
  const word = {
    'tilfoejet': ['ilanngussaq', 'ilanngussat'],
    'aendret': ['allanngortitaq', 'allanngortitat'],
    'fikset': ['aaqqitaq', 'aaqqitat'],
  };
  final parts = [
    for (final c in _categories)
      if (_count(counts, c) > 0)
        '${word[c]![_count(counts, c) == 1 ? 0 : 1]} ${_count(counts, c)}',
  ];
  return _joinList(parts, 'aamma');
}

// ---- about.showOlder ----
String _daShowOlder(num days) =>
    'Vis ældre ændringer ($days ${days == 1 ? 'dag' : 'dage'})';
String _enShowOlder(num days) =>
    'Show older changes ($days ${days == 1 ? 'day' : 'days'})';
String _klShowOlder(num days) =>
    'Allannguutit pisoqaanerusut takukkit (${days == 1 ? 'ulloq 1' : 'ullut $days'})';

// ---- about.builtAt ----
String _daBuiltAt(String when) => 'Bygget $when';
String _enBuiltAt(String when) => 'Built $when';
String _klBuiltAt(String when) =>
    when == _klUnknown ? 'Ilisimaneqanngitsumik sanaaq' : '$when sananeqarpoq';

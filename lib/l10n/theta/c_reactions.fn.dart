// HAND-WRITTEN Dart ports of the function messages in cReactions.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_reactions.dart';

typedef CReactionsShowMoreReactionsFn = String Function(num n);
typedef CReactionsReactionChipFn = String Function(String emoji, num n);
typedef CReactionsWhoReactedFn = String Function(String emoji);
typedef CReactionsReactionCountFn = String Function(num n);
typedef CReactionsPillTipFn = String Function(bool touch);

// ---- cReactions.showMoreReactions ----
String _daShowMoreReactions(num n) =>
    n == 1 ? 'Vis 1 reaktion mere' : 'Vis $n flere reaktioner';
String _enShowMoreReactions(num n) =>
    'Show $n more ${n == 1 ? 'reaction' : 'reactions'}';
String _klShowMoreReactions(num n) => n == 1
    ? 'Qisuariarneq suli 1 takutiguk'
    : 'Qisuariarnerit suli $n takutikkit';

// ---- cReactions.reactionChip ----
String _daReactionChip(String emoji, num n) => '$emoji $n';
String _enReactionChip(String emoji, num n) => '$emoji $n';
String _klReactionChip(String emoji, num n) => '$emoji $n';

// ---- cReactions.whoReacted ----
String _daWhoReacted(String emoji) => 'Hvem reagerede med $emoji';
String _enWhoReacted(String emoji) => 'Who reacted with $emoji';
String _klWhoReacted(String emoji) => '$emoji-mik atuilluni kina qisuariarpa?';

// ---- cReactions.reactionCount ----
String _daReactionCount(num n) => '$n ${n == 1 ? 'reaktion' : 'reaktioner'}';
String _enReactionCount(num n) => '$n ${n == 1 ? 'reaction' : 'reactions'}';
String _klReactionCount(num n) =>
    n == 1 ? 'qisuariarneq 1' : 'qisuariarnerit $n';

// ---- cReactions.pillTip ----
String _daPillTip(bool touch) =>
    '${touch ? 'Dobbelttryk' : 'Dobbeltklik'} på en reaktion for at tilføje eller fjerne din med det samme.';
String _enPillTip(bool touch) =>
    '${touch ? 'Double-tap' : 'Double-click'} a reaction to add or remove yours straight away.';
String _klPillTip(bool touch) =>
    'Qisuariarneq marloriarlugu tooruk, ingerlaannaq qisuariaatit ilanngunniarlugu peerniarluguluunniit.';

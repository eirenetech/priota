// HAND-WRITTEN Dart ports of the function messages in cReactions.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_reactions.dart';

typedef CReactionsShowMoreReactionsFn = String Function(Object? a0);
typedef CReactionsReactionChipFn = String Function(Object? a0, Object? a1);
typedef CReactionsWhoReactedFn = String Function(Object? a0);
typedef CReactionsReactionCountFn = String Function(Object? a0);
typedef CReactionsPillTipFn = String Function(Object? a0);

// ---- cReactions.showMoreReactions ----
// da (upstream, compiled): (n) => n === 1 ? "Vis 1 reaktion mere" : `Vis ${n} flere reaktioner`
// en (upstream, compiled): (n) => `Show ${n} more ${n === 1 ? "reaction" : "reactions"}`
// kl (upstream, compiled): (n) => n === 1 ? "Qisuariarneq suli 1 takutiguk" : `Qisuariarnerit suli ${n} takutikkit`
String _daShowMoreReactions(Object? a0) => todoMessage('cReactions.showMoreReactions', [a0]);
String _enShowMoreReactions(Object? a0) => todoMessage('cReactions.showMoreReactions', [a0]);
String _klShowMoreReactions(Object? a0) => todoMessage('cReactions.showMoreReactions', [a0]);

// ---- cReactions.reactionChip ----
// da (upstream, compiled): (emoji, n) => `${emoji} ${n}`
// en (upstream, compiled): (emoji, n) => `${emoji} ${n}`
// kl (upstream, compiled): (emoji, n) => `${emoji} ${n}`
String _daReactionChip(Object? a0, Object? a1) => todoMessage('cReactions.reactionChip', [a0, a1]);
String _enReactionChip(Object? a0, Object? a1) => todoMessage('cReactions.reactionChip', [a0, a1]);
String _klReactionChip(Object? a0, Object? a1) => todoMessage('cReactions.reactionChip', [a0, a1]);

// ---- cReactions.whoReacted ----
// da (upstream, compiled): (emoji) => `Hvem reagerede med ${emoji}`
// en (upstream, compiled): (emoji) => `Who reacted with ${emoji}`
// kl (upstream, compiled): (emoji) => `${emoji}-mik atuilluni kina qisuariarpa?`
String _daWhoReacted(Object? a0) => todoMessage('cReactions.whoReacted', [a0]);
String _enWhoReacted(Object? a0) => todoMessage('cReactions.whoReacted', [a0]);
String _klWhoReacted(Object? a0) => todoMessage('cReactions.whoReacted', [a0]);

// ---- cReactions.reactionCount ----
// da (upstream, compiled): (n) => `${n} ${n === 1 ? "reaktion" : "reaktioner"}`
// en (upstream, compiled): (n) => `${n} ${n === 1 ? "reaction" : "reactions"}`
// kl (upstream, compiled): (n) => n === 1 ? "qisuariarneq 1" : `qisuariarnerit ${n}`
String _daReactionCount(Object? a0) => todoMessage('cReactions.reactionCount', [a0]);
String _enReactionCount(Object? a0) => todoMessage('cReactions.reactionCount', [a0]);
String _klReactionCount(Object? a0) => todoMessage('cReactions.reactionCount', [a0]);

// ---- cReactions.pillTip ----
// da (upstream, compiled): (touch) => `${touch ? "Dobbelttryk" : "Dobbeltklik"} p\xE5 en reaktion for at tilf\xF8je eller fjerne din med det samme.`
// en (upstream, compiled): (touch) => `${touch ? "Double-tap" : "Double-click"} a reaction to add or remove yours straight away.`
// kl (upstream, compiled): () => `Qisuariarneq marloriarlugu tooruk, ingerlaannaq qisuariaatit ilanngunniarlugu peerniarluguluunniit.`
String _daPillTip(Object? a0) => todoMessage('cReactions.pillTip', [a0]);
String _enPillTip(Object? a0) => todoMessage('cReactions.pillTip', [a0]);
String _klPillTip(Object? a0) => todoMessage('cReactions.pillTip', [a0]);

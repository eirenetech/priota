// HAND-WRITTEN Dart ports of the function messages in cGroupRules.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_group_rules.dart';

typedef CGroupRulesTitleOfFn = String Function(Object? a0);
typedef CGroupRulesBodyOfFn = String Function(Object? a0);
typedef CGroupRulesMoveUpFn = String Function(Object? a0);
typedef CGroupRulesMoveDownFn = String Function(Object? a0);
typedef CGroupRulesNewTitlePlaceholderFn = String Function(Object? a0);
typedef CGroupRulesDeleteBodyFn = String Function(Object? a0, Object? a1);

// ---- cGroupRules.titleOf ----
// da (upstream, compiled): (n) => `Titel p\xE5 regel ${n}`
// en (upstream, compiled): (n) => `Title of rule ${n}`
// kl (upstream, compiled): (n) => `Malittarisassap ${n}-p taaguutaa`
String _daTitleOf(Object? a0) => todoMessage('cGroupRules.titleOf', [a0]);
String _enTitleOf(Object? a0) => todoMessage('cGroupRules.titleOf', [a0]);
String _klTitleOf(Object? a0) => todoMessage('cGroupRules.titleOf', [a0]);

// ---- cGroupRules.bodyOf ----
// da (upstream, compiled): (n) => `Uddybning af regel ${n}`
// en (upstream, compiled): (n) => `Details of rule ${n}`
// kl (upstream, compiled): (n) => `Malittarisassap ${n}-p nassuiarnera`
String _daBodyOf(Object? a0) => todoMessage('cGroupRules.bodyOf', [a0]);
String _enBodyOf(Object? a0) => todoMessage('cGroupRules.bodyOf', [a0]);
String _klBodyOf(Object? a0) => todoMessage('cGroupRules.bodyOf', [a0]);

// ---- cGroupRules.moveUp ----
// da (upstream, compiled): (n) => `Flyt regel ${n} op`
// en (upstream, compiled): (n) => `Move rule ${n} up`
// kl (upstream, compiled): (n) => `Malittarisassaq ${n} qummut nuuguk`
String _daMoveUp(Object? a0) => todoMessage('cGroupRules.moveUp', [a0]);
String _enMoveUp(Object? a0) => todoMessage('cGroupRules.moveUp', [a0]);
String _klMoveUp(Object? a0) => todoMessage('cGroupRules.moveUp', [a0]);

// ---- cGroupRules.moveDown ----
// da (upstream, compiled): (n) => `Flyt regel ${n} ned`
// en (upstream, compiled): (n) => `Move rule ${n} down`
// kl (upstream, compiled): (n) => `Malittarisassaq ${n} ammut nuuguk`
String _daMoveDown(Object? a0) => todoMessage('cGroupRules.moveDown', [a0]);
String _enMoveDown(Object? a0) => todoMessage('cGroupRules.moveDown', [a0]);
String _klMoveDown(Object? a0) => todoMessage('cGroupRules.moveDown', [a0]);

// ---- cGroupRules.newTitlePlaceholder ----
// da (upstream, compiled): (n) => `Regel ${n}, kort og konkret`
// en (upstream, compiled): (n) => `Rule ${n}, short and specific`
// kl (upstream, compiled): (n) => `Malittarisassaq ${n}, naatsoq erseqqissorlu`
String _daNewTitlePlaceholder(Object? a0) => todoMessage('cGroupRules.newTitlePlaceholder', [a0]);
String _enNewTitlePlaceholder(Object? a0) => todoMessage('cGroupRules.newTitlePlaceholder', [a0]);
String _klNewTitlePlaceholder(Object? a0) => todoMessage('cGroupRules.newTitlePlaceholder', [a0]);

// ---- cGroupRules.deleteBody ----
// da (upstream, compiled): (position, title) => `"${position}. ${title}" slettes, og de \xF8vrige regler rykker op.`
// en (upstream, compiled): (position, title) => `"${position}. ${title}" will be deleted, and the other rules will move up.`
// kl (upstream, compiled): (position, title) => `"${position}. ${title}" peerneqassaaq, malittarisassallu sinneri qummut nuussapput.`
String _daDeleteBody(Object? a0, Object? a1) => todoMessage('cGroupRules.deleteBody', [a0, a1]);
String _enDeleteBody(Object? a0, Object? a1) => todoMessage('cGroupRules.deleteBody', [a0, a1]);
String _klDeleteBody(Object? a0, Object? a1) => todoMessage('cGroupRules.deleteBody', [a0, a1]);

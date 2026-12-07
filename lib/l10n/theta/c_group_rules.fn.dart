// HAND-WRITTEN Dart ports of the function messages in cGroupRules.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_group_rules.dart';

typedef CGroupRulesTitleOfFn = String Function(num n);
typedef CGroupRulesBodyOfFn = String Function(num n);
typedef CGroupRulesMoveUpFn = String Function(num n);
typedef CGroupRulesMoveDownFn = String Function(num n);
typedef CGroupRulesNewTitlePlaceholderFn = String Function(num n);
typedef CGroupRulesDeleteBodyFn = String Function(num position, String title);

// ---- cGroupRules.titleOf ----
String _daTitleOf(num n) => 'Titel på regel $n';
String _enTitleOf(num n) => 'Title of rule $n';
String _klTitleOf(num n) => 'Malittarisassap $n-p taaguutaa';

// ---- cGroupRules.bodyOf ----
String _daBodyOf(num n) => 'Uddybning af regel $n';
String _enBodyOf(num n) => 'Details of rule $n';
String _klBodyOf(num n) => 'Malittarisassap $n-p nassuiarnera';

// ---- cGroupRules.moveUp ----
String _daMoveUp(num n) => 'Flyt regel $n op';
String _enMoveUp(num n) => 'Move rule $n up';
String _klMoveUp(num n) => 'Malittarisassaq $n qummut nuuguk';

// ---- cGroupRules.moveDown ----
String _daMoveDown(num n) => 'Flyt regel $n ned';
String _enMoveDown(num n) => 'Move rule $n down';
String _klMoveDown(num n) => 'Malittarisassaq $n ammut nuuguk';

// ---- cGroupRules.newTitlePlaceholder ----
String _daNewTitlePlaceholder(num n) => 'Regel $n, kort og konkret';
String _enNewTitlePlaceholder(num n) => 'Rule $n, short and specific';
String _klNewTitlePlaceholder(num n) =>
    'Malittarisassaq $n, naatsoq erseqqissorlu';

// ---- cGroupRules.deleteBody ----
String _daDeleteBody(num position, String title) =>
    '"$position. $title" slettes, og de øvrige regler rykker op.';
String _enDeleteBody(num position, String title) =>
    '"$position. $title" will be deleted, and the other rules will move up.';
String _klDeleteBody(num position, String title) =>
    '"$position. $title" peerneqassaaq, malittarisassallu sinneri qummut nuussapput.';

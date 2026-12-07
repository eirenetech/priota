// HAND-WRITTEN Dart ports of the function messages in cComposer.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_composer.dart';

/// Renders a key name as a key cap (upstream `<kbd>`).
typedef CComposerKbdFn = RichSpan Function(String key);

typedef CComposerMentionTrimmedFn = String Function(String name);

/// [mod] is the modifier key's name (`⌘` or `Ctrl`).
typedef CComposerSubmitHintFn = RichMsg Function(
  CComposerKbdFn kbd,
  String mod,
);

// ---- cComposer.mentionTrimmed ----
String _daMentionTrimmed(String name) => 'Omtale forkortet til $name';
String _enMentionTrimmed(String name) => 'Mention shortened to $name';
String _klMentionTrimmed(String name) =>
    'Taaneqartoq naalisinneqarpoq ${klCase(name, '-mut', '-imut')}';

// ---- cComposer.submitHint ----
RichMsg _submitHint(
  CComposerKbdFn kbd,
  String mod,
  String send,
  String newLine,
) => RichMsg([
  kbd(mod),
  const RichSpan.text(' + '),
  kbd('Enter'),
  RichSpan.text(' $send · '),
  kbd('Enter'),
  RichSpan.text(' $newLine'),
]);
RichMsg _daSubmitHint(CComposerKbdFn kbd, String mod) =>
    _submitHint(kbd, mod, 'sender', 'laver linjeskift');
RichMsg _enSubmitHint(CComposerKbdFn kbd, String mod) =>
    _submitHint(kbd, mod, 'to send', 'for a new line');
RichMsg _klSubmitHint(CComposerKbdFn kbd, String mod) =>
    _submitHint(kbd, mod, 'nassiussivoq', 'titarnertaap tullianut nuuppoq');

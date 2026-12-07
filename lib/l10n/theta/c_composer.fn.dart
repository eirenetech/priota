// HAND-WRITTEN Dart ports of the function messages in cComposer.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_composer.dart';

typedef CComposerMentionTrimmedFn = String Function(Object? a0);
typedef CComposerSubmitHintFn = String Function(Object? a0, Object? a1);

// ---- cComposer.mentionTrimmed ----
// da (upstream, compiled): (name) => `Omtale forkortet til ${name}`
// en (upstream, compiled): (name) => `Mention shortened to ${name}`
// kl (upstream, compiled): (name) => `Taaneqartoq naalisinneqarpoq ${klCase(name, "-mut", "-imut")}`
String _daMentionTrimmed(Object? a0) => todoMessage('cComposer.mentionTrimmed', [a0]);
String _enMentionTrimmed(Object? a0) => todoMessage('cComposer.mentionTrimmed', [a0]);
String _klMentionTrimmed(Object? a0) => todoMessage('cComposer.mentionTrimmed', [a0]);

// ---- cComposer.submitHint ----
// da (upstream, compiled): (kbd, mod) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ kbd(mod), " + ", kbd("Enter"), " sender \xB7 ", kbd("Enter"), " laver linjeskift" ] })
// en (upstream, compiled): (kbd, mod) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ kbd(mod), " + ", kbd("Enter"), " to send \xB7 ", kbd("Enter"), " for a new line" ] })
// kl (upstream, compiled): (kbd, mod) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ kbd(mod), " + ", kbd("Enter"), " nassiussivoq \xB7 ", kbd("Enter"), " titarnertaap tullianut nuuppoq" ] })
String _daSubmitHint(Object? a0, Object? a1) => todoMessage('cComposer.submitHint', [a0, a1]);
String _enSubmitHint(Object? a0, Object? a1) => todoMessage('cComposer.submitHint', [a0, a1]);
String _klSubmitHint(Object? a0, Object? a1) => todoMessage('cComposer.submitHint', [a0, a1]);

// HAND-WRITTEN Dart ports of the function messages in settingsAccount.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'settings_account.dart';

typedef SettingsAccountNameHintFn = String Function(Object? a0);

// ---- settingsAccount.nameHint ----
// da (upstream, compiled): (link) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Redig\xE9r dit visningsnavn p\xE5 din ", link("profilside"), "." ] })
// en (upstream, compiled): (link) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Edit your display name on your ", link("profile page"), "." ] })
// kl (upstream, compiled): (link) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Redig\xE9r dit visningsnavn p\xE5 din ", link("profilside"), "." ] })
String _daNameHint(Object? a0) => todoMessage('settingsAccount.nameHint', [a0]);
String _enNameHint(Object? a0) => todoMessage('settingsAccount.nameHint', [a0]);
String _klNameHint(Object? a0) => todoMessage('settingsAccount.nameHint', [a0]);

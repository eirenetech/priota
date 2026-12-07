// HAND-WRITTEN Dart ports of the function messages in settingsPrivacy.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'settings_privacy.dart';

typedef SettingsPrivacyIntroFn = String Function(Object? a0);

// ---- settingsPrivacy.intro ----
// da (upstream, compiled): (link) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "L\xE6s hvordan vi behandler dine oplysninger i ", link("Thetas privatlivspolitik"), "." ] })
// en (upstream, compiled): (link) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Read how we handle your information in ", link("Theta's privacy policy"), "." ] })
// kl (upstream, compiled): (link) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Paasissutissat ilinnut tunngasut qanoq suliarisarnerivut ", link("Theta-p namminermut paasissutissat pillugit politikkiani"), " atuakkit." ] })
String _daIntro(Object? a0) => todoMessage('settingsPrivacy.intro', [a0]);
String _enIntro(Object? a0) => todoMessage('settingsPrivacy.intro', [a0]);
String _klIntro(Object? a0) => todoMessage('settingsPrivacy.intro', [a0]);

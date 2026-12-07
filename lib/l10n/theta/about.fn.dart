// HAND-WRITTEN Dart ports of the function messages in about.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'about.dart';

typedef AboutLastUpdatedFn = String Function(Object? a0);
typedef AboutQuestionCountFn = String Function(Object? a0);
typedef AboutUpdatedFn = String Function(Object? a0);
typedef AboutHelpBulbFn = String Function(Object? a0);
typedef AboutDayHeadingFn = String Function(Object? a0, Object? a1, Object? a2);
typedef AboutCategoryFn = String Function(Object? a0);
typedef AboutTallyFn = String Function(Object? a0);
typedef AboutShowOlderFn = String Function(Object? a0);
typedef AboutBuiltAtFn = String Function(Object? a0);

// ---- about.lastUpdated ----
// da (upstream, compiled): (when) => `Senest opdateret ${when}`
// en (upstream, compiled): (when) => `Last updated ${when}`
// kl (upstream, compiled): (when) => `Senest opdateret ${when}`
String _daLastUpdated(Object? a0) => todoMessage('about.lastUpdated', [a0]);
String _enLastUpdated(Object? a0) => todoMessage('about.lastUpdated', [a0]);
String _klLastUpdated(Object? a0) => todoMessage('about.lastUpdated', [a0]);

// ---- about.questionCount ----
// da (upstream, compiled): (n) => `${n} sp\xF8rgsm\xE5l`
// en (upstream, compiled): (n) => `${n} ${n === 1 ? "question" : "questions"}`
// kl (upstream, compiled): (n) => `${n} sp\xF8rgsm\xE5l`
String _daQuestionCount(Object? a0) => todoMessage('about.questionCount', [a0]);
String _enQuestionCount(Object? a0) => todoMessage('about.questionCount', [a0]);
String _klQuestionCount(Object? a0) => todoMessage('about.questionCount', [a0]);

// ---- about.updated ----
// da (upstream, compiled): (when) => `opdateret ${when}`
// en (upstream, compiled): (when) => `updated ${when}`
// kl (upstream, compiled): (when) => `opdateret ${when}`
String _daUpdated(Object? a0) => todoMessage('about.updated', [a0]);
String _enUpdated(Object? a0) => todoMessage('about.updated', [a0]);
String _klUpdated(Object? a0) => todoMessage('about.updated', [a0]);

// ---- about.helpBulb ----
// da (upstream, compiled): (bulb) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Er der noget, der ikke virker? Tryk p\xE5 lampen ", bulb, " \xF8verst til h\xF8jre, og skriv, hvad der gik galt. S\xE5 lander det direkte hos holdet, der bygger Theta." ] })
// en (upstream, compiled): (bulb) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Is something not working? Tap the lamp ", bulb, " in the top right and tell us what went wrong. It goes straight to the team building Theta." ] })
// kl (upstream, compiled): (bulb) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Er der noget, der ikke virker? Tryk p\xE5 lampen ", bulb, " \xF8verst til h\xF8jre, og skriv, hvad der gik galt. S\xE5 lander det direkte hos holdet, der bygger Theta." ] })
String _daHelpBulb(Object? a0) => todoMessage('about.helpBulb', [a0]);
String _enHelpBulb(Object? a0) => todoMessage('about.helpBulb', [a0]);
String _klHelpBulb(Object? a0) => todoMessage('about.helpBulb', [a0]);

// ---- about.dayHeading ----
// da (upstream, compiled): (day, month, year) => `${day}. ${month} ${year}`
// en (upstream, compiled): (day, month, year) => `${day} ${month} ${year}`
// kl (upstream, compiled): (day, month, year) => `${day}. ${month} ${year}`
String _daDayHeading(Object? a0, Object? a1, Object? a2) => todoMessage('about.dayHeading', [a0, a1, a2]);
String _enDayHeading(Object? a0, Object? a1, Object? a2) => todoMessage('about.dayHeading', [a0, a1, a2]);
String _klDayHeading(Object? a0, Object? a1, Object? a2) => todoMessage('about.dayHeading', [a0, a1, a2]);

// ---- about.category ----
// da (upstream, compiled): (c) => ({ tilfoejet: "Tilf\xF8jet", aendret: "\xC6ndret", fikset: "Fikset" })[c]
// en (upstream, compiled): (c) => ({ tilfoejet: "Added", aendret: "Changed", fikset: "Fixed" })[c]
// kl (upstream, compiled): (c) => ({ tilfoejet: "Ilanngussat", aendret: "Allanngortitat", fikset: "Aaqqitat" })[c]
String _daCategory(Object? a0) => todoMessage('about.category', [a0]);
String _enCategory(Object? a0) => todoMessage('about.category', [a0]);
String _klCategory(Object? a0) => todoMessage('about.category', [a0]);

// ---- about.tally ----
// da (upstream, compiled): (counts) => (0, import_changelogCategories.tallySentence)(counts)
// en (upstream, compiled): (counts) => { const parts = Object.keys(TALLY_WORD_EN).filter((c) => counts[c] > 0).map((c) => `${counts[c]} ${TALLY_WORD_EN[c]}`); if (parts.length <= 1) return parts[0] ?? ""; return `${parts.slice(0, -1).join(", ")} and ${parts[parts.length - 1]}`; }
// kl (upstream, compiled): (counts) => { const word = { tilfoejet: ["ilanngussaq", "ilanngussat"], aendret: ["allanngortitaq", "allanngortitat"], fikset: ["aaqqitaq", "aaqqitat"] }; const parts = Object.keys(word).filter((c) => counts[c] > 0).map((c) => `${word[c][counts[c] === 1 ? 0 : 1]} ${counts[c]}`); if (parts.length <= 1) return parts[0] ?? ""; return `${parts.slice(0, -1).join(", ")} aamma ${parts[parts.length - 1]}`; }
String _daTally(Object? a0) => todoMessage('about.tally', [a0]);
String _enTally(Object? a0) => todoMessage('about.tally', [a0]);
String _klTally(Object? a0) => todoMessage('about.tally', [a0]);

// ---- about.showOlder ----
// da (upstream, compiled): (days) => `Vis \xE6ldre \xE6ndringer (${days} ${days === 1 ? "dag" : "dage"})`
// en (upstream, compiled): (days) => `Show older changes (${days} ${days === 1 ? "day" : "days"})`
// kl (upstream, compiled): (days) => `Allannguutit pisoqaanerusut takukkit (${days === 1 ? "ulloq 1" : `ullut ${days}`})`
String _daShowOlder(Object? a0) => todoMessage('about.showOlder', [a0]);
String _enShowOlder(Object? a0) => todoMessage('about.showOlder', [a0]);
String _klShowOlder(Object? a0) => todoMessage('about.showOlder', [a0]);

// ---- about.builtAt ----
// da (upstream, compiled): (when) => `Bygget ${when}`
// en (upstream, compiled): (when) => `Built ${when}`
// kl (upstream, compiled): (when) => when === KL_UNKNOWN ? "Ilisimaneqanngitsumik sanaaq" : `${when} sananeqarpoq`
String _daBuiltAt(Object? a0) => todoMessage('about.builtAt', [a0]);
String _enBuiltAt(Object? a0) => todoMessage('about.builtAt', [a0]);
String _klBuiltAt(Object? a0) => todoMessage('about.builtAt', [a0]);

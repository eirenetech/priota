// HAND-WRITTEN Dart ports of the function messages in cModeration.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_moderation.dart';

typedef CModerationReportedByFn = String Function(Object? a0);
typedef CModerationRuleRefFn = String Function(Object? a0, Object? a1);
typedef CModerationReviewedByFn = String Function(Object? a0, Object? a1);
typedef CModerationCopyDeletedFn = String Function(Object? a0);
typedef CModerationCopyEditedFn = String Function(Object? a0);
typedef CModerationPictureDescriptionFn = String Function(Object? a0);
typedef CModerationVideoDescriptionFn = String Function(Object? a0);
typedef CModerationVerdictOnFn = String Function(Object? a0, Object? a1, Object? a2);

// ---- cModeration.reportedBy ----
// da (upstream, compiled): (name) => `Anmeldt af ${name}`
// en (upstream, compiled): (name) => `Reported by ${name}`
// kl (upstream, compiled): (name) => `${klCase(name, "-mit", "-imit")} nalunaarutigineqarpoq`
String _daReportedBy(Object? a0) => todoMessage('cModeration.reportedBy', [a0]);
String _enReportedBy(Object? a0) => todoMessage('cModeration.reportedBy', [a0]);
String _klReportedBy(Object? a0) => todoMessage('cModeration.reportedBy', [a0]);

// ---- cModeration.ruleRef ----
// da (upstream, compiled): (position, title) => `\xB7 regel ${position}: ${title}`
// en (upstream, compiled): (position, title) => `\xB7 rule ${position}: ${title}`
// kl (upstream, compiled): (position, title) => `\xB7 malittarisassaq ${position}: ${title}`
String _daRuleRef(Object? a0, Object? a1) => todoMessage('cModeration.ruleRef', [a0, a1]);
String _enRuleRef(Object? a0, Object? a1) => todoMessage('cModeration.ruleRef', [a0, a1]);
String _klRuleRef(Object? a0, Object? a1) => todoMessage('cModeration.ruleRef', [a0, a1]);

// ---- cModeration.reviewedBy ----
// da (upstream, compiled): (status, name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ status, " af", " ", name ] })
// en (upstream, compiled): (status, name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ status, " by", " ", name ] })
// kl (upstream, compiled): (status, name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ status, " \u2014", " ", name ] })
String _daReviewedBy(Object? a0, Object? a1) => todoMessage('cModeration.reviewedBy', [a0, a1]);
String _enReviewedBy(Object? a0, Object? a1) => todoMessage('cModeration.reviewedBy', [a0, a1]);
String _klReviewedBy(Object? a0, Object? a1) => todoMessage('cModeration.reviewedBy', [a0, a1]);

// ---- cModeration.copyDeleted ----
// da (upstream, compiled): (isComment) => `Forfatteren har slettet ${isComment ? "kommentaren" : "opslaget"}. Du ser en kopi, der blev gemt, da det blev anmeldt.`
// en (upstream, compiled): (isComment) => `The author has deleted the ${isComment ? "comment" : "post"}. You're seeing a copy that was saved when it was reported.`
// kl (upstream, compiled): (isComment) => `Allattup ${isComment ? "oqaaseqaat" : "allagarsiussaq"} peerpaa. Nalunaarutigineqartup assilinera toqqortaq takuat.`
String _daCopyDeleted(Object? a0) => todoMessage('cModeration.copyDeleted', [a0]);
String _enCopyDeleted(Object? a0) => todoMessage('cModeration.copyDeleted', [a0]);
String _klCopyDeleted(Object? a0) => todoMessage('cModeration.copyDeleted', [a0]);

// ---- cModeration.copyEdited ----
// da (upstream, compiled): (isComment) => `Forfatteren har redigeret ${isComment ? "kommentaren" : "opslaget"} efter anmeldelsen. Du ser teksten, som den var, da det blev anmeldt.`
// en (upstream, compiled): (isComment) => `The author edited the ${isComment ? "comment" : "post"} after it was reported. You're seeing the text as it was when it was reported.`
// kl (upstream, compiled): (isComment) => `Allattup ${isComment ? "oqaaseqaat" : "allagarsiussaq"} nalunaarutigineqareersoq aaqqissorpaa. Allagaq nalunaaruteqannginnermi piusoq takuat.`
String _daCopyEdited(Object? a0) => todoMessage('cModeration.copyEdited', [a0]);
String _enCopyEdited(Object? a0) => todoMessage('cModeration.copyEdited', [a0]);
String _klCopyEdited(Object? a0) => todoMessage('cModeration.copyEdited', [a0]);

// ---- cModeration.pictureDescription ----
// da (upstream, compiled): (n) => `Billede ${n} \u2013 beskrivelse:`
// en (upstream, compiled): (n) => `Picture ${n} \u2013 description:`
// kl (upstream, compiled): (n) => `Billede ${n} \u2013 beskrivelse:`
String _daPictureDescription(Object? a0) => todoMessage('cModeration.pictureDescription', [a0]);
String _enPictureDescription(Object? a0) => todoMessage('cModeration.pictureDescription', [a0]);
String _klPictureDescription(Object? a0) => todoMessage('cModeration.pictureDescription', [a0]);

// ---- cModeration.videoDescription ----
// da (upstream, compiled): (n) => `Video ${n} \u2013 beskrivelse:`
// en (upstream, compiled): (n) => `Video ${n} \u2013 description:`
// kl (upstream, compiled): (n) => `Video ${n} \u2013 beskrivelse:`
String _daVideoDescription(Object? a0) => todoMessage('cModeration.videoDescription', [a0]);
String _enVideoDescription(Object? a0) => todoMessage('cModeration.videoDescription', [a0]);
String _klVideoDescription(Object? a0) => todoMessage('cModeration.videoDescription', [a0]);

// ---- cModeration.verdictOn ----
// da (upstream, compiled): (verb, isComment, name) => `${verb} ${isComment ? "kommentaren" : "opslaget"} fra ${name}`
// en (upstream, compiled): (verb, isComment, name) => `${verb} the ${isComment ? "comment" : "post"} from ${name}`
// kl (upstream, compiled): (verb, isComment, name) => `${verb} ${isComment ? "kommentaren" : "opslaget"} fra ${name}`
String _daVerdictOn(Object? a0, Object? a1, Object? a2) => todoMessage('cModeration.verdictOn', [a0, a1, a2]);
String _enVerdictOn(Object? a0, Object? a1, Object? a2) => todoMessage('cModeration.verdictOn', [a0, a1, a2]);
String _klVerdictOn(Object? a0, Object? a1, Object? a2) => todoMessage('cModeration.verdictOn', [a0, a1, a2]);

// HAND-WRITTEN Dart ports of the function messages in decisions.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'decisions.dart';

typedef DecisionsHeadingFn = String Function(Object? a0, Object? a1);
typedef DecisionsInGroupFn = String Function(Object? a0);
typedef DecisionsRuleFn = String Function(Object? a0, Object? a1);
typedef DecisionsModeratorNoteFn = String Function(Object? a0);
typedef DecisionsRephraseFn = String Function(Object? a0);
typedef DecisionsSeeInThreadFn = String Function(Object? a0);
typedef DecisionsGoneFn = String Function(Object? a0, Object? a1);
typedef DecisionsThetaHeadingFn = String Function(Object? a0, Object? a1);
typedef DecisionsThetaReasonFn = String Function(Object? a0);
typedef DecisionsThetaNoteFn = String Function(Object? a0);

// ---- decisions.heading ----
// da (upstream, compiled): (isComment, removal) => { const subject = isComment ? "Din kommentar" : "Dit opslag"; return removal === "hidden" ? `${subject} er skjult` : removal === "deleted" ? `${subject} er slettet` : `${subject} blev fjernet af en moderator`; }
// en (upstream, compiled): (isComment, removal) => { const subject = isComment ? "Your comment" : "Your post"; return removal === "hidden" ? `${subject} has been hidden` : removal === "deleted" ? `${subject} has been deleted` : `${subject} was removed by a moderator`; }
// kl (upstream, compiled): (isComment, removal) => { const subject = isComment ? "Oqaaseqaatit" : "Allagarsiussat"; return removal === "hidden" ? `${subject} isertorneqarpoq` : removal === "deleted" ? `${subject} peerneqarpoq` : `${subject} nakkutilliisumit peerneqarpoq`; }
String _daHeading(Object? a0, Object? a1) => todoMessage('decisions.heading', [a0, a1]);
String _enHeading(Object? a0, Object? a1) => todoMessage('decisions.heading', [a0, a1]);
String _klHeading(Object? a0, Object? a1) => todoMessage('decisions.heading', [a0, a1]);

// ---- decisions.inGroup ----
// da (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "I ", group ] })
// en (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "In ", group ] })
// kl (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Eqimattat: ", group ] })
String _daInGroup(Object? a0) => todoMessage('decisions.inGroup', [a0]);
String _enInGroup(Object? a0) => todoMessage('decisions.inGroup', [a0]);
String _klInGroup(Object? a0) => todoMessage('decisions.inGroup', [a0]);

// ---- decisions.rule ----
// da (upstream, compiled): (position, title) => `Regel ${position} \u2014 ${title}`
// en (upstream, compiled): (position, title) => `Rule ${position} \u2014 ${title}`
// kl (upstream, compiled): (position, title) => `Malittarisassaq ${position} \u2014 ${title}`
String _daRule(Object? a0, Object? a1) => todoMessage('decisions.rule', [a0, a1]);
String _enRule(Object? a0, Object? a1) => todoMessage('decisions.rule', [a0, a1]);
String _klRule(Object? a0, Object? a1) => todoMessage('decisions.rule', [a0, a1]);

// ---- decisions.moderatorNote ----
// da (upstream, compiled): (note) => `Moderatorens bem\xE6rkning: ${note}`
// en (upstream, compiled): (note) => `The moderator's note: ${note}`
// kl (upstream, compiled): (note) => `Nakkutilliisup oqaaseqaataa: ${note}`
String _daModeratorNote(Object? a0) => todoMessage('decisions.moderatorNote', [a0]);
String _enModeratorNote(Object? a0) => todoMessage('decisions.moderatorNote', [a0]);
String _klModeratorNote(Object? a0) => todoMessage('decisions.moderatorNote', [a0]);

// ---- decisions.rephrase ----
// da (upstream, compiled): (isComment) => isComment ? "Hvis du kan omformulere din kommentar, s\xE5 den f\xF8lger gruppens regler, er du velkommen til at skrive den igen." : "Hvis du kan omformulere dit opslag, s\xE5 det f\xF8lger gruppens regler, er du velkommen til at sl\xE5 det op igen."
// en (upstream, compiled): (isComment) => isComment ? "If you can rephrase your comment so it follows the group rules, you're welcome to write it again." : "If you can rephrase your post so it follows the group rules, you're welcome to post it again."
// kl (upstream, compiled): (isComment) => isComment ? "Oqaaseqaatit eqimattap malittarisassaanut naapertuuttumik allanngortissinnaagukkit allaqqiinnassaatit." : "Allagarsiussat eqimattap malittarisassaanut naapertuuttumik allanngortissinnaagukkit allagarsiusseqqiinnassaatit."
String _daRephrase(Object? a0) => todoMessage('decisions.rephrase', [a0]);
String _enRephrase(Object? a0) => todoMessage('decisions.rephrase', [a0]);
String _klRephrase(Object? a0) => todoMessage('decisions.rephrase', [a0]);

// ---- decisions.seeInThread ----
// da (upstream, compiled): (isComment) => `Se ${isComment ? "kommentaren" : "opslaget"} i tr\xE5den`
// en (upstream, compiled): (isComment) => `See the ${isComment ? "comment" : "post"} in the thread`
// kl (upstream, compiled): (isComment) => `${isComment ? "Oqaaseqaat" : "Allagarsiussaq"} inissisimaffiani takuuk`
String _daSeeInThread(Object? a0) => todoMessage('decisions.seeInThread', [a0]);
String _enSeeInThread(Object? a0) => todoMessage('decisions.seeInThread', [a0]);
String _klSeeInThread(Object? a0) => todoMessage('decisions.seeInThread', [a0]);

// ---- decisions.gone ----
// da (upstream, compiled): (isComment, deleted) => `${isComment ? "Kommentaren" : "Opslaget"} ${deleted ? "er slettet og kan ikke l\xE6ngere ses." : "kan ikke l\xE6ngere \xE5bnes."}`
// en (upstream, compiled): (isComment, deleted) => `The ${isComment ? "comment" : "post"} ${deleted ? "has been deleted and can no longer be seen." : "can no longer be opened."}`
// kl (upstream, compiled): (isComment, deleted) => `${isComment ? "Oqaaseqaat" : "Allagarsiussaq"} ${deleted ? "peerneqarpoq takuneqarsinnaajunnaarlunilu." : "ammarneqarsinnaajunnaarpoq."}`
String _daGone(Object? a0, Object? a1) => todoMessage('decisions.gone', [a0, a1]);
String _enGone(Object? a0, Object? a1) => todoMessage('decisions.gone', [a0, a1]);
String _klGone(Object? a0, Object? a1) => todoMessage('decisions.gone', [a0, a1]);

// ---- decisions.thetaHeading ----
// da (upstream, compiled): (isComment, deleted) => `Theta har ${deleted ? "slettet" : "skjult"} ${isComment ? "din kommentar" : "dit opslag"}`
// en (upstream, compiled): (isComment, deleted) => `Theta has ${deleted ? "deleted" : "hidden"} ${isComment ? "your comment" : "your post"}`
// kl (upstream, compiled): (isComment, deleted) => `Theta har ${deleted ? "slettet" : "skjult"} ${isComment ? "din kommentar" : "dit opslag"}`
String _daThetaHeading(Object? a0, Object? a1) => todoMessage('decisions.thetaHeading', [a0, a1]);
String _enThetaHeading(Object? a0, Object? a1) => todoMessage('decisions.thetaHeading', [a0, a1]);
String _klThetaHeading(Object? a0, Object? a1) => todoMessage('decisions.thetaHeading', [a0, a1]);

// ---- decisions.thetaReason ----
// da (upstream, compiled): (category) => `Anmeldt til Theta som ulovligt indhold: ${category}`
// en (upstream, compiled): (category) => `Reported to Theta as illegal content: ${category}`
// kl (upstream, compiled): (category) => `Anmeldt til Theta som ulovligt indhold: ${category}`
String _daThetaReason(Object? a0) => todoMessage('decisions.thetaReason', [a0]);
String _enThetaReason(Object? a0) => todoMessage('decisions.thetaReason', [a0]);
String _klThetaReason(Object? a0) => todoMessage('decisions.thetaReason', [a0]);

// ---- decisions.thetaNote ----
// da (upstream, compiled): (note) => `Note fra Theta: ${note}`
// en (upstream, compiled): (note) => `Note from Theta: ${note}`
// kl (upstream, compiled): (note) => `Note fra Theta: ${note}`
String _daThetaNote(Object? a0) => todoMessage('decisions.thetaNote', [a0]);
String _enThetaNote(Object? a0) => todoMessage('decisions.thetaNote', [a0]);
String _klThetaNote(Object? a0) => todoMessage('decisions.thetaNote', [a0]);

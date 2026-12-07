// HAND-WRITTEN Dart ports of the function messages in dmsBubble.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'dms_bubble.dart';

typedef DmsBubbleSystemLeftFn = String Function(Object? a0);
typedef DmsBubbleSystemRejoinedFn = String Function(Object? a0);
typedef DmsBubbleSystemRemovedFn = String Function(Object? a0);
typedef DmsBubbleSystemRemovedByFn = String Function(Object? a0, Object? a1);
typedef DmsBubbleSystemJoinedViaLinkFn = String Function(Object? a0);
typedef DmsBubbleSystemAddedFn = String Function(Object? a0);
typedef DmsBubbleSystemRenamedFn = String Function(Object? a0, Object? a1);
typedef DmsBubbleSystemNameClearedFn = String Function(Object? a0);
typedef DmsBubbleSystemUpdatedFn = String Function(Object? a0);
typedef DmsBubbleReplyToFn = String Function(Object? a0);
typedef DmsBubbleReportFromFn = String Function(Object? a0);
typedef DmsBubbleActionsForFn = String Function(Object? a0);
typedef DmsBubbleAwaitingVideoFn = String Function(Object? a0);
typedef DmsBubbleSentAtFn = String Function(Object? a0);
typedef DmsBubbleShowMediaFn = String Function(Object? a0, Object? a1);

// ---- dmsBubble.systemLeft ----
// da (upstream, compiled): (name) => `${name} forlod samtalen`
// en (upstream, compiled): (name) => `${name} left the conversation`
// kl (upstream, compiled): (name) => `${name} oqaloqatigiinnermit anivoq`
String _daSystemLeft(Object? a0) => todoMessage('dmsBubble.systemLeft', [a0]);
String _enSystemLeft(Object? a0) => todoMessage('dmsBubble.systemLeft', [a0]);
String _klSystemLeft(Object? a0) => todoMessage('dmsBubble.systemLeft', [a0]);

// ---- dmsBubble.systemRejoined ----
// da (upstream, compiled): (name) => `${name} kom tilbage til samtalen`
// en (upstream, compiled): (name) => `${name} re-entered the conversation`
// kl (upstream, compiled): (name) => `${name} oqaloqatigiinnermut uteqqippoq`
String _daSystemRejoined(Object? a0) => todoMessage('dmsBubble.systemRejoined', [a0]);
String _enSystemRejoined(Object? a0) => todoMessage('dmsBubble.systemRejoined', [a0]);
String _klSystemRejoined(Object? a0) => todoMessage('dmsBubble.systemRejoined', [a0]);

// ---- dmsBubble.systemRemoved ----
// da (upstream, compiled): (name) => `${name} blev fjernet fra samtalen`
// en (upstream, compiled): (name) => `${name} was removed from the conversation`
// kl (upstream, compiled): (name) => `${name} oqaloqatigiinnermit peerneqarpoq`
String _daSystemRemoved(Object? a0) => todoMessage('dmsBubble.systemRemoved', [a0]);
String _enSystemRemoved(Object? a0) => todoMessage('dmsBubble.systemRemoved', [a0]);
String _klSystemRemoved(Object? a0) => todoMessage('dmsBubble.systemRemoved', [a0]);

// ---- dmsBubble.systemRemovedBy ----
// da (upstream, compiled): (name, removed) => `${name} fjernede ${removed} fra samtalen`
// en (upstream, compiled): (name, removed) => `${name} removed ${removed} from the conversation`
// kl (upstream, compiled): (name, removed) => `${name} fjernede ${removed} fra samtalen`
String _daSystemRemovedBy(Object? a0, Object? a1) => todoMessage('dmsBubble.systemRemovedBy', [a0, a1]);
String _enSystemRemovedBy(Object? a0, Object? a1) => todoMessage('dmsBubble.systemRemovedBy', [a0, a1]);
String _klSystemRemovedBy(Object? a0, Object? a1) => todoMessage('dmsBubble.systemRemovedBy', [a0, a1]);

// ---- dmsBubble.systemJoinedViaLink ----
// da (upstream, compiled): (name) => `${name} kom med via invitationslinket`
// en (upstream, compiled): (name) => `${name} joined through the invitation link`
// kl (upstream, compiled): (name) => `${name} kom med via invitationslinket`
String _daSystemJoinedViaLink(Object? a0) => todoMessage('dmsBubble.systemJoinedViaLink', [a0]);
String _enSystemJoinedViaLink(Object? a0) => todoMessage('dmsBubble.systemJoinedViaLink', [a0]);
String _klSystemJoinedViaLink(Object? a0) => todoMessage('dmsBubble.systemJoinedViaLink', [a0]);

// ---- dmsBubble.systemAdded ----
// da (upstream, compiled): (name) => `${name} blev tilf\xF8jet til samtalen`
// en (upstream, compiled): (name) => `${name} was added to the conversation`
// kl (upstream, compiled): (name) => `${name} oqaloqatigiinnermut ilanngunneqarpoq`
String _daSystemAdded(Object? a0) => todoMessage('dmsBubble.systemAdded', [a0]);
String _enSystemAdded(Object? a0) => todoMessage('dmsBubble.systemAdded', [a0]);
String _klSystemAdded(Object? a0) => todoMessage('dmsBubble.systemAdded', [a0]);

// ---- dmsBubble.systemRenamed ----
// da (upstream, compiled): (name, to) => `${name} \xE6ndrede samtalens navn til "${to}"`
// en (upstream, compiled): (name, to) => `${name} renamed the conversation to \u201C${to}\u201D`
// kl (upstream, compiled): (name, to) => `${name} oqaloqatigiinnerup aqqanik allannguivoq: "${to}"`
String _daSystemRenamed(Object? a0, Object? a1) => todoMessage('dmsBubble.systemRenamed', [a0, a1]);
String _enSystemRenamed(Object? a0, Object? a1) => todoMessage('dmsBubble.systemRenamed', [a0, a1]);
String _klSystemRenamed(Object? a0, Object? a1) => todoMessage('dmsBubble.systemRenamed', [a0, a1]);

// ---- dmsBubble.systemNameCleared ----
// da (upstream, compiled): (name) => `${name} fjernede samtalens navn`
// en (upstream, compiled): (name) => `${name} removed the conversation's name`
// kl (upstream, compiled): (name) => `${klCase(name, "-p", "-ip")} oqaloqatigiinnerup aqqa peerpaa`
String _daSystemNameCleared(Object? a0) => todoMessage('dmsBubble.systemNameCleared', [a0]);
String _enSystemNameCleared(Object? a0) => todoMessage('dmsBubble.systemNameCleared', [a0]);
String _klSystemNameCleared(Object? a0) => todoMessage('dmsBubble.systemNameCleared', [a0]);

// ---- dmsBubble.systemUpdated ----
// da (upstream, compiled): (name) => `${name} opdaterede samtalen`
// en (upstream, compiled): (name) => `${name} updated the conversation`
// kl (upstream, compiled): (name) => `${name} oqaloqatigiinnermik nutarterivoq`
String _daSystemUpdated(Object? a0) => todoMessage('dmsBubble.systemUpdated', [a0]);
String _enSystemUpdated(Object? a0) => todoMessage('dmsBubble.systemUpdated', [a0]);
String _klSystemUpdated(Object? a0) => todoMessage('dmsBubble.systemUpdated', [a0]);

// ---- dmsBubble.replyTo ----
// da (upstream, compiled): (author) => `Svar p\xE5 besked fra ${author}`
// en (upstream, compiled): (author) => `Reply to message from ${author}`
// kl (upstream, compiled): (author) => `${author}: Oqariartuut akiguk`
String _daReplyTo(Object? a0) => todoMessage('dmsBubble.replyTo', [a0]);
String _enReplyTo(Object? a0) => todoMessage('dmsBubble.replyTo', [a0]);
String _klReplyTo(Object? a0) => todoMessage('dmsBubble.replyTo', [a0]);

// ---- dmsBubble.reportFrom ----
// da (upstream, compiled): (author) => `Anmeld besked fra ${author}`
// en (upstream, compiled): (author) => `Report message from ${author}`
// kl (upstream, compiled): (author) => `${author}: Oqariartuut nalunaarutigiuk`
String _daReportFrom(Object? a0) => todoMessage('dmsBubble.reportFrom', [a0]);
String _enReportFrom(Object? a0) => todoMessage('dmsBubble.reportFrom', [a0]);
String _klReportFrom(Object? a0) => todoMessage('dmsBubble.reportFrom', [a0]);

// ---- dmsBubble.actionsFor ----
// da (upstream, compiled): (author) => `Handlinger for besked fra ${author}`
// en (upstream, compiled): (author) => `Actions for message from ${author}`
// kl (upstream, compiled): (author) => `${author}: Oqariartuummut iliuutsit`
String _daActionsFor(Object? a0) => todoMessage('dmsBubble.actionsFor', [a0]);
String _enActionsFor(Object? a0) => todoMessage('dmsBubble.actionsFor', [a0]);
String _klActionsFor(Object? a0) => todoMessage('dmsBubble.actionsFor', [a0]);

// ---- dmsBubble.awaitingVideo ----
// da (upstream, compiled): (videos) => videos > 1 ? "Sendes, n\xE5r videoerne er klar" : "Sendes, n\xE5r videoen er klar"
// en (upstream, compiled): (videos) => videos > 1 ? "Sends when the videos are ready" : "Sends when the video is ready"
// kl (upstream, compiled): (videos) => videos > 1 ? "Videot piareerpata nassiunneqassaaq" : "Video piareerpat nassiunneqassaaq"
String _daAwaitingVideo(Object? a0) => todoMessage('dmsBubble.awaitingVideo', [a0]);
String _enAwaitingVideo(Object? a0) => todoMessage('dmsBubble.awaitingVideo', [a0]);
String _klAwaitingVideo(Object? a0) => todoMessage('dmsBubble.awaitingVideo', [a0]);

// ---- dmsBubble.sentAt ----
// da (upstream, compiled): (when) => `Sendt ${when}`
// en (upstream, compiled): (when) => `Sent ${when}`
// kl (upstream, compiled): (when) => `Nassiunneqarpoq ${when}`
String _daSentAt(Object? a0) => todoMessage('dmsBubble.sentAt', [a0]);
String _enSentAt(Object? a0) => todoMessage('dmsBubble.sentAt', [a0]);
String _klSentAt(Object? a0) => todoMessage('dmsBubble.sentAt', [a0]);

// ---- dmsBubble.showMedia ----
// da (upstream, compiled): (n, videos) => videos ? `Vis ${n} billeder og videoer` : n === 1 ? "Vis billede" : `Vis ${n} billeder`
// en (upstream, compiled): (n, videos) => videos ? `Show ${n} pictures and videos` : n === 1 ? "Show picture" : `Show ${n} pictures`
// kl (upstream, compiled): (n, videos) => videos ? `Assit videollu ${n} takutikkit` : n === 1 ? "Asseq takutiguk" : `Assit ${n} takutikkit`
String _daShowMedia(Object? a0, Object? a1) => todoMessage('dmsBubble.showMedia', [a0, a1]);
String _enShowMedia(Object? a0, Object? a1) => todoMessage('dmsBubble.showMedia', [a0, a1]);
String _klShowMedia(Object? a0, Object? a1) => todoMessage('dmsBubble.showMedia', [a0, a1]);

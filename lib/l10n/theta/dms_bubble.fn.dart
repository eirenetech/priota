// HAND-WRITTEN Dart ports of the function messages in dmsBubble.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'dms_bubble.dart';

typedef DmsBubbleSystemLeftFn = String Function(String name);
typedef DmsBubbleSystemRejoinedFn = String Function(String name);
typedef DmsBubbleSystemRemovedFn = String Function(String name);
typedef DmsBubbleSystemRemovedByFn = String Function(
  String name,
  String removed,
);
typedef DmsBubbleSystemJoinedViaLinkFn = String Function(String name);
typedef DmsBubbleSystemAddedFn = String Function(String name);
typedef DmsBubbleSystemRenamedFn = String Function(String name, String to);
typedef DmsBubbleSystemNameClearedFn = String Function(String name);
typedef DmsBubbleSystemUpdatedFn = String Function(String name);
typedef DmsBubbleReplyToFn = String Function(String author);
typedef DmsBubbleReportFromFn = String Function(String author);
typedef DmsBubbleActionsForFn = String Function(String author);
typedef DmsBubbleAwaitingVideoFn = String Function(num videos);
typedef DmsBubbleSentAtFn = String Function(String when);
typedef DmsBubbleShowMediaFn = String Function(num n, bool videos);

// ---- dmsBubble.systemLeft ----
// da (upstream, compiled): (name) => `${name} forlod samtalen`
// en (upstream, compiled): (name) => `${name} left the conversation`
// kl (upstream, compiled): (name) => `${name} oqaloqatigiinnermit anivoq`
String _daSystemLeft(String name) => '$name forlod samtalen';
String _enSystemLeft(String name) => '$name left the conversation';
String _klSystemLeft(String name) => '$name oqaloqatigiinnermit anivoq';

// ---- dmsBubble.systemRejoined ----
// da (upstream, compiled): (name) => `${name} kom tilbage til samtalen`
// en (upstream, compiled): (name) => `${name} re-entered the conversation`
// kl (upstream, compiled): (name) => `${name} oqaloqatigiinnermut uteqqippoq`
String _daSystemRejoined(String name) => '$name kom tilbage til samtalen';
String _enSystemRejoined(String name) => '$name re-entered the conversation';
String _klSystemRejoined(String name) => '$name oqaloqatigiinnermut uteqqippoq';

// ---- dmsBubble.systemRemoved ----
// da (upstream, compiled): (name) => `${name} blev fjernet fra samtalen`
// en (upstream, compiled): (name) => `${name} was removed from the conversation`
// kl (upstream, compiled): (name) => `${name} oqaloqatigiinnermit peerneqarpoq`
String _daSystemRemoved(String name) => '$name blev fjernet fra samtalen';
String _enSystemRemoved(String name) =>
    '$name was removed from the conversation';
String _klSystemRemoved(String name) =>
    '$name oqaloqatigiinnermit peerneqarpoq';

// ---- dmsBubble.systemRemovedBy ----
// da (upstream, compiled): (name, removed) => `${name} fjernede ${removed} fra samtalen`
// en (upstream, compiled): (name, removed) => `${name} removed ${removed} from the conversation`
// kl (upstream, compiled): (name, removed) => `${name} fjernede ${removed} fra samtalen`
String _daSystemRemovedBy(String name, String removed) =>
    '$name fjernede $removed fra samtalen';
String _enSystemRemovedBy(String name, String removed) =>
    '$name removed $removed from the conversation';
String _klSystemRemovedBy(String name, String removed) =>
    '${klCase(name, '-p', '-ip')} $removed oqaloqatigiinnermit peerpaa';

// ---- dmsBubble.systemJoinedViaLink ----
// da (upstream, compiled): (name) => `${name} kom med via invitationslinket`
// en (upstream, compiled): (name) => `${name} joined through the invitation link`
// kl (upstream, compiled): (name) => `${name} kom med via invitationslinket`
String _daSystemJoinedViaLink(String name) =>
    '$name kom med via invitationslinket';
String _enSystemJoinedViaLink(String name) =>
    '$name joined through the invitation link';
String _klSystemJoinedViaLink(String name) =>
    '$name qaaqqusissummut linki atorlugu peqataalerpoq';

// ---- dmsBubble.systemAdded ----
// da (upstream, compiled): (name) => `${name} blev tilf\xF8jet til samtalen`
// en (upstream, compiled): (name) => `${name} was added to the conversation`
// kl (upstream, compiled): (name) => `${name} oqaloqatigiinnermut ilanngunneqarpoq`
String _daSystemAdded(String name) => '$name blev tilføjet til samtalen';
String _enSystemAdded(String name) => '$name was added to the conversation';
String _klSystemAdded(String name) =>
    '$name oqaloqatigiinnermut ilanngunneqarpoq';

// ---- dmsBubble.systemRenamed ----
// da (upstream, compiled): (name, to) => `${name} \xE6ndrede samtalens navn til "${to}"`
// en (upstream, compiled): (name, to) => `${name} renamed the conversation to \u201C${to}\u201D`
// kl (upstream, compiled): (name, to) => `${name} oqaloqatigiinnerup aqqanik allannguivoq: "${to}"`
String _daSystemRenamed(String name, String to) =>
    '$name ændrede samtalens navn til "$to"';
String _enSystemRenamed(String name, String to) =>
    '$name renamed the conversation to “$to”';
String _klSystemRenamed(String name, String to) =>
    '$name oqaloqatigiinnerup aqqanik allannguivoq: "$to"';

// ---- dmsBubble.systemNameCleared ----
// da (upstream, compiled): (name) => `${name} fjernede samtalens navn`
// en (upstream, compiled): (name) => `${name} removed the conversation's name`
// kl (upstream, compiled): (name) => `${klCase(name, "-p", "-ip")} oqaloqatigiinnerup aqqa peerpaa`
String _daSystemNameCleared(String name) => '$name fjernede samtalens navn';
String _enSystemNameCleared(String name) =>
    "$name removed the conversation's name";
String _klSystemNameCleared(String name) =>
    '${klCase(name, '-p', '-ip')} oqaloqatigiinnerup aqqa peerpaa';

// ---- dmsBubble.systemUpdated ----
// da (upstream, compiled): (name) => `${name} opdaterede samtalen`
// en (upstream, compiled): (name) => `${name} updated the conversation`
// kl (upstream, compiled): (name) => `${name} oqaloqatigiinnermik nutarterivoq`
String _daSystemUpdated(String name) => '$name opdaterede samtalen';
String _enSystemUpdated(String name) => '$name updated the conversation';
String _klSystemUpdated(String name) =>
    '$name oqaloqatigiinnermik nutarterivoq';

// ---- dmsBubble.replyTo ----
// da (upstream, compiled): (author) => `Svar p\xE5 besked fra ${author}`
// en (upstream, compiled): (author) => `Reply to message from ${author}`
// kl (upstream, compiled): (author) => `${author}: Oqariartuut akiguk`
String _daReplyTo(String author) => 'Svar på besked fra $author';
String _enReplyTo(String author) => 'Reply to message from $author';
String _klReplyTo(String author) => '$author: Oqariartuut akiguk';

// ---- dmsBubble.reportFrom ----
// da (upstream, compiled): (author) => `Anmeld besked fra ${author}`
// en (upstream, compiled): (author) => `Report message from ${author}`
// kl (upstream, compiled): (author) => `${author}: Oqariartuut nalunaarutigiuk`
String _daReportFrom(String author) => 'Anmeld besked fra $author';
String _enReportFrom(String author) => 'Report message from $author';
String _klReportFrom(String author) => '$author: Oqariartuut nalunaarutigiuk';

// ---- dmsBubble.actionsFor ----
// da (upstream, compiled): (author) => `Handlinger for besked fra ${author}`
// en (upstream, compiled): (author) => `Actions for message from ${author}`
// kl (upstream, compiled): (author) => `${author}: Oqariartuummut iliuutsit`
String _daActionsFor(String author) => 'Handlinger for besked fra $author';
String _enActionsFor(String author) => 'Actions for message from $author';
String _klActionsFor(String author) => '$author: Oqariartuummut iliuutsit';

// ---- dmsBubble.awaitingVideo ----
// da (upstream, compiled): (videos) => videos > 1 ? "Sendes, n\xE5r videoerne er klar" : "Sendes, n\xE5r videoen er klar"
// en (upstream, compiled): (videos) => videos > 1 ? "Sends when the videos are ready" : "Sends when the video is ready"
// kl (upstream, compiled): (videos) => videos > 1 ? "Videot piareerpata nassiunneqassaaq" : "Video piareerpat nassiunneqassaaq"
String _daAwaitingVideo(num videos) => videos > 1
    ? 'Sendes, når videoerne er klar'
    : 'Sendes, når videoen er klar';
String _enAwaitingVideo(num videos) => videos > 1
    ? 'Sends when the videos are ready'
    : 'Sends when the video is ready';
String _klAwaitingVideo(num videos) => videos > 1
    ? 'Videot piareerpata nassiunneqassaaq'
    : 'Video piareerpat nassiunneqassaaq';

// ---- dmsBubble.sentAt ----
// da (upstream, compiled): (when) => `Sendt ${when}`
// en (upstream, compiled): (when) => `Sent ${when}`
// kl (upstream, compiled): (when) => `Nassiunneqarpoq ${when}`
String _daSentAt(String when) => 'Sendt $when';
String _enSentAt(String when) => 'Sent $when';
String _klSentAt(String when) => 'Nassiunneqarpoq $when';

// ---- dmsBubble.showMedia ----
// da (upstream, compiled): (n, videos) => videos ? `Vis ${n} billeder og videoer` : n === 1 ? "Vis billede" : `Vis ${n} billeder`
// en (upstream, compiled): (n, videos) => videos ? `Show ${n} pictures and videos` : n === 1 ? "Show picture" : `Show ${n} pictures`
// kl (upstream, compiled): (n, videos) => videos ? `Assit videollu ${n} takutikkit` : n === 1 ? "Asseq takutiguk" : `Assit ${n} takutikkit`
String _daShowMedia(num n, bool videos) => videos
    ? 'Vis $n billeder og videoer'
    : (n == 1 ? 'Vis billede' : 'Vis $n billeder');
String _enShowMedia(num n, bool videos) => videos
    ? 'Show $n pictures and videos'
    : (n == 1 ? 'Show picture' : 'Show $n pictures');
String _klShowMedia(num n, bool videos) => videos
    ? 'Assit videollu $n takutikkit'
    : (n == 1 ? 'Asseq takutiguk' : 'Assit $n takutikkit');

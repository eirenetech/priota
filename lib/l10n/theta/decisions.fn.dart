// HAND-WRITTEN Dart ports of the function messages in decisions.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'decisions.dart';

/// [removal] is `hidden`, `deleted` or null (upstream `Removal`).
typedef DecisionsHeadingFn = String Function(bool isComment, String? removal);
typedef DecisionsInGroupFn = RichMsg Function(RichSpan group);
typedef DecisionsRuleFn = String Function(num position, String title);
typedef DecisionsModeratorNoteFn = String Function(String note);
typedef DecisionsRephraseFn = String Function(bool isComment);
typedef DecisionsSeeInThreadFn = String Function(bool isComment);
typedef DecisionsGoneFn = String Function(bool isComment, bool deleted);
typedef DecisionsThetaHeadingFn = String Function(bool isComment, bool deleted);
typedef DecisionsThetaReasonFn = String Function(String category);
typedef DecisionsThetaNoteFn = String Function(String note);

// ---- decisions.heading ----
String _daHeading(bool isComment, String? removal) {
  final subject = isComment ? 'Din kommentar' : 'Dit opslag';
  return removal == 'hidden'
      ? '$subject er skjult'
      : removal == 'deleted'
      ? '$subject er slettet'
      : '$subject blev fjernet af en moderator';
}

String _enHeading(bool isComment, String? removal) {
  final subject = isComment ? 'Your comment' : 'Your post';
  return removal == 'hidden'
      ? '$subject has been hidden'
      : removal == 'deleted'
      ? '$subject has been deleted'
      : '$subject was removed by a moderator';
}

String _klHeading(bool isComment, String? removal) {
  final subject = isComment ? 'Oqaaseqaatit' : 'Allagarsiussat';
  return removal == 'hidden'
      ? '$subject isertorneqarpoq'
      : removal == 'deleted'
      ? '$subject peerneqarpoq'
      : '$subject nakkutilliisumit peerneqarpoq';
}

// ---- decisions.inGroup ----
RichMsg _daInGroup(RichSpan group) =>
    RichMsg([const RichSpan.text('I '), group]);
RichMsg _enInGroup(RichSpan group) =>
    RichMsg([const RichSpan.text('In '), group]);
RichMsg _klInGroup(RichSpan group) =>
    RichMsg([const RichSpan.text('Eqimattat: '), group]);

// ---- decisions.rule ----
String _daRule(num position, String title) => 'Regel $position — $title';
String _enRule(num position, String title) => 'Rule $position — $title';
String _klRule(num position, String title) =>
    'Malittarisassaq $position — $title';

// ---- decisions.moderatorNote ----
String _daModeratorNote(String note) => 'Moderatorens bemærkning: $note';
String _enModeratorNote(String note) => "The moderator's note: $note";
String _klModeratorNote(String note) => 'Nakkutilliisup oqaaseqaataa: $note';

// ---- decisions.rephrase ----
String _daRephrase(bool isComment) => isComment
    ? 'Hvis du kan omformulere din kommentar, så den følger gruppens regler, er du velkommen til at skrive den igen.'
    : 'Hvis du kan omformulere dit opslag, så det følger gruppens regler, er du velkommen til at slå det op igen.';
String _enRephrase(bool isComment) => isComment
    ? "If you can rephrase your comment so it follows the group rules, you're welcome to write it again."
    : "If you can rephrase your post so it follows the group rules, you're welcome to post it again.";
String _klRephrase(bool isComment) => isComment
    ? 'Oqaaseqaatit eqimattap malittarisassaanut naapertuuttumik allanngortissinnaagukkit allaqqiinnassaatit.'
    : 'Allagarsiussat eqimattap malittarisassaanut naapertuuttumik allanngortissinnaagukkit allagarsiusseqqiinnassaatit.';

// ---- decisions.seeInThread ----
String _daSeeInThread(bool isComment) =>
    'Se ${isComment ? 'kommentaren' : 'opslaget'} i tråden';
String _enSeeInThread(bool isComment) =>
    'See the ${isComment ? 'comment' : 'post'} in the thread';
String _klSeeInThread(bool isComment) =>
    '${isComment ? 'Oqaaseqaat' : 'Allagarsiussaq'} inissisimaffiani takuuk';

// ---- decisions.gone ----
String _daGone(bool isComment, bool deleted) =>
    '${isComment ? 'Kommentaren' : 'Opslaget'} ${deleted ? 'er slettet og kan ikke længere ses.' : 'kan ikke længere åbnes.'}';
String _enGone(bool isComment, bool deleted) =>
    'The ${isComment ? 'comment' : 'post'} ${deleted ? 'has been deleted and can no longer be seen.' : 'can no longer be opened.'}';
String _klGone(bool isComment, bool deleted) =>
    '${isComment ? 'Oqaaseqaat' : 'Allagarsiussaq'} ${deleted ? 'peerneqarpoq takuneqarsinnaajunnaarlunilu.' : 'ammarneqarsinnaajunnaarpoq.'}';

// ---- decisions.thetaHeading ----
String _daThetaHeading(bool isComment, bool deleted) =>
    'Theta har ${deleted ? 'slettet' : 'skjult'} ${isComment ? 'din kommentar' : 'dit opslag'}';
String _enThetaHeading(bool isComment, bool deleted) =>
    'Theta has ${deleted ? 'deleted' : 'hidden'} ${isComment ? 'your comment' : 'your post'}';
String _klThetaHeading(bool isComment, bool deleted) =>
    _enThetaHeading(isComment, deleted);

// ---- decisions.thetaReason ----
String _daThetaReason(String category) =>
    'Anmeldt til Theta som ulovligt indhold: $category';
String _enThetaReason(String category) =>
    'Reported to Theta as illegal content: $category';
String _klThetaReason(String category) => _enThetaReason(category);

// ---- decisions.thetaNote ----
String _daThetaNote(String note) => 'Note fra Theta: $note';
String _enThetaNote(String note) => 'Note from Theta: $note';
String _klThetaNote(String note) => _enThetaNote(note);

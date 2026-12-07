// HAND-WRITTEN Dart ports of the function messages in cModeration.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_moderation.dart';

typedef CModerationReportedByFn = String Function(String name);
typedef CModerationRuleRefFn = String Function(num position, String title);
typedef CModerationReviewedByFn = RichMsg Function(
  String status,
  RichSpan name,
);
typedef CModerationCopyDeletedFn = String Function(bool isComment);
typedef CModerationCopyEditedFn = String Function(bool isComment);
typedef CModerationPictureDescriptionFn = String Function(num n);
typedef CModerationVideoDescriptionFn = String Function(num n);
typedef CModerationVerdictOnFn = String Function(
  String verb,
  bool isComment,
  String name,
);

// ---- cModeration.reportedBy ----
String _daReportedBy(String name) => 'Anmeldt af $name';
String _enReportedBy(String name) => 'Reported by $name';
String _klReportedBy(String name) =>
    '${klCase(name, '-mit', '-imit')} nalunaarutigineqarpoq';

// ---- cModeration.ruleRef ----
String _daRuleRef(num position, String title) => '· regel $position: $title';
String _enRuleRef(num position, String title) => '· rule $position: $title';
String _klRuleRef(num position, String title) =>
    '· malittarisassaq $position: $title';

// ---- cModeration.reviewedBy ----
RichMsg _daReviewedBy(String status, RichSpan name) =>
    RichMsg([RichSpan.text('$status af '), name]);
RichMsg _enReviewedBy(String status, RichSpan name) =>
    RichMsg([RichSpan.text('$status by '), name]);
RichMsg _klReviewedBy(String status, RichSpan name) =>
    RichMsg([RichSpan.text('$status — '), name]);

// ---- cModeration.copyDeleted ----
String _daCopyDeleted(bool isComment) =>
    'Forfatteren har slettet ${isComment ? 'kommentaren' : 'opslaget'}. Du ser en kopi, der blev gemt, da det blev anmeldt.';
String _enCopyDeleted(bool isComment) =>
    "The author has deleted the ${isComment ? 'comment' : 'post'}. You're seeing a copy that was saved when it was reported.";
String _klCopyDeleted(bool isComment) =>
    'Allattup ${isComment ? 'oqaaseqaat' : 'allagarsiussaq'} peerpaa. Nalunaarutigineqartup assilinera toqqortaq takuat.';

// ---- cModeration.copyEdited ----
String _daCopyEdited(bool isComment) =>
    'Forfatteren har redigeret ${isComment ? 'kommentaren' : 'opslaget'} efter anmeldelsen. Du ser teksten, som den var, da det blev anmeldt.';
String _enCopyEdited(bool isComment) =>
    "The author edited the ${isComment ? 'comment' : 'post'} after it was reported. You're seeing the text as it was when it was reported.";
String _klCopyEdited(bool isComment) =>
    'Allattup ${isComment ? 'oqaaseqaat' : 'allagarsiussaq'} nalunaarutigineqareersoq aaqqissorpaa. Allagaq nalunaaruteqannginnermi piusoq takuat.';

// ---- cModeration.pictureDescription ----
String _daPictureDescription(num n) => 'Billede $n – beskrivelse:';
String _enPictureDescription(num n) => 'Picture $n – description:';
String _klPictureDescription(num n) => 'Asseq $n – nassuiaaneq:';

// ---- cModeration.videoDescription ----
String _daVideoDescription(num n) => 'Video $n – beskrivelse:';
String _enVideoDescription(num n) => 'Video $n – description:';
String _klVideoDescription(num n) => 'Video $n – nassuiaaneq:';

// ---- cModeration.verdictOn ----
String _daVerdictOn(String verb, bool isComment, String name) =>
    '$verb ${isComment ? 'kommentaren' : 'opslaget'} fra $name';
String _enVerdictOn(String verb, bool isComment, String name) =>
    '$verb the ${isComment ? 'comment' : 'post'} from $name';
String _klVerdictOn(String verb, bool isComment, String name) => '$verb: $name';

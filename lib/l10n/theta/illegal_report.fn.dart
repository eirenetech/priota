// HAND-WRITTEN Dart ports of the function messages in illegalReport.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'illegal_report.dart';

typedef IllegalReportCategoryFn = String Function(String category);
typedef IllegalReportReportedPostFn = String Function(
  String reporter,
  String group,
);
typedef IllegalReportReportedCommentFn = String Function(
  String reporter,
  String group,
);
typedef IllegalReportIllegalLabelFn = String Function(String category);

// ---- illegalReport.category ----
// da (upstream, compiled): (category) => CATEGORY_DA[category]
// en (upstream, compiled): (category) => CATEGORY_EN[category]
// kl (upstream, compiled): (category) => ({ threats: "Sioorasaarineq iml. nakuuserneq", hate_speech: "Uumissuilluni oqalunneq", child_sexual_material: "Meeqqanik kinguaassiutitigut kannguttaatsuliornermut tunngasut", intimate_images: "Akuerineqarnani assinik qaninngoornermut tunngasunik siammarterineq", fraud: "Peqquserlunneq", other: "Inerteqqutaasut allat" })[category]
String _daCategory(String category) => _categoryDa[category] ?? category;
String _enCategory(String category) => _categoryEn[category] ?? category;
String _klCategory(String category) => _categoryKl[category] ?? category;

// ---- illegalReport.reportedPost ----
// da (upstream, compiled): (reporter, group) => `${reporter} anmeldte et opslag i ${group}`
// en (upstream, compiled): (reporter, group) => `${reporter} reported a post in ${group}`
// kl (upstream, compiled): (reporter, group) => `${reporter}: allagarsiussaq nalunaarutigaa (${group})`
String _daReportedPost(String reporter, String group) =>
    '$reporter anmeldte et opslag i $group';
String _enReportedPost(String reporter, String group) =>
    '$reporter reported a post in $group';
String _klReportedPost(String reporter, String group) =>
    '$reporter: allagarsiussaq nalunaarutigaa ($group)';

// ---- illegalReport.reportedComment ----
// da (upstream, compiled): (reporter, group) => `${reporter} anmeldte en kommentar i ${group}`
// en (upstream, compiled): (reporter, group) => `${reporter} reported a comment in ${group}`
// kl (upstream, compiled): (reporter, group) => `${reporter}: oqaaseqaat nalunaarutigaa (${group})`
String _daReportedComment(String reporter, String group) =>
    '$reporter anmeldte en kommentar i $group';
String _enReportedComment(String reporter, String group) =>
    '$reporter reported a comment in $group';
String _klReportedComment(String reporter, String group) =>
    '$reporter: oqaaseqaat nalunaarutigaa ($group)';

// ---- illegalReport.illegalLabel ----
// da (upstream, compiled): (category) => `Ulovligt indhold: ${category}`
// en (upstream, compiled): (category) => `Illegal content: ${category}`
// kl (upstream, compiled): (category) => `Imarisaq inatsisinik unioqqutitsisoq: ${category}`
String _daIllegalLabel(String category) => 'Ulovligt indhold: $category';
String _enIllegalLabel(String category) => 'Illegal content: $category';
String _klIllegalLabel(String category) =>
    'Imarisaq inatsisinik unioqqutitsisoq: $category';

// `IllegalContentCategory` (lib/api/contentReports): the six categories.
const _categoryDa = {
  'threats': 'Trusler eller vold',
  'hate_speech': 'Hadtale',
  'child_sexual_material': 'Seksuelt materiale med børn',
  'intimate_images': 'Deling af intime billeder uden samtykke',
  'fraud': 'Svindel',
  'other': 'Andet ulovligt',
};
const _categoryEn = {
  'threats': 'Threats or violence',
  'hate_speech': 'Hate speech',
  'child_sexual_material': 'Sexual material involving children',
  'intimate_images': 'Sharing intimate images without consent',
  'fraud': 'Fraud',
  'other': 'Other illegal content',
};
const _categoryKl = {
  'threats': 'Sioorasaarineq iml. nakuuserneq',
  'hate_speech': 'Uumissuilluni oqalunneq',
  'child_sexual_material':
      'Meeqqanik kinguaassiutitigut kannguttaatsuliornermut tunngasut',
  'intimate_images':
      'Akuerineqarnani assinik qaninngoornermut tunngasunik siammarterineq',
  'fraud': 'Peqquserlunneq',
  'other': 'Inerteqqutaasut allat',
};

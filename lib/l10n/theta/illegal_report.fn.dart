// HAND-WRITTEN Dart ports of the function messages in illegalReport.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'illegal_report.dart';

typedef IllegalReportCategoryFn = String Function(Object? a0);
typedef IllegalReportReportedPostFn = String Function(Object? a0, Object? a1);
typedef IllegalReportReportedCommentFn = String Function(Object? a0, Object? a1);
typedef IllegalReportIllegalLabelFn = String Function(Object? a0);

// ---- illegalReport.category ----
// da (upstream, compiled): (category) => CATEGORY_DA[category]
// en (upstream, compiled): (category) => CATEGORY_EN[category]
// kl (upstream, compiled): (category) => ({ threats: "Sioorasaarineq iml. nakuuserneq", hate_speech: "Uumissuilluni oqalunneq", child_sexual_material: "Meeqqanik kinguaassiutitigut kannguttaatsuliornermut tunngasut", intimate_images: "Akuerineqarnani assinik qaninngoornermut tunngasunik siammarterineq", fraud: "Peqquserlunneq", other: "Inerteqqutaasut allat" })[category]
String _daCategory(Object? a0) => todoMessage('illegalReport.category', [a0]);
String _enCategory(Object? a0) => todoMessage('illegalReport.category', [a0]);
String _klCategory(Object? a0) => todoMessage('illegalReport.category', [a0]);

// ---- illegalReport.reportedPost ----
// da (upstream, compiled): (reporter, group) => `${reporter} anmeldte et opslag i ${group}`
// en (upstream, compiled): (reporter, group) => `${reporter} reported a post in ${group}`
// kl (upstream, compiled): (reporter, group) => `${reporter}: allagarsiussaq nalunaarutigaa (${group})`
String _daReportedPost(Object? a0, Object? a1) => todoMessage('illegalReport.reportedPost', [a0, a1]);
String _enReportedPost(Object? a0, Object? a1) => todoMessage('illegalReport.reportedPost', [a0, a1]);
String _klReportedPost(Object? a0, Object? a1) => todoMessage('illegalReport.reportedPost', [a0, a1]);

// ---- illegalReport.reportedComment ----
// da (upstream, compiled): (reporter, group) => `${reporter} anmeldte en kommentar i ${group}`
// en (upstream, compiled): (reporter, group) => `${reporter} reported a comment in ${group}`
// kl (upstream, compiled): (reporter, group) => `${reporter}: oqaaseqaat nalunaarutigaa (${group})`
String _daReportedComment(Object? a0, Object? a1) => todoMessage('illegalReport.reportedComment', [a0, a1]);
String _enReportedComment(Object? a0, Object? a1) => todoMessage('illegalReport.reportedComment', [a0, a1]);
String _klReportedComment(Object? a0, Object? a1) => todoMessage('illegalReport.reportedComment', [a0, a1]);

// ---- illegalReport.illegalLabel ----
// da (upstream, compiled): (category) => `Ulovligt indhold: ${category}`
// en (upstream, compiled): (category) => `Illegal content: ${category}`
// kl (upstream, compiled): (category) => `Imarisaq inatsisinik unioqqutitsisoq: ${category}`
String _daIllegalLabel(Object? a0) => todoMessage('illegalReport.illegalLabel', [a0]);
String _enIllegalLabel(Object? a0) => todoMessage('illegalReport.illegalLabel', [a0]);
String _klIllegalLabel(Object? a0) => todoMessage('illegalReport.illegalLabel', [a0]);

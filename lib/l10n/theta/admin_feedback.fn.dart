// HAND-WRITTEN Dart ports of the function messages in adminFeedback.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'admin_feedback.dart';

typedef AdminFeedbackSyncResultFn = String Function(Object? a0, Object? a1, Object? a2);
typedef AdminFeedbackSummaryVoiceFn = String Function(Object? a0);
typedef AdminFeedbackSummaryImagesFn = String Function(Object? a0, Object? a1);
typedef AdminFeedbackImagesFn = String Function(Object? a0);
typedef AdminFeedbackImageAltFn = String Function(Object? a0);
typedef AdminFeedbackMarkSolvedForFn = String Function(Object? a0);
typedef AdminFeedbackIgnoreForFn = String Function(Object? a0);
typedef AdminFeedbackReopenForFn = String Function(Object? a0);
typedef AdminFeedbackEmailToFn = String Function(Object? a0);
typedef AdminFeedbackReplySentFn = String Function(Object? a0, Object? a1, Object? a2);
typedef AdminFeedbackReplyToFn = String Function(Object? a0, Object? a1);
typedef AdminFeedbackFixedBannerFn = String Function(Object? a0);
typedef AdminFeedbackRepliesHeadingFn = String Function(Object? a0);

// ---- adminFeedback.syncResult ----
// da (upstream, compiled): (checked, moved, skipped) => `Tjekkede ${checked} sag${checked === 1 ? "" : "er"} i Linear` + (moved > 0 ? ` \u2014 opdaterede ${moved}.` : " \u2014 ingen \xE6ndringer.") + (skipped > 0 ? ` ${skipped} sag${skipped === 1 ? "" : "er"} kunne ikke l\xE6ses og blev sprunget over.` : "")
// en (upstream, compiled): (checked, moved, skipped) => `Checked ${checked} ${plural(checked, "item", "items")} in Linear` + (moved > 0 ? ` \u2014 updated ${moved}.` : " \u2014 no changes.") + (skipped > 0 ? ` ${skipped} ${plural(skipped, "item", "items")} couldn't be read and ${plural(skipped, "was", "were")} skipped.` : "")
// kl (upstream, compiled): (checked, moved, skipped) => (checked === 1 ? "Linear-imi suliassaq 1 misissorneqarpoq" : `Linear-imi suliassat ${checked} misissorneqarput`) + (moved > 0 ? ` \u2014 ${moved} nutarterneqarput.` : " \u2014 allannguuteqanngilaq.") + (skipped > 0 ? skipped === 1 ? " Suliassaq 1 atuarneqarsinnaanngimmat qaangerneqarpoq." : ` Suliassat ${skipped} atuarneqarsinnaanngimmata qaangerneqarput.` : "")
String _daSyncResult(Object? a0, Object? a1, Object? a2) => todoMessage('adminFeedback.syncResult', [a0, a1, a2]);
String _enSyncResult(Object? a0, Object? a1, Object? a2) => todoMessage('adminFeedback.syncResult', [a0, a1, a2]);
String _klSyncResult(Object? a0, Object? a1, Object? a2) => todoMessage('adminFeedback.syncResult', [a0, a1, a2]);

// ---- adminFeedback.summaryVoice ----
// da (upstream, compiled): (who) => `${who}: stemmebesked`
// en (upstream, compiled): (who) => `${who}: voice message`
// kl (upstream, compiled): (who) => `${who}: nipikkut oqariartuut`
String _daSummaryVoice(Object? a0) => todoMessage('adminFeedback.summaryVoice', [a0]);
String _enSummaryVoice(Object? a0) => todoMessage('adminFeedback.summaryVoice', [a0]);
String _klSummaryVoice(Object? a0) => todoMessage('adminFeedback.summaryVoice', [a0]);

// ---- adminFeedback.summaryImages ----
// da (upstream, compiled): (who, n) => `${who}: ${n} ${n === 1 ? "billede" : "billeder"}`
// en (upstream, compiled): (who, n) => `${who}: ${n} ${plural(n, "image", "images")}`
// kl (upstream, compiled): (who, n) => `${who}: ${n === 1 ? "asseq 1" : `assit ${n}`}`
String _daSummaryImages(Object? a0, Object? a1) => todoMessage('adminFeedback.summaryImages', [a0, a1]);
String _enSummaryImages(Object? a0, Object? a1) => todoMessage('adminFeedback.summaryImages', [a0, a1]);
String _klSummaryImages(Object? a0, Object? a1) => todoMessage('adminFeedback.summaryImages', [a0, a1]);

// ---- adminFeedback.images ----
// da (upstream, compiled): (n) => n === 1 ? "Billede" : "Billeder"
// en (upstream, compiled): (n) => plural(n, "Image", "Images")
// kl (upstream, compiled): (n) => n === 1 ? "Asseq" : "Assit"
String _daImages(Object? a0) => todoMessage('adminFeedback.images', [a0]);
String _enImages(Object? a0) => todoMessage('adminFeedback.images', [a0]);
String _klImages(Object? a0) => todoMessage('adminFeedback.images', [a0]);

// ---- adminFeedback.imageAlt ----
// da (upstream, compiled): (i) => `Billede ${i}`
// en (upstream, compiled): (i) => `Image ${i}`
// kl (upstream, compiled): (i) => `Asseq ${i}`
String _daImageAlt(Object? a0) => todoMessage('adminFeedback.imageAlt', [a0]);
String _enImageAlt(Object? a0) => todoMessage('adminFeedback.imageAlt', [a0]);
String _klImageAlt(Object? a0) => todoMessage('adminFeedback.imageAlt', [a0]);

// ---- adminFeedback.markSolvedFor ----
// da (upstream, compiled): (name) => `Mark\xE9r ${daGenitive(name)} feedback som l\xF8st`
// en (upstream, compiled): (name) => `Mark ${name}'s feedback as solved`
// kl (upstream, compiled): (name) => `Naammassisutut nalunaaqutseruk: ${name}`
String _daMarkSolvedFor(Object? a0) => todoMessage('adminFeedback.markSolvedFor', [a0]);
String _enMarkSolvedFor(Object? a0) => todoMessage('adminFeedback.markSolvedFor', [a0]);
String _klMarkSolvedFor(Object? a0) => todoMessage('adminFeedback.markSolvedFor', [a0]);

// ---- adminFeedback.ignoreFor ----
// da (upstream, compiled): (name) => `Ignor\xE9r ${daGenitive(name)} feedback`
// en (upstream, compiled): (name) => `Ignore ${name}'s feedback`
// kl (upstream, compiled): (name) => `Qaangeruk: ${name}`
String _daIgnoreFor(Object? a0) => todoMessage('adminFeedback.ignoreFor', [a0]);
String _enIgnoreFor(Object? a0) => todoMessage('adminFeedback.ignoreFor', [a0]);
String _klIgnoreFor(Object? a0) => todoMessage('adminFeedback.ignoreFor', [a0]);

// ---- adminFeedback.reopenFor ----
// da (upstream, compiled): (name) => `Gen\xE5bn ${daGenitive(name)} feedback`
// en (upstream, compiled): (name) => `Reopen ${name}'s feedback`
// kl (upstream, compiled): (name) => `Ammaqqiuk: ${name}`
String _daReopenFor(Object? a0) => todoMessage('adminFeedback.reopenFor', [a0]);
String _enReopenFor(Object? a0) => todoMessage('adminFeedback.reopenFor', [a0]);
String _klReopenFor(Object? a0) => todoMessage('adminFeedback.reopenFor', [a0]);

// ---- adminFeedback.emailTo ----
// da (upstream, compiled): (address) => `Send e-mail til ${address}`
// en (upstream, compiled): (address) => `Send an email to ${address}`
// kl (upstream, compiled): (address) => `E-mail nassiuguk uunga: ${address}`
String _daEmailTo(Object? a0) => todoMessage('adminFeedback.emailTo', [a0]);
String _enEmailTo(Object? a0) => todoMessage('adminFeedback.emailTo', [a0]);
String _klEmailTo(Object? a0) => todoMessage('adminFeedback.emailTo', [a0]);

// ---- adminFeedback.replySent ----
// da (upstream, compiled): (date, by, subject) => `Svar sendt ${date}${by ? ` af ${by}` : ""}${subject ? ` \xB7 ${subject}` : ""}`
// en (upstream, compiled): (date, by, subject) => `Reply sent ${date}${by ? ` by ${by}` : ""}${subject ? ` \xB7 ${subject}` : ""}`
// kl (upstream, compiled): (date, by, subject) => `Akissut nassiunneqarpoq ${date}${by ? ` \u2014 ${by}` : ""}${subject ? ` \xB7 ${subject}` : ""}`
String _daReplySent(Object? a0, Object? a1, Object? a2) => todoMessage('adminFeedback.replySent', [a0, a1, a2]);
String _enReplySent(Object? a0, Object? a1, Object? a2) => todoMessage('adminFeedback.replySent', [a0, a1, a2]);
String _klReplySent(Object? a0, Object? a1, Object? a2) => todoMessage('adminFeedback.replySent', [a0, a1, a2]);

// ---- adminFeedback.replyTo ----
// da (upstream, compiled): (name, address) => `Til ${name} \xB7 ${address ?? "ingen e-mailadresse"}`
// en (upstream, compiled): (name, address) => `To ${name} \xB7 ${address ?? "no email address"}`
// kl (upstream, compiled): (name, address) => `Uunga: ${name} \xB7 ${address ?? "e-mailimik najugaqanngilaq"}`
String _daReplyTo(Object? a0, Object? a1) => todoMessage('adminFeedback.replyTo', [a0, a1]);
String _enReplyTo(Object? a0, Object? a1) => todoMessage('adminFeedback.replyTo', [a0, a1]);
String _klReplyTo(Object? a0, Object? a1) => todoMessage('adminFeedback.replyTo', [a0, a1]);

// ---- adminFeedback.fixedBanner ----
// da (upstream, compiled): (date) => `Rettet i Linear ${date} \u2014 afsenderen har ikke f\xE5et svar endnu.`
// en (upstream, compiled): (date) => `Fixed in Linear ${date} \u2014 the sender hasn't been answered yet.`
// kl (upstream, compiled): (date) => `Fixed in Linear ${date} \u2014 the sender hasn't been answered yet.`
String _daFixedBanner(Object? a0) => todoMessage('adminFeedback.fixedBanner', [a0]);
String _enFixedBanner(Object? a0) => todoMessage('adminFeedback.fixedBanner', [a0]);
String _klFixedBanner(Object? a0) => todoMessage('adminFeedback.fixedBanner', [a0]);

// ---- adminFeedback.repliesHeading ----
// da (upstream, compiled): (n) => n === 1 ? "1 svar" : `${n} svar`
// en (upstream, compiled): (n) => n === 1 ? "1 reply" : `${n} replies`
// kl (upstream, compiled): (n) => n === 1 ? "1 reply" : `${n} replies`
String _daRepliesHeading(Object? a0) => todoMessage('adminFeedback.repliesHeading', [a0]);
String _enRepliesHeading(Object? a0) => todoMessage('adminFeedback.repliesHeading', [a0]);
String _klRepliesHeading(Object? a0) => todoMessage('adminFeedback.repliesHeading', [a0]);

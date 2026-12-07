// HAND-WRITTEN Dart ports of the function messages in adminFeedback.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'admin_feedback.dart';

typedef AdminFeedbackSyncResultFn = String Function(
  num checked,
  num moved,
  num skipped,
);
typedef AdminFeedbackSummaryVoiceFn = String Function(String who);
typedef AdminFeedbackSummaryImagesFn = String Function(String who, num n);
typedef AdminFeedbackImagesFn = String Function(num n);
typedef AdminFeedbackImageAltFn = String Function(num i);
typedef AdminFeedbackMarkSolvedForFn = String Function(String name);
typedef AdminFeedbackIgnoreForFn = String Function(String name);
typedef AdminFeedbackReopenForFn = String Function(String name);
typedef AdminFeedbackEmailToFn = String Function(String address);
typedef AdminFeedbackReplySentFn = String Function(
  String date,
  String? by,
  String? subject,
);
typedef AdminFeedbackReplyToFn = String Function(String name, String? address);
typedef AdminFeedbackFixedBannerFn = String Function(String date);
typedef AdminFeedbackRepliesHeadingFn = String Function(num n);

String _plural(num n, String one, String many) => n == 1 ? one : many;

bool _set(String? s) => s != null && s.isNotEmpty;

// ---- adminFeedback.syncResult ----
String _daSyncResult(num checked, num moved, num skipped) =>
    'Tjekkede $checked sag${checked == 1 ? '' : 'er'} i Linear'
    '${moved > 0 ? ' — opdaterede $moved.' : ' — ingen ændringer.'}'
    '${skipped > 0 ? ' $skipped sag${skipped == 1 ? '' : 'er'} kunne ikke læses og blev sprunget over.' : ''}';
String _enSyncResult(num checked, num moved, num skipped) =>
    'Checked $checked ${_plural(checked, 'item', 'items')} in Linear'
    '${moved > 0 ? ' — updated $moved.' : ' — no changes.'}'
    '${skipped > 0 ? ' $skipped ${_plural(skipped, 'item', 'items')} couldn\'t be read and ${_plural(skipped, 'was', 'were')} skipped.' : ''}';
String _klSyncResult(num checked, num moved, num skipped) =>
    (checked == 1
        ? 'Linear-imi suliassaq 1 misissorneqarpoq'
        : 'Linear-imi suliassat $checked misissorneqarput') +
    (moved > 0 ? ' — $moved nutarterneqarput.' : ' — allannguuteqanngilaq.') +
    (skipped > 0
        ? (skipped == 1
              ? ' Suliassaq 1 atuarneqarsinnaanngimmat qaangerneqarpoq.'
              : ' Suliassat $skipped atuarneqarsinnaanngimmata qaangerneqarput.')
        : '');

// ---- adminFeedback.summaryVoice ----
String _daSummaryVoice(String who) => '$who: stemmebesked';
String _enSummaryVoice(String who) => '$who: voice message';
String _klSummaryVoice(String who) => '$who: nipikkut oqariartuut';

// ---- adminFeedback.summaryImages ----
String _daSummaryImages(String who, num n) =>
    '$who: $n ${n == 1 ? 'billede' : 'billeder'}';
String _enSummaryImages(String who, num n) =>
    '$who: $n ${_plural(n, 'image', 'images')}';
String _klSummaryImages(String who, num n) =>
    '$who: ${n == 1 ? 'asseq 1' : 'assit $n'}';

// ---- adminFeedback.images ----
String _daImages(num n) => n == 1 ? 'Billede' : 'Billeder';
String _enImages(num n) => _plural(n, 'Image', 'Images');
String _klImages(num n) => n == 1 ? 'Asseq' : 'Assit';

// ---- adminFeedback.imageAlt ----
String _daImageAlt(num i) => 'Billede $i';
String _enImageAlt(num i) => 'Image $i';
String _klImageAlt(num i) => 'Asseq $i';

// ---- adminFeedback.markSolvedFor ----
String _daMarkSolvedFor(String name) =>
    'Markér ${daGenitive(name)} feedback som løst';
String _enMarkSolvedFor(String name) => "Mark $name's feedback as solved";
String _klMarkSolvedFor(String name) => 'Naammassisutut nalunaaqutseruk: $name';

// ---- adminFeedback.ignoreFor ----
String _daIgnoreFor(String name) => 'Ignorér ${daGenitive(name)} feedback';
String _enIgnoreFor(String name) => "Ignore $name's feedback";
String _klIgnoreFor(String name) => 'Qaangeruk: $name';

// ---- adminFeedback.reopenFor ----
String _daReopenFor(String name) => 'Genåbn ${daGenitive(name)} feedback';
String _enReopenFor(String name) => "Reopen $name's feedback";
String _klReopenFor(String name) => 'Ammaqqiuk: $name';

// ---- adminFeedback.emailTo ----
String _daEmailTo(String address) => 'Send e-mail til $address';
String _enEmailTo(String address) => 'Send an email to $address';
String _klEmailTo(String address) => 'E-mail nassiuguk uunga: $address';

// ---- adminFeedback.replySent ----
String _daReplySent(String date, String? by, String? subject) =>
    'Svar sendt $date${_set(by) ? ' af $by' : ''}${_set(subject) ? ' · $subject' : ''}';
String _enReplySent(String date, String? by, String? subject) =>
    'Reply sent $date${_set(by) ? ' by $by' : ''}${_set(subject) ? ' · $subject' : ''}';
String _klReplySent(String date, String? by, String? subject) =>
    'Akissut nassiunneqarpoq $date${_set(by) ? ' — $by' : ''}${_set(subject) ? ' · $subject' : ''}';

// ---- adminFeedback.replyTo ----
String _daReplyTo(String name, String? address) =>
    'Til $name · ${address ?? 'ingen e-mailadresse'}';
String _enReplyTo(String name, String? address) =>
    'To $name · ${address ?? 'no email address'}';
String _klReplyTo(String name, String? address) =>
    'Uunga: $name · ${address ?? 'e-mailimik najugaqanngilaq'}';

// ---- adminFeedback.fixedBanner ----
String _daFixedBanner(String date) =>
    'Rettet i Linear $date — afsenderen har ikke fået svar endnu.';
String _enFixedBanner(String date) =>
    "Fixed in Linear $date — the sender hasn't been answered yet.";
String _klFixedBanner(String date) =>
    "Fixed in Linear $date — the sender hasn't been answered yet.";

// ---- adminFeedback.repliesHeading ----
String _daRepliesHeading(num n) => n == 1 ? '1 svar' : '$n svar';
String _enRepliesHeading(num n) => n == 1 ? '1 reply' : '$n replies';
String _klRepliesHeading(num n) => n == 1 ? '1 reply' : '$n replies';

// HAND-WRITTEN Dart ports of the function messages in cDms.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_dms.dart';

typedef CDmsReportedFn = String Function(String reporter, String reported);
typedef CDmsReportedAtFn = RichMsg Function(RichSpan when);
typedef CDmsOnlyTheirMessagesFn = String Function(String name);

/// [when] may be null (upstream: a falsy ReactNode), then it is left out.
typedef CDmsHandledByFn = RichMsg Function(String name, RichSpan? when);
typedef CDmsMarkHandledOfFn = String Function(String name);
typedef CDmsDismissReportOfFn = String Function(String name);
typedef CDmsMarkHandledByFn = String Function(String name);
typedef CDmsDismissReportByFn = String Function(String name);
typedef CDmsUnreadConversationsFn = String Function(num n);

// ---- cDms.reported ----
String _daReported(String reporter, String reported) =>
    '$reporter anmeldte $reported';
String _enReported(String reporter, String reported) =>
    '$reporter reported $reported';
String _klReported(String reporter, String reported) =>
    '${klCase(reporter, '-p', '-ip')} $reported nalunaarutigaa';

// ---- cDms.reportedAt ----
RichMsg _daReportedAt(RichSpan when) =>
    RichMsg([const RichSpan.text('Anmeldt '), when]);
RichMsg _enReportedAt(RichSpan when) =>
    RichMsg([const RichSpan.text('Reported '), when]);
RichMsg _klReportedAt(RichSpan when) =>
    RichMsg([const RichSpan.text('Nalunaarutigineqarpoq '), when]);

// ---- cDms.onlyTheirMessages ----
String _daOnlyTheirMessages(String name) =>
    'Du ser kun de beskeder, $name har sendt. Resten af samtalen er privat.';
String _enOnlyTheirMessages(String name) =>
    'You only see the messages $name sent. The rest of the conversation is private.';
String _klOnlyTheirMessages(String name) =>
    'Oqariartuutit ${klCase(name, '-p', '-ip')} nassiussai kisiisa takuatit. Oqaloqatigiinnerup sinnera allanut matoqqavoq.';

// ---- cDms.handledBy ----
RichMsg _handledBy(String lead, RichSpan? when) => RichMsg([
  RichSpan.text(lead),
  if (when != null) ...[const RichSpan.text(' '), when],
]);
RichMsg _daHandledBy(String name, RichSpan? when) =>
    _handledBy('Behandlet af $name', when);
RichMsg _enHandledBy(String name, RichSpan? when) =>
    _handledBy('Handled by $name', when);
RichMsg _klHandledBy(String name, RichSpan? when) =>
    _handledBy('Sullissisoq: $name', when);

// ---- cDms.markHandledOf ----
String _daMarkHandledOf(String name) =>
    'Markér anmeldelsen af $name som behandlet';
String _enMarkHandledOf(String name) =>
    'Mark the report about $name as handled';
String _klMarkHandledOf(String name) =>
    'Suliarineqareersutut nalunaaqutseruk: ${klCase(name, '-p', '-ip')} nalunaarutigineqarnera';

// ---- cDms.dismissReportOf ----
String _daDismissReportOf(String name) => 'Afvis anmeldelsen af $name';
String _enDismissReportOf(String name) => 'Dismiss the report about $name';
String _klDismissReportOf(String name) =>
    'Nalunaarutiginninneq itigartiguk: ${klCase(name, '-p', '-ip')} nalunaarutigineqarnera';

// ---- cDms.markHandledBy ----
String _daMarkHandledBy(String name) =>
    'Markér ${daGenitive(name)} anmeldelse som behandlet';
String _enMarkHandledBy(String name) => "Mark $name's report as handled";
String _klMarkHandledBy(String name) =>
    'Suliarineqareersutut nalunaaqutseruk: ${klCase(name, '-p', '-ip')} nalunaarutiginninnera';

// ---- cDms.dismissReportBy ----
String _daDismissReportBy(String name) =>
    'Afvis ${daGenitive(name)} anmeldelse';
String _enDismissReportBy(String name) => "Dismiss $name's report";
String _klDismissReportBy(String name) =>
    'Nalunaarutiginninneq itigartiguk: ${klCase(name, '-p', '-ip')} nalunaarutiginninnera';

// ---- cDms.unreadConversations ----
String _daUnreadConversations(num n) => '$n ulæste samtaler';
String _enUnreadConversations(num n) =>
    n == 1 ? '1 unread conversation' : '$n unread conversations';
String _klUnreadConversations(num n) => n == 1
    ? 'Oqaloqatigiinneq 1 atuarneqanngitsoq'
    : 'Oqaloqatigiinnerit $n atuarneqanngitsut';

// HAND-WRITTEN Dart ports of the function messages in verification.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'verification.dart';

typedef VerificationRequiresTitleFn = String Function(String shortName);
typedef VerificationRequiresBodyFn = String Function(String provider);
typedef VerificationVerifiedAsFn = String Function(String shortName);
typedef VerificationAndJoinedFn = String Function(String groups);
typedef VerificationBadgeTitleFn = String Function(String shortName);
typedef VerificationVerifiedOnFn = String Function(String date);
typedef VerificationMemberOfFn = String Function(String groups);
typedef VerificationRemoveConfirmTitleFn = String Function(String provider);

// ---- verification.requiresTitle ----
// da (upstream, compiled): (shortName) => `Denne gruppe kr\xE6ver ${shortName}-medlemskab`
// en (upstream, compiled): (shortName) => `This group requires a ${shortName} membership`
// kl (upstream, compiled): (shortName) => `Eqimattami uani ${shortName}-mi ilaasortaaneq piumasaqaataavoq`
String _daRequiresTitle(String shortName) =>
    'Denne gruppe kræver $shortName-medlemskab';
String _enRequiresTitle(String shortName) =>
    'This group requires a $shortName membership';
String _klRequiresTitle(String shortName) =>
    'Eqimattami uani $shortName-mi ilaasortaaneq piumasaqaataavoq';

// ---- verification.requiresBody ----
// da (upstream, compiled): (provider) => `Bekr\xE6ft dit medlemskab hos ${provider}, s\xE5 bliver du meldt ind med det samme. Er du ikke medlem endnu, kan du melde dig ind undervejs.`
// en (upstream, compiled): (provider) => `Confirm your membership with ${provider} and you are added straight away. Not a member yet? You can join along the way.`
// kl (upstream, compiled): (provider) => `${klCase(provider, "-mi", "-imi")} ilaasortaanerit uppernarsaruk, taava erniinnaq ilanngunneqassaatit. Suli ilaasortaanngikkuit ingerlanerani ilaasortanngorsinnaavutit.`
String _daRequiresBody(String provider) =>
    'Bekræft dit medlemskab hos $provider, så bliver du meldt ind med det samme. Er du ikke medlem endnu, kan du melde dig ind undervejs.';
String _enRequiresBody(String provider) =>
    'Confirm your membership with $provider and you are added straight away. Not a member yet? You can join along the way.';
String _klRequiresBody(String provider) =>
    '${klCase(provider, '-mi', '-imi')} ilaasortaanerit uppernarsaruk, taava erniinnaq ilanngunneqassaatit. Suli ilaasortaanngikkuit ingerlanerani ilaasortanngorsinnaavutit.';

// ---- verification.verifiedAs ----
// da (upstream, compiled): (shortName) => `Du er nu verificeret som ${shortName}-medlem`
// en (upstream, compiled): (shortName) => `You are now verified as a ${shortName} member`
// kl (upstream, compiled): (shortName) => `Maanna ${shortName}-mi ilaasortatut uppernarsarneqarputit`
String _daVerifiedAs(String shortName) =>
    'Du er nu verificeret som $shortName-medlem';
String _enVerifiedAs(String shortName) =>
    'You are now verified as a $shortName member';
String _klVerifiedAs(String shortName) =>
    'Maanna $shortName-mi ilaasortatut uppernarsarneqarputit';

// ---- verification.andJoined ----
// da (upstream, compiled): (groups) => ` og meldt ind i ${groups}`
// en (upstream, compiled): (groups) => ` and have joined ${groups}`
// kl (upstream, compiled): (groups) => ` ${klCase(groups, "-mullu", "-imullu")} ilanngunneqarlutit`
String _daAndJoined(String groups) => ' og meldt ind i $groups';
String _enAndJoined(String groups) => ' and have joined $groups';
String _klAndJoined(String groups) =>
    ' ${klCase(groups, '-mullu', '-imullu')} ilanngunneqarlutit';

// ---- verification.badgeTitle ----
// da (upstream, compiled): (shortName) => `Bekr\xE6ftet af ${shortName}`
// en (upstream, compiled): (shortName) => `Confirmed by ${shortName}`
// kl (upstream, compiled): (shortName) => `${klCase(shortName, "-mit", "-imit")} uppernarsarneqarpoq`
String _daBadgeTitle(String shortName) => 'Bekræftet af $shortName';
String _enBadgeTitle(String shortName) => 'Confirmed by $shortName';
String _klBadgeTitle(String shortName) =>
    '${klCase(shortName, '-mit', '-imit')} uppernarsarneqarpoq';

// ---- verification.verifiedOn ----
// da (upstream, compiled): (date) => `Bekr\xE6ftet ${date}`
// en (upstream, compiled): (date) => `Confirmed ${date}`
// kl (upstream, compiled): (date) => `Uppernarsarneqarpoq ${date}`
String _daVerifiedOn(String date) => 'Bekræftet $date';
String _enVerifiedOn(String date) => 'Confirmed $date';
String _klVerifiedOn(String date) => 'Uppernarsarneqarpoq $date';

// ---- verification.memberOf ----
// da (upstream, compiled): (groups) => `Medlem af ${groups} via medlemskabet`
// en (upstream, compiled): (groups) => `Member of ${groups} through the membership`
// kl (upstream, compiled): (groups) => `Ilaasortaaneq aqqutigalugu ${klCase(groups, "-mi", "-imi")} ilaasortaavutit`
String _daMemberOf(String groups) => 'Medlem af $groups via medlemskabet';
String _enMemberOf(String groups) => 'Member of $groups through the membership';
String _klMemberOf(String groups) =>
    'Ilaasortaaneq aqqutigalugu ${klCase(groups, '-mi', '-imi')} ilaasortaavutit';

// ---- verification.removeConfirmTitle ----
// da (upstream, compiled): (provider) => `Fjern medlemskab af ${provider}?`
// en (upstream, compiled): (provider) => `Remove membership of ${provider}?`
// kl (upstream, compiled): (provider) => `${klCase(provider, "-mi", "-imi")} ilaasortaaneq peerniarpiuk?`
String _daRemoveConfirmTitle(String provider) =>
    'Fjern medlemskab af $provider?';
String _enRemoveConfirmTitle(String provider) =>
    'Remove membership of $provider?';
String _klRemoveConfirmTitle(String provider) =>
    '${klCase(provider, '-mi', '-imi')} ilaasortaaneq peerniarpiuk?';

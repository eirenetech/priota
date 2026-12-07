// HAND-WRITTEN Dart ports of the function messages in verification.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'verification.dart';

typedef VerificationRequiresTitleFn = String Function(Object? a0);
typedef VerificationRequiresBodyFn = String Function(Object? a0);
typedef VerificationVerifiedAsFn = String Function(Object? a0);
typedef VerificationAndJoinedFn = String Function(Object? a0);
typedef VerificationBadgeTitleFn = String Function(Object? a0);
typedef VerificationVerifiedOnFn = String Function(Object? a0);
typedef VerificationMemberOfFn = String Function(Object? a0);
typedef VerificationRemoveConfirmTitleFn = String Function(Object? a0);

// ---- verification.requiresTitle ----
// da (upstream, compiled): (shortName) => `Denne gruppe kr\xE6ver ${shortName}-medlemskab`
// en (upstream, compiled): (shortName) => `This group requires a ${shortName} membership`
// kl (upstream, compiled): (shortName) => `Eqimattami uani ${shortName}-mi ilaasortaaneq piumasaqaataavoq`
String _daRequiresTitle(Object? a0) => todoMessage('verification.requiresTitle', [a0]);
String _enRequiresTitle(Object? a0) => todoMessage('verification.requiresTitle', [a0]);
String _klRequiresTitle(Object? a0) => todoMessage('verification.requiresTitle', [a0]);

// ---- verification.requiresBody ----
// da (upstream, compiled): (provider) => `Bekr\xE6ft dit medlemskab hos ${provider}, s\xE5 bliver du meldt ind med det samme. Er du ikke medlem endnu, kan du melde dig ind undervejs.`
// en (upstream, compiled): (provider) => `Confirm your membership with ${provider} and you are added straight away. Not a member yet? You can join along the way.`
// kl (upstream, compiled): (provider) => `${klCase(provider, "-mi", "-imi")} ilaasortaanerit uppernarsaruk, taava erniinnaq ilanngunneqassaatit. Suli ilaasortaanngikkuit ingerlanerani ilaasortanngorsinnaavutit.`
String _daRequiresBody(Object? a0) => todoMessage('verification.requiresBody', [a0]);
String _enRequiresBody(Object? a0) => todoMessage('verification.requiresBody', [a0]);
String _klRequiresBody(Object? a0) => todoMessage('verification.requiresBody', [a0]);

// ---- verification.verifiedAs ----
// da (upstream, compiled): (shortName) => `Du er nu verificeret som ${shortName}-medlem`
// en (upstream, compiled): (shortName) => `You are now verified as a ${shortName} member`
// kl (upstream, compiled): (shortName) => `Maanna ${shortName}-mi ilaasortatut uppernarsarneqarputit`
String _daVerifiedAs(Object? a0) => todoMessage('verification.verifiedAs', [a0]);
String _enVerifiedAs(Object? a0) => todoMessage('verification.verifiedAs', [a0]);
String _klVerifiedAs(Object? a0) => todoMessage('verification.verifiedAs', [a0]);

// ---- verification.andJoined ----
// da (upstream, compiled): (groups) => ` og meldt ind i ${groups}`
// en (upstream, compiled): (groups) => ` and have joined ${groups}`
// kl (upstream, compiled): (groups) => ` ${klCase(groups, "-mullu", "-imullu")} ilanngunneqarlutit`
String _daAndJoined(Object? a0) => todoMessage('verification.andJoined', [a0]);
String _enAndJoined(Object? a0) => todoMessage('verification.andJoined', [a0]);
String _klAndJoined(Object? a0) => todoMessage('verification.andJoined', [a0]);

// ---- verification.badgeTitle ----
// da (upstream, compiled): (shortName) => `Bekr\xE6ftet af ${shortName}`
// en (upstream, compiled): (shortName) => `Confirmed by ${shortName}`
// kl (upstream, compiled): (shortName) => `${klCase(shortName, "-mit", "-imit")} uppernarsarneqarpoq`
String _daBadgeTitle(Object? a0) => todoMessage('verification.badgeTitle', [a0]);
String _enBadgeTitle(Object? a0) => todoMessage('verification.badgeTitle', [a0]);
String _klBadgeTitle(Object? a0) => todoMessage('verification.badgeTitle', [a0]);

// ---- verification.verifiedOn ----
// da (upstream, compiled): (date) => `Bekr\xE6ftet ${date}`
// en (upstream, compiled): (date) => `Confirmed ${date}`
// kl (upstream, compiled): (date) => `Uppernarsarneqarpoq ${date}`
String _daVerifiedOn(Object? a0) => todoMessage('verification.verifiedOn', [a0]);
String _enVerifiedOn(Object? a0) => todoMessage('verification.verifiedOn', [a0]);
String _klVerifiedOn(Object? a0) => todoMessage('verification.verifiedOn', [a0]);

// ---- verification.memberOf ----
// da (upstream, compiled): (groups) => `Medlem af ${groups} via medlemskabet`
// en (upstream, compiled): (groups) => `Member of ${groups} through the membership`
// kl (upstream, compiled): (groups) => `Ilaasortaaneq aqqutigalugu ${klCase(groups, "-mi", "-imi")} ilaasortaavutit`
String _daMemberOf(Object? a0) => todoMessage('verification.memberOf', [a0]);
String _enMemberOf(Object? a0) => todoMessage('verification.memberOf', [a0]);
String _klMemberOf(Object? a0) => todoMessage('verification.memberOf', [a0]);

// ---- verification.removeConfirmTitle ----
// da (upstream, compiled): (provider) => `Fjern medlemskab af ${provider}?`
// en (upstream, compiled): (provider) => `Remove membership of ${provider}?`
// kl (upstream, compiled): (provider) => `${klCase(provider, "-mi", "-imi")} ilaasortaaneq peerniarpiuk?`
String _daRemoveConfirmTitle(Object? a0) => todoMessage('verification.removeConfirmTitle', [a0]);
String _enRemoveConfirmTitle(Object? a0) => todoMessage('verification.removeConfirmTitle', [a0]);
String _klRemoveConfirmTitle(Object? a0) => todoMessage('verification.removeConfirmTitle', [a0]);

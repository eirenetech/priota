// HAND-WRITTEN Dart ports of the function messages in verificationGate.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'verification_gate.dart';

typedef VerificationGateSheetWhyAnnouncedFn = String Function(Object? a0);
typedef VerificationGateSentOnFn = String Function(Object? a0);
typedef VerificationGateAnnouncedTitleFn = String Function(Object? a0);
typedef VerificationGateAnnouncedBodyFn = String Function(Object? a0);
typedef VerificationGateConfirmedByThetaFn = String Function(Object? a0);
typedef VerificationGateWithdrawJoinFn = String Function(Object? a0);
typedef VerificationGateWithdrawGroupFn = String Function(Object? a0);
typedef VerificationGateSignupKeptFn = String Function(Object? a0);
typedef VerificationGateRecipientReadOnlyFn = String Function(Object? a0);
typedef VerificationGateLaunchBodyFn = String Function(Object? a0);
typedef VerificationGateLaunchCreatedFn = String Function(Object? a0);
typedef VerificationGateLaunchCreatingFn = String Function(Object? a0);

// ---- verificationGate.sheetWhyAnnounced ----
// da (upstream, compiled): (date) => `P\xE5 Theta m\xF8der du rigtige mennesker. Fra den ${date} skal du v\xE6re verificeret for at skrive opslag, kommentere, reagere, blive medlem af grupper og sende beskeder.`
// en (upstream, compiled): (date) => `On Theta you meet real people. From ${date} you need to be verified to post, comment, react, join groups and send messages.`
// kl (upstream, compiled): (date) => `Theta-mi inuit piviusut naapittarpatit. Ulloq ${date} aallarnerfigalugu allagarsiussanik allanniaruit, oqaaseqarniaruit, qisuariarniaruit, eqimattanut ilaasortanngorniaruit oqariartuutinilluunniit nassiussiniaruit uppernarsarneqarsimasariaqarputit.`
String _daSheetWhyAnnounced(Object? a0) => todoMessage('verificationGate.sheetWhyAnnounced', [a0]);
String _enSheetWhyAnnounced(Object? a0) => todoMessage('verificationGate.sheetWhyAnnounced', [a0]);
String _klSheetWhyAnnounced(Object? a0) => todoMessage('verificationGate.sheetWhyAnnounced', [a0]);

// ---- verificationGate.sentOn ----
// da (upstream, compiled): (date) => `Sendt den ${date}`
// en (upstream, compiled): (date) => `Sent ${date}`
// kl (upstream, compiled): (date) => `Nassiunneqarpoq ${date}`
String _daSentOn(Object? a0) => todoMessage('verificationGate.sentOn', [a0]);
String _enSentOn(Object? a0) => todoMessage('verificationGate.sentOn', [a0]);
String _klSentOn(Object? a0) => todoMessage('verificationGate.sentOn', [a0]);

// ---- verificationGate.announcedTitle ----
// da (upstream, compiled): (date) => `Bliv verificeret inden den ${date}`
// en (upstream, compiled): (date) => `Get verified before ${date}`
// kl (upstream, compiled): (date) => `Kinaassutsit ${date} sioqqullugu uppernarsaruk`
String _daAnnouncedTitle(Object? a0) => todoMessage('verificationGate.announcedTitle', [a0]);
String _enAnnouncedTitle(Object? a0) => todoMessage('verificationGate.announcedTitle', [a0]);
String _klAnnouncedTitle(Object? a0) => todoMessage('verificationGate.announcedTitle', [a0]);

// ---- verificationGate.announcedBody ----
// da (upstream, compiled): (date) => `Fra den ${date} skal du v\xE6re verificeret for at skrive opslag, kommentere, reagere, blive medlem af grupper og sende beskeder. Det tager under et minut med MitID.`
// en (upstream, compiled): (date) => `From ${date} you need to be verified to post, comment, react, join groups and send messages. It takes less than a minute with MitID.`
// kl (upstream, compiled): (date) => `Ulloq ${date} aallarnerfigalugu allagarsiussanik allanniaruit, oqaaseqarniaruit, qisuariarniaruit, eqimattanut ilaasortanngorniaruit oqariartuutinilluunniit nassiussiniaruit uppernarsarneqarsimasariaqarputit. MitID atorlugu minutsi ataaseq inorlugu sivisussuseqarpoq.`
String _daAnnouncedBody(Object? a0) => todoMessage('verificationGate.announcedBody', [a0]);
String _enAnnouncedBody(Object? a0) => todoMessage('verificationGate.announcedBody', [a0]);
String _klAnnouncedBody(Object? a0) => todoMessage('verificationGate.announcedBody', [a0]);

// ---- verificationGate.confirmedByTheta ----
// da (upstream, compiled): (date) => `Bekr\xE6ftet af Theta den ${date}`
// en (upstream, compiled): (date) => `Confirmed by Theta on ${date}`
// kl (upstream, compiled): (date) => `Theta-mit uppernarsarneqarpoq ${date}`
String _daConfirmedByTheta(Object? a0) => todoMessage('verificationGate.confirmedByTheta', [a0]);
String _enConfirmedByTheta(Object? a0) => todoMessage('verificationGate.confirmedByTheta', [a0]);
String _klConfirmedByTheta(Object? a0) => todoMessage('verificationGate.confirmedByTheta', [a0]);

// ---- verificationGate.withdrawJoin ----
// da (upstream, compiled): (group) => `Fortryd dit \xF8nske om at blive medlem af ${group}`
// en (upstream, compiled): (group) => `Undo your wish to join ${group}`
// kl (upstream, compiled): (group) => `Peqqissimigit: ${klCase(group, "-mut", "-imut")} ilaasortanngorniarnerit`
String _daWithdrawJoin(Object? a0) => todoMessage('verificationGate.withdrawJoin', [a0]);
String _enWithdrawJoin(Object? a0) => todoMessage('verificationGate.withdrawJoin', [a0]);
String _klWithdrawJoin(Object? a0) => todoMessage('verificationGate.withdrawJoin', [a0]);

// ---- verificationGate.withdrawGroup ----
// da (upstream, compiled): (name) => `Fortryd oprettelsen af ${name}`
// en (upstream, compiled): (name) => `Undo creating ${name}`
// kl (upstream, compiled): (name) => `Peqqissimigit: ${klCase(name, "-mik", "-imik")} pilersitsiniarneq`
String _daWithdrawGroup(Object? a0) => todoMessage('verificationGate.withdrawGroup', [a0]);
String _enWithdrawGroup(Object? a0) => todoMessage('verificationGate.withdrawGroup', [a0]);
String _klWithdrawGroup(Object? a0) => todoMessage('verificationGate.withdrawGroup', [a0]);

// ---- verificationGate.signupKept ----
// da (upstream, compiled): (groups) => `${groups} venter p\xE5 dig. Du bliver medlem, eller din anmodning bliver sendt, s\xE5 snart du er verificeret.`
// en (upstream, compiled): (groups) => `${groups} is waiting for you. You become a member, or your request is sent, as soon as you are verified.`
// kl (upstream, compiled): (groups) => `${klCase(groups, "-p", "-ip")} utaqqivaatit. Uppernarsarneqariaruit ilaasortanngussaatit imaluunniit qinnuteqaatit nassiunneqassaaq.`
String _daSignupKept(Object? a0) => todoMessage('verificationGate.signupKept', [a0]);
String _enSignupKept(Object? a0) => todoMessage('verificationGate.signupKept', [a0]);
String _klSignupKept(Object? a0) => todoMessage('verificationGate.signupKept', [a0]);

// ---- verificationGate.recipientReadOnly ----
// da (upstream, compiled): (name) => `${name} er ikke verificeret endnu og kan f\xF8rst svare, n\xE5r det er sket.`
// en (upstream, compiled): (name) => `${name} isn't verified yet and can't reply until they are.`
// kl (upstream, compiled): (name) => `${name} suli uppernarsarneqanngilaq, uppernarsarneqareeruni aatsaat akisinnaassaaq.`
String _daRecipientReadOnly(Object? a0) => todoMessage('verificationGate.recipientReadOnly', [a0]);
String _enRecipientReadOnly(Object? a0) => todoMessage('verificationGate.recipientReadOnly', [a0]);
String _klRecipientReadOnly(Object? a0) => todoMessage('verificationGate.recipientReadOnly', [a0]);

// ---- verificationGate.launchBody ----
// da (upstream, compiled): (name) => `Vi har gemt ${name}. F\xE6llesskabet bliver oprettet, s\xE5 snart du er verificeret. Det tager under et minut med MitID.`
// en (upstream, compiled): (name) => `We have saved ${name}. The community is created as soon as you're verified. It takes less than a minute with MitID.`
// kl (upstream, compiled): (name) => `${name} toqqorparput. Uppernarsarneqariaruit peqatigiinneq pilersinneqassaaq. MitID atorlugu minutsi ataaseq inorlugu sivisussuseqarpoq.`
String _daLaunchBody(Object? a0) => todoMessage('verificationGate.launchBody', [a0]);
String _enLaunchBody(Object? a0) => todoMessage('verificationGate.launchBody', [a0]);
String _klLaunchBody(Object? a0) => todoMessage('verificationGate.launchBody', [a0]);

// ---- verificationGate.launchCreated ----
// da (upstream, compiled): (name) => `Du er verificeret, og ${name} er oprettet.`
// en (upstream, compiled): (name) => `You're verified, and ${name} has been created.`
// kl (upstream, compiled): (name) => `Uppernarsarneqarputit, aamma ${name} pilersinneqareerpoq.`
String _daLaunchCreated(Object? a0) => todoMessage('verificationGate.launchCreated', [a0]);
String _enLaunchCreated(Object? a0) => todoMessage('verificationGate.launchCreated', [a0]);
String _klLaunchCreated(Object? a0) => todoMessage('verificationGate.launchCreated', [a0]);

// ---- verificationGate.launchCreating ----
// da (upstream, compiled): (name) => `Du er verificeret. ${name} bliver oprettet\u2026`
// en (upstream, compiled): (name) => `You're verified. ${name} is being created\u2026`
// kl (upstream, compiled): (name) => `Uppernarsarneqarputit. ${name} pilersinneqarpoq\u2026`
String _daLaunchCreating(Object? a0) => todoMessage('verificationGate.launchCreating', [a0]);
String _enLaunchCreating(Object? a0) => todoMessage('verificationGate.launchCreating', [a0]);
String _klLaunchCreating(Object? a0) => todoMessage('verificationGate.launchCreating', [a0]);

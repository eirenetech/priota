// HAND-WRITTEN Dart ports of the function messages in verificationGate.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'verification_gate.dart';

typedef VerificationGateSheetWhyAnnouncedFn = String Function(String date);
typedef VerificationGateSentOnFn = String Function(String date);
typedef VerificationGateAnnouncedTitleFn = String Function(String date);
typedef VerificationGateAnnouncedBodyFn = String Function(String date);
typedef VerificationGateConfirmedByThetaFn = String Function(String date);
typedef VerificationGateWithdrawJoinFn = String Function(String group);
typedef VerificationGateWithdrawGroupFn = String Function(String name);
typedef VerificationGateSignupKeptFn = String Function(String groups);
typedef VerificationGateRecipientReadOnlyFn = String Function(String name);
typedef VerificationGateLaunchBodyFn = String Function(String name);
typedef VerificationGateLaunchCreatedFn = String Function(String name);
typedef VerificationGateLaunchCreatingFn = String Function(String name);

// ---- verificationGate.sheetWhyAnnounced ----
// da (upstream, compiled): (date) => `P\xE5 Theta m\xF8der du rigtige mennesker. Fra den ${date} skal du v\xE6re verificeret for at skrive opslag, kommentere, reagere, blive medlem af grupper og sende beskeder.`
// en (upstream, compiled): (date) => `On Theta you meet real people. From ${date} you need to be verified to post, comment, react, join groups and send messages.`
// kl (upstream, compiled): (date) => `Theta-mi inuit piviusut naapittarpatit. Ulloq ${date} aallarnerfigalugu allagarsiussanik allanniaruit, oqaaseqarniaruit, qisuariarniaruit, eqimattanut ilaasortanngorniaruit oqariartuutinilluunniit nassiussiniaruit uppernarsarneqarsimasariaqarputit.`
String _daSheetWhyAnnounced(String date) =>
    'På Theta møder du rigtige mennesker. Fra den $date skal du være verificeret for at skrive opslag, kommentere, reagere, blive medlem af grupper og sende beskeder.';
String _enSheetWhyAnnounced(String date) =>
    'On Theta you meet real people. From $date you need to be verified to post, comment, react, join groups and send messages.';
String _klSheetWhyAnnounced(String date) =>
    'Theta-mi inuit piviusut naapittarpatit. Ulloq $date aallarnerfigalugu allagarsiussanik allanniaruit, oqaaseqarniaruit, qisuariarniaruit, eqimattanut ilaasortanngorniaruit oqariartuutinilluunniit nassiussiniaruit uppernarsarneqarsimasariaqarputit.';

// ---- verificationGate.sentOn ----
// da (upstream, compiled): (date) => `Sendt den ${date}`
// en (upstream, compiled): (date) => `Sent ${date}`
// kl (upstream, compiled): (date) => `Nassiunneqarpoq ${date}`
String _daSentOn(String date) => 'Sendt den $date';
String _enSentOn(String date) => 'Sent $date';
String _klSentOn(String date) => 'Nassiunneqarpoq $date';

// ---- verificationGate.announcedTitle ----
// da (upstream, compiled): (date) => `Bliv verificeret inden den ${date}`
// en (upstream, compiled): (date) => `Get verified before ${date}`
// kl (upstream, compiled): (date) => `Kinaassutsit ${date} sioqqullugu uppernarsaruk`
String _daAnnouncedTitle(String date) => 'Bliv verificeret inden den $date';
String _enAnnouncedTitle(String date) => 'Get verified before $date';
String _klAnnouncedTitle(String date) =>
    'Kinaassutsit $date sioqqullugu uppernarsaruk';

// ---- verificationGate.announcedBody ----
// da (upstream, compiled): (date) => `Fra den ${date} skal du v\xE6re verificeret for at skrive opslag, kommentere, reagere, blive medlem af grupper og sende beskeder. Det tager under et minut med MitID.`
// en (upstream, compiled): (date) => `From ${date} you need to be verified to post, comment, react, join groups and send messages. It takes less than a minute with MitID.`
// kl (upstream, compiled): (date) => `Ulloq ${date} aallarnerfigalugu allagarsiussanik allanniaruit, oqaaseqarniaruit, qisuariarniaruit, eqimattanut ilaasortanngorniaruit oqariartuutinilluunniit nassiussiniaruit uppernarsarneqarsimasariaqarputit. MitID atorlugu minutsi ataaseq inorlugu sivisussuseqarpoq.`
String _daAnnouncedBody(String date) =>
    'Fra den $date skal du være verificeret for at skrive opslag, kommentere, reagere, blive medlem af grupper og sende beskeder. Det tager under et minut med MitID.';
String _enAnnouncedBody(String date) =>
    'From $date you need to be verified to post, comment, react, join groups and send messages. It takes less than a minute with MitID.';
String _klAnnouncedBody(String date) =>
    'Ulloq $date aallarnerfigalugu allagarsiussanik allanniaruit, oqaaseqarniaruit, qisuariarniaruit, eqimattanut ilaasortanngorniaruit oqariartuutinilluunniit nassiussiniaruit uppernarsarneqarsimasariaqarputit. MitID atorlugu minutsi ataaseq inorlugu sivisussuseqarpoq.';

// ---- verificationGate.confirmedByTheta ----
// da (upstream, compiled): (date) => `Bekr\xE6ftet af Theta den ${date}`
// en (upstream, compiled): (date) => `Confirmed by Theta on ${date}`
// kl (upstream, compiled): (date) => `Theta-mit uppernarsarneqarpoq ${date}`
String _daConfirmedByTheta(String date) => 'Bekræftet af Theta den $date';
String _enConfirmedByTheta(String date) => 'Confirmed by Theta on $date';
String _klConfirmedByTheta(String date) =>
    'Theta-mit uppernarsarneqarpoq $date';

// ---- verificationGate.withdrawJoin ----
// da (upstream, compiled): (group) => `Fortryd dit \xF8nske om at blive medlem af ${group}`
// en (upstream, compiled): (group) => `Undo your wish to join ${group}`
// kl (upstream, compiled): (group) => `Peqqissimigit: ${klCase(group, "-mut", "-imut")} ilaasortanngorniarnerit`
String _daWithdrawJoin(String group) =>
    'Fortryd dit ønske om at blive medlem af $group';
String _enWithdrawJoin(String group) => 'Undo your wish to join $group';
String _klWithdrawJoin(String group) =>
    'Peqqissimigit: ${klCase(group, '-mut', '-imut')} ilaasortanngorniarnerit';

// ---- verificationGate.withdrawGroup ----
// da (upstream, compiled): (name) => `Fortryd oprettelsen af ${name}`
// en (upstream, compiled): (name) => `Undo creating ${name}`
// kl (upstream, compiled): (name) => `Peqqissimigit: ${klCase(name, "-mik", "-imik")} pilersitsiniarneq`
String _daWithdrawGroup(String name) => 'Fortryd oprettelsen af $name';
String _enWithdrawGroup(String name) => 'Undo creating $name';
String _klWithdrawGroup(String name) =>
    'Peqqissimigit: ${klCase(name, '-mik', '-imik')} pilersitsiniarneq';

// ---- verificationGate.signupKept ----
// da (upstream, compiled): (groups) => `${groups} venter p\xE5 dig. Du bliver medlem, eller din anmodning bliver sendt, s\xE5 snart du er verificeret.`
// en (upstream, compiled): (groups) => `${groups} is waiting for you. You become a member, or your request is sent, as soon as you are verified.`
// kl (upstream, compiled): (groups) => `${klCase(groups, "-p", "-ip")} utaqqivaatit. Uppernarsarneqariaruit ilaasortanngussaatit imaluunniit qinnuteqaatit nassiunneqassaaq.`
String _daSignupKept(String groups) =>
    '$groups venter på dig. Du bliver medlem, eller din anmodning bliver sendt, så snart du er verificeret.';
String _enSignupKept(String groups) =>
    '$groups is waiting for you. You become a member, or your request is sent, as soon as you are verified.';
String _klSignupKept(String groups) =>
    '${klCase(groups, '-p', '-ip')} utaqqivaatit. Uppernarsarneqariaruit ilaasortanngussaatit imaluunniit qinnuteqaatit nassiunneqassaaq.';

// ---- verificationGate.recipientReadOnly ----
// da (upstream, compiled): (name) => `${name} er ikke verificeret endnu og kan f\xF8rst svare, n\xE5r det er sket.`
// en (upstream, compiled): (name) => `${name} isn't verified yet and can't reply until they are.`
// kl (upstream, compiled): (name) => `${name} suli uppernarsarneqanngilaq, uppernarsarneqareeruni aatsaat akisinnaassaaq.`
String _daRecipientReadOnly(String name) =>
    '$name er ikke verificeret endnu og kan først svare, når det er sket.';
String _enRecipientReadOnly(String name) =>
    "$name isn't verified yet and can't reply until they are.";
String _klRecipientReadOnly(String name) =>
    '$name suli uppernarsarneqanngilaq, uppernarsarneqareeruni aatsaat akisinnaassaaq.';

// ---- verificationGate.launchBody ----
// da (upstream, compiled): (name) => `Vi har gemt ${name}. F\xE6llesskabet bliver oprettet, s\xE5 snart du er verificeret. Det tager under et minut med MitID.`
// en (upstream, compiled): (name) => `We have saved ${name}. The community is created as soon as you're verified. It takes less than a minute with MitID.`
// kl (upstream, compiled): (name) => `${name} toqqorparput. Uppernarsarneqariaruit peqatigiinneq pilersinneqassaaq. MitID atorlugu minutsi ataaseq inorlugu sivisussuseqarpoq.`
String _daLaunchBody(String name) =>
    'Vi har gemt $name. Fællesskabet bliver oprettet, så snart du er verificeret. Det tager under et minut med MitID.';
String _enLaunchBody(String name) =>
    "We have saved $name. The community is created as soon as you're verified. It takes less than a minute with MitID.";
String _klLaunchBody(String name) =>
    '$name toqqorparput. Uppernarsarneqariaruit peqatigiinneq pilersinneqassaaq. MitID atorlugu minutsi ataaseq inorlugu sivisussuseqarpoq.';

// ---- verificationGate.launchCreated ----
// da (upstream, compiled): (name) => `Du er verificeret, og ${name} er oprettet.`
// en (upstream, compiled): (name) => `You're verified, and ${name} has been created.`
// kl (upstream, compiled): (name) => `Uppernarsarneqarputit, aamma ${name} pilersinneqareerpoq.`
String _daLaunchCreated(String name) =>
    'Du er verificeret, og $name er oprettet.';
String _enLaunchCreated(String name) =>
    "You're verified, and $name has been created.";
String _klLaunchCreated(String name) =>
    'Uppernarsarneqarputit, aamma $name pilersinneqareerpoq.';

// ---- verificationGate.launchCreating ----
// da (upstream, compiled): (name) => `Du er verificeret. ${name} bliver oprettet\u2026`
// en (upstream, compiled): (name) => `You're verified. ${name} is being created\u2026`
// kl (upstream, compiled): (name) => `Uppernarsarneqarputit. ${name} pilersinneqarpoq\u2026`
String _daLaunchCreating(String name) =>
    'Du er verificeret. $name bliver oprettet…';
String _enLaunchCreating(String name) =>
    "You're verified. $name is being created…";
String _klLaunchCreating(String name) =>
    'Uppernarsarneqarputit. $name pilersinneqarpoq…';

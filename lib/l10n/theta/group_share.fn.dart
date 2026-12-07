// HAND-WRITTEN Dart ports of the function messages in groupShare.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'group_share.dart';

typedef GroupShareDraftFn = String Function(
  String group,
  String url,
  String name,
);

// ---- groupShare.draft ----
// da (upstream, compiled): (group, url, name) => `Hej med jer! Skal vi ikke f\xE5 vores data og f\xE6llesskaber ud af big techs kl\xF8r? Jeg har oprettet "${group}" p\xE5 Theta, det nye danske sociale medie. Theta er non-profit og bygges af kooperativet Os & Data. Det hostes hos DTU Computerome i Danmark, finansieres af danske fonde og ejes demokratisk af danske civilsamfundsorganisationer. P\xE5 Theta kan vi lave grupper og begivenheder og skrive sammen, ligesom p\xE5 Facebook, Messenger, WhatsApp eller Signal. S\xE5 kan vi f\xE5 alle med. Kom med her: ${url} ${name}`.trimEnd()
// en (upstream, compiled): (group, url, name) => `Hi everyone! Shall we get our data and our communities out of big tech's claws? I've created "${group}" on Theta, the new Danish social network. Theta is non-profit and built by the cooperative Os & Data. It's hosted at DTU Computerome in Denmark, funded by Danish foundations and democratically owned by Danish civil society organisations. On Theta we can make groups and events and talk to each other, just like on Facebook, Messenger, WhatsApp or Signal. That way we can bring everyone along. Join here: ${url} ${name}`.trimEnd()
// kl (upstream, compiled): (group, url, name) => `Hej med jer! Skal vi ikke f\xE5 vores data og f\xE6llesskaber ud af big techs kl\xF8r? Jeg har oprettet "${group}" p\xE5 Theta, det nye danske sociale medie. Theta er non-profit og bygges af kooperativet Os & Data. Det hostes hos DTU Computerome i Danmark, finansieres af danske fonde og ejes demokratisk af danske civilsamfundsorganisationer. P\xE5 Theta kan vi lave grupper og begivenheder og skrive sammen, ligesom p\xE5 Facebook, Messenger, WhatsApp eller Signal. S\xE5 kan vi f\xE5 alle med. Kom med her: ${url} ${name}`.trimEnd()
String _daDraft(String group, String url, String name) =>
    'Hej med jer!\n\nSkal vi ikke få vores data og fællesskaber ud af big techs klør? Jeg har oprettet "$group" på Theta, det nye danske sociale medie.\n\nTheta er non-profit og bygges af kooperativet Os & Data. Det hostes hos DTU Computerome i Danmark, finansieres af danske fonde og ejes demokratisk af danske civilsamfundsorganisationer.\n\nPå Theta kan vi lave grupper og begivenheder og skrive sammen, ligesom på Facebook, Messenger, WhatsApp eller Signal. Så kan vi få alle med.\n\nKom med her: $url\n\n$name'
        .trimRight();
String _enDraft(String group, String url, String name) =>
    'Hi everyone!\n\nShall we get our data and our communities out of big tech\'s claws? I\'ve created "$group" on Theta, the new Danish social network.\n\nTheta is non-profit and built by the cooperative Os & Data. It\'s hosted at DTU Computerome in Denmark, funded by Danish foundations and democratically owned by Danish civil society organisations.\n\nOn Theta we can make groups and events and talk to each other, just like on Facebook, Messenger, WhatsApp or Signal. That way we can bring everyone along.\n\nJoin here: $url\n\n$name'
        .trimRight();
String _klDraft(String group, String url, String name) =>
    'Inuulluaqqusivunga!\n\nPaasissutissavut ataqatigiissutivullu big tech-ip kukiinit peersinnaanngilagut? "$group" Theta-mi pilersippara, Danmarkimi inunnut attaveqaatit nutaat.\n\nTheta iluanaarniutaanngilaq, suleqatigiiffimmillu Os & Data-mit sanaajuvoq. DTU Computerome-mi toqqorneqarpoq, Danmarkimi aningaasaateqarfinnit aningaasalersorneqarpoq, Danmarkimilu innuttaasut kattuffiinit oqartussaaqataanikkut pigineqarluni.\n\nTheta-mi eqimattanik pisussanillu pilersitsisinnaavugut allaqatigiissinnaallutalu, soorlu Facebook-imi, Messenger-imi, WhatsApp-imi Signal-imiluunniit. Taamaalilluta tamatta peqataasinnaavugut.\n\nUani peqataagit: $url\n\n$name'
        .trimRight();

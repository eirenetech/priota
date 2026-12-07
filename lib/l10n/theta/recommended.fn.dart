// HAND-WRITTEN Dart ports of the function messages in recommended.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'recommended.dart';

typedef RecommendedLiftActiveFn = String Function(Object? a0);
typedef RecommendedLiftJoinsFn = String Function(Object? a0);
typedef RecommendedLiftKnownFn = String Function(Object? a0);
typedef RecommendedLowerDormantFn = String Function(Object? a0);
typedef RecommendedLegendAFn = String Function(Object? a0);
typedef RecommendedLegendJFn = String Function(Object? a0);
typedef RecommendedLegendKFn = String Function(Object? a0);
typedef RecommendedLegendDormantFn = String Function(Object? a0);
typedef RecommendedWeightFn = String Function(Object? a0);

// ---- recommended.liftActive ----
// da (upstream, compiled): (days) => `Mange forskellige mennesker har skrevet opslag eller kommentarer i den de seneste ${days} dage. Det er antallet af mennesker, der t\xE6ller, ikke hvor meget \xE9n person skriver.`
// en (upstream, compiled): (days) => `Many different people have posted or commented in it in the last ${days} days. It is the number of people that counts, not how much one person writes.`
// kl (upstream, compiled): (days) => `Inuit amerlasuut ullut kingulliit ${klCase(days, "-mi", "-imi")} allagarsiussanik oqaaseqaatinilluunniit allattarput. Inuit amerlassusaat pingaarneruvoq, inuup ataatsip allattagaanut sanilliullugu.`
String _daLiftActive(Object? a0) => todoMessage('recommended.liftActive', [a0]);
String _enLiftActive(Object? a0) => todoMessage('recommended.liftActive', [a0]);
String _klLiftActive(Object? a0) => todoMessage('recommended.liftActive', [a0]);

// ---- recommended.liftJoins ----
// da (upstream, compiled): (days) => `Den har f\xE5et nye medlemmer de seneste ${days} dage.`
// en (upstream, compiled): (days) => `It has gained new members in the last ${days} days.`
// kl (upstream, compiled): (days) => `Ullut ${days} kingulliit ilaasortanik nutaanik pissarsivoq.`
String _daLiftJoins(Object? a0) => todoMessage('recommended.liftJoins', [a0]);
String _enLiftJoins(Object? a0) => todoMessage('recommended.liftJoins', [a0]);
String _klLiftJoins(Object? a0) => todoMessage('recommended.liftJoins', [a0]);

// ---- recommended.liftKnown ----
// da (upstream, compiled): (max) => `Folk, du kender, er med i den. Det er folk, du deler en gruppe med, som har under ${max} medlemmer. Det t\xE6ller kun i offentlige grupper, s\xE5 ingen kan regne ud, hvem der er med i en privat gruppe.`
// en (upstream, compiled): (max) => `People you know are in it. They are people you share a group of fewer than ${max} members with. This only counts for public groups, so nobody can work out who is in a private group.`
// kl (upstream, compiled): (max) => `Folk, du kender, er med i den. Det er folk, du deler en gruppe med, som har under ${max} medlemmer. Det t\xE6ller kun i offentlige grupper, s\xE5 ingen kan regne ud, hvem der er med i en privat gruppe.`
String _daLiftKnown(Object? a0) => todoMessage('recommended.liftKnown', [a0]);
String _enLiftKnown(Object? a0) => todoMessage('recommended.liftKnown', [a0]);
String _klLiftKnown(Object? a0) => todoMessage('recommended.liftKnown', [a0]);

// ---- recommended.lowerDormant ----
// da (upstream, compiled): (days) => `Ingen har skrevet et opslag eller en kommentar i den i ${days} dage.`
// en (upstream, compiled): (days) => `Nobody has written a post or a comment in it for ${days} days.`
// kl (upstream, compiled): (days) => `Ulluni ${klCase(days, "-ni", "-ini")} allagarsiussaqarnanilu oqaaseqaateqanngilaq.`
String _daLowerDormant(Object? a0) => todoMessage('recommended.lowerDormant', [a0]);
String _enLowerDormant(Object? a0) => todoMessage('recommended.lowerDormant', [a0]);
String _klLowerDormant(Object? a0) => todoMessage('recommended.lowerDormant', [a0]);

// ---- recommended.legendA ----
// da (upstream, compiled): (days) => `antal forskellige folk, der har skrevet et opslag eller en kommentar de seneste ${days} dage`
// en (upstream, compiled): (days) => `number of different people who wrote a post or a comment in the last ${days} days`
// kl (upstream, compiled): (days) => `ullut ${days} kingulliit allagarsiussanik oqaaseqaatinilluunniit allattut amerlassusaat`
String _daLegendA(Object? a0) => todoMessage('recommended.legendA', [a0]);
String _enLegendA(Object? a0) => todoMessage('recommended.legendA', [a0]);
String _klLegendA(Object? a0) => todoMessage('recommended.legendA', [a0]);

// ---- recommended.legendJ ----
// da (upstream, compiled): (days) => `antal nye medlemmer de seneste ${days} dage`
// en (upstream, compiled): (days) => `number of new members in the last ${days} days`
// kl (upstream, compiled): (days) => `ullut ${days} kingulliit ilaasortat nutaat amerlassusaat`
String _daLegendJ(Object? a0) => todoMessage('recommended.legendJ', [a0]);
String _enLegendJ(Object? a0) => todoMessage('recommended.legendJ', [a0]);
String _klLegendJ(Object? a0) => todoMessage('recommended.legendJ', [a0]);

// ---- recommended.legendK ----
// da (upstream, compiled): (max) => `antal folk, du kender, i gruppen: folk, du deler en gruppe under ${max} medlemmer med. Altid 0 i en privat gruppe`
// en (upstream, compiled): (max) => `number of people you know in the group: people you share a group of under ${max} members with. Always 0 in a private group`
// kl (upstream, compiled): (max) => `eqimattami ilisarisimasappit amerlassusaat: inuit eqimattami ${max} inorlugit ilaasortallip ataani peqatigisatit. Tamatigut 0-iuvoq eqimattami matoqqasumi`
String _daLegendK(Object? a0) => todoMessage('recommended.legendK', [a0]);
String _enLegendK(Object? a0) => todoMessage('recommended.legendK', [a0]);
String _klLegendK(Object? a0) => todoMessage('recommended.legendK', [a0]);

// ---- recommended.legendDormant ----
// da (upstream, compiled): (days) => `\xBBStille\xAB betyder, at ingen har skrevet et opslag eller en kommentar i ${days} dage.`
// en (upstream, compiled): (days) => `"Quiet" means nobody has written a post or a comment for ${days} days.`
// kl (upstream, compiled): (days) => `\xBBNipaatsoq\xAB isumaqarpoq ulluni ${days} ilanngussamik oqaaseqaammilluunniit allattoqarsimannginnera.`
String _daLegendDormant(Object? a0) => todoMessage('recommended.legendDormant', [a0]);
String _enLegendDormant(Object? a0) => todoMessage('recommended.legendDormant', [a0]);
String _klLegendDormant(Object? a0) => todoMessage('recommended.legendDormant', [a0]);

// ---- recommended.weight ----
// da (upstream, compiled): (key) => nameOf(WEIGHTS_DA, key)
// en (upstream, compiled): (key) => nameOf(WEIGHTS_EN, key)
// kl (upstream, compiled): (key) => nameOf(WEIGHTS_DA, key)
String _daWeight(Object? a0) => todoMessage('recommended.weight', [a0]);
String _enWeight(Object? a0) => todoMessage('recommended.weight', [a0]);
String _klWeight(Object? a0) => todoMessage('recommended.weight', [a0]);

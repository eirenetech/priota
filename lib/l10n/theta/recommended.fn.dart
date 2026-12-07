// HAND-WRITTEN Dart ports of the function messages in recommended.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'recommended.dart';

typedef RecommendedLiftActiveFn = String Function(String days);
typedef RecommendedLiftJoinsFn = String Function(String days);
typedef RecommendedLiftKnownFn = String Function(String max);
typedef RecommendedLowerDormantFn = String Function(String days);
typedef RecommendedLegendAFn = String Function(String days);
typedef RecommendedLegendJFn = String Function(String days);
typedef RecommendedLegendKFn = String Function(String max);
typedef RecommendedLegendDormantFn = String Function(String days);

/// The name of a `policy.groupRank.weights` factor, or null for one the
/// server added after this was written (the page shows its key either way).
typedef RecommendedWeightFn = String? Function(String key);

const _weightsDa = <String, String>{
  'sizeWeight': 'Vægt for antal medlemmer',
  'activePeopleWeight': 'Vægt for folk, der har skrevet',
  'joinsWeight': 'Vægt for nye medlemmer',
  'windowDays': 'Dage, der tælles med for aktivitet og nye medlemmer',
  'dormantDays':
      'Dage uden opslag og kommentarer, før en gruppe regnes for stille',
  'dormantMultiplier': 'Gange med for en stille gruppe',
  'subgroupMultiplier': 'Gange med for en undergruppe',
  'nearPostnummer': 'Tillæg for samme postnummer',
  'nearKommune': 'Tillæg for samme kommune',
  'nearRegion': 'Tillæg for samme region',
  'peopleYouKnowWeight': 'Vægt for folk, du kender',
  'knownGroupMaxMembers':
      'Største gruppe, hvor man regnes for at kende hinanden',
};

const _weightsEn = <String, String>{
  'sizeWeight': 'Weight for the number of members',
  'activePeopleWeight': 'Weight for people who have posted',
  'joinsWeight': 'Weight for new members',
  'windowDays': 'Days counted for activity and new members',
  'dormantDays':
      'Days without posts or comments before a group counts as quiet',
  'dormantMultiplier': 'Multiplier for a quiet group',
  'subgroupMultiplier': 'Multiplier for a subgroup',
  'nearPostnummer': 'Bonus for the same postcode',
  'nearKommune': 'Bonus for the same municipality',
  'nearRegion': 'Bonus for the same region',
  'peopleYouKnowWeight': 'Weight for people you know',
  'knownGroupMaxMembers':
      'Largest group where people count as knowing each other',
};

// Unreviewed Greenlandic upstream (OSO-1430).
const _weightsKl = <String, String>{
  'sizeWeight': 'Ilaasortat amerlassusiisa oqimaassusaat',
  'activePeopleWeight': 'Allattut oqimaassusaat',
  'joinsWeight': 'Ilaasortat nutaat oqimaassusaat',
  'windowDays': 'Ullut peqataaneq ilaasortallu nutaat naatsorsorneqartut',
  'dormantDays':
      'Ullut allaffiunngitsut, eqimattat nipaallisutut naatsorsorneqalersinnagit',
  'dormantMultiplier': 'Eqimattat nipaallisut amerleqqutaat',
  'subgroupMultiplier': 'Eqimattat ataaniittut amerleqqutaat',
  'nearPostnummer': 'Postnormu assigiik ilassutaa',
  'nearKommune': 'Kommuuni assigiik ilassutaa',
  'nearRegion': 'Nunap immikkoortua assigiik ilassutaa',
  'peopleYouKnowWeight': 'Ilisarisimasatit oqimaassusaat',
  'knownGroupMaxMembers':
      'Eqimattat annerpaat, ilaasortaasa imminnut ilisimasutut naatsorsorneqarfiat',
};

// ---- recommended.liftActive ----
// da (upstream, compiled): (days) => `Mange forskellige mennesker har skrevet opslag eller kommentarer i den de seneste ${days} dage. Det er antallet af mennesker, der t\xE6ller, ikke hvor meget \xE9n person skriver.`
// en (upstream, compiled): (days) => `Many different people have posted or commented in it in the last ${days} days. It is the number of people that counts, not how much one person writes.`
// kl (upstream, compiled): (days) => `Inuit amerlasuut ullut kingulliit ${klCase(days, "-mi", "-imi")} allagarsiussanik oqaaseqaatinilluunniit allattarput. Inuit amerlassusaat pingaarneruvoq, inuup ataatsip allattagaanut sanilliullugu.`
String _daLiftActive(String days) =>
    'Mange forskellige mennesker har skrevet opslag eller kommentarer i den de seneste $days dage. Det er antallet af mennesker, der tæller, ikke hvor meget én person skriver.';
String _enLiftActive(String days) =>
    'Many different people have posted or commented in it in the last $days days. It is the number of people that counts, not how much one person writes.';
String _klLiftActive(String days) =>
    'Inuit amerlasuut ullut kingulliit ${klCase(days, '-mi', '-imi')} allagarsiussanik oqaaseqaatinilluunniit allattarput. Inuit amerlassusaat pingaarneruvoq, inuup ataatsip allattagaanut sanilliullugu.';

// ---- recommended.liftJoins ----
// da (upstream, compiled): (days) => `Den har f\xE5et nye medlemmer de seneste ${days} dage.`
// en (upstream, compiled): (days) => `It has gained new members in the last ${days} days.`
// kl (upstream, compiled): (days) => `Ullut ${days} kingulliit ilaasortanik nutaanik pissarsivoq.`
String _daLiftJoins(String days) =>
    'Den har fået nye medlemmer de seneste $days dage.';
String _enLiftJoins(String days) =>
    'It has gained new members in the last $days days.';
String _klLiftJoins(String days) =>
    'Ullut $days kingulliit ilaasortanik nutaanik pissarsivoq.';

// ---- recommended.liftKnown ----
// da (upstream, compiled): (max) => `Folk, du kender, er med i den. Det er folk, du deler en gruppe med, som har under ${max} medlemmer. Det t\xE6ller kun i offentlige grupper, s\xE5 ingen kan regne ud, hvem der er med i en privat gruppe.`
// en (upstream, compiled): (max) => `People you know are in it. They are people you share a group of fewer than ${max} members with. This only counts for public groups, so nobody can work out who is in a private group.`
// kl (upstream, compiled): (max) => `Folk, du kender, er med i den. Det er folk, du deler en gruppe med, som har under ${max} medlemmer. Det t\xE6ller kun i offentlige grupper, s\xE5 ingen kan regne ud, hvem der er med i en privat gruppe.`
String _daLiftKnown(String max) =>
    'Folk, du kender, er med i den. Det er folk, du deler en gruppe med, som har under $max medlemmer. Det tæller kun i offentlige grupper, så ingen kan regne ud, hvem der er med i en privat gruppe.';
String _enLiftKnown(String max) =>
    'People you know are in it. They are people you share a group of fewer than $max members with. This only counts for public groups, so nobody can work out who is in a private group.';
String _klLiftKnown(String max) =>
    'Ilisarisimasatit ilaasortaapput. Taakku tassaapput inuit eqimattami $max inorlugit ilaasortalimmi peqatigisatit. Eqimattani tamanut ammasuni taamaallaat peqataasunik kisitsisoqartarpoq, taamaammat eqimattami matoqqasumi ilaasortat qanoq amerlatiginersut ilisimaneqanngilaq.';

// ---- recommended.lowerDormant ----
// da (upstream, compiled): (days) => `Ingen har skrevet et opslag eller en kommentar i den i ${days} dage.`
// en (upstream, compiled): (days) => `Nobody has written a post or a comment in it for ${days} days.`
// kl (upstream, compiled): (days) => `Ulluni ${klCase(days, "-ni", "-ini")} allagarsiussaqarnanilu oqaaseqaateqanngilaq.`
String _daLowerDormant(String days) =>
    'Ingen har skrevet et opslag eller en kommentar i den i $days dage.';
String _enLowerDormant(String days) =>
    'Nobody has written a post or a comment in it for $days days.';
String _klLowerDormant(String days) =>
    'Ulluni ${klCase(days, '-ni', '-ini')} allagarsiussaqarnanilu oqaaseqaateqanngilaq.';

// ---- recommended.legendA ----
// da (upstream, compiled): (days) => `antal forskellige folk, der har skrevet et opslag eller en kommentar de seneste ${days} dage`
// en (upstream, compiled): (days) => `number of different people who wrote a post or a comment in the last ${days} days`
// kl (upstream, compiled): (days) => `ullut ${days} kingulliit allagarsiussanik oqaaseqaatinilluunniit allattut amerlassusaat`
String _daLegendA(String days) =>
    'antal forskellige folk, der har skrevet et opslag eller en kommentar de seneste $days dage';
String _enLegendA(String days) =>
    'number of different people who wrote a post or a comment in the last $days days';
String _klLegendA(String days) =>
    'ullut $days kingulliit allagarsiussanik oqaaseqaatinilluunniit allattut amerlassusaat';

// ---- recommended.legendJ ----
// da (upstream, compiled): (days) => `antal nye medlemmer de seneste ${days} dage`
// en (upstream, compiled): (days) => `number of new members in the last ${days} days`
// kl (upstream, compiled): (days) => `ullut ${days} kingulliit ilaasortat nutaat amerlassusaat`
String _daLegendJ(String days) => 'antal nye medlemmer de seneste $days dage';
String _enLegendJ(String days) =>
    'number of new members in the last $days days';
String _klLegendJ(String days) =>
    'ullut $days kingulliit ilaasortat nutaat amerlassusaat';

// ---- recommended.legendK ----
// da (upstream, compiled): (max) => `antal folk, du kender, i gruppen: folk, du deler en gruppe under ${max} medlemmer med. Altid 0 i en privat gruppe`
// en (upstream, compiled): (max) => `number of people you know in the group: people you share a group of under ${max} members with. Always 0 in a private group`
// kl (upstream, compiled): (max) => `eqimattami ilisarisimasappit amerlassusaat: inuit eqimattami ${max} inorlugit ilaasortallip ataani peqatigisatit. Tamatigut 0-iuvoq eqimattami matoqqasumi`
String _daLegendK(String max) =>
    'antal folk, du kender, i gruppen: folk, du deler en gruppe under $max medlemmer med. Altid 0 i en privat gruppe';
String _enLegendK(String max) =>
    'number of people you know in the group: people you share a group of under $max members with. Always 0 in a private group';
String _klLegendK(String max) =>
    'eqimattami ilisarisimasappit amerlassusaat: inuit eqimattami $max inorlugit ilaasortallip ataani peqatigisatit. Tamatigut 0-iuvoq eqimattami matoqqasumi';

// ---- recommended.legendDormant ----
// da (upstream, compiled): (days) => `\xBBStille\xAB betyder, at ingen har skrevet et opslag eller en kommentar i ${days} dage.`
// en (upstream, compiled): (days) => `"Quiet" means nobody has written a post or a comment for ${days} days.`
// kl (upstream, compiled): (days) => `\xBBNipaatsoq\xAB isumaqarpoq ulluni ${days} ilanngussamik oqaaseqaammilluunniit allattoqarsimannginnera.`
String _daLegendDormant(String days) =>
    '»Stille« betyder, at ingen har skrevet et opslag eller en kommentar i $days dage.';
String _enLegendDormant(String days) =>
    '"Quiet" means nobody has written a post or a comment for $days days.';
String _klLegendDormant(String days) =>
    '»Nipaatsoq« isumaqarpoq ulluni $days ilanngussamik oqaaseqaammilluunniit allattoqarsimannginnera.';

// ---- recommended.weight ----
// da (upstream, compiled): (key) => nameOf(WEIGHTS_DA, key)
// en (upstream, compiled): (key) => nameOf(WEIGHTS_EN, key)
// kl (upstream, compiled): (key) => nameOf(WEIGHTS_DA, key)
String? _daWeight(String key) => _weightsDa[key];
String? _enWeight(String key) => _weightsEn[key];
String? _klWeight(String key) => _weightsKl[key];

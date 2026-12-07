// HAND-WRITTEN Dart ports of the function messages in cKrea.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_krea.dart';

/// [key] is a `KartonKey` (next-app/lib/krea/collage.ts): white, cream, …
typedef CKreaKartonNameFn = String Function(String key);
typedef CKreaRemovePhotoFn = String Function(num n);
typedef CKreaCutInFn = String Function(num n);
typedef CKreaPieceFn = String Function(num n, bool glued);
typedef CKreaLooseHelpFn = String Function(num n);

// ---- cKrea.kartonName ----
String _daKartonName(String key) =>
    const {
      'white': 'Hvid',
      'cream': 'Creme',
      'yellow': 'Gul',
      'orange': 'Orange',
      'red': 'Rød',
      'rose': 'Lyserød',
      'purple': 'Lilla',
      'blue': 'Blå',
      'skyblue': 'Lyseblå',
      'green': 'Grøn',
      'darkgreen': 'Mørkegrøn',
      'brown': 'Brun',
      'black': 'Sort',
      'sunset': 'Solnedgang',
      'sea': 'Hav',
      'meadow': 'Eng',
      'heather': 'Lyng',
      'night': 'Nat',
    }[key] ??
    key;
String _enKartonName(String key) =>
    const {
      'white': 'White',
      'cream': 'Cream',
      'yellow': 'Yellow',
      'orange': 'Orange',
      'red': 'Red',
      'rose': 'Pink',
      'purple': 'Purple',
      'blue': 'Blue',
      'skyblue': 'Light blue',
      'green': 'Green',
      'darkgreen': 'Dark green',
      'brown': 'Brown',
      'black': 'Black',
      'sunset': 'Sunset',
      'sea': 'Sea',
      'meadow': 'Meadow',
      'heather': 'Heather',
      'night': 'Night',
    }[key] ??
    key;
String _klKartonName(String key) =>
    const {
      'white': 'Qaqortoq',
      'cream': 'Qaqortuaraq',
      'yellow': 'Sungaartoq',
      'orange': 'Orangeqalipaatilik',
      'red': 'Aappaluttoq',
      'rose': 'Aappalutsuaraq',
      'purple': 'Tungujortaarnartoq',
      'blue': 'Tungujortoq',
      'skyblue': 'Tungujortuaraq',
      'green': 'Qorsuk',
      'darkgreen': 'Qorsuk taartoq',
      'brown': 'Kajortoq',
      'black': 'Qernertoq',
      'sunset': 'Seqernup tarrinnera',
      'sea': 'Imaq',
      'meadow': 'Naggorissoq',
      'heather': 'Paarnaqutit',
      'night': 'Unnuaq',
    }[key] ??
    key;

// ---- cKrea.removePhoto ----
String _daRemovePhoto(num n) => 'Fjern billede $n';
String _enRemovePhoto(num n) => 'Remove photo $n';
String _klRemovePhoto(num n) => 'Asseq $n peeruk';

// ---- cKrea.cutIn ----
String _daCutIn(num n) => 'Klip i billede $n';
String _enCutIn(num n) => 'Cut photo $n';
String _klCutIn(num n) => 'Asseq $n qiuguk';

// ---- cKrea.piece ----
String _daPiece(num n, bool glued) =>
    'Udklip $n${glued ? ', sidder fast' : ''}';
String _enPiece(num n, bool glued) => 'Cutout $n${glued ? ', stuck down' : ''}';
String _klPiece(num n, bool glued) => 'Ilaa $n${glued ? ', nipititaq' : ''}';

// ---- cKrea.looseHelp ----
String _daLooseHelp(num n) =>
    '${n == 1 ? 'Et udklip ligger' : '$n udklip ligger'} løst på kartonen. Sæt ${n == 1 ? 'det' : 'dem'} fast med limstift eller tape, før du bruger billedet.';
String _enLooseHelp(num n) =>
    '${n == 1 ? 'One cutout is' : '$n cutouts are'} lying loose on the card. Hold ${n == 1 ? 'it' : 'them'} down with the glue stick or tape before you use the picture.';
String _klLooseHelp(num n) =>
    'Ilaat $n pappiaqqami nipitinneqanngillat. Asseq atortinnagu nipititsissummik tape-milluunniit nipitikkit.';

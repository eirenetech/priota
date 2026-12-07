// HAND-WRITTEN Dart ports of the function messages in cKrea.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_krea.dart';

typedef CKreaKartonNameFn = String Function(Object? a0);
typedef CKreaRemovePhotoFn = String Function(Object? a0);
typedef CKreaCutInFn = String Function(Object? a0);
typedef CKreaPieceFn = String Function(Object? a0, Object? a1);
typedef CKreaLooseHelpFn = String Function(Object? a0);

// ---- cKrea.kartonName ----
// da (upstream, compiled): (key) => KARTON_DA[key]
// en (upstream, compiled): (key) => KARTON_EN[key]
// kl (upstream, compiled): (key) => KARTON_DA[key]
String _daKartonName(Object? a0) => todoMessage('cKrea.kartonName', [a0]);
String _enKartonName(Object? a0) => todoMessage('cKrea.kartonName', [a0]);
String _klKartonName(Object? a0) => todoMessage('cKrea.kartonName', [a0]);

// ---- cKrea.removePhoto ----
// da (upstream, compiled): (n) => `Fjern billede ${n}`
// en (upstream, compiled): (n) => `Remove photo ${n}`
// kl (upstream, compiled): (n) => `Fjern billede ${n}`
String _daRemovePhoto(Object? a0) => todoMessage('cKrea.removePhoto', [a0]);
String _enRemovePhoto(Object? a0) => todoMessage('cKrea.removePhoto', [a0]);
String _klRemovePhoto(Object? a0) => todoMessage('cKrea.removePhoto', [a0]);

// ---- cKrea.cutIn ----
// da (upstream, compiled): (n) => `Klip i billede ${n}`
// en (upstream, compiled): (n) => `Cut photo ${n}`
// kl (upstream, compiled): (n) => `Klip i billede ${n}`
String _daCutIn(Object? a0) => todoMessage('cKrea.cutIn', [a0]);
String _enCutIn(Object? a0) => todoMessage('cKrea.cutIn', [a0]);
String _klCutIn(Object? a0) => todoMessage('cKrea.cutIn', [a0]);

// ---- cKrea.piece ----
// da (upstream, compiled): (n, glued) => `Udklip ${n}${glued ? ", sidder fast" : ""}`
// en (upstream, compiled): (n, glued) => `Cutout ${n}${glued ? ", stuck down" : ""}`
// kl (upstream, compiled): (n, glued) => `Udklip ${n}${glued ? ", sidder fast" : ""}`
String _daPiece(Object? a0, Object? a1) => todoMessage('cKrea.piece', [a0, a1]);
String _enPiece(Object? a0, Object? a1) => todoMessage('cKrea.piece', [a0, a1]);
String _klPiece(Object? a0, Object? a1) => todoMessage('cKrea.piece', [a0, a1]);

// ---- cKrea.looseHelp ----
// da (upstream, compiled): (n) => `${n === 1 ? "Et udklip ligger" : `${n} udklip ligger`} l\xF8st p\xE5 kartonen. S\xE6t ${n === 1 ? "det" : "dem"} fast med limstift eller tape, f\xF8r du bruger billedet.`
// en (upstream, compiled): (n) => `${n === 1 ? "One cutout is" : `${n} cutouts are`} lying loose on the card. Hold ${n === 1 ? "it" : "them"} down with the glue stick or tape before you use the picture.`
// kl (upstream, compiled): (n) => `${n === 1 ? "Et udklip ligger" : `${n} udklip ligger`} l\xF8st p\xE5 kartonen. S\xE6t ${n === 1 ? "det" : "dem"} fast med limstift eller tape, f\xF8r du bruger billedet.`
String _daLooseHelp(Object? a0) => todoMessage('cKrea.looseHelp', [a0]);
String _enLooseHelp(Object? a0) => todoMessage('cKrea.looseHelp', [a0]);
String _klLooseHelp(Object? a0) => todoMessage('cKrea.looseHelp', [a0]);

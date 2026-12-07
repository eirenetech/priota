// HAND-WRITTEN Dart ports of the function messages in cPerler.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_perler.dart';

typedef CPerlerColourFn = String Function(Object? a0);
typedef CPerlerCellFn = String Function(Object? a0, Object? a1, Object? a2, Object? a3);

// ---- cPerler.colour ----
// da (upstream, compiled): (key) => COLOURS_DA[key]
// en (upstream, compiled): (key) => COLOURS_EN[key]
// kl (upstream, compiled): (key) => COLOURS_DA[key]
String _daColour(Object? a0) => todoMessage('cPerler.colour', [a0]);
String _enColour(Object? a0) => todoMessage('cPerler.colour', [a0]);
String _klColour(Object? a0) => todoMessage('cPerler.colour', [a0]);

// ---- cPerler.cell ----
// da (upstream, compiled): (row, col, colour, ironed) => `R\xE6kke ${row}, kolonne ${col}: ${colour === null ? "tom pind" : `${colour.toLowerCase()} perle${ironed ? ", str\xF8get" : ""}`}`
// en (upstream, compiled): (row, col, colour, ironed) => `Row ${row}, column ${col}: ${colour === null ? "empty peg" : `${colour.toLowerCase()} bead${ironed ? ", ironed" : ""}`}`
// kl (upstream, compiled): (row, col, colour, ironed) => `R\xE6kke ${row}, kolonne ${col}: ${colour === null ? "tom pind" : `${colour.toLowerCase()} perle${ironed ? ", str\xF8get" : ""}`}`
String _daCell(Object? a0, Object? a1, Object? a2, Object? a3) => todoMessage('cPerler.cell', [a0, a1, a2, a3]);
String _enCell(Object? a0, Object? a1, Object? a2, Object? a3) => todoMessage('cPerler.cell', [a0, a1, a2, a3]);
String _klCell(Object? a0, Object? a1, Object? a2, Object? a3) => todoMessage('cPerler.cell', [a0, a1, a2, a3]);

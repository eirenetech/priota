// HAND-WRITTEN Dart ports of the function messages in cPerler.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_perler.dart';

/// [key] is a `ColourKey` (next-app/lib/perler/board.ts): white, cream, …
typedef CPerlerColourFn = String Function(String key);

/// [colour] is the bead's colour name (`colour(key)`), null for an empty peg.
typedef CPerlerCellFn = String Function(
  num row,
  num col,
  String? colour,
  bool ironed,
);

// ---- cPerler.colour ----
String _daColour(String key) =>
    const {
      'white': 'Hvid',
      'cream': 'Creme',
      'yellow': 'Gul',
      'orange': 'Orange',
      'red': 'Rød',
      'pink': 'Pink',
      'rose': 'Lyserød',
      'purple': 'Lilla',
      'lavender': 'Lavendel',
      'navy': 'Mørkeblå',
      'blue': 'Blå',
      'skyblue': 'Lyseblå',
      'teal': 'Turkis',
      'darkgreen': 'Mørkegrøn',
      'green': 'Grøn',
      'lime': 'Lysegrøn',
      'brown': 'Brun',
      'tan': 'Lysebrun',
      'grey': 'Grå',
      'black': 'Sort',
    }[key] ??
    key;
String _enColour(String key) =>
    const {
      'white': 'White',
      'cream': 'Cream',
      'yellow': 'Yellow',
      'orange': 'Orange',
      'red': 'Red',
      'pink': 'Pink',
      'rose': 'Light pink',
      'purple': 'Purple',
      'lavender': 'Lavender',
      'navy': 'Dark blue',
      'blue': 'Blue',
      'skyblue': 'Light blue',
      'teal': 'Turquoise',
      'darkgreen': 'Dark green',
      'green': 'Green',
      'lime': 'Light green',
      'brown': 'Brown',
      'tan': 'Light brown',
      'grey': 'Grey',
      'black': 'Black',
    }[key] ??
    key;
String _klColour(String key) =>
    const {
      'white': 'Qaqortoq',
      'cream': 'Qaqortuaannangajaq',
      'yellow': 'Sungaartoq',
      'orange': 'Orangesaaq',
      'red': 'Aappaluttoq',
      'pink': 'Aappalaartuaraq',
      'rose': 'Aappaluttuaraq qalipaaminnguaq',
      'purple': 'Violetti',
      'lavender': 'Violetti qalipaaminnguaq',
      'navy': 'Tungujortoq taartoq',
      'blue': 'Tungujortoq',
      'skyblue': 'Tungujortuaraq',
      'teal': 'Turkisi',
      'darkgreen': 'Qorsuk taartoq',
      'green': 'Qorsuk',
      'lime': 'Qorsuaraq',
      'brown': 'Kajortoq',
      'tan': 'Kajortuaraq',
      'grey': 'Qasertoq',
      'black': 'Qernertoq',
    }[key] ??
    key;

// ---- cPerler.cell ----
String _daCell(num row, num col, String? colour, bool ironed) =>
    'Række $row, kolonne $col: ${colour == null ? 'tom pind' : '${colour.toLowerCase()} perle${ironed ? ', strøget' : ''}'}';
String _enCell(num row, num col, String? colour, bool ironed) =>
    'Row $row, column $col: ${colour == null ? 'empty peg' : '${colour.toLowerCase()} bead${ironed ? ', ironed' : ''}'}';
String _klCell(num row, num col, String? colour, bool ironed) =>
    'Titarneq $row, tukimut $col: ${colour == null ? 'imaqanngitsoq' : 'sapangaq ${colour.toLowerCase()}${ironed ? ', nanerneqarsimasoq' : ''}'}';

// HAND-WRITTEN Dart ports of the function messages in cSignIn.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_sign_in.dart';

typedef CSignInToSeeFn = String Function(Object? a0);

// ---- cSignIn.toSee ----
// da (upstream, compiled): (what) => `for at se ${what}.`
// en (upstream, compiled): (what) => `to see ${what}.`
// kl (upstream, compiled): (what) => `${what} takuniarlugu.`
String _daToSee(Object? a0) => todoMessage('cSignIn.toSee', [a0]);
String _enToSee(Object? a0) => todoMessage('cSignIn.toSee', [a0]);
String _klToSee(Object? a0) => todoMessage('cSignIn.toSee', [a0]);

// HAND-WRITTEN Dart ports of the function messages in connect.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'connect.dart';

typedef ConnectWantsToFn = String Function(Object? a0);
typedef ConnectSignedInAsFn = String Function(Object? a0);
typedef ConnectReturnAfterFn = String Function(Object? a0);
typedef ConnectWhySignInFn = String Function(Object? a0);

// ---- connect.wantsTo ----
// da (upstream, compiled): (app) => `${app} vil gerne:`
// en (upstream, compiled): (app) => `${app} would like to:`
// kl (upstream, compiled): (app) => `${app} vil gerne:`
String _daWantsTo(Object? a0) => todoMessage('connect.wantsTo', [a0]);
String _enWantsTo(Object? a0) => todoMessage('connect.wantsTo', [a0]);
String _klWantsTo(Object? a0) => todoMessage('connect.wantsTo', [a0]);

// ---- connect.signedInAs ----
// da (upstream, compiled): (name) => `Logget ind som ${name}`
// en (upstream, compiled): (name) => `Signed in as ${name}`
// kl (upstream, compiled): (name) => `Logget ind som ${name}`
String _daSignedInAs(Object? a0) => todoMessage('connect.signedInAs', [a0]);
String _enSignedInAs(Object? a0) => todoMessage('connect.signedInAs', [a0]);
String _klSignedInAs(Object? a0) => todoMessage('connect.signedInAs', [a0]);

// ---- connect.returnAfter ----
// da (upstream, compiled): (app) => `Bagefter sendes du tilbage til ${app}.`
// en (upstream, compiled): (app) => `Afterwards you are sent back to ${app}.`
// kl (upstream, compiled): (app) => `Bagefter sendes du tilbage til ${app}.`
String _daReturnAfter(Object? a0) => todoMessage('connect.returnAfter', [a0]);
String _enReturnAfter(Object? a0) => todoMessage('connect.returnAfter', [a0]);
String _klReturnAfter(Object? a0) => todoMessage('connect.returnAfter', [a0]);

// ---- connect.whySignIn ----
// da (upstream, compiled): (app) => `${app} bruger din Theta-konto til at logge dig ind. Log ind her, s\xE5 sendes du videre til ${app}. F\xF8rste gang bliver du spurgt, hvad ${app} m\xE5 se.`
// en (upstream, compiled): (app) => `${app} uses your Theta account to sign you in. Sign in here and you are sent on to ${app}. The first time, you are asked what ${app} may see.`
// kl (upstream, compiled): (app) => `${app} bruger din Theta-konto til at logge dig ind. Log ind her, s\xE5 sendes du videre til ${app}. F\xF8rste gang bliver du spurgt, hvad ${app} m\xE5 se.`
String _daWhySignIn(Object? a0) => todoMessage('connect.whySignIn', [a0]);
String _enWhySignIn(Object? a0) => todoMessage('connect.whySignIn', [a0]);
String _klWhySignIn(Object? a0) => todoMessage('connect.whySignIn', [a0]);

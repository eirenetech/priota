// HAND-WRITTEN Dart ports of the function messages in connect.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'connect.dart';

typedef ConnectWantsToFn = String Function(String app);
typedef ConnectSignedInAsFn = String Function(String name);
typedef ConnectReturnAfterFn = String Function(String app);
typedef ConnectWhySignInFn = String Function(String app);

// ---- connect.wantsTo ----
String _daWantsTo(String app) => '$app vil gerne:';
String _enWantsTo(String app) => '$app would like to:';
String _klWantsTo(String app) => '$app kissaavoq:';

// ---- connect.signedInAs ----
String _daSignedInAs(String name) => 'Logget ind som $name';
String _enSignedInAs(String name) => 'Signed in as $name';
String _klSignedInAs(String name) =>
    '${klCase(name, '-tut', '-itut')} iserfigisimavutit';

// ---- connect.returnAfter ----
String _daReturnAfter(String app) => 'Bagefter sendes du tilbage til $app.';
String _enReturnAfter(String app) => 'Afterwards you are sent back to $app.';
String _klReturnAfter(String app) =>
    'Kingorna ${klCase(app, '-mut', '-imut')} uterteqqinneqassaatit.';

// ---- connect.whySignIn ----
String _daWhySignIn(String app) =>
    '$app bruger din Theta-konto til at logge dig ind. Log ind her, så sendes du videre til $app. Første gang bliver du spurgt, hvad $app må se.';
String _enWhySignIn(String app) =>
    '$app uses your Theta account to sign you in. Sign in here and you are sent on to $app. The first time, you are asked what $app may see.';
String _klWhySignIn(String app) =>
    '$app Theta-mi kontot atorlugu iserteqqissaatit. Maani iserit, taava ${klCase(app, '-mut', '-imut')} ingerlaqqissaatit. Siullermeerluni aperineqassaatit $app suut takusinnaanerai.';

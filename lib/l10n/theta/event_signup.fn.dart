// HAND-WRITTEN Dart ports of the function messages in eventSignup.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'event_signup.dart';

typedef EventSignupEmailSentFn = String Function(String email);
typedef EventSignupOrganizedByFn = String Function(String names);
typedef EventSignupSeatsLeftFn = String Function(num n);

// ---- eventSignup.emailSent ----
// da (upstream, compiled): (email) => `Vi har sendt en e-mail til ${email}. Tryk p\xE5 knappen i den for at bekr\xE6fte din tilmelding.`
// en (upstream, compiled): (email) => `We've sent an email to ${email}. Press the button in it to confirm your sign-up.`
// kl (upstream, compiled): (email) => `E-mail uunga nassiupparput: ${email}. Nalunaarnerit uppernarsarniarlugu attataasaq tassaniittoq tooruk.`
String _daEmailSent(String email) =>
    "Vi har sendt en e-mail til $email. Tryk på knappen i den for at bekræfte din tilmelding.";
String _enEmailSent(String email) =>
    "We've sent an email to $email. Press the button in it to confirm your sign-up.";
String _klEmailSent(String email) =>
    "E-mail uunga nassiupparput: $email. Nalunaarnerit uppernarsarniarlugu attataasaq tassaniittoq tooruk.";

// ---- eventSignup.organizedBy ----
// da (upstream, compiled): (names) => `Arrangeret af ${names}`
// en (upstream, compiled): (names) => `Organised by ${names}`
// kl (upstream, compiled): (names) => `Aaqqissuussisoq: ${names}`
String _daOrganizedBy(String names) => "Arrangeret af $names";
String _enOrganizedBy(String names) => "Organised by $names";
String _klOrganizedBy(String names) => "Aaqqissuussisoq: $names";

// ---- eventSignup.seatsLeft ----
// da (upstream, compiled): (n) => n === 1 ? "1 plads tilbage" : `${n} pladser tilbage`
// en (upstream, compiled): (n) => n === 1 ? "1 place left" : `${n} places left`
// kl (upstream, compiled): (n) => `${klNum(n, "-t", "-it")} inissat nunngutaat`
String _daSeatsLeft(num n) => n == 1 ? "1 plads tilbage" : "$n pladser tilbage";
String _enSeatsLeft(num n) => n == 1 ? "1 place left" : "$n places left";
String _klSeatsLeft(num n) => "${klNum(n, "-t", "-it")} inissat nunngutaat";

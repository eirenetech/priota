// HAND-WRITTEN Dart ports of the function messages in auth.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'auth.dart';

typedef AuthCodeSentFn = String Function(Object? a0);
typedef AuthNoMailFn = String Function(Object? a0);
typedef AuthPitchHeadlineFn = String Function(Object? a0);
typedef AuthConfirmationSentFn = String Function(Object? a0);
typedef AuthSignedInAsOtherFn = String Function(Object? a0, Object? a1);
typedef AuthInvitedToFn = String Function(Object? a0);
typedef AuthSignupCodeSentFn = String Function(Object? a0);
typedef AuthPrivacyNoteFn = String Function(Object? a0, Object? a1);

// ---- auth.codeSent ----
// da (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Hvis der findes en konto med den adresse, har vi sendt en mail til ", email, " med en seks-cifret kode." ] })
// en (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "If there's an account with that address, we've sent an email to ", email, " with a six-digit code." ] })
// kl (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Hvis der findes en konto med den adresse, har vi sendt en mail til ", email, " med en seks-cifret kode." ] })
String _daCodeSent(Object? a0) => todoMessage('auth.codeSent', [a0]);
String _enCodeSent(Object? a0) => todoMessage('auth.codeSent', [a0]);
String _klCodeSent(Object? a0) => todoMessage('auth.codeSent', [a0]);

// ---- auth.noMail ----
// da (upstream, compiled): (again) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Har du ikke modtaget en mail? ", again("Send igen") ] })
// en (upstream, compiled): (again) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Didn't get an email? ", again("Send again") ] })
// kl (upstream, compiled): (again) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "E-mail tigusimanngiliuk? ", again("Nassiuteqqiguk") ] })
String _daNoMail(Object? a0) => todoMessage('auth.noMail', [a0]);
String _enNoMail(Object? a0) => todoMessage('auth.noMail', [a0]);
String _klNoMail(Object? a0) => todoMessage('auth.noMail', [a0]);

// ---- auth.pitchHeadline ----
// da (upstream, compiled): (br) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Et demokratisk ejet,", br, "non-profit alternativ til eksisterende sociale medier" ] })
// en (upstream, compiled): (br) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "A democratically owned,", br, "non-profit alternative to today's social media" ] })
// kl (upstream, compiled): (br) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Et demokratisk ejet,", br, "non-profit alternativ til eksisterende sociale medier" ] })
String _daPitchHeadline(Object? a0) => todoMessage('auth.pitchHeadline', [a0]);
String _enPitchHeadline(Object? a0) => todoMessage('auth.pitchHeadline', [a0]);
String _klPitchHeadline(Object? a0) => todoMessage('auth.pitchHeadline', [a0]);

// ---- auth.confirmationSent ----
// da (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Vi har sendt en bekr\xE6ftelsesmail til ", email, ". Klik p\xE5 linket for at aktivere din konto." ] })
// en (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "We've sent a confirmation email to ", email, ". Click the link to activate your account." ] })
// kl (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Uppernarsaatitut e-mail uunga nassiupparput: ", email, ". Kontot aallartinniarlugu linki tooruk." ] })
String _daConfirmationSent(Object? a0) => todoMessage('auth.confirmationSent', [a0]);
String _enConfirmationSent(Object? a0) => todoMessage('auth.confirmationSent', [a0]);
String _klConfirmationSent(Object? a0) => todoMessage('auth.confirmationSent', [a0]);

// ---- auth.signedInAsOther ----
// da (upstream, compiled): (invited, name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Invitationen er til ", invited, ", men du er logget ind som ", name, ". Log ud for at oprette en konto til invitationen." ] })
// en (upstream, compiled): (invited, name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "The invitation is for ", invited, ", but you're signed in as ", name, ". Sign out to create an account for the invitation." ] })
// kl (upstream, compiled): (invited, name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Invitationen er til ", invited, ", men du er logget ind som ", name, ". Log ud for at oprette en konto til invitationen." ] })
String _daSignedInAsOther(Object? a0, Object? a1) => todoMessage('auth.signedInAsOther', [a0, a1]);
String _enSignedInAsOther(Object? a0, Object? a1) => todoMessage('auth.signedInAsOther', [a0, a1]);
String _klSignedInAsOther(Object? a0, Object? a1) => todoMessage('auth.signedInAsOther', [a0, a1]);

// ---- auth.invitedTo ----
// da (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Du er inviteret til ", group, ". Opret en konto for at blive medlem." ] })
// en (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "You've been invited to ", group, ". Create an account to join." ] })
// kl (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Uunga qaaqqusaavutit: ", group, ". Ilaasortanngorniarlutit kontomik pilersitsigit." ] })
String _daInvitedTo(Object? a0) => todoMessage('auth.invitedTo', [a0]);
String _enInvitedTo(Object? a0) => todoMessage('auth.invitedTo', [a0]);
String _klInvitedTo(Object? a0) => todoMessage('auth.invitedTo', [a0]);

// ---- auth.signupCodeSent ----
// da (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Vi har sendt en mail til ", email, " med en seks-cifret kode. Skriv den her for at g\xF8re din konto f\xE6rdig." ] })
// en (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "We've sent an email to ", email, " with a six-digit code. Enter it here to finish your account." ] })
// kl (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Vi har sendt en mail til ", email, " med en seks-cifret kode. Skriv den her for at g\xF8re din konto f\xE6rdig." ] })
String _daSignupCodeSent(Object? a0) => todoMessage('auth.signupCodeSent', [a0]);
String _enSignupCodeSent(Object? a0) => todoMessage('auth.signupCodeSent', [a0]);
String _klSignupCodeSent(Object? a0) => todoMessage('auth.signupCodeSent', [a0]);

// ---- auth.privacyNote ----
// da (upstream, compiled): (policy, terms) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "N\xE5r du opretter en konto, accepterer du vores ", terms("vilk\xE5r for brug"), ", og vi behandler dine oplysninger som beskrevet i vores ", policy("privatlivspolitik"), "." ] })
// en (upstream, compiled): (policy, terms) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "When you create an account, you accept our ", terms("terms of use"), ", and we process your information as described in our ", policy("privacy policy"), "." ] })
// kl (upstream, compiled): (policy, terms) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "N\xE5r du opretter en konto, accepterer du vores ", terms("vilk\xE5r for brug"), ", og vi behandler dine oplysninger som beskrevet i vores ", policy("privatlivspolitik"), "." ] })
String _daPrivacyNote(Object? a0, Object? a1) => todoMessage('auth.privacyNote', [a0, a1]);
String _enPrivacyNote(Object? a0, Object? a1) => todoMessage('auth.privacyNote', [a0, a1]);
String _klPrivacyNote(Object? a0, Object? a1) => todoMessage('auth.privacyNote', [a0, a1]);

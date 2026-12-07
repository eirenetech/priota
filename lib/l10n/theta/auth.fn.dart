// HAND-WRITTEN Dart ports of the function messages in auth.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'auth.dart';

/// Upstream `LinkFn`: the caller turns the given words into a link (or a
/// button), e.g. `(text) => RichSpan.link(text, '/privatliv')`.
typedef AuthLinkFn = RichSpan Function(String text);

typedef AuthCodeSentFn = RichMsg Function(RichSpan email);
typedef AuthNoMailFn = RichMsg Function(AuthLinkFn again);

/// [br] is the line break (upstream `<br />`), e.g. `RichSpan.text('\n')`.
typedef AuthPitchHeadlineFn = RichMsg Function(RichSpan br);
typedef AuthConfirmationSentFn = RichMsg Function(RichSpan email);
typedef AuthSignedInAsOtherFn = RichMsg Function(RichSpan invited, RichSpan name);
typedef AuthInvitedToFn = RichMsg Function(RichSpan group);
typedef AuthSignupCodeSentFn = RichMsg Function(RichSpan email);
typedef AuthPrivacyNoteFn = RichMsg Function(AuthLinkFn policy, AuthLinkFn terms);

RichSpan _t(String s) => RichSpan.text(s);

// ---- auth.codeSent ----
RichMsg _daCodeSent(RichSpan email) => RichMsg([
      _t('Hvis der findes en konto med den adresse, har vi sendt en mail til '),
      email,
      _t(' med en seks-cifret kode.'),
    ]);
RichMsg _enCodeSent(RichSpan email) => RichMsg([
      _t("If there's an account with that address, we've sent an email to "),
      email,
      _t(' with a six-digit code.'),
    ]);
RichMsg _klCodeSent(RichSpan email) => RichMsg([
      _t('Najugaq taanna kontoqarfiuppat '),
      email,
      _t('-mut kodimik kisitsisinik arfinilinnik imalimmik e-mailimik nassiussaqarpugut.'),
    ]);

// ---- auth.noMail ----
RichMsg _daNoMail(AuthLinkFn again) => RichMsg([_t('Har du ikke modtaget en mail? '), again('Send igen')]);
RichMsg _enNoMail(AuthLinkFn again) => RichMsg([_t("Didn't get an email? "), again('Send again')]);
RichMsg _klNoMail(AuthLinkFn again) => RichMsg([_t('E-mail tigusimanngiliuk? '), again('Nassiuteqqiguk')]);

// ---- auth.pitchHeadline ----
RichMsg _daPitchHeadline(RichSpan br) => RichMsg([
      _t('Et demokratisk ejet,'),
      br,
      _t('non-profit alternativ til eksisterende sociale medier'),
    ]);
RichMsg _enPitchHeadline(RichSpan br) => RichMsg([
      _t('A democratically owned,'),
      br,
      _t("non-profit alternative to today's social media"),
    ]);
RichMsg _klPitchHeadline(RichSpan br) => RichMsg([
      _t('Inuiaqatigiinnit piginneqartoq,'),
      br,
      _t('iluanaarniutiginngitsoq, inunnut attaveqaatinut pioreersunut taarsiullugu'),
    ]);

// ---- auth.confirmationSent ----
RichMsg _daConfirmationSent(RichSpan email) => RichMsg([
      _t('Vi har sendt en bekræftelsesmail til '),
      email,
      _t('. Klik på linket for at aktivere din konto.'),
    ]);
RichMsg _enConfirmationSent(RichSpan email) => RichMsg([
      _t("We've sent a confirmation email to "),
      email,
      _t('. Click the link to activate your account.'),
    ]);
RichMsg _klConfirmationSent(RichSpan email) => RichMsg([
      _t('Uppernarsaatitut e-mail uunga nassiupparput: '),
      email,
      _t('. Kontot aallartinniarlugu linki tooruk.'),
    ]);

// ---- auth.signedInAsOther ----
RichMsg _daSignedInAsOther(RichSpan invited, RichSpan name) => RichMsg([
      _t('Invitationen er til '),
      invited,
      _t(', men du er logget ind som '),
      name,
      _t('. Log ud for at oprette en konto til invitationen.'),
    ]);
RichMsg _enSignedInAsOther(RichSpan invited, RichSpan name) => RichMsg([
      _t('The invitation is for '),
      invited,
      _t(", but you're signed in as "),
      name,
      _t('. Sign out to create an account for the invitation.'),
    ]);
RichMsg _klSignedInAsOther(RichSpan invited, RichSpan name) => RichMsg([
      _t('Qaaqqusissut '),
      invited,
      _t('-mut tunngavoq, kisianni '),
      name,
      _t('-tut isersimavutit. Qaaqqusissummut kontomik pilersitsiniaruit anigit.'),
    ]);

// ---- auth.invitedTo ----
RichMsg _daInvitedTo(RichSpan group) =>
    RichMsg([_t('Du er inviteret til '), group, _t('. Opret en konto for at blive medlem.')]);
RichMsg _enInvitedTo(RichSpan group) =>
    RichMsg([_t("You've been invited to "), group, _t('. Create an account to join.')]);
RichMsg _klInvitedTo(RichSpan group) =>
    RichMsg([_t('Uunga qaaqqusaavutit: '), group, _t('. Ilaasortanngorniarlutit kontomik pilersitsigit.')]);

// ---- auth.signupCodeSent ----
RichMsg _daSignupCodeSent(RichSpan email) => RichMsg([
      _t('Vi har sendt en mail til '),
      email,
      _t(' med en seks-cifret kode. Skriv den her for at gøre din konto færdig.'),
    ]);
RichMsg _enSignupCodeSent(RichSpan email) => RichMsg([
      _t("We've sent an email to "),
      email,
      _t(' with a six-digit code. Enter it here to finish your account.'),
    ]);
RichMsg _klSignupCodeSent(RichSpan email) => RichMsg([
      email,
      _t('-mut kodimik kisitsisinik arfinilinnik imalimmik e-mailimik nassiussaqarpugut. Kontot naammassiniarlugu maani allaguk.'),
    ]);

// ---- auth.privacyNote ----
RichMsg _daPrivacyNote(AuthLinkFn policy, AuthLinkFn terms) => RichMsg([
      _t('Når du opretter en konto, accepterer du vores '),
      terms('vilkår for brug'),
      _t(', og vi behandler dine oplysninger som beskrevet i vores '),
      policy('privatlivspolitik'),
      _t('.'),
    ]);
RichMsg _enPrivacyNote(AuthLinkFn policy, AuthLinkFn terms) => RichMsg([
      _t('When you create an account, you accept our '),
      terms('terms of use'),
      _t(', and we process your information as described in our '),
      policy('privacy policy'),
      _t('.'),
    ]);
RichMsg _klPrivacyNote(AuthLinkFn policy, AuthLinkFn terms) => RichMsg([
      _t('Kontomik pilersitsiguit '),
      terms('atuinermut piumasaqaatitsinnut'),
      _t(' akuersivutit, paasissutissatillu '),
      policy('namminermut paasissutissat pillugit politikkitsinni'),
      _t(' allaqqasut malillugit suliarissavavut.'),
    ]);

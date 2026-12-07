// HAND-WRITTEN Dart ports of the function messages in launchCreate.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'launch_create.dart';

typedef LaunchCreateCodeSentToFn = RichMsg Function(RichSpan email);

// ---- launchCreate.codeSentTo ----
// da (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Vi har sendt en kode til ", email, "." ] })
// en (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "We've sent a code to ", email, "." ] })
// kl (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Vi har sendt en kode til ", email, "." ] })
RichMsg _daCodeSentTo(RichSpan email) => RichMsg([
  const RichSpan.text('Vi har sendt en kode til '),
  email,
  const RichSpan.text('.'),
]);
RichMsg _enCodeSentTo(RichSpan email) => RichMsg([
  const RichSpan.text("We've sent a code to "),
  email,
  const RichSpan.text('.'),
]);
RichMsg _klCodeSentTo(RichSpan email) => RichMsg([
  const RichSpan.text('Kodi uunga nassiupparput: '),
  email,
  const RichSpan.text('.'),
]);

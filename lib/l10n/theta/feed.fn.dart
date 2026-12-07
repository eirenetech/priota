// HAND-WRITTEN Dart ports of the function messages in feed.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'feed.dart';

typedef FeedNewPostsFn = String Function(num n);

/// [explore] makes the "Udforsk grupper" link from its text.
typedef FeedEmptyHintFn = RichMsg Function(
  RichSpan Function(String text) explore,
);

// ---- feed.newPosts ----
// da (upstream, compiled): (n) => n === 1 ? "1 nyt opslag" : `${n} nye opslag`
// en (upstream, compiled): (n) => n === 1 ? "1 new post" : `${n} new posts`
// kl (upstream, compiled): (n) => n === 1 ? "allagarsiussaq nutaaq 1" : `allagarsiussat nutaat ${n}`
String _daNewPosts(num n) => n == 1 ? '1 nyt opslag' : '$n nye opslag';
String _enNewPosts(num n) => n == 1 ? '1 new post' : '$n new posts';
String _klNewPosts(num n) =>
    n == 1 ? 'allagarsiussaq nutaaq 1' : 'allagarsiussat nutaat $n';

// ---- feed.emptyHint ----
// da (upstream, compiled): (explore) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ explore("Udforsk grupper"), " ", "og find f\xE6llesskaber at f\xF8lge med i." ] })
// en (upstream, compiled): (explore) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ explore("Explore groups"), " ", "and find communities to follow." ] })
// kl (upstream, compiled): (explore) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ explore("Eqimattat misissukkit"), " ", "peqatigiinnerillu malinnaaffigisassatit nassaarikkit." ] })
RichMsg _daEmptyHint(RichSpan Function(String text) explore) => RichMsg([
  explore('Udforsk grupper'),
  const RichSpan.text(' og find fællesskaber at følge med i.'),
]);
RichMsg _enEmptyHint(RichSpan Function(String text) explore) => RichMsg([
  explore('Explore groups'),
  const RichSpan.text(' and find communities to follow.'),
]);
RichMsg _klEmptyHint(RichSpan Function(String text) explore) => RichMsg([
  explore('Eqimattat misissukkit'),
  const RichSpan.text(' peqatigiinnerillu malinnaaffigisassatit nassaarikkit.'),
]);

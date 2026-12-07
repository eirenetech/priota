// HAND-WRITTEN Dart ports of the function messages in feed.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'feed.dart';

typedef FeedNewPostsFn = String Function(Object? a0);
typedef FeedEmptyHintFn = String Function(Object? a0);

// ---- feed.newPosts ----
// da (upstream, compiled): (n) => n === 1 ? "1 nyt opslag" : `${n} nye opslag`
// en (upstream, compiled): (n) => n === 1 ? "1 new post" : `${n} new posts`
// kl (upstream, compiled): (n) => n === 1 ? "allagarsiussaq nutaaq 1" : `allagarsiussat nutaat ${n}`
String _daNewPosts(Object? a0) => todoMessage('feed.newPosts', [a0]);
String _enNewPosts(Object? a0) => todoMessage('feed.newPosts', [a0]);
String _klNewPosts(Object? a0) => todoMessage('feed.newPosts', [a0]);

// ---- feed.emptyHint ----
// da (upstream, compiled): (explore) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ explore("Udforsk grupper"), " ", "og find f\xE6llesskaber at f\xF8lge med i." ] })
// en (upstream, compiled): (explore) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ explore("Explore groups"), " ", "and find communities to follow." ] })
// kl (upstream, compiled): (explore) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ explore("Eqimattat misissukkit"), " ", "peqatigiinnerillu malinnaaffigisassatit nassaarikkit." ] })
String _daEmptyHint(Object? a0) => todoMessage('feed.emptyHint', [a0]);
String _enEmptyHint(Object? a0) => todoMessage('feed.emptyHint', [a0]);
String _klEmptyHint(Object? a0) => todoMessage('feed.emptyHint', [a0]);

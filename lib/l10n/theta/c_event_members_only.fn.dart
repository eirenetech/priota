// HAND-WRITTEN Dart ports of the function messages in cEventMembersOnly.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_event_members_only.dart';

typedef CEventMembersOnlyTitleOneFn = String Function(Object? a0);
typedef CEventMembersOnlyBodyOneFn = String Function(Object? a0);

// ---- cEventMembersOnly.titleOne ----
// da (upstream, compiled): (group) => `Kun for medlemmer af ${group}`
// en (upstream, compiled): (group) => `For members of ${group} only`
// kl (upstream, compiled): (group) => `${group}: ilaasortanuinnaq`
String _daTitleOne(Object? a0) => todoMessage('cEventMembersOnly.titleOne', [a0]);
String _enTitleOne(Object? a0) => todoMessage('cEventMembersOnly.titleOne', [a0]);
String _klTitleOne(Object? a0) => todoMessage('cEventMembersOnly.titleOne', [a0]);

// ---- cEventMembersOnly.bodyOne ----
// da (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "For at se begivenheden skal du tilmelde dig gruppen ", group, "." ] })
// en (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "To see the event, join the group ", group, "." ] })
// kl (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Pisussaq takuniarlugu eqimattanut ", group, " ilaasortanngorit." ] })
String _daBodyOne(Object? a0) => todoMessage('cEventMembersOnly.bodyOne', [a0]);
String _enBodyOne(Object? a0) => todoMessage('cEventMembersOnly.bodyOne', [a0]);
String _klBodyOne(Object? a0) => todoMessage('cEventMembersOnly.bodyOne', [a0]);

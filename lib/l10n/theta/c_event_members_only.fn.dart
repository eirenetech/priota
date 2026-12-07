// HAND-WRITTEN Dart ports of the function messages in cEventMembersOnly.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_event_members_only.dart';

typedef CEventMembersOnlyTitleOneFn = String Function(String group);
typedef CEventMembersOnlyBodyOneFn = RichMsg Function(RichSpan group);

// ---- cEventMembersOnly.titleOne ----
String _daTitleOne(String group) => 'Kun for medlemmer af $group';
String _enTitleOne(String group) => 'For members of $group only';
String _klTitleOne(String group) => '$group: ilaasortanuinnaq';

// ---- cEventMembersOnly.bodyOne ----
RichMsg _daBodyOne(RichSpan group) => RichMsg([
      const RichSpan.text('For at se begivenheden skal du tilmelde dig gruppen '),
      group,
      const RichSpan.text('.'),
    ]);
RichMsg _enBodyOne(RichSpan group) =>
    RichMsg([const RichSpan.text('To see the event, join the group '), group, const RichSpan.text('.')]);
RichMsg _klBodyOne(RichSpan group) => RichMsg([
      const RichSpan.text('Pisussaq takuniarlugu eqimattanut '),
      group,
      const RichSpan.text(' ilaasortanngorit.'),
    ]);

// Who a conversation is with and what to call it, as
// next-app/app/beskeder/participants.ts upstream.

import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/dms.dart';

/// A function message's answer as text, whether it is ported as a `String`
/// or (for a sentence upstream writes in JSX) as a [RichMsg].
String msgText(Object? v) => switch (v) {
  RichMsg m => m.plain,
  String s => s,
  null => '',
  _ => v.toString(),
};

/// A function message's answer as a widget: links and bold words kept when
/// it is a [RichMsg].
Widget msgWidget(
  Object? v, {
  TextStyle? style,
  TextAlign? textAlign,
  int? maxLines,
}) => v is RichMsg
    ? RichMessageText(v, style: style, textAlign: textAlign)
    : Text(
        msgText(v),
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
      );

/// A person's label; never empty.
String personName(UserSummary? user, DmsMessages t) {
  final n = user?.name?.trim() ?? '';
  return n.isEmpty ? t.unknownPerson : n;
}

/// First whitespace-separated token of a display name.
String firstName(String displayName) {
  final parts = displayName.trim().split(RegExp(r'\s+'));
  return parts.isEmpty || parts.first.isEmpty ? displayName : parts.first;
}

/// The others in the room: the viewer's own seat left out.
List<UserSummary> otherParticipants(List<Participant> participants) => [
  for (final p in participants)
    if (!p.isSelf) p.user,
];

/// Who a request is from: whoever brought the viewer in, or in a 1:1 the
/// one other person.
UserSummary? requestSender(Conversation c) {
  final added = c.addedBy;
  if (added != null) return added;
  final others = otherParticipants(c.participants);
  return !c.isGroup && others.length == 1 ? others.first : null;
}

class TitleParticipants {
  TitleParticipants(this.users, {required this.allLeft, required this.deleted});

  final List<UserSummary> users;
  final bool allLeft;
  final bool deleted;
}

/// The others still here or, when every one has left, those who were.
TitleParticipants titleParticipants(Conversation c) {
  final here = otherParticipants(c.participants);
  if (here.isNotEmpty) {
    return TitleParticipants(here, allLeft: false, deleted: false);
  }
  final gone = otherParticipants(c.formerParticipants);
  final deleted = gone.isEmpty && c.deletedParticipantCount > 0;
  return TitleParticipants(
    gone,
    allLeft: gone.isNotEmpty || deleted,
    deleted: deleted,
  );
}

String participantNames(
  List<UserSummary> users,
  DmsMessages t, {
  bool firstNameOnly = false,
}) {
  if (users.isEmpty) return t.noParticipants;
  return users
      .map((u) {
        final n = personName(u, t);
        return firstNameOnly ? firstName(n) : n;
      })
      .join(', ');
}

/// "Anna Andersen (dig)": a note to self, as the picker offers it.
String yourselfLabel(UserSummary? user, DmsMessages t) =>
    msgText(t.yourself(personName(user, t)));

int _everOthers(Conversation c) =>
    otherParticipants(c.participants).length +
    otherParticipants(c.formerParticipants).length +
    c.deletedParticipantCount;

/// What to call a conversation, everywhere one is labelled: its name, or
/// the participants.
String conversationTitle(
  Conversation c,
  DmsMessages t, {
  bool firstNameOnly = false,
  bool ignoreName = false,
}) {
  final named = ignoreName ? null : c.name?.trim();
  if (named != null && named.isNotEmpty) return named;
  if (c.isSelfConversation) {
    final me = c.self;
    return firstNameOnly
        ? msgText(t.yourself(firstName(personName(me, t))))
        : yourselfLabel(me, t);
  }
  final title = titleParticipants(c);
  if (title.deleted) return t.deletedPerson;
  if (c.isGroup && _everOthers(c) < 2) return t.newGroupChat;
  return participantNames(title.users, t, firstNameOnly: firstNameOnly);
}

/// `?til-ids=7,9`: the ids in order, each once.
List<int> parseRecipientIds(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  final seen = <int>{};
  for (final s in raw.split(',')) {
    if (RegExp(r'^\d+$').hasMatch(s)) seen.add(int.parse(s));
  }
  return seen.toList();
}

/// The most people a conversation can hold, the viewer included.
const kMaxParticipants = 100;
const kMaxOthers = kMaxParticipants - 1;

// The composer's rules that are not widgets: series dates
// (next-app/lib/eventDates.ts), the invitation list's parser
// (lib/inviteEmails.ts) and what the "Offentlig begivenhed" switch means
// (EventComposer's `publicityOf`).

import 'package:priota/core/api/models.dart';

const maxSeriesDates = 52;
const maxInvitees = 5000;

DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// The same calendar day a year later.
DateTime yearAfter(DateTime d) => DateTime(d.year + 1, d.month, d.day);

/// How many dates a series from [start] to [until] (both days) has.
int seriesDateCount(DateTime start, String repeat, DateTime until) {
  final first = _day(start);
  final last = _day(until);
  if (last.isBefore(first)) return 0;
  final days = last.difference(first).inDays;
  final step = switch (repeat) {
    'weekly' => 7,
    'biweekly' => 14,
    'triweekly' => 21,
    _ => 0,
  };
  if (step > 0) return days ~/ step + 1;
  // Monthly: the same weekday in the same week of the month (the 2nd Tuesday).
  final nth = ((first.day - 1) ~/ 7) + 1;
  var count = 0;
  for (var i = 0; ; i++) {
    final month = DateTime.utc(first.year, first.month + i, 1);
    if (month.isAfter(last)) return count;
    final offset = (first.weekday - month.weekday + 7) % 7;
    final date = 1 + offset + (nth - 1) * 7;
    final day = DateTime.utc(month.year, month.month, date);
    if (day.month == month.month && !day.isAfter(last)) count++;
  }
}

/// `range`: the end is not after the first date or more than a year on;
/// `oneDate`: the series would have only one date. Null: fine.
String? repeatUntilProblem(DateTime start, String repeat, DateTime? until) {
  if (until == null) return 'range';
  final first = _day(start);
  final last = _day(until);
  final limit = _day(yearAfter(start));
  if (!(last.isAfter(first) && !last.isAfter(limit))) return 'range';
  return seriesDateCount(start, repeat, until) < 2 ? 'oneDate' : null;
}

class ParsedInviteEmails {
  const ParsedInviteEmails(this.valid, this.invalid, this.duplicates);

  final List<String> valid;

  /// Line number and the entries on it that are not addresses.
  final List<(int, List<String>)> invalid;

  /// The address, its line and the line it first stood on.
  final List<(String, int, int)> duplicates;
}

final _separators = RegExp(r'[\s,;]+');
final _lines = RegExp(r'\r?\n');
final _email = RegExp(
  r"^(?!\.)(?!.*\.\.)([a-z0-9_'+\-.]*)[a-z0-9_+-]@([a-z0-9][a-z0-9-]*\.)+[a-z]{2,}$",
);
final _wrapping = RegExp(r'''^[<"']+|[>"']+$''');
final _named = RegExp(r'(?:"[^"]*"|[^,;<>"])*<([^<>\s]+)>');

/// Addresses pasted any which way: comma, semicolon, space or line break,
/// `Navn <adresse>` too. Lower-cased; a repeat is kept once.
ParsedInviteEmails parseInviteEmails(String text) {
  final valid = <String>[];
  final invalid = <(int, List<String>)>[];
  final duplicates = <(String, int, int)>[];
  final firstLine = <String, int>{};
  final lines = text.split(_lines);
  for (var i = 0; i < lines.length; i++) {
    final line = i + 1;
    final bad = <String>[];
    final cleaned = lines[i].replaceAllMapped(_named, (m) => ' ${m[1]} ');
    for (final raw in cleaned.split(_separators)) {
      final entry = raw.trim().replaceAll(_wrapping, '').trim();
      if (entry.isEmpty) continue;
      final email = entry.toLowerCase();
      if (!_email.hasMatch(email)) {
        bad.add(entry);
        continue;
      }
      final first = firstLine[email];
      if (first != null) {
        duplicates.add((email, line, first));
        continue;
      }
      firstLine[email] = line;
      valid.add(email);
    }
    if (bad.isNotEmpty) invalid.add((line, bad));
  }
  return ParsedInviteEmails(valid, invalid, duplicates);
}

/// `invalid`, `tooMany` or null.
String? inviteListProblem(ParsedInviteEmails p) {
  if (p.invalid.isNotEmpty) return 'invalid';
  if (p.valid.length > maxInvitees) return 'tooMany';
  return null;
}

/// What the "Offentlig begivenhed" switch would do with these groups.
class Publicity {
  const Publicity({
    required this.somePublicGroup,
    required this.everyKnown,
    required this.notAllowed,
    required this.signupBlocked,
  });

  factory Publicity.of(List<int> groupIds, List<Group> myGroups) {
    final hosting = [
      for (final id in groupIds) myGroups.where((g) => g.id == id).firstOrNull,
    ];
    final everyKnown = hosting.isNotEmpty && hosting.every((g) => g != null);
    final somePublic = hosting.any((g) => g?.privacyLevel == 'public_group');
    final someAllows = hosting.any((g) => g?.raw['allowPublicPosts'] == true);
    return Publicity(
      somePublicGroup: somePublic,
      everyKnown: everyKnown,
      notAllowed: everyKnown && !somePublic && !someAllows,
      signupBlocked: everyKnown && !someAllows,
    );
  }

  final bool somePublicGroup;
  final bool everyKnown;

  /// Every group known, none public and none allowing public events.
  final bool notAllowed;

  /// Open sign-up needs a group that allows public posts.
  final bool signupBlocked;
}

/// The viewer is an active admin of [groupId].
bool administers(List<Group> myGroups, int? groupId) => myGroups.any(
  (g) =>
      g.id == groupId &&
      g.membershipStatus == 'active' &&
      g.membershipRole == 'admin',
);

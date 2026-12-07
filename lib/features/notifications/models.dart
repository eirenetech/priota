import 'package:priota/core/api/models.dart';

/// The parts of a `Notification` the core [AppNotification] does not parse.
extension NotificationExtras on AppNotification {
  List<UserSummary> get otherActors => [
    if (raw['otherActors'] is List)
      for (final a in (raw['otherActors'] as List).whereType<Json>())
        UserSummary.fromJson(a),
  ];

  String? get groupCoverImageUrl => raw['groupCoverImageUrl'] is String
      ? raw['groupCoverImageUrl'] as String
      : null;

  /// A connected app's message: its name and logo (`AppIdentity`).
  ({String name, String? logoUrl})? get app {
    final a = raw['app'];
    if (a is! Json) return null;
    return (
      name: a['name'] is String ? a['name'] as String : '',
      logoUrl: a['logoUrl'] is String ? a['logoUrl'] as String : null,
    );
  }

  /// What was reacted with, newest first.
  List<({String emoji, String? url})> get reactionEmojis => [
    if (raw['reactionEmojis'] is List)
      for (final e in (raw['reactionEmojis'] as List).whereType<Json>())
        (
          emoji: e['emoji'] is String ? e['emoji'] as String : '',
          url: e['url'] is String ? e['url'] as String : null,
        ),
  ];

  bool get canMarkRead => can['markRead'] ?? false;
  bool get canDelete => can['delete'] ?? false;
  bool get canMuteOptions => can['muteOptions'] ?? false;
}

/// `NotificationMuteOptions`: what "Vis mig mindre som dette" offers for one
/// row, and how each stands now.
class NotificationMuteOptions {
  NotificationMuteOptions({this.category, this.post, this.event, this.group});

  factory NotificationMuteOptions.fromJson(Json j) {
    final c = j['category'];
    final p = j['post'];
    final e = j['event'];
    final g = j['group'];
    return NotificationMuteOptions(
      category: c is Json
          ? MuteCategory(
              key: c['key'] is String ? c['key'] as String : '',
              push: c['push'] == true,
              inApp: c['inApp'] is bool ? c['inApp'] as bool : null,
              email: c['email'] == true,
            )
          : null,
      post: p is Json
          ? MutePost(
              id: (p['id'] as num?)?.toInt() ?? 0,
              excerpt: p['excerpt'] is String ? p['excerpt'] as String : null,
              muted: p['muted'] == true,
            )
          : null,
      event: e is Json
          ? MuteNamed(
              id: (e['id'] as num?)?.toInt() ?? 0,
              name: e['title'] is String ? e['title'] as String : '',
              muted: e['muted'] == true,
            )
          : null,
      group: g is Json
          ? MuteNamed(
              id: (g['id'] as num?)?.toInt() ?? 0,
              name: g['name'] is String ? g['name'] as String : '',
              muted: g['muted'] == true,
            )
          : null,
    );
  }

  final MuteCategory? category;
  final MutePost? post;
  final MuteNamed? event;
  final MuteNamed? group;

  bool get offersAny =>
      category != null || post != null || event != null || group != null;
}

class MuteCategory {
  MuteCategory({
    required this.key,
    required this.push,
    required this.inApp,
    required this.email,
  });

  /// A `NotificationCategory`: activity, reactions, mentions, groups, …
  final String key;
  final bool push;

  /// Null where the type has no bell channel (`messages`).
  final bool? inApp;
  final bool email;
}

class MutePost {
  MutePost({required this.id, this.excerpt, required this.muted});
  final int id;
  final String? excerpt;
  final bool muted;
}

class MuteNamed {
  MuteNamed({required this.id, required this.name, required this.muted});
  final int id;
  final String name;
  final bool muted;
}

/// The dialog's ticks (upstream `MuteDraft`). A ticked channel is one to turn
/// OFF; `inApp` stays false where there is no bell channel.
class MuteDraft {
  const MuteDraft({
    this.push = false,
    this.inApp = false,
    this.email = false,
    this.post = false,
    this.event = false,
    this.group = false,
  });

  factory MuteDraft.of(NotificationMuteOptions o) => MuteDraft(
    push: o.category?.push == false,
    inApp: o.category?.inApp == false,
    email: o.category?.email == false,
    post: o.post?.muted ?? false,
    event: o.event?.muted ?? false,
    group: o.group?.muted ?? false,
  );

  final bool push;
  final bool inApp;
  final bool email;
  final bool post;
  final bool event;
  final bool group;

  MuteDraft copyWith({
    bool? push,
    bool? inApp,
    bool? email,
    bool? post,
    bool? event,
    bool? group,
  }) => MuteDraft(
    push: push ?? this.push,
    inApp: inApp ?? this.inApp,
    email: email ?? this.email,
    post: post ?? this.post,
    event: event ?? this.event,
    group: group ?? this.group,
  );
}

/// Only what changed (upstream `muteOptionsPatch`), so "Gem" with nothing
/// touched writes nothing and an option not offered is never named. Null when
/// there is nothing to send.
Map<String, Object>? muteOptionsPatch(NotificationMuteOptions o, MuteDraft d) {
  final patch = <String, Object>{};
  final c = o.category;
  if (c != null) {
    final category = <String, bool>{};
    if (!d.push != c.push) category['push'] = !d.push;
    if (c.inApp != null && !d.inApp != c.inApp) category['inApp'] = !d.inApp;
    if (!d.email != c.email) category['email'] = !d.email;
    if (category.isNotEmpty) patch['category'] = category;
  }
  if (o.post != null && d.post != o.post!.muted) patch['post'] = d.post;
  if (o.event != null && d.event != o.event!.muted) patch['event'] = d.event;
  if (o.group != null && d.group != o.group!.muted) patch['group'] = d.group;
  return patch.isEmpty ? null : patch;
}

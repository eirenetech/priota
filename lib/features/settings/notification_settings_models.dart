// Models for /indstillinger/notifikationer and /email-indstillinger/{token}
// (`NotificationPreferences`, `GroupNotificationOverride`, `PushSubscription`,
// `EmailPreferences` in .upstream/theta/backend/openapi.json), and the group-override rules
// ported from upstream's components/GroupNotificationSettings.tsx.

import 'package:priota/core/api/models.dart';

bool? _nb(Object? v) => v is bool ? v : null;

/// The account-wide preferences. [raw] holds every boolean switch by its API
/// name (`pushActivity`, `emailNews`, `dailyDigest`, …).
class NotificationPreferences {
  NotificationPreferences({
    required this.raw,
    required this.digestHour,
    this.quietHoursStart,
    this.quietHoursEnd,
    required this.groupOverrides,
    this.canUpdate = true,
  });

  factory NotificationPreferences.fromJson(Json j) {
    final can = j['can'];
    return NotificationPreferences(
      raw: j,
      digestHour: j['digestHour'] is num ? (j['digestHour'] as num).toInt() : 8,
      quietHoursStart: j['quietHoursStart'] is num
          ? (j['quietHoursStart'] as num).toInt()
          : null,
      quietHoursEnd: j['quietHoursEnd'] is num
          ? (j['quietHoursEnd'] as num).toInt()
          : null,
      groupOverrides: [
        if (j['groupOverrides'] is List)
          for (final o in (j['groupOverrides'] as List).whereType<Json>())
            GroupNotificationOverride.fromJson(o),
      ],
      canUpdate: can is Json ? can['update'] != false : true,
    );
  }

  final Json raw;
  final int digestHour;
  final int? quietHoursStart;
  final int? quietHoursEnd;
  final List<GroupNotificationOverride> groupOverrides;
  final bool canUpdate;

  /// A boolean switch by its API name; absent reads as off.
  bool flag(String field) => raw[field] == true;

  bool get dailyDigest => flag('dailyDigest');

  NotificationPreferences withOverride(
    int groupId,
    GroupNotificationOverride? next,
  ) {
    final rest = groupOverrides.where((o) => o.groupId != groupId).toList();
    if (next != null) rest.add(next);
    rest.sort((a, b) => a.groupId.compareTo(b.groupId));
    return NotificationPreferences(
      raw: raw,
      digestHour: digestHour,
      quietHoursStart: quietHoursStart,
      quietHoursEnd: quietHoursEnd,
      groupOverrides: rest,
      canUpdate: canUpdate,
    );
  }
}

/// One group's row. `null` in a field means "follow my account-wide setting".
class GroupNotificationOverride {
  GroupNotificationOverride({
    required this.groupId,
    this.group,
    required this.draft,
    this.canRemove = true,
  });

  factory GroupNotificationOverride.fromJson(Json j) {
    final can = j['can'];
    return GroupNotificationOverride(
      groupId: j['groupId'] is num ? (j['groupId'] as num).toInt() : 0,
      group: GroupSummary.maybe(j['group']),
      draft: GroupOverrideDraft.fromJson(j),
      canRemove: can is Json ? can['remove'] != false : true,
    );
  }

  final int groupId;
  final GroupSummary? group;
  final GroupOverrideDraft draft;
  final bool canRemove;

  bool get muted => draft.muted;
}

/// The whole row, because `PUT …/groups/{ref}` is a whole-row upsert and an
/// absent field is cleared (upstream `GroupOverrideDraft`).
class GroupOverrideDraft {
  const GroupOverrideDraft({
    this.muted = false,
    this.postsOverride,
    this.commentsOverride,
    this.eventsOverride,
    this.digestOverride,
    this.aboutMeOverride,
    this.pushOverride,
    this.emailOverride,
  });

  factory GroupOverrideDraft.fromJson(Json j) => GroupOverrideDraft(
    muted: j['muted'] == true,
    postsOverride: _nb(j['postsOverride']),
    commentsOverride: _nb(j['commentsOverride']),
    eventsOverride: _nb(j['eventsOverride']),
    digestOverride: _nb(j['digestOverride']),
    aboutMeOverride: _nb(j['aboutMeOverride']),
    pushOverride: _nb(j['pushOverride']),
    emailOverride: _nb(j['emailOverride']),
  );

  static const inheritEverything = GroupOverrideDraft();

  final bool muted;
  final bool? postsOverride;
  final bool? commentsOverride;
  final bool? eventsOverride;
  final bool? digestOverride;

  /// "Når det angår mig". Only `false` is read by the server.
  final bool? aboutMeOverride;
  final bool? pushOverride;
  final bool? emailOverride;

  Json toJson() => {
    'muted': muted,
    'postsOverride': postsOverride,
    'commentsOverride': commentsOverride,
    'eventsOverride': eventsOverride,
    'digestOverride': digestOverride,
    'aboutMeOverride': aboutMeOverride,
    'pushOverride': pushOverride,
    'emailOverride': emailOverride,
  };

  /// A row identical in effect to no row: the dialog refuses to save it.
  bool get saysNothing =>
      !muted &&
      postsOverride == null &&
      commentsOverride == null &&
      eventsOverride == null &&
      digestOverride == null &&
      aboutMeOverride == null &&
      pushOverride == null &&
      emailOverride == null;

  GroupOverrideDraft copyWith({
    bool? muted,
    Object? postsOverride = _keep,
    Object? commentsOverride = _keep,
    Object? eventsOverride = _keep,
    Object? digestOverride = _keep,
    Object? aboutMeOverride = _keep,
    Object? pushOverride = _keep,
    Object? emailOverride = _keep,
  }) {
    bool? pick(Object? v, bool? old) => identical(v, _keep) ? old : v as bool?;
    return GroupOverrideDraft(
      muted: muted ?? this.muted,
      postsOverride: pick(postsOverride, this.postsOverride),
      commentsOverride: pick(commentsOverride, this.commentsOverride),
      eventsOverride: pick(eventsOverride, this.eventsOverride),
      digestOverride: pick(digestOverride, this.digestOverride),
      aboutMeOverride: pick(aboutMeOverride, this.aboutMeOverride),
      pushOverride: pick(pushOverride, this.pushOverride),
      emailOverride: pick(emailOverride, this.emailOverride),
    );
  }

  /// A muted row in the switches' own terms: everything off and out of the
  /// e-mail. The channel choices are kept.
  GroupOverrideDraft get _fromMuted => !muted
      ? this
      : copyWith(
          muted: false,
          postsOverride: false,
          commentsOverride: false,
          eventsOverride: false,
          digestOverride: false,
          aboutMeOverride: false,
        );

  /// One switch's write. "Når det angår mig" writes `null` for on.
  GroupOverrideDraft withSwitch(OverrideSwitch s, bool on) {
    final d = _fromMuted;
    return switch (s) {
      OverrideSwitch.posts => d.copyWith(postsOverride: on),
      OverrideSwitch.comments => d.copyWith(commentsOverride: on),
      OverrideSwitch.events => d.copyWith(eventsOverride: on),
      OverrideSwitch.aboutMe => d.copyWith(aboutMeOverride: on ? null : false),
      OverrideSwitch.digest => d.copyWith(digestOverride: on),
    };
  }

  /// Every switch's resolved position.
  Map<OverrideSwitch, bool> resolve(AccountDefaults defaults) {
    final d = _fromMuted;
    return {
      OverrideSwitch.posts: d.postsOverride ?? defaults.posts,
      OverrideSwitch.comments: d.commentsOverride ?? defaults.comments,
      OverrideSwitch.events: d.eventsOverride ?? defaults.events,
      OverrideSwitch.digest: d.digestOverride ?? defaults.digest,
      OverrideSwitch.aboutMe: d.aboutMeOverride != false,
    };
  }

  /// The setting in one word (upstream `deriveSummary`).
  GroupSummaryKind summary(AccountDefaults defaults) {
    final r = resolve(defaults);
    if (r[OverrideSwitch.posts]! ||
        r[OverrideSwitch.comments]! ||
        r[OverrideSwitch.events]!) {
      return GroupSummaryKind.custom;
    }
    return r[OverrideSwitch.aboutMe]!
        ? GroupSummaryKind.me
        : GroupSummaryKind.muted;
  }
}

const Object _keep = Object();

enum OverrideSwitch { posts, comments, events, aboutMe, digest }

enum GroupSummaryKind { muted, me, custom }

/// What each switch does when a group has no opinion of its own (upstream
/// `accountDefaults`). New events are opt-in on push and e-mail, so their
/// inherited position is off; "Når det angår mig" inherits on.
class AccountDefaults {
  const AccountDefaults({
    required this.posts,
    required this.comments,
    required this.events,
    required this.digest,
  });

  factory AccountDefaults.of(NotificationPreferences? prefs) {
    final posts = prefs == null
        ? false
        : prefs.flag('pushPosts') ||
              prefs.flag('emailPosts') ||
              prefs.flag('inAppPosts');
    return AccountDefaults(
      posts: posts,
      comments: posts,
      events: false,
      digest: prefs?.dailyDigest ?? true,
    );
  }

  final bool posts;
  final bool comments;
  final bool events;
  final bool digest;
}

/// A device that gets push for this account (`PushSubscription`).
class PushDevice {
  PushDevice({
    required this.id,
    required this.kind,
    this.platform,
    this.userAgent,
    this.errorCount = 0,
    this.createdAt,
    this.updatedAt,
    this.canDelete = true,
  });

  factory PushDevice.fromJson(Json j) {
    final can = j['can'];
    return PushDevice(
      id: '${j['id'] ?? ''}',
      kind: j['kind'] is String ? j['kind'] as String : 'web',
      platform: j['platform'] is String ? j['platform'] as String : null,
      userAgent: j['userAgent'] is String ? j['userAgent'] as String : null,
      errorCount: j['errorCount'] is num ? (j['errorCount'] as num).toInt() : 0,
      createdAt: j['createdAt'] is String
          ? DateTime.tryParse(j['createdAt'] as String)?.toLocal()
          : null,
      updatedAt: j['updatedAt'] is String
          ? DateTime.tryParse(j['updatedAt'] as String)?.toLocal()
          : null,
      canDelete: can is Json ? can['delete'] != false : true,
    );
  }

  final String id;

  /// `web` (a browser), `expo` (Theta's app) or `voip` (calls on iOS).
  final String kind;

  /// `ios` / `android` for the app's devices.
  final String? platform;
  final String? userAgent;
  final int errorCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool canDelete;
}

/// The e-mail switches the signed link in a mail opens (`EmailPreferences`).
class EmailPreferences {
  EmailPreferences(this.raw);

  factory EmailPreferences.fromJson(Json j) => EmailPreferences(j);

  final Json raw;

  bool flag(String field) => raw[field] == true;
}

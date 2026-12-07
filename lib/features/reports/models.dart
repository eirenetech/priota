import 'package:priota/core/api/models.dart';

/// What an "Ulovligt indhold" report says the content is (OSO-1594), in the
/// form's order (`ILLEGAL_CONTENT_CATEGORIES` upstream).
const illegalContentCategories = [
  'threats',
  'hate_speech',
  'child_sexual_material',
  'intimate_images',
  'fraud',
  'other',
];

/// The four fixed reasons a group is reported for (OSO-1527), in order.
const groupReportReasons = ['spam', 'hateful', 'impersonation', 'other'];

/// Whether an illegal-content report may be sent: a category, and words with
/// "Andet ulovligt" (`illegalReportReady` upstream).
bool illegalReportReady(String? category, String text) =>
    category != null && (category != 'other' || text.trim().isNotEmpty);

/// The two routes a post or comment may be reported by: to the group's
/// admins (`rules`, `can.flag`) and to Theta (`illegal`, `can.reportIllegal`).
class ReportRoutes {
  const ReportRoutes({required this.rules, required this.illegal});

  final bool rules;
  final bool illegal;

  bool get any => rules || illegal;
}

/// A group rule (`GroupRule`), for the reporter's rule picker.
class GroupRule {
  GroupRule({required this.id, required this.position, required this.title});

  factory GroupRule.fromJson(Json j) => GroupRule(
    id: (j['id'] as num?)?.toInt() ?? 0,
    position: (j['position'] as num?)?.toInt() ?? 0,
    title: j['title'] as String? ?? '',
  );

  final int id;
  final int position;
  final String title;
}

/// `GET /conversations/{id}/report-targets`: who can be reported from a
/// conversation, and to which shared groups.
class ReportTargets {
  ReportTargets({
    required this.user,
    required this.groups,
    required this.toStaff,
    required this.alreadyReported,
    required this.alreadyReportedIllegal,
    required this.canReport,
    required this.canReportIllegal,
  });

  factory ReportTargets.fromJson(Json j) {
    final can = j['can'] is Json ? j['can'] as Json : const <String, dynamic>{};
    final groups = j['groups'];
    return ReportTargets(
      user: UserSummary.maybe(j['user']),
      groups: groups is List
          ? groups.whereType<Json>().map(GroupSummary.fromJson).toList()
          : <GroupSummary>[],
      toStaff: j['toStaff'] == true,
      alreadyReported: j['alreadyReported'] == true,
      alreadyReportedIllegal: j['alreadyReportedIllegal'] == true,
      canReport: can['report'] == true,
      canReportIllegal: can['reportIllegal'] == true,
    );
  }

  final UserSummary? user;
  final List<GroupSummary> groups;
  final bool toStaff;
  final bool alreadyReported;
  final bool alreadyReportedIllegal;
  final bool canReport;
  final bool canReportIllegal;
}

/// `DmReportResult`.
class DmReportResult {
  DmReportResult({required this.blocked, required this.declined});

  factory DmReportResult.fromJson(Object? v) {
    final j = v is Json ? v : const <String, dynamic>{};
    return DmReportResult(
      blocked: j['blocked'] == true,
      declined: j['declined'] == true,
    );
  }

  final bool blocked;
  final bool declined;
}

/// A moderation decision as the affected person sees it: everything comes off
/// the `postRejected` notification, whose `template.params` are a snapshot of
/// what the author was told (DecisionClient.tsx upstream).
class Decision {
  Decision(this.notification);

  final AppNotification notification;

  Json get _params {
    final template = notification.raw['template'];
    final params = template is Json ? template['params'] : null;
    return params is Json ? params : const {};
  }

  String? _str(String key) {
    final v = _params[key];
    return v is String && v.isNotEmpty ? v : null;
  }

  bool get isComment => _params['isComment'] == true;

  /// `hidden`, `deleted`, or null (a row from before OSO-666).
  String? get removal => _str('removal');
  int? get rulePosition {
    final v = _params['rulePosition'];
    return v is num ? v.toInt() : null;
  }

  String? get ruleTitle => _str('ruleTitle');
  String? get reviewNote => _str('reviewNote');

  /// Removed by Theta's team after a report of illegal content (OSO-1595).
  bool get byTheta => _params['byTheta'] == true;

  /// The category, `other` when unknown.
  String get category {
    final c = _str('category');
    return c != null && illegalContentCategories.contains(c) ? c : 'other';
  }

  int? get commentId {
    final v = notification.raw['commentId'];
    return v is num ? v.toInt() : null;
  }

  /// The way into the thread, only for content still the author's to read.
  String? get contextHref {
    final group = notification.group;
    final postId = notification.postId;
    if (removal != 'hidden' || group == null || postId == null) return null;
    final c = commentId;
    return '/grupper/${group.slug}/opslag/$postId'
        '${c != null && c != postId ? '#kommentar-$c' : ''}';
  }
}

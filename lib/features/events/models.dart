// The events area's models: `Event` and what hangs off it, parsed
// defensively from .upstream/theta/backend/openapi.json. Every model keeps its JSON in `raw`.

import 'package:priota/core/api/models.dart';

DateTime? _date(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

int _int(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;

int? _intOrNull(Object? v) => v is num ? v.toInt() : null;

String? _str(Object? v) => v is String ? v : null;

Json _map(Object? v) => v is Json ? v : const {};

List<T> _list<T>(Object? v, T Function(Json) parse) =>
    v is List ? v.whereType<Json>().map(parse).toList() : <T>[];

Map<String, bool> _can(Object? v) => {
  if (v is Json)
    for (final e in v.entries)
      if (e.value is bool) e.key: e.value as bool,
};

List<Json>? _blocks(Object? v) =>
    v is List ? v.whereType<Json>().toList() : null;

/// `going`, `interested`, `not_going`: the three answers (`RsvpStatus`).
abstract final class Rsvp {
  static const going = 'going';
  static const interested = 'interested';
  static const notGoing = 'not_going';
  static const all = [going, interested, notGoing];

  static String? parse(Object? v) => v is String && all.contains(v) ? v : null;
}

class EventPoint {
  const EventPoint(this.lat, this.lng);

  static EventPoint? maybe(Object? v) {
    if (v is! Json) return null;
    final lat = v['lat'];
    final lng = v['lng'];
    if (lat is! num || lng is! num) return null;
    return EventPoint(lat.toDouble(), lng.toDouble());
  }

  final double lat;
  final double lng;

  Map<String, Object> toJson() => {'lat': lat, 'lng': lng};

  @override
  bool operator ==(Object other) =>
      other is EventPoint && other.lat == lat && other.lng == lng;

  @override
  int get hashCode => Object.hash(lat, lng);
}

class RsvpSummary {
  const RsvpSummary({
    this.goingCount = 0,
    this.interestedCount = 0,
    this.notGoingCount = 0,
  });

  factory RsvpSummary.fromJson(Object? v) {
    final j = _map(v);
    return RsvpSummary(
      goingCount: _int(j['goingCount']),
      interestedCount: _int(j['interestedCount']),
      notGoingCount: _int(j['notGoingCount']),
    );
  }

  final int goingCount;
  final int interestedCount;
  final int notGoingCount;

  Json toJson() => {
    'goingCount': goingCount,
    'interestedCount': interestedCount,
    'notGoingCount': notGoingCount,
  };
}

/// `RsvpState`: what `PUT`/`DELETE /events/{id}/rsvp` answer, the complete
/// and authoritative summary plus the viewer's own answer.
class RsvpState {
  const RsvpState({required this.rsvpSummary, this.myRsvp});

  factory RsvpState.fromJson(Object? v) {
    final j = _map(v);
    return RsvpState(
      rsvpSummary: RsvpSummary.fromJson(j['rsvpSummary']),
      myRsvp: Rsvp.parse(j['myRsvp']),
    );
  }

  final RsvpSummary rsvpSummary;
  final String? myRsvp;
}

class EventFaqItem {
  const EventFaqItem({
    required this.question,
    required this.answer,
    this.answerBlocks,
    this.answerHtml = '',
  });

  factory EventFaqItem.fromJson(Json j) => EventFaqItem(
    question: _str(j['question']) ?? '',
    answer: _str(j['answer']) ?? '',
    answerBlocks: _blocks(j['answerBlocks']),
    answerHtml: _str(j['answerHtml']) ?? '',
  );

  final String question;
  final String answer;
  final List<Json>? answerBlocks;
  final String answerHtml;
}

class MyAttendanceRequest {
  const MyAttendanceRequest({
    required this.status,
    this.note,
    this.responseMessage,
    this.createdAt,
    this.decidedAt,
  });

  static MyAttendanceRequest? maybe(Object? v) {
    if (v is! Json) return null;
    return MyAttendanceRequest(
      status: _str(v['status']) ?? 'pending',
      note: _str(v['note']),
      responseMessage: _str(v['responseMessage']),
      createdAt: _date(v['createdAt']),
      decidedAt: _date(v['decidedAt']),
    );
  }

  /// `pending` or `declined`.
  final String status;
  final String? note;
  final String? responseMessage;
  final DateTime? createdAt;
  final DateTime? decidedAt;
}

class EventSignupGroup {
  const EventSignupGroup({
    required this.id,
    required this.slug,
    required this.name,
    this.joinsAsRequest = false,
    this.viewerStatus,
    this.offerJoin = false,
  });

  static EventSignupGroup? maybe(Object? v) {
    if (v is! Json) return null;
    return EventSignupGroup(
      id: _int(v['id']),
      slug: _str(v['slug']) ?? '${v['id']}',
      name: _str(v['name']) ?? '',
      joinsAsRequest: v['joinsAsRequest'] == true,
      viewerStatus: _str(v['viewerStatus']),
      offerJoin: v['offerJoin'] == true,
    );
  }

  final int id;
  final String slug;
  final String name;
  final bool joinsAsRequest;
  final String? viewerStatus;
  final bool offerJoin;
}

class EventHostGroup {
  const EventHostGroup({
    required this.id,
    required this.slug,
    required this.name,
    this.imageUrl,
  });

  static EventHostGroup? maybe(Object? v) {
    if (v is! Json) return null;
    return EventHostGroup(
      id: _int(v['id']),
      slug: _str(v['slug']) ?? '${v['id']}',
      name: _str(v['name']) ?? '',
      imageUrl: _str(v['imageUrl']),
    );
  }

  final int id;
  final String slug;
  final String name;
  final String? imageUrl;
}

/// `weekly`, `biweekly`, `triweekly` or `monthly`.
class EventSeries {
  const EventSeries({
    required this.id,
    required this.repeat,
    this.lastStartsAt,
    this.laterCount = 0,
  });

  static EventSeries? maybe(Object? v) {
    if (v is! Json) return null;
    return EventSeries(
      id: _int(v['id']),
      repeat: _str(v['repeat']) ?? 'weekly',
      lastStartsAt: _date(v['lastStartsAt']),
      laterCount: _int(v['laterCount']),
    );
  }

  static const repeats = ['weekly', 'biweekly', 'triweekly', 'monthly'];

  final int id;
  final String repeat;
  final DateTime? lastStartsAt;
  final int laterCount;
}

/// An event (`Event` in the API).
class ThetaEvent {
  ThetaEvent({
    required this.raw,
    required this.can,
    required this.id,
    required this.title,
    this.description,
    this.descriptionHtml,
    this.descriptionBlocks,
    required this.faq,
    this.location,
    this.locationUrl,
    this.point,
    this.address,
    required this.startsAt,
    this.endsAt,
    this.isPrivate = false,
    this.isPubliclyVisible = false,
    this.isPublic = false,
    this.openSignup = false,
    this.inviteOnly = false,
    this.requestQuestion,
    this.myAttendanceRequest,
    this.pendingRequestCount,
    this.signupGroup,
    this.capacity,
    this.coverUploadId,
    this.coverUrl,
    this.coverSquareUrl,
    this.createdAt,
    this.createdBy,
    required this.editors,
    this.hostGroup,
    this.muted = false,
    required this.groups,
    this.discussionGroupId,
    required this.rsvpSummary,
    this.myRsvp,
    required this.goingAvatars,
    this.commentCount = 0,
    this.postCount = 0,
    this.series,
    this.groupless = false,
    this.listed = false,
    this.viewerRemoved = false,
  });

  factory ThetaEvent.fromJson(Json j) => ThetaEvent(
    raw: j,
    can: _can(j['can']),
    id: _int(j['id']),
    title: _str(j['title']) ?? '',
    description: _str(j['description']),
    descriptionHtml: _str(j['descriptionHtml']),
    descriptionBlocks: _blocks(j['descriptionBlocks']),
    faq: _list(j['faq'], EventFaqItem.fromJson),
    location: _str(j['location']),
    locationUrl: _str(j['locationUrl']),
    point: EventPoint.maybe(j['point']),
    address: _str(j['address']),
    startsAt: _date(j['startsAt']) ?? DateTime.now(),
    endsAt: _date(j['endsAt']),
    isPrivate: j['isPrivate'] == true,
    isPubliclyVisible: j['isPubliclyVisible'] == true,
    isPublic: j['isPublic'] == true,
    openSignup: j['openSignup'] == true,
    inviteOnly: j['inviteOnly'] == true,
    requestQuestion: _str(j['requestQuestion']),
    myAttendanceRequest: MyAttendanceRequest.maybe(j['myAttendanceRequest']),
    pendingRequestCount: _intOrNull(j['pendingRequestCount']),
    signupGroup: EventSignupGroup.maybe(j['signupGroup']),
    capacity: _intOrNull(j['capacity']),
    coverUploadId: _intOrNull(j['coverUploadId']),
    coverUrl: _str(j['coverUrl']),
    coverSquareUrl: _str(j['coverSquareUrl2x']) ?? _str(j['coverSquareUrl']),
    createdAt: _date(j['createdAt']),
    createdBy: UserSummary.maybe(j['createdBy']),
    editors: _list(j['editors'], UserSummary.fromJson),
    hostGroup: EventHostGroup.maybe(j['hostGroup']),
    muted: j['muted'] == true,
    groups: _list(j['groups'], GroupSummary.fromJson),
    discussionGroupId: _intOrNull(j['discussionGroupId']),
    rsvpSummary: RsvpSummary.fromJson(j['rsvpSummary']),
    myRsvp: Rsvp.parse(j['myRsvp']),
    goingAvatars: _list(j['goingAvatars'], UserSummary.fromJson),
    commentCount: _int(j['commentCount']),
    postCount: _int(j['postCount']),
    series: EventSeries.maybe(j['series']),
    groupless: j['groupless'] == true,
    listed: j['listed'] == true,
    viewerRemoved: j['viewerRemoved'] == true,
  );

  final Json raw;

  /// `EventCapabilities`: edit, delete, manageEditors, rsvp, rsvpGoing,
  /// comment, commentWithAttachment, readDiscussion, requestAttendance,
  /// manageAttendance, removeAttendees.
  final Map<String, bool> can;

  final int id;
  final String title;
  final String? description;
  final String? descriptionHtml;
  final List<Json>? descriptionBlocks;
  final List<EventFaqItem> faq;
  final String? location;
  final String? locationUrl;
  final EventPoint? point;
  final String? address;
  final DateTime startsAt;
  final DateTime? endsAt;
  final bool isPrivate;
  final bool isPubliclyVisible;
  final bool isPublic;
  final bool openSignup;
  final bool inviteOnly;
  final String? requestQuestion;
  final MyAttendanceRequest? myAttendanceRequest;
  final int? pendingRequestCount;
  final EventSignupGroup? signupGroup;
  final int? capacity;
  final int? coverUploadId;
  final String? coverUrl;
  final String? coverSquareUrl;
  final DateTime? createdAt;
  final UserSummary? createdBy;
  final List<UserSummary> editors;
  final EventHostGroup? hostGroup;
  final bool muted;
  final List<GroupSummary> groups;
  final int? discussionGroupId;
  final RsvpSummary rsvpSummary;
  final String? myRsvp;
  final List<UserSummary> goingAvatars;
  final int commentCount;
  final int postCount;
  final EventSeries? series;
  final bool groupless;
  final bool listed;
  final bool viewerRemoved;

  bool cap(String name) => can[name] ?? false;

  /// The same event with the RSVP answer the server returned spliced in.
  ThetaEvent withRsvp(RsvpState s) => ThetaEvent.fromJson({
    ...raw,
    'rsvpSummary': s.rsvpSummary.toJson(),
    'myRsvp': s.myRsvp,
  });

  /// Capacity reached, from the counts (`can.rsvpGoing` is the viewer's own).
  bool get isFull => capacity != null && rsvpSummary.goingCount >= capacity!;
}

/// One answer on `GET /events/{id}/rsvps` (`Rsvp` in the API).
class EventRsvp {
  const EventRsvp({required this.user, required this.status, this.createdAt});

  factory EventRsvp.fromJson(Json j) => EventRsvp(
    user: UserSummary.fromJson(_map(j['user'])),
    status: Rsvp.parse(j['status']) ?? Rsvp.going,
    createdAt: _date(j['createdAt']),
  );

  final UserSummary user;
  final String status;
  final DateTime? createdAt;
}

class AttendanceRequestState {
  const AttendanceRequestState({
    this.myAttendanceRequest,
    required this.rsvpSummary,
    this.myRsvp,
  });

  factory AttendanceRequestState.fromJson(Object? v) {
    final j = _map(v);
    return AttendanceRequestState(
      myAttendanceRequest: MyAttendanceRequest.maybe(j['myAttendanceRequest']),
      rsvpSummary: RsvpSummary.fromJson(j['rsvpSummary']),
      myRsvp: Rsvp.parse(j['myRsvp']),
    );
  }

  final MyAttendanceRequest? myAttendanceRequest;
  final RsvpSummary rsvpSummary;
  final String? myRsvp;
}

/// A request to attend an invite-only event, as its organisers see it.
class AttendanceRequest {
  AttendanceRequest({
    required this.raw,
    required this.user,
    required this.status,
    this.note,
    this.responseMessage,
    this.createdAt,
    this.decidedAt,
    this.mitIdVerifiedAt,
    this.thetaVerifiedAt,
    this.memberSince,
    required this.sharedGroups,
    this.sharedGroupsTotal = 0,
    required this.can,
  });

  factory AttendanceRequest.fromJson(Json j) {
    final shared = j['sharedGroups'];
    return AttendanceRequest(
      raw: j,
      user: UserSummary.fromJson(_map(j['user'])),
      status: _str(j['status']) ?? 'pending',
      note: _str(j['note']),
      responseMessage: _str(j['responseMessage']),
      createdAt: _date(j['createdAt']),
      decidedAt: _date(j['decidedAt']),
      mitIdVerifiedAt: _date(j['mitIdVerifiedAt']),
      thetaVerifiedAt: _date(j['thetaVerifiedAt']),
      memberSince: _date(j['memberSince']),
      sharedGroups: shared is Json
          ? _list(shared['groups'], GroupSummary.fromJson)
          : const [],
      sharedGroupsTotal: shared is Json ? _int(shared['total']) : 0,
      can: _can(j['can']),
    );
  }

  final Json raw;
  final UserSummary user;
  final String status;
  final String? note;
  final String? responseMessage;
  final DateTime? createdAt;
  final DateTime? decidedAt;
  final DateTime? mitIdVerifiedAt;
  final DateTime? thetaVerifiedAt;
  final DateTime? memberSince;
  final List<GroupSummary> sharedGroups;
  final int sharedGroupsTotal;
  final Map<String, bool> can;
}

class AttendanceDecisionResult {
  const AttendanceDecisionResult({
    this.approved = 0,
    this.declined = 0,
    required this.rsvpSummary,
    this.pendingRequestCount = 0,
  });

  factory AttendanceDecisionResult.fromJson(Object? v) {
    final j = _map(v);
    return AttendanceDecisionResult(
      approved: _int(j['approved']),
      declined: _int(j['declined']),
      rsvpSummary: RsvpSummary.fromJson(j['rsvpSummary']),
      pendingRequestCount: _int(j['pendingRequestCount']),
    );
  }

  final int approved;
  final int declined;
  final RsvpSummary rsvpSummary;
  final int pendingRequestCount;
}

class EventRemoval {
  const EventRemoval({required this.user, this.removedAt});

  factory EventRemoval.fromJson(Json j) => EventRemoval(
    user: UserSummary.fromJson(_map(j['user'])),
    removedAt: _date(j['removedAt']),
  );

  final UserSummary user;
  final DateTime? removedAt;
}

class Invitee {
  const Invitee({required this.email, required this.status});

  factory Invitee.fromJson(Json j) => Invitee(
    email: _str(j['email']) ?? '',
    status: _str(j['status']) ?? 'not_responded',
  );

  final String email;

  /// `attending`, `declined` or `not_responded`.
  final String status;
}

class InviteeList {
  const InviteeList({
    required this.invitees,
    this.total = 0,
    this.attending = 0,
    this.declined = 0,
    this.notResponded = 0,
    this.added = 0,
    this.removed = 0,
    this.autoApproved = 0,
  });

  /// `InviteeList`, or `ReplaceInviteesResult` (which adds the three tallies).
  factory InviteeList.fromJson(Object? v) {
    final j = _map(v);
    final c = _map(j['counts']);
    return InviteeList(
      invitees: _list(j['invitees'], Invitee.fromJson),
      total: _int(c['total']),
      attending: _int(c['attending']),
      declined: _int(c['declined']),
      notResponded: _int(c['notResponded']),
      added: _int(j['added']),
      removed: _int(j['removed']),
      autoApproved: _int(j['autoApproved']),
    );
  }

  final List<Invitee> invitees;
  final int total;
  final int attending;
  final int declined;
  final int notResponded;
  final int added;
  final int removed;
  final int autoApproved;
}

/// One hit from `GET /places/search`.
class PlaceHit {
  const PlaceHit({required this.label, required this.point});

  static PlaceHit? maybe(Json j) {
    final p = EventPoint.maybe(j['point']);
    if (p == null) return null;
    return PlaceHit(label: _str(j['label']) ?? '', point: p);
  }

  final String label;
  final EventPoint point;
}

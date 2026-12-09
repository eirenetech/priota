import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';

/// An event as the group's events tab lists it: the few fields of `Event`
/// a row shows. The event page itself belongs to the events area.
class GroupEventItem {
  GroupEventItem({
    required this.raw,
    required this.id,
    required this.title,
    this.startsAt,
    this.endsAt,
    this.location,
    this.address,
    this.coverUrl,
    this.going = 0,
    this.hasMoreDates = false,
    this.lat,
    this.lng,
    this.groupIds = const {},
    this.myRsvp,
  });

  factory GroupEventItem.fromJson(Json j) {
    DateTime? date(Object? v) =>
        v is String ? DateTime.tryParse(v)?.toLocal() : null;
    String? str(Object? v) => v is String && v.isNotEmpty ? v : null;
    final rsvp = j['rsvpSummary'];
    final series = j['series'];
    final point = j['point'];
    double? deg(String k) =>
        point is Json && point[k] is num ? (point[k] as num).toDouble() : null;
    int? id(Object? g) =>
        g is Json && g['id'] is num ? (g['id'] as num).toInt() : null;
    return GroupEventItem(
      raw: j,
      id: j['id'] is num ? (j['id'] as num).toInt() : 0,
      title: str(j['title']) ?? '',
      startsAt: date(j['startsAt']),
      endsAt: date(j['endsAt']),
      location: str(j['location']),
      address: str(j['address']),
      coverUrl: str(j['coverSquareUrl2x']) ?? str(j['coverSquareUrl']),
      going: rsvp is Json && rsvp['going'] is num
          ? (rsvp['going'] as num).toInt()
          : 0,
      hasMoreDates: series is Json,
      lat: deg('lat'),
      lng: deg('lng'),
      groupIds: {
        for (final g in (j['groups'] is List ? j['groups'] as List : const []))
          ?id(g),
        ?id(j['hostGroup']),
      },
      myRsvp: str(j['myRsvp']),
    );
  }

  final Json raw;
  final int id;
  final String title;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String? location;
  final String? address;
  final String? coverUrl;
  final int going;
  final bool hasMoreDates;

  /// The event's pin, when it has one.
  final double? lat;
  final double? lng;

  /// The groups it hangs off, its host among them.
  final Set<int> groupIds;

  /// The reader's answer: `going`, `interested`, `not_going`, or null.
  final String? myRsvp;
}

extension GroupEventsApi on ApiClient {
  /// `GET /events?group={slug}`: upcoming, or [past].
  Future<Paged<GroupEventItem>> fetchGroupEvents(
    String slug, {
    bool past = false,
    String? cursor,
  }) async {
    final res = await get(
      '/events',
      query: {'group': slug, if (past) 'past': 'true', 'cursor': cursor},
    );
    return Paged.fromResponse(res, GroupEventItem.fromJson);
  }
}

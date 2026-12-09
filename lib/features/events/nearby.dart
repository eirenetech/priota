// "Nær dig" among events. Theta's `GET /events` lists every event the viewer
// may see in all of Denmark, by date, with no filter for place, so Priota
// measures here: from the centre of the area on the viewer's profile
// (`baseLocation`, the same origin Theta's own "Nærmest" for groups uses) to
// each event's pin. The device's position is never read or sent.

import 'dart:math' as math;

import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/locations.dart';
import 'package:priota/features/profile/profile_api.dart';

/// How far from the reader's area an event still counts as near.
const double kNearKm = 50;

/// The great-circle distance between two points, in km.
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * r * math.asin(math.sqrt(a.toDouble()));
}

/// Where the reader is (their profile's area) and which groups are theirs.
class EventsPlace {
  const EventsPlace({this.area, this.myGroupIds = const {}});

  /// Signed out, or nothing could be read.
  static const none = EventsPlace();

  /// The profile's area; null when none is chosen or it is unknown.
  final DkLocation? area;
  final Set<int> myGroupIds;

  /// Whether distances can be measured: an area smaller than the country.
  bool get hasOrigin => area != null && area!.type != 'land';

  /// The distance in km from the area's centre to a pin, or null.
  double? kmTo(double? lat, double? lng) {
    final a = area;
    if (!hasOrigin || lat == null || lng == null) return null;
    return distanceKm(a!.lat, a.lon, lat, lng);
  }

  /// Whether one of [groupIds] is a group of the reader's.
  bool isMine(Iterable<int> groupIds) => groupIds.any(myGroupIds.contains);

  /// Near: in one of the reader's groups, wherever it is, or pinned within
  /// [kNearKm] of their area.
  bool isNear(Iterable<int> groupIds, double? lat, double? lng) {
    if (isMine(groupIds)) return true;
    final km = kmTo(lat, lng);
    return km != null && km <= kNearKm;
  }
}

const _maxAge = Duration(minutes: 10);

final _cache = Expando<({Future<EventsPlace> place, DateTime at})>();

/// The reader's [EventsPlace], read once per client and kept a while; [fresh]
/// reads it again (pull to refresh). Failures give what could be read.
Future<EventsPlace> loadEventsPlace(
  ApiClient api,
  int? meId, {
  bool fresh = false,
}) {
  if (meId == null) return Future.value(EventsPlace.none);
  final hit = _cache[api];
  if (!fresh && hit != null && DateTime.now().difference(hit.at) < _maxAge) {
    return hit.place;
  }
  final place = _read(api, meId);
  _cache[api] = (place: place, at: DateTime.now());
  return place;
}

/// Drops the kept place, after the profile's area was changed.
void forgetEventsPlace(ApiClient api) => _cache[api] = null;

Future<EventsPlace> _read(ApiClient api, int meId) async {
  String? token;
  var ids = <int>{};
  var complete = true;
  Future<void> profile() async {
    try {
      token = (await api.userProfile(meId)).baseLocation;
    } catch (_) {
      complete = false;
    }
  }

  Future<void> groups() async {
    try {
      ids = {for (final g in await api.fetchMyGroups()) g.id};
    } catch (_) {
      complete = false;
    }
  }

  await Future.wait([profile(), groups()]);
  // A partial answer is used now but not kept.
  if (!complete) forgetEventsPlace(api);
  return EventsPlace(area: lookupLocation(token), myGroupIds: ids);
}

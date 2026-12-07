// The calls of "Udforsk grupper" and the maps: nearest groups, the count,
// the map's places and pins, and place search for the pin picker.

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/groups/models.dart';

/// `PlaceHit`: an address search result.
class PlaceHit {
  PlaceHit({required this.label, required this.point});

  static PlaceHit? maybe(Object? v) {
    if (v is! Json) return null;
    final p = GeoPoint.maybe(v['point']);
    final label = v['label'];
    if (p == null || label is! String) return null;
    return PlaceHit(label: label, point: p);
  }

  final String label;
  final GeoPoint point;
}

/// `AreaShape`: an area's outline. Coordinates are `[lng, lat]` pairs.
class AreaShape {
  AreaShape({required this.polygons, this.southWest, this.northEast});

  static AreaShape? maybe(Object? v) {
    if (v is! Json) return null;
    GeoPoint? corner(Object? c) =>
        c is List && c.length == 2 && c[0] is num && c[1] is num
        ? GeoPoint((c[1] as num).toDouble(), (c[0] as num).toDouble())
        : null;
    final bbox = v['bbox'];
    final polygons = <List<GeoPoint>>[];
    final raw = v['polygons'];
    if (raw is List) {
      for (final poly in raw.whereType<List>()) {
        // A polygon is a list of rings; the first ring is the outline.
        final ring = poly.isNotEmpty && poly.first is List
            ? poly.first as List
            : const [];
        polygons.add([
          for (final c in ring)
            if (corner(c) != null) corner(c)!,
        ]);
      }
    }
    return AreaShape(
      polygons: polygons,
      southWest: bbox is List && bbox.length == 2 ? corner(bbox[0]) : null,
      northEast: bbox is List && bbox.length == 2 ? corner(bbox[1]) : null,
    );
  }

  final List<List<GeoPoint>> polygons;
  final GeoPoint? southWest;
  final GeoPoint? northEast;
}

extension ExploreApi on ApiClient {
  /// `GET /groups/near`: by the viewer's saved area; the device's position
  /// is never sent.
  Future<NearbyGroups> fetchNearGroups({bool publicOnly = false}) async {
    final res = await get(
      '/groups/near',
      query: {if (publicOnly) 'public': 'true'},
    );
    return NearbyGroups.fromJson(
      res.data is Json ? res.data as Json : const {},
    );
  }

  Future<GroupCount> fetchGroupCount({
    String? q,
    bool publicOnly = false,
  }) async {
    final res = await get(
      '/group-count',
      query: {
        if (q != null && q.isNotEmpty) 'q': q,
        if (publicOnly) 'public': 'true',
      },
    );
    return GroupCount.fromJson(res.data is Json ? res.data as Json : const {});
  }

  /// Every place with groups but no pin (`hasPoint=false`), all pages.
  Future<List<GroupPlace>> fetchGroupPlaces({
    String? q,
    bool publicOnly = false,
  }) async {
    final all = <GroupPlace>[];
    String? cursor;
    do {
      final res = await get(
        '/group-locations',
        query: {
          if (q != null && q.isNotEmpty) 'q': q,
          if (publicOnly) 'public': 'true',
          'hasPoint': 'false',
          'limit': 100,
          'cursor': cursor,
        },
      );
      final page = Paged.fromResponse(res, GroupPlace.fromJson);
      all.addAll(page.items.where((p) => p.location != null));
      cursor = page.hasMore ? page.nextCursor : null;
    } while (cursor != null);
    return all;
  }

  /// Every group with a precise position, all pages.
  Future<List<GroupPin>> fetchGroupPins({
    String? q,
    bool publicOnly = false,
  }) async {
    final all = <GroupPin>[];
    String? cursor;
    do {
      final res = await get(
        '/group-points',
        query: {
          if (q != null && q.isNotEmpty) 'q': q,
          if (publicOnly) 'public': 'true',
          'limit': 100,
          'cursor': cursor,
        },
      );
      final page = Paged.fromResponse(res, GroupPin.fromJson);
      all.addAll(page.items.where((p) => p.point != null));
      cursor = page.hasMore ? page.nextCursor : null;
    } while (cursor != null);
    return all;
  }

  /// Address search (at least two characters). The error code
  /// `placesUnavailable` means the search service is down.
  Future<List<PlaceHit>> searchPlaces(String q) async {
    final res = await get('/places/search', query: {'q': q.trim()});
    final data = res.data;
    return [
      if (data is List)
        for (final h in data)
          if (PlaceHit.maybe(h) != null) PlaceHit.maybe(h)!,
    ];
  }

  /// An area's outline, or null (404 or no shape).
  Future<AreaShape?> fetchAreaShape(String token) async {
    try {
      final res = await get(
        '/places/areas/${Uri.encodeComponent(token)}/shape',
      );
      return AreaShape.maybe(res.data);
    } on ApiException catch (e) {
      if (e.status == 404) return null;
      rethrow;
    }
  }

  /// `PUT /me/group-order`: the whole list, top first.
  Future<void> saveGroupOrder(List<int> groupIds) =>
      put('/me/group-order', body: {'groupIds': groupIds});
}

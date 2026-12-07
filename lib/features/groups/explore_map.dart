// The map view of "Udforsk grupper" (upstream GroupExploreMap,
// GroupExploreMapInner): places with groups as count markers, groups with a
// pin as picture markers, clustered by a pixel grid at the current zoom.
// A tap opens the group's card or the place's list in a bottom sheet.

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:priota/ui/rich_content.dart' show openLink;
import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/groups/explore_api.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/locations.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/features/groups/widgets.dart';
import 'package:priota/l10n/app/groups.dart';
import 'package:priota/l10n/theta/c_group.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';

/// Tests set this so no map tile is fetched from the network.
bool debugDisableMapTiles = false;

const kOsmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const kMapUserAgentPackage = 'com.eirenetech.priota';

/// Denmark, as the web's maps open.
final kDenmarkCenter = const LatLng(56.1, 10.2);
const double kDenmarkZoom = 7;

/// The OpenStreetMap tiles (nothing when [debugDisableMapTiles]).
Widget osmTileLayer() => debugDisableMapTiles
    ? const SizedBox.shrink()
    : TileLayer(
        urlTemplate: kOsmTileUrl,
        userAgentPackageName: kMapUserAgentPackage,
      );

/// "© OpenStreetMap" in the corner.
Widget osmAttribution(BuildContext context) =>
    SimpleAttributionLayer.singleLink(
      text: GroupsAppMessages.of(context).mapAttribution,
      onTap: () => openLink('https://www.openstreetmap.org/copyright'),
    );

/// Zoom buttons for mouse users (the map's own zoom is the wheel or pinch).
class MapZoomButtons extends StatelessWidget {
  const MapZoomButtons({super.key, required this.controller});

  final MapController controller;

  void _zoom(double by) {
    final cam = controller.camera;
    controller.move(cam.center, (cam.zoom + by).clamp(3, 18));
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupsAppMessages.of(context);
    return Align(
      alignment: Alignment.topRight,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Card(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: m.zoomIn,
                icon: const Icon(Icons.add),
                onPressed: () => _zoom(1),
              ),
              IconButton(
                tooltip: m.zoomOut,
                icon: const Icon(Icons.remove),
                onPressed: () => _zoom(-1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One thing on the map before clustering.
class _MapItem {
  _MapItem({required this.point, required this.count, this.token, this.pin});

  final LatLng point;

  /// Groups here: a place's `groupCount`, 1 for a pin.
  final int count;

  /// The place token, for a place.
  final String? token;

  /// The single group (a pin, or a place with one group).
  final GroupPin? pin;
}

/// A marker after clustering: one item, or several close together.
class _Cluster {
  _Cluster(this.items);

  final List<_MapItem> items;

  int get count => items.fold(0, (a, b) => a + b.count);

  LatLng get center {
    var lat = 0.0, lng = 0.0;
    for (final i in items) {
      lat += i.point.latitude;
      lng += i.point.longitude;
    }
    return LatLng(lat / items.length, lng / items.length);
  }
}

/// Web-Mercator pixel position at [zoom] (256 px tiles).
math.Point<double> _project(LatLng p, double zoom) {
  final scale = 256 * math.pow(2, zoom).toDouble();
  final x = (p.longitude + 180) / 360 * scale;
  final s = math.sin(p.latitude * math.pi / 180).clamp(-0.9999, 0.9999);
  final y = (0.5 - math.log((1 + s) / (1 - s)) / (4 * math.pi)) * scale;
  return math.Point(x, y);
}

/// Groups items whose markers would overlap (a 55 px grid, as upstream's
/// cluster radius).
List<_Cluster> _clusterItems(List<_MapItem> items, double zoom) {
  final cells = <String, List<_MapItem>>{};
  for (final i in items) {
    final p = _project(i.point, zoom.roundToDouble());
    final key = '${(p.x / 55).floor()}:${(p.y / 55).floor()}';
    (cells[key] ??= []).add(i);
  }
  return [for (final c in cells.values) _Cluster(c)];
}

class ExploreMap extends StatefulWidget {
  const ExploreMap({super.key, required this.query, required this.publicOnly});

  final String query;
  final bool publicOnly;

  @override
  State<ExploreMap> createState() => _ExploreMapState();
}

class _ExploreMapState extends State<ExploreMap> {
  final _controller = MapController();
  List<_MapItem>? _items;
  Object? _error;
  double _zoom = kDenmarkZoom;
  int _generation = 0;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didUpdateWidget(ExploreMap old) {
    super.didUpdateWidget(old);
    if (old.query != widget.query || old.publicOnly != widget.publicOnly) {
      _load();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final gen = ++_generation;
    setState(() => _error = null);
    try {
      final q = widget.query;
      final results = await Future.wait([
        _api.fetchGroupPlaces(q: q, publicOnly: widget.publicOnly),
        _api.fetchGroupPins(q: q, publicOnly: widget.publicOnly),
      ]);
      if (!mounted || gen != _generation) return;
      final places = results[0] as List<GroupPlace>;
      final pins = results[1] as List<GroupPin>;
      final items = <_MapItem>[
        for (final p in places)
          if (lookupLocation(p.location) case final loc?)
            _MapItem(
              point: LatLng(loc.lat, loc.lon),
              count: p.groupCount,
              token: p.location,
              pin: p.groupCount == 1 ? p.group : null,
            ),
        for (final p in pins)
          _MapItem(point: LatLng(p.point!.lat, p.point!.lng), count: 1, pin: p),
      ];
      setState(() => _items = items);
      if (items.isEmpty && q.isNotEmpty) {
        showToast(context, CGroupMessages.of(context).noGroupsFound);
      }
    } on ApiException catch (e) {
      if (mounted && gen == _generation) setState(() => _error = e);
    }
  }

  void _openCluster(_Cluster c) {
    if (c.items.length > 1) {
      final zoom = _controller.camera.zoom;
      if (zoom < 17) {
        _controller.move(c.center, math.min(zoom + 2, 18));
        return;
      }
    }
    final item = c.items.first;
    if (item.pin != null && item.count == 1) {
      _openGroupSheet(item.pin!);
    } else if (item.token != null) {
      _openPlaceSheet(item.token!);
    }
  }

  void _openGroupSheet(GroupPin pin) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: AsyncView<Group>(
              load: () => _api.fetchGroup(pin.slug),
              builder: (ctx, g) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GroupCardView(group: g),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      openGroup(context, g.slug, title: g.name);
                    },
                    child: Text(CGroupMessages.of(ctx).openGroup(g.name)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openPlaceSheet(String token) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => _PlaceSheet(
        token: token,
        query: widget.query,
        publicOnly: widget.publicOnly,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = CGroupMessages.of(context);
    final items = _items;
    if (_error != null && items == null) {
      return EmptyView(
        icon: Icons.map_outlined,
        text: m.mapFailed,
        action: TextButton(
          onPressed: _load,
          child: Text(CommonMessages.of(context).tryAgain),
        ),
      );
    }
    final clusters = items == null
        ? const <_Cluster>[]
        : _clusterItems(items, _zoom);
    return Stack(
      children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: kDenmarkCenter,
            initialZoom: kDenmarkZoom,
            minZoom: 3,
            maxZoom: 18,
            backgroundColor: const Color(0xFFAADAFF),
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            onPositionChanged: (camera, _) {
              if (camera.zoom.round() != _zoom.round()) {
                setState(() => _zoom = camera.zoom);
              }
            },
          ),
          children: [
            osmTileLayer(),
            MarkerLayer(
              markers: [
                for (final c in clusters)
                  Marker(
                    point: c.center,
                    width: 44,
                    height: 44,
                    child: _ClusterMarker(
                      cluster: c,
                      onTap: () => _openCluster(c),
                    ),
                  ),
              ],
            ),
            osmAttribution(context),
          ],
        ),
        MapZoomButtons(controller: _controller),
        if (items == null)
          Center(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 12),
                    Text(m.loadingMap),
                  ],
                ),
              ),
            ),
          )
        else if (items.isEmpty && widget.query.isEmpty)
          Center(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  widget.publicOnly ? m.noPublicPlacesYet : m.noPlacesYet,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ClusterMarker extends StatelessWidget {
  const _ClusterMarker({required this.cluster, required this.onTap});

  final _Cluster cluster;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final single = cluster.items.length == 1 ? cluster.items.first : null;
    final pin = single?.count == 1 ? single?.pin : null;
    final label = pin != null
        ? CGroupMessages.of(context).openGroup(pin.name)
        : '${GroupsExploreAppMessages.of(context).groupsHere}: ${cluster.count}';
    Widget child;
    if (pin != null) {
      child = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [BoxShadow(blurRadius: 3, color: Colors.black26)],
        ),
        child: ClipOval(
          child: pin.imageUrl == null
              ? GroupInitial(id: pin.id, name: pin.name, fontSize: 14)
              : NetImage(pin.imageUrl, width: 40, height: 40),
        ),
      );
    } else {
      final n = cluster.count;
      final color = cluster.items.length == 1
          ? scheme.primary
          : n < 10
          ? Colors.green.shade600
          : n < 100
          ? Colors.amber.shade700
          : Colors.orange.shade800;
      child = Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Text(
          '$n',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(onTap: onTap, child: child),
      ),
    );
  }
}

/// The groups at one place (`GET /groups?location=…&hasPoint=false`).
class _PlaceSheet extends StatefulWidget {
  const _PlaceSheet({
    required this.token,
    required this.query,
    required this.publicOnly,
  });

  final String token;
  final String query;
  final bool publicOnly;

  @override
  State<_PlaceSheet> createState() => _PlaceSheetState();
}

class _PlaceSheetState extends State<_PlaceSheet> {
  final _groups = <Group>[];
  String? _cursor;
  bool _hasMore = true;
  bool _loading = false;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _more());
  }

  Future<void> _more() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await AppScope.api(context).listGroups(
        location: widget.token,
        hasPoint: false,
        q: widget.query,
        publicOnly: widget.publicOnly,
        cursor: _cursor,
      );
      if (!mounted) return;
      setState(() {
        _groups.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = lookupLocation(widget.token);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (loc != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  locationLabel(context, loc),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final g in _groups)
                    GroupListTile(
                      group: g,
                      subtitle: [
                        if (ancestorPath(g).isNotEmpty) ancestorPath(g),
                        memberCountLabel(context, g.memberCount),
                      ].join(' · '),
                      onTap: () {
                        Navigator.pop(context);
                        openGroup(context, g.slug, title: g.name);
                      },
                    ),
                  if (_error != null)
                    Center(
                      child: TextButton(
                        onPressed: _more,
                        child: Text(CommonMessages.of(context).tryAgain),
                      ),
                    )
                  else if (_loading)
                    const LoadingView()
                  else if (_hasMore)
                    Center(
                      child: TextButton(
                        onPressed: _more,
                        child: Text(CommonMessages.of(context).showMore),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Keeps [Timer]-based debouncing out of the screens.
class Debouncer {
  Debouncer(this.delay);

  final Duration delay;
  Timer? _timer;

  void call(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() => _timer?.cancel();
}

// `/kort/naal` and `/kort/punkt`. On the web these are pages for Theta's
// native app's WebView (a pin picker that posts its answer to the app, and a
// read-only map). In Priota they are ordinary pages: the picker returns its
// answer to whoever pushed it.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/groups/explore_api.dart';
import 'package:priota/features/groups/explore_map.dart';
import 'package:priota/features/groups/locations.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/l10n/app/groups.dart';
import 'package:priota/l10n/theta/c_events.dart';
import 'package:priota/l10n/theta/c_pin.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/l10n/theta/pin_page.dart';
import 'package:priota/ui/rich_content.dart' show openLink;

final _tokenPattern = RegExp(r'^(land|region|kommune|postnummer):[a-z0-9]+$');

GeoPoint? _pointFromQuery(Map<String, String> q) {
  final lat = double.tryParse(q['lat'] ?? '');
  final lng = double.tryParse(q['lng'] ?? '');
  if (lat == null || lng == null || !lat.isFinite || !lng.isFinite) {
    return null;
  }
  if (lat.abs() > 90 || lng.abs() > 180) return null;
  return GeoPoint(lat, lng);
}

/// `/kort/naal`: choose a place on a map.
///
/// Push it and await the answer:
/// ```dart
/// final result = await context.push<Map<String, Object?>>(
///   '/kort/naal?lat=55.67&lng=12.56',            // or ?mode=group&token=kommune:0101
/// );
/// ```
/// `result` is null when the person went back without choosing, else
/// `{'point': {'lat': double, 'lng': double} | null, 'address': String?,
/// 'token': String?}`. `token` (an area such as `kommune:0101`) is only set in
/// `mode=group`, where an area may be chosen instead of, or under, a pin;
/// `point: null` means "no pin" (removed).
///
/// Query: `lat`, `lng` (the starting pin, both finite), `mode=group`,
/// `token` (the current area; must look like `kommune:0751`).
class PinPickerScreen extends StatefulWidget {
  const PinPickerScreen({super.key, this.query = const {}, this.onDone});

  final Map<String, String> query;

  /// Instead of popping the route (tests, embedding).
  final void Function(Map<String, Object?> result)? onDone;

  @override
  State<PinPickerScreen> createState() => _PinPickerScreenState();
}

class _PinPickerScreenState extends State<PinPickerScreen> {
  final _map = MapController();
  final _search = TextEditingController();
  final _debounce = Debouncer(const Duration(milliseconds: 250));
  late GeoPoint? _point = _pointFromQuery(widget.query);
  String? _address;
  late String? _token = _tokenPattern.hasMatch(widget.query['token'] ?? '')
      ? widget.query['token']
      : null;
  List<PlaceHit> _hits = const [];
  List<DkLocation> _areas = const [];
  bool _searched = false;
  bool _unavailable = false;
  AreaShape? _shape;
  int _searchGeneration = 0;

  bool get _groupMode => widget.query['mode'] == 'group';

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    if (_token != null && _point == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadShape());
    }
  }

  @override
  void dispose() {
    _debounce.dispose();
    _search.dispose();
    _map.dispose();
    super.dispose();
  }

  LatLng get _start {
    final p = _point;
    if (p != null) return LatLng(p.lat, p.lng);
    final loc = lookupLocation(_token);
    if (loc != null) return LatLng(loc.lat, loc.lon);
    return kDenmarkCenter;
  }

  double get _startZoom {
    if (_point != null) return 16;
    final loc = lookupLocation(_token);
    return switch (loc?.type) {
      'land' => 6,
      'region' => 8,
      'kommune' => 10,
      'postnummer' => 12,
      _ => kDenmarkZoom,
    };
  }

  Future<void> _loadShape() async {
    final token = _token;
    if (token == null || token == 'land:dk') return;
    try {
      final shape = await _api.fetchAreaShape(token);
      if (!mounted || token != _token) return;
      setState(() => _shape = shape);
      final sw = shape?.southWest, ne = shape?.northEast;
      if (sw != null && ne != null) {
        _map.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds(
              LatLng(sw.lat, sw.lng),
              LatLng(ne.lat, ne.lng),
            ),
            padding: const EdgeInsets.all(24),
          ),
        );
      }
    } on ApiException {
      // No outline: the area's centre is enough.
    }
  }

  void _onSearch(String text) {
    final q = text.trim();
    setState(() {
      _areas = _groupMode ? searchLocations(q, limit: 6) : const [];
    });
    if (q.length < 2) {
      setState(() {
        _hits = const [];
        _searched = false;
      });
      return;
    }
    _debounce(() async {
      final gen = ++_searchGeneration;
      try {
        final hits = await _api.searchPlaces(q);
        if (!mounted || gen != _searchGeneration) return;
        setState(() {
          _hits = hits;
          _searched = true;
          _unavailable = false;
        });
      } on ApiException {
        if (!mounted || gen != _searchGeneration) return;
        setState(() {
          _hits = const [];
          _searched = true;
          _unavailable = true;
        });
      }
    });
  }

  void _clearSuggestions() {
    _search.clear();
    _hits = const [];
    _areas = const [];
    _searched = false;
  }

  void _pickHit(PlaceHit hit) {
    setState(() {
      _point = hit.point;
      _address = hit.label;
      _clearSuggestions();
    });
    _map.move(LatLng(hit.point.lat, hit.point.lng), 16);
  }

  void _pickArea(DkLocation loc) {
    setState(() {
      _token = loc.token;
      _point = null;
      _address = null;
      _shape = null;
      _clearSuggestions();
    });
    _map.move(LatLng(loc.lat, loc.lon), _startZoom);
    _loadShape();
  }

  void _setPin(LatLng p) {
    setState(() {
      _point = GeoPoint(p.latitude, p.longitude);
      _address = null;
    });
  }

  void _done() {
    final p = _point;
    final result = <String, Object?>{
      'point': p == null ? null : {'lat': p.lat, 'lng': p.lng},
      'address': _address,
      'token': _groupMode ? _token : null,
    };
    if (widget.onDone != null) {
      widget.onDone!(result);
    } else {
      context.pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = CPinMessages.of(context);
    final page = PinPageMessages.of(context);
    final theme = Theme.of(context);
    final area = lookupLocation(_token);
    final p = _point;
    return Scaffold(
      appBar: AppBar(
        title: Text(m.placeLabel),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: FilledButton(onPressed: _done, child: Text(page.use)),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _search,
              decoration: InputDecoration(
                labelText: _groupMode ? m.placeLabel : m.searchLabel,
                hintText: _groupMode ? m.placePlaceholder : m.searchPlaceholder,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: _onSearch,
            ),
          ),
          if (_groupMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text(m.placeHelp, style: theme.textTheme.bodySmall),
            ),
          if (_areas.isNotEmpty || _hits.isNotEmpty || _searched)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final a in _areas)
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.map_outlined),
                      title: Text(locationLabel(context, a)),
                      onTap: () => _pickArea(a),
                    ),
                  for (final h in _hits)
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.place_outlined),
                      title: Text(h.label),
                      onTap: () => _pickHit(h),
                    ),
                  if (_searched && _hits.isEmpty && _areas.isEmpty)
                    ListTile(
                      dense: true,
                      title: Text(
                        _unavailable
                            ? (_groupMode ? m.placeUnavailable : m.unavailable)
                            : (_groupMode ? m.noPlaces : m.noHits),
                      ),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (_groupMode && area != null)
                  InputChip(
                    avatar: const Icon(Icons.map_outlined, size: 18),
                    label: Text(locationLabel(context, area)),
                    deleteButtonTooltipMessage: m.removePlace,
                    onDeleted: () => setState(() {
                      _token = null;
                      _shape = null;
                    }),
                  ),
                if (p != null) ...[
                  Text(_address ?? m.pinSet),
                  TextButton(
                    onPressed: () => setState(() {
                      _point = null;
                      _address = null;
                    }),
                    child: Text(m.remove),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: Semantics(
              label: _groupMode ? m.placeMapLabel : m.mapLabel,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _map,
                    options: MapOptions(
                      initialCenter: _start,
                      initialZoom: _startZoom,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                      onTap: (_, latLng) => _setPin(latLng),
                    ),
                    children: [
                      osmTileLayer(),
                      if (_shape != null)
                        PolygonLayer(
                          polygons: [
                            for (final ring in _shape!.polygons)
                              if (ring.length > 2)
                                Polygon(
                                  points: [
                                    for (final c in ring) LatLng(c.lat, c.lng),
                                  ],
                                  color: theme.colorScheme.primary.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderColor: theme.colorScheme.primary,
                                  borderStrokeWidth: 2,
                                ),
                          ],
                        ),
                      if (p != null)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(p.lat, p.lng),
                              width: 40,
                              height: 40,
                              alignment: Alignment.topCenter,
                              child: Icon(
                                Icons.location_on,
                                size: 40,
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ],
                        ),
                      osmAttribution(context),
                    ],
                  ),
                  MapZoomButtons(controller: _map),
                  if (p != null)
                    Positioned(
                      left: 8,
                      bottom: 8,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(m.dragHint),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// `/kort/punkt?lat=…&lng=…`: a fixed map with a pin; a tap opens the route
/// in the browser. Nothing for missing or impossible coordinates.
class MapPointScreen extends StatelessWidget {
  const MapPointScreen({super.key, this.query = const {}});

  final Map<String, String> query;

  /// The route to a point, on OpenStreetMap.
  static String directionsUrl(GeoPoint p) =>
      'https://www.openstreetmap.org/directions?to=${p.lat}%2C${p.lng}';

  @override
  Widget build(BuildContext context) {
    final p = _pointFromQuery(query);
    final title = GroupsMessages.of(context).map;
    if (p == null) {
      return Scaffold(appBar: AppBar(title: Text(title)));
    }
    final app = GroupsAppMessages.of(context);
    final point = LatLng(p.lat, p.lng);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.directions_outlined),
            label: Text(app.openDirections),
            onPressed: () => openLink(directionsUrl(p)),
          ),
        ],
      ),
      body: Semantics(
        label: CEventsMessages.of(context).mapOfPlace,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: point,
            initialZoom: 15,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none,
            ),
            onTap: (_, _) => openLink(directionsUrl(p)),
          ),
          children: [
            osmTileLayer(),
            MarkerLayer(
              markers: [
                Marker(
                  point: point,
                  width: 40,
                  height: 40,
                  alignment: Alignment.topCenter,
                  child: Icon(
                    Icons.location_on,
                    size: 40,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ),
            osmAttribution(context),
          ],
        ),
      ),
    );
  }
}

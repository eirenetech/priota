import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/features/events/widgets/event_map.dart';
import 'package:priota/l10n/theta/c_pin.dart';

/// Denmark's middle, where an empty map opens.
const _denmark = LatLng(56.0, 10.5);

/// The server takes points in Denmark only (`PointInput`).
bool pointInDenmark(LatLng p) =>
    p.latitude >= 54.4 &&
    p.latitude <= 57.9 &&
    p.longitude >= 7.9 &&
    p.longitude <= 15.3;

/// The event's pin (`PlaceField` with `PinPicker`): an address search
/// (`GET /places/search`) and a map to click on. [onChanged] gets the point
/// and the address (null when the pin was set by hand or removed).
class PlaceField extends StatefulWidget {
  const PlaceField({
    super.key,
    required this.point,
    required this.address,
    required this.onChanged,
    this.error,
  });

  final EventPoint? point;
  final String? address;
  final void Function(EventPoint? point, String? address) onChanged;

  /// The server's refusal of the pin, shown under it.
  final String? error;

  @override
  State<PlaceField> createState() => _PlaceFieldState();
}

class _PlaceFieldState extends State<PlaceField> {
  final _query = TextEditingController();
  final _map = MapController();
  Timer? _debounce;
  List<PlaceHit> _hits = const [];
  bool _searching = false;
  bool _unavailable = false;
  bool _searched = false;
  int _generation = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQuery(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(q));
  }

  Future<void> _search(String q) async {
    final gen = ++_generation;
    if (q.trim().length < 2) {
      setState(() {
        _hits = const [];
        _searched = false;
      });
      return;
    }
    setState(() => _searching = true);
    try {
      final hits = await AppScope.api(context).searchPlaces(q.trim());
      if (!mounted || gen != _generation) return;
      setState(() {
        _hits = hits;
        _searching = false;
        _searched = true;
        _unavailable = false;
      });
    } on ApiException {
      if (!mounted || gen != _generation) return;
      setState(() {
        _searching = false;
        _unavailable = true;
        _hits = const [];
      });
    }
  }

  void _pick(PlaceHit hit) {
    widget.onChanged(hit.point, hit.label);
    setState(() {
      _hits = const [];
      _query.clear();
      _searched = false;
    });
    if (EventMap.showTiles) {
      _map.move(LatLng(hit.point.lat, hit.point.lng), 15);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CPinMessages.of(context);
    final theme = Theme.of(context);
    final p = widget.point;
    final at = p == null ? null : LatLng(p.lat, p.lng);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _query,
          onChanged: _onQuery,
          decoration: InputDecoration(
            labelText: t.searchLabel,
            hintText: t.searchPlaceholder,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searching
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
            border: const OutlineInputBorder(),
          ),
        ),
        if (_unavailable)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(t.unavailable, style: theme.textTheme.bodySmall),
          )
        else if (_searched && _hits.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(t.noHits, style: theme.textTheme.bodySmall),
          ),
        for (final hit in _hits)
          ListTile(
            dense: true,
            leading: const Icon(Icons.place_outlined),
            title: Text(hit.label),
            onTap: () => _pick(hit),
          ),
        const SizedBox(height: 8),
        if (widget.address != null || p != null)
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.address ?? t.pinSet,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              TextButton(
                onPressed: () => widget.onChanged(null, null),
                child: Text(t.remove),
              ),
            ],
          ),
        Semantics(
          label: t.mapLabel,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 220,
              child: EventMap.showTiles
                  ? FlutterMap(
                      mapController: _map,
                      options: MapOptions(
                        initialCenter: at ?? _denmark,
                        initialZoom: at == null ? 6 : 15,
                        onTap: (_, ll) {
                          if (!pointInDenmark(ll)) return;
                          widget.onChanged(
                            EventPoint(ll.latitude, ll.longitude),
                            null,
                          );
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: osmTileUrl,
                          userAgentPackageName: osmUserAgentPackage,
                        ),
                        if (at != null)
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: at,
                                width: 36,
                                height: 36,
                                alignment: Alignment.topCenter,
                                child: const MapPin(),
                              ),
                            ],
                          ),
                        const MapAttribution(),
                      ],
                    )
                  : ColoredBox(
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
            ),
          ),
        ),
        if (widget.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              widget.error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
      ],
    );
  }
}

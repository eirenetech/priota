import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:priota/features/events/event_format.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/l10n/app/events.dart';
import 'package:priota/l10n/theta/c_events.dart';
import 'package:priota/ui/rich_content.dart' show openLink;

/// OpenStreetMap's standard tiles, as the web uses (`lib/mapTiles.ts`).
const osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// Identifies the app to the tile server, as OSM's usage policy asks.
const osmUserAgentPackage = 'dk.priota.app';

/// The pin, shaped and coloured as the web's.
class MapPin extends StatelessWidget {
  const MapPin({super.key});

  @override
  Widget build(BuildContext context) => Icon(
    Icons.location_on,
    size: 36,
    color: Theme.of(context).colorScheme.primary,
  );
}

/// The credit OSM's licence asks for, in the map's corner.
class MapAttribution extends StatelessWidget {
  const MapAttribution({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomRight,
    child: ColoredBox(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        child: Text(
          AppEventsMessages.of(context).mapAttribution,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ),
    ),
  );
}

/// An event's pin (`EventMap`): a still map and "Vis rute". A click on the
/// map opens the route too.
class EventMap extends StatelessWidget {
  const EventMap({super.key, required this.point, this.address});

  final EventPoint point;
  final String? address;

  /// Widget tests turn the tiles off: they would go to the network.
  static bool showTiles = true;

  @override
  Widget build(BuildContext context) {
    final t = CEventsMessages.of(context);
    final at = LatLng(point.lat, point.lng);
    final route = routeHref(point);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: address != null ? t.mapOf(address!) : t.mapOfPlace,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 192,
                child: showTiles
                    ? FlutterMap(
                        options: MapOptions(
                          initialCenter: at,
                          initialZoom: 15,
                          interactionOptions: const InteractionOptions(
                            flags: InteractiveFlag.none,
                          ),
                          onTap: (_, _) => openLink(route),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: osmTileUrl,
                            userAgentPackageName: osmUserAgentPackage,
                          ),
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
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                      ),
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () => openLink(route),
            icon: const Icon(Icons.directions_outlined, size: 18),
            label: Text(t.showRoute),
          ),
        ],
      ),
    );
  }
}

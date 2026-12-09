// Port of next-app/lib/locations.ts: Danish places referenced by a typed
// token (`kommune:0101`, `postnummer:4100`, `region:1081`, `land:dk`).

import 'package:flutter/widgets.dart';

import 'package:priota/features/groups/locations_data.dart';
import 'package:priota/l10n/app/groups.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/format.dart';

class DkLocation {
  const DkLocation(this.token, this.type, this.name, this.lat, this.lon);

  final String token;

  /// `land`, `region`, `kommune` or `postnummer`.
  final String type;
  final String name;
  final double lat;
  final double lon;

  String get code => token.contains(':') ? token.split(':')[1] : '';
}

DkLocation? lookupLocation(String? token) {
  if (token == null) return null;
  final e = kDkLocations[token];
  if (e == null) return null;
  return DkLocation(token, e.$1, e.$2, e.$3, e.$4);
}

/// "Hele Danmark", "Region Nordjylland", "Aalborg Kommune", "9000 Aalborg".
String locationLabel(BuildContext context, DkLocation loc) {
  final f = FormatMessages.of(context);
  return switch (loc.type) {
    'land' => f.wholeCountry,
    'region' => loc.name,
    'kommune' => f.municipality(loc.name),
    _ => '${loc.code} ${loc.name}',
  };
}

String? tokenLabel(BuildContext context, String? token) {
  final loc = lookupLocation(token);
  return loc == null ? null : locationLabel(context, loc);
}

const _typeRank = {'land': 0, 'region': 1, 'kommune': 2, 'postnummer': 3};

// i18n-ignore: search terms, not shown
const _nationwideAliases = [
  'danmark',
  'hele',
  'landsdækkende',
  'landsdaekkende',
  'land',
  'dk',
];

/// Numeric queries match postal codes by prefix; text matches place names.
/// Broader tiers rank first.
List<DkLocation> searchLocations(String term, {int limit = 8}) {
  final q = term.trim().toLowerCase();
  if (q.isEmpty) return const [];
  final numeric = RegExp(r'^\d+$').hasMatch(q);
  final out = <DkLocation>[];
  for (final e in kDkLocations.entries) {
    final v = e.value;
    final loc = DkLocation(e.key, v.$1, v.$2, v.$3, v.$4);
    final hit = numeric
        ? loc.type == 'postnummer' && loc.code.startsWith(q)
        : loc.type == 'land'
        ? _nationwideAliases.any((w) => w.startsWith(q))
        : loc.name.toLowerCase().contains(q);
    if (hit) out.add(loc);
  }
  out.sort((a, b) {
    final t = (_typeRank[a.type] ?? 9) - (_typeRank[b.type] ?? 9);
    return t != 0 ? t : a.name.compareTo(b.name);
  });
  return out.take(limit).toList();
}

/// "1,2 km", "350 m", "ca. 12 km" (upstream `formatDistance`).
String formatDistance(BuildContext context, double meters, bool approximate) {
  final rounded = (meters / 50).round() * 50;
  String text;
  if (rounded < 1000) {
    text = '$rounded m';
  } else {
    final tenths = (meters / 100).round() / 10;
    final n = tenths >= 10
        ? '${(meters / 1000).round()}'
        : tenths.toStringAsFixed(1);
    text =
        '${appLocaleOf(context) == AppLocale.en ? n : n.replaceAll('.', ',')} km';
  }
  return approximate
      ? '${GroupsExploreAppMessages.of(context).approx} $text'
      : text;
}

// Port of next-app/components/LocationPicker.tsx: a search over the Danish
// places in locations_data.dart (regions, kommuner, postnumre) that picks
// one token, shown as a clearable chip once chosen.

import 'package:material_ui/material_ui.dart';

import 'package:priota/features/groups/locations.dart';
import 'package:priota/l10n/theta/c_location.dart';

class LocationPicker extends StatefulWidget {
  const LocationPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
  });

  /// The chosen token (`kommune:0630`), or null.
  final String? value;
  final ValueChanged<String?> onChanged;

  /// The search field's label.
  final String? label;

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = CLocationMessages.of(context);
    final value = widget.value;
    // A set token is always shown, even one the dataset no longer knows, so
    // a saved place is never hidden as if there were none.
    if (value != null) {
      final loc = lookupLocation(value);
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: InputChip(
          avatar: const Icon(Icons.place_outlined, size: 18),
          label: Text(loc == null ? value : locationLabel(context, loc)),
          deleteButtonTooltipMessage: t.clear,
          onDeleted: () => widget.onChanged(null),
        ),
      );
    }
    final hits = searchLocations(_query.text, limit: 6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _query,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: t.searchPlaceholder,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (_) => setState(() {}),
        ),
        for (final h in hits)
          ListTile(
            dense: true,
            leading: const Icon(Icons.place_outlined),
            title: Text(locationLabel(context, h)),
            onTap: () {
              _query.clear();
              widget.onChanged(h.token);
            },
          ),
      ],
    );
  }
}

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';

/// The side menu's group shortcuts: the viewer's favourite groups, or their
/// first groups in their own order when none is a favourite.
class StudioGroups {
  const StudioGroups({required this.shortcuts, this.total});

  final List<Group> shortcuts;

  /// How many groups the viewer is in, when the first page held them all.
  final int? total;

  /// At most this many shortcuts.
  static const max = 5;

  /// Picks the shortcuts from the viewer's groups (in their order).
  factory StudioGroups.pick(List<Group> groups, {required bool complete}) {
    final favourites = groups.where(isFavourite).toList();
    return StudioGroups(
      shortcuts: (favourites.isEmpty ? groups : favourites)
          .take(max)
          .toList(growable: false),
      total: complete ? groups.length : null,
    );
  }

  /// `viewerMembership.isFavourite` (or a top-level `isFavourite`).
  static bool isFavourite(Group g) {
    final vm = g.raw['viewerMembership'];
    final favourite = vm is Map ? vm['isFavourite'] : null;
    return favourite is bool ? favourite : g.raw['isFavourite'] == true;
  }
}

/// Read-only calls of the studio shell (the groups area owns the group
/// pages and their calls; this is only what the side menu shows).
extension StudioApi on ApiClient {
  /// `GET /groups?member=me&sort=personal`: the first page of my groups in
  /// my order.
  Future<StudioGroups> fetchStudioGroups() async {
    final res = await get(
      '/groups',
      query: {'member': 'me', 'sort': 'personal', 'limit': 100},
    );
    final page = Paged.fromResponse(res, Group.fromJson);
    return StudioGroups.pick(page.items, complete: !page.hasMore);
  }
}

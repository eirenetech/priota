// `/grupper/mine`: my groups in my order (upstream MyGroupsView), with a
// local search. The favourite star and "Skift rækkefølge" come from
// upstream's side menu (SideMenu, FavouriteStar), which Priota has no room
// for: they live here.

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/groups/explore_api.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/features/groups/widgets.dart';
import 'package:priota/l10n/app/groups.dart';
import 'package:priota/l10n/theta/c_favourite.dart';
import 'package:priota/l10n/theta/c_side_menu.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/states.dart';
import 'package:priota/theme/skin_widgets.dart';
import 'package:priota/ui/skin_parts.dart';

class MyGroupsScreen extends StatefulWidget {
  const MyGroupsScreen({super.key});

  @override
  State<MyGroupsScreen> createState() => _MyGroupsScreenState();
}

class _MyGroupsScreenState extends State<MyGroupsScreen> {
  List<Group>? _groups;
  Object? _error;
  String _query = '';
  bool _reordering = false;
  final _favouriteBusy = <int>{};

  /// Order saves run one at a time, in order.
  Future<void> _saveChain = Future.value();

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    try {
      final groups = await _api.fetchMyGroups();
      if (mounted) {
        setState(() {
          _groups = groups;
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _toggleFavourite(Group g) async {
    setState(() => _favouriteBusy.add(g.id));
    try {
      await _api.setFavourite(g.slug, !g.isFavourite);
      await _load();
    } on ApiException catch (e) {
      if (mounted) {
        showToast(
          context,
          e.message.isNotEmpty
              ? e.message
              : CFavouriteMessages.of(context).notSaved,
        );
      }
    } finally {
      if (mounted) setState(() => _favouriteBusy.remove(g.id));
    }
  }

  /// [to] is the index after removing [from] (`onReorderItem`'s contract).
  void _move(int from, int to) {
    final list = [..._groups!];
    list.insert(to, list.removeAt(from));
    setState(() => _groups = list);
    final ids = [for (final g in list) g.id];
    _saveChain = _saveChain.then((_) async {
      try {
        await _api.saveGroupOrder(ids);
      } on ApiException catch (e) {
        if (!mounted) return;
        showError(context, e);
        await _load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupsMessages.of(context);
    final side = CSideMenuMessages.of(context);
    final groups = _groups;
    // The studio skins show the title as the page heading.
    final studio = !context.skin.isClassic;
    return Scaffold(
      appBar: AppBar(
        title: studio ? null : Text(m.myGroups),
        actions: [
          if (groups != null && groups.length > 1)
            TextButton(
              onPressed: () => setState(() => _reordering = !_reordering),
              child: Text(_reordering ? side.reorderDone : side.reorder),
            ),
          DesktopRefreshButton(onPressed: _load),
        ],
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    final m = GroupsMessages.of(context);
    final groups = _groups;
    if (groups == null) {
      return _error != null
          ? ErrorView(
              error: _error!,
              onRetry: () {
                setState(() => _error = null);
                _load();
              },
            )
          : const LoadingView();
    }
    if (groups.isEmpty) {
      return EmptyView(
        icon: Icons.groups_outlined,
        text: m.noGroupsYet,
        action: FilledButton(
          onPressed: () => context.go('/grupper'),
          child: Text(m.exploreGroups),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        final padding = readablePadding(c.maxWidth);
        if (_reordering) return _reorderList(groups, padding);
        final q = _query.trim().toLowerCase();
        final shown = q.isEmpty
            ? groups
            : groups.where((g) => g.name.toLowerCase().contains(q)).toList();
        return RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: padding,
            children: [
              if (!context.skin.isClassic)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: SkinPageHeading(
                    m.myGroups,
                    action: TextButton(
                      onPressed: () => context.go('/grupper'),
                      child: Text(m.exploreGroups),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () => context.go('/grupper'),
                      child: Text(m.exploreGroups),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    labelText: m.searchMyGroups,
                    hintText: m.searchMyGroupsPlaceholder,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              if (shown.isEmpty)
                EmptyView(text: m.noGroupNamed(_query.trim()))
              else
                for (final g in shown)
                  SkinListItem(divider: false, gap: 9, child: _row(g)),
            ],
          ),
        );
      },
    );
  }

  Widget _row(Group g) {
    final fav = CFavouriteMessages.of(context);
    return GroupListTile(
      group: g,
      onTap: () async {
        await openGroup(context, g.slug, title: g.name);
        if (mounted) _load();
      },
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (g.unreadCount > 0) Badge(label: Text('${g.unreadCount}')),
          IconButton(
            tooltip: g.isFavourite ? fav.remove : fav.add,
            icon: Icon(
              g.isFavourite ? Icons.star : Icons.star_border,
              color: g.isFavourite ? Colors.amber.shade700 : null,
            ),
            onPressed: _favouriteBusy.contains(g.id)
                ? null
                : () => _toggleFavourite(g),
          ),
        ],
      ),
    );
  }

  Widget _reorderList(List<Group> groups, EdgeInsets padding) {
    final side = CSideMenuMessages.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: padding.add(const EdgeInsets.fromLTRB(16, 8, 16, 8)),
          child: Text(side.moveHint),
        ),
        Expanded(
          child: ReorderableListView.builder(
            padding: padding,
            buildDefaultDragHandles: false,
            itemCount: groups.length,
            onReorderItem: _move,
            itemBuilder: (context, i) {
              final g = groups[i];
              final studio = !context.skin.isClassic;
              final tile = GroupListTile(
                key: studio ? null : ValueKey(g.id),
                group: g,
                onTap: () {},
                trailing: ReorderableDragStartListener(
                  index: i,
                  child: Tooltip(
                    message:
                        '${side.moveGroup(g.name)} · ${GroupsExploreAppMessages.of(context).dragToMove}',
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.drag_handle),
                    ),
                  ),
                ),
              );
              if (!studio) return tile;
              return SkinListItem(
                key: ValueKey(g.id),
                divider: false,
                gap: 9,
                child: tile,
              );
            },
          ),
        ),
      ],
    );
  }
}

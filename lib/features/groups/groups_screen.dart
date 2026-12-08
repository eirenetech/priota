// `/grupper`: "Udforsk grupper" (upstream GrupperView, NearestList,
// GroupCount): search, sort, public only, grid or map, and "Nærmest".
// The tab's own page; "Mine grupper" (`/grupper/mine`) is a link from here.

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/groups/explore_api.dart';
import 'package:priota/features/groups/explore_map.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/locations.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/features/groups/widgets.dart';
import 'package:priota/l10n/app/groups.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_group.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/format.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/ui/states.dart';
import 'package:priota/theme/skin_widgets.dart';

/// The orders of the explore list; `nearest` is "Nærmest" (`GET /groups/near`).
const exploreSorts = ['recommended', 'largest', 'newest', 'nearest'];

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

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final _search = TextEditingController();
  final _debounce = Debouncer(const Duration(milliseconds: 250));
  String _query = '';
  String _sort = 'recommended';
  bool _publicOnly = false;
  bool _map = false;
  int _generation = 0;
  GroupCount? _count;
  int _countGeneration = 0;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCount());
  }

  @override
  void dispose() {
    _debounce.dispose();
    _search.dispose();
    super.dispose();
  }

  bool get _showsCount => _map || _sort != 'nearest';

  /// Keeps the last number while a new one loads.
  Future<void> _loadCount() async {
    if (!_showsCount) return;
    final gen = ++_countGeneration;
    try {
      final c = await _api.fetchGroupCount(q: _query, publicOnly: _publicOnly);
      if (mounted && gen == _countGeneration) setState(() => _count = c);
    } on ApiException {
      // The count is a hint; the list says the rest.
    }
  }

  void _onSearch(String text) {
    _debounce(() {
      final q = text.trim();
      final cut = q.length > 100 ? q.substring(0, 100) : q;
      if (cut == _query) return;
      setState(() => _query = cut);
      _loadCount();
    });
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
    _loadCount();
  }

  void _setSort(String s) {
    if (s == _sort) return;
    setState(() => _sort = s);
    _loadCount();
  }

  void _setPublicOnly(bool v) {
    setState(() => _publicOnly = v);
    _loadCount();
  }

  void _refresh() {
    setState(() => _generation++);
    _loadCount();
  }

  String _sortLabel(CGroupMessages m, String s) => switch (s) {
    'largest' => m.sortLargest,
    'newest' => m.sortNewest,
    'nearest' => m.sortNearest,
    _ => m.sortRecommended,
  };

  @override
  Widget build(BuildContext context) {
    final m = GroupsMessages.of(context);
    // The studio skins show the title as the page heading.
    final studio = !context.skin.isClassic;
    return Scaffold(
      appBar: AppBar(
        title: studio ? null : Text(m.exploreGroups),
        actions: [
          TextButton(
            onPressed: () => context.push('/grupper/mine'),
            child: Text(m.myGroups),
          ),
          DesktopRefreshButton(onPressed: _refresh),
          const ProfileButton(),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, c) {
          final side = readablePadding(c.maxWidth).left;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16 + side, 8, 16 + side, 4),
                child: studio
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SkinPageHeading(m.exploreGroups),
                          _controls(context),
                        ],
                      )
                    : _controls(context),
              ),
              Expanded(
                child: KeyedSubtree(
                  key: ValueKey(_generation),
                  child: _content(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _controls(BuildContext context) {
    final m = GroupsMessages.of(context);
    final cg = CGroupMessages.of(context);
    final f = FormatMessages.of(context);
    final theme = Theme.of(context);
    final current = _sortLabel(cg, _sort);
    final count = _count;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(m.exploreIntro, style: theme.textTheme.bodyMedium),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              icon: const Icon(Icons.add),
              label: Text(m.createGroup),
              onPressed: () => context.push('/grupper/opret'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _search,
          maxLength: 100,
          decoration: InputDecoration(
            labelText: cg.searchGroups,
            prefixIcon: const Icon(Icons.search),
            counterText: '',
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: m.clearSearch,
                    icon: const Icon(Icons.close),
                    onPressed: _clearSearch,
                  ),
          ),
          onChanged: (v) {
            setState(() {});
            _onSearch(v);
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              label: m.view,
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.grid_view),
                    label: Text(m.grid),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.map_outlined),
                    label: Text(m.map),
                  ),
                ],
                selected: {_map},
                onSelectionChanged: (s) {
                  setState(() => _map = s.first);
                  _loadCount();
                },
              ),
            ),
            if (!_map)
              PopupMenuButton<String>(
                tooltip: _publicOnly
                    ? cg.sortGroupsByPublic(current)
                    : cg.sortGroupsBy(current),
                initialValue: _sort,
                onSelected: _setSort,
                itemBuilder: (_) => [
                  for (final s in exploreSorts)
                    CheckedPopupMenuItem(
                      value: s,
                      checked: s == _sort,
                      child: Text(_sortLabel(cg, s)),
                    ),
                ],
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sort, size: 18),
                      const SizedBox(width: 6),
                      Text(current),
                    ],
                  ),
                ),
              ),
            FilterChip(
              label: Text(cg.publicOnly),
              selected: _publicOnly,
              onSelected: _setPublicOnly,
            ),
            if (!_map && _sort == 'recommended')
              IconButton(
                tooltip: cg.howRecommendedWorks,
                icon: const Icon(Icons.info_outline),
                onPressed: () => context.push('/om/anbefalet'),
              ),
          ],
        ),
        if (_showsCount && count != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              [
                f.count(
                  formatCount(context, count.total),
                  cg.groupWord(count.total),
                ),
                if (_map && count.withoutLocation > 0)
                  cg.withoutLocation(
                    count.withoutLocation,
                    formatCount(context, count.withoutLocation),
                  ),
              ].join('\n'),
              style: theme.textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  Widget _content() {
    if (_map) return ExploreMap(query: _query, publicOnly: _publicOnly);
    if (_sort == 'nearest') {
      return NearestList(
        key: ValueKey('near:$_publicOnly'),
        query: _query,
        publicOnly: _publicOnly,
      );
    }
    return GroupGrid(
      key: ValueKey('grid:$_query:$_sort:$_publicOnly'),
      load: (cursor) => _api.listGroups(
        cursor: cursor,
        q: _query,
        sort: _sort,
        publicOnly: _publicOnly,
      ),
    );
  }
}

/// Group cards in 1–3 columns with infinite scroll.
class GroupGrid extends StatefulWidget {
  const GroupGrid({super.key, required this.load});

  final Future<Paged<Group>> Function(String? cursor) load;

  @override
  State<GroupGrid> createState() => _GroupGridState();
}

class _GroupGridState extends State<GroupGrid> {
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
      final page = await widget.load(_cursor);
      if (!mounted) return;
      setState(() {
        final seen = {for (final g in _groups) g.id};
        _groups.addAll(page.items.where((g) => !seen.contains(g.id)));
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
    final cg = CGroupMessages.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final width = c.maxWidth;
        // The studio skins' cards are rows (the prototype's group list):
        // two columns at most.
        final columns = !context.skin.isClassic
            ? (width >= 1000 ? 2 : 1)
            : width >= 1100
            ? 3
            : width >= 640
            ? 2
            : 1;
        final side = width > 1200 ? (width - 1200) / 2 : 0.0;
        final rows = <List<Group>>[
          for (var i = 0; i < _groups.length; i += columns)
            _groups.sublist(i, (i + columns).clamp(0, _groups.length)),
        ];
        final footer = _error != null
            ? ErrorView(error: _error!, onRetry: _more)
            : _loading
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const CircularProgressIndicator(),
                    if (_groups.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(cg.loadingMoreGroups),
                    ],
                  ],
                ),
              )
            : _groups.isEmpty && !_hasMore
            ? EmptyView(text: cg.noGroupsFound)
            : const SizedBox(height: 24);
        return RefreshIndicator(
          onRefresh: () async {
            setState(() {
              _groups.clear();
              _cursor = null;
              _hasMore = true;
            });
            await _more();
          },
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16 + side, 8, 16 + side, 16),
            itemCount: rows.length + 1,
            itemBuilder: (context, i) {
              if (i == rows.length) return footer;
              if (i >= rows.length - 2 &&
                  _hasMore &&
                  !_loading &&
                  _error == null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _more();
                });
              }
              final row = rows[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var k = 0; k < columns; k++) ...[
                      if (k > 0) const SizedBox(width: 12),
                      Expanded(
                        child: k < row.length
                            ? GroupCardView(group: row[k])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// "Nærmest": groups near the viewer's saved area, then groups whose area
/// is theirs (upstream NearestList). The search filters both by name.
class NearestList extends StatefulWidget {
  const NearestList({super.key, required this.query, required this.publicOnly});

  final String query;
  final bool publicOnly;

  @override
  State<NearestList> createState() => _NearestListState();
}

class _NearestListState extends State<NearestList> {
  late Future<NearbyGroups> _future = _load();

  Future<NearbyGroups> _load() =>
      AppScope.api(context).fetchNearGroups(publicOnly: widget.publicOnly);

  bool _matches(Group g) =>
      widget.query.isEmpty ||
      g.name.toLowerCase().contains(widget.query.toLowerCase());

  @override
  Widget build(BuildContext context) {
    final cg = CGroupMessages.of(context);
    return FutureBuilder<NearbyGroups>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasError) {
          return NearFailedView(
            onRetry: () => setState(() => _future = _load()),
          );
        }
        final data = snap.data;
        if (data == null) return const LoadingView();
        final near = data.near.where((n) => _matches(n.group)).toList();
        final area = data.inYourArea.where(_matches).toList();
        final me = AppScope.of(context).me;
        final children = <Widget>[];
        if (data.origin == null) {
          children.add(
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(cg.nearAreaPrompt),
                if (me != null)
                  TextButton(
                    onPressed: () => context.push('/profil/${me.id}?rediger=1'),
                    child: Text(cg.nearAreaPick),
                  ),
              ],
            ),
          );
        } else {
          if (data.approximate) children.add(Text(cg.nearApproximate));
          if (near.isNotEmpty) {
            children.add(_heading(context, cg.nearYou));
            for (final n in near) {
              children.add(
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GroupCardView(
                    group: n.group,
                    extraLine: formatDistance(
                      context,
                      n.distanceM,
                      data.approximate,
                    ),
                  ),
                ),
              );
            }
          }
          if (area.isNotEmpty) {
            children.add(_heading(context, cg.inYourArea));
            for (final g in area) {
              children.add(
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GroupCardView(
                    group: g,
                    extraLine: tokenLabel(context, g.baseLocation),
                  ),
                ),
              );
            }
          }
          if (near.isEmpty && area.isEmpty) {
            children.add(EmptyView(text: cg.noGroupsFound));
          }
        }
        return LayoutBuilder(
          builder: (context, c) => ListView(
            padding: readablePadding(c.maxWidth)
                .add(const EdgeInsets.fromLTRB(16, 8, 16, 16)),
            children: children,
          ),
        );
      },
    );
  }

  Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// The near list's failure text is `nearFailed`, not the API's message.
class NearFailedView extends StatelessWidget {
  const NearFailedView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => EmptyView(
    text: CGroupMessages.of(context).nearFailed,
    action: TextButton(
      onPressed: onRetry,
      child: Text(CommonMessages.of(context).tryAgain),
    ),
  );
}

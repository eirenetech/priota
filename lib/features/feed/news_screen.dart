// The Nyheder tab of the news experiment (upstream experiments/news/:
// NewsTab, NewsCard, NewsSettingsDialog, ShareNewsDialog). Shown only to a
// reader who has switched the experiment on (`me.enabledExperiments`).

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/format.dart';
import 'package:priota/features/feed/feed_api.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/locations_data.dart';
import 'package:priota/features/groups/locations.dart';
import 'package:priota/l10n/app/feed.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/rich_content.dart' show openLink;
import 'package:priota/ui/skin_parts.dart';

const _greenland = 'land:gl';

/// A kommune token's name ("Silkeborg"), or Greenland.
String newsAreaName(BuildContext context, String token) => token == _greenland
    ? NewsMessages.of(context).greenland
    : (lookupLocation(token)?.name ?? token);

String _joinNames(List<String> names, String and) => names.length < 2
    ? (names.isEmpty ? '' : names.first)
    : '${names.sublist(0, names.length - 1).join(', ')} $and ${names.last}';

class NewsTab extends StatefulWidget {
  const NewsTab({super.key});

  @override
  State<NewsTab> createState() => _NewsTabState();
}

class _NewsTabState extends State<NewsTab> {
  NewsPrefs? _prefs;
  bool _prefsFailed = false;
  List<NewsSource>? _sources;
  String? _chosen;
  bool _pickDismissed = true;
  bool _saveFailed = false;

  final _items = <NewsItem>[];
  String? _cursor;
  bool _hasMore = false;
  bool _loading = false;
  bool _listFailed = false;
  String _listKey = '';
  int _generation = 0;

  ApiClient get _api => AppScope.api(context);
  int? get _userId => AppScope.read(context).me?.id;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _chosen = prefs.getString('theta:news:chip:$_userId');
      _pickDismissed =
          prefs.getString('theta:news:pick-kommune-dismissed:$_userId') == '1';
    });
    _loadSources();
    try {
      final p = await _api.fetchNewsPrefs();
      if (!mounted) return;
      setState(() => _prefs = p);
      _reloadList();
    } on ApiException {
      if (mounted) setState(() => _prefsFailed = true);
    }
  }

  Future<void> _loadSources() async {
    try {
      final s = await _api.fetchNewsSources();
      if (mounted) setState(() => _sources = s);
    } on ApiException {
      if (mounted) setState(() => _sources = const []);
    }
  }

  NewsChip? get _chip {
    final chips = _prefs?.chips ?? const <NewsChip>[];
    for (final c in chips) {
      if (c.key == _chosen) return c;
    }
    for (final c in chips) {
      if (c.kind == 'local') return c;
    }
    for (final c in chips) {
      if (c.kind == 'all') return c;
    }
    return null;
  }

  List<String> get _sourceIds => _chip?.sourceIds ?? const [];

  /// Reads the list again when the chosen chip's sources changed.
  void _reloadList({bool force = false}) {
    final key = _sourceIds.join(',');
    if (!force && key == _listKey) return;
    _listKey = key;
    _generation++;
    setState(() {
      _items.clear();
      _cursor = null;
      _hasMore = false;
      _listFailed = false;
    });
    if (_sourceIds.isNotEmpty) _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading) return;
    final gen = _generation;
    setState(() {
      _loading = true;
      _listFailed = false;
    });
    try {
      final page = await _api.fetchNews(_sourceIds, cursor: _cursor);
      if (!mounted || gen != _generation) return;
      setState(() {
        final seen = <Object>{
          for (final i in _items) ...[i.id, i.url],
        };
        for (final i in page.items) {
          if (seen.contains(i.id) || seen.contains(i.url)) continue;
          seen
            ..add(i.id)
            ..add(i.url);
          _items.add(i);
        }
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
      });
    } on ApiException {
      if (!mounted || gen != _generation) return;
      setState(() {
        _loading = false;
        _listFailed = true;
      });
    }
  }

  Future<void> _choose(NewsChip c) async {
    setState(() => _chosen = c.key);
    _reloadList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theta:news:chip:$_userId', c.key);
  }

  Future<void> _hidePick() async {
    setState(() => _pickDismissed = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theta:news:pick-kommune-dismissed:$_userId', '1');
  }

  Future<void> _save({
    required List<String> kommuner,
    required List<String> muted,
  }) async {
    setState(() => _saveFailed = false);
    try {
      final p = await _api.saveNewsPrefs(
        kommuner: kommuner,
        mutedSourceIds: muted,
      );
      if (!mounted) return;
      setState(() => _prefs = p);
      _reloadList();
    } on ApiException {
      if (mounted) setState(() => _saveFailed = true);
      rethrow;
    }
  }

  Future<void> _fewerFrom(String sourceId) async {
    final p = _prefs!;
    try {
      await _save(kommuner: p.kommuner, muted: [...p.mutedSourceIds, sourceId]);
    } on ApiException {
      // Shown above the list.
    }
  }

  Future<void> _openSettings() async {
    final p = _prefs;
    if (p == null) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _NewsSettingsDialog(
        prefs: p,
        sources: _sources ?? const [],
        onSave: (k, muted) => _save(kommuner: k, muted: muted),
      ),
    );
  }

  String _chipLabel(NewsChip c) {
    final m = NewsMessages.of(context);
    return switch (c.kind) {
      'local' => _joinNames([
        for (final k in c.kommuner) newsAreaName(context, k),
      ], m.and),
      'national' => m.denmark,
      _ => m.all,
    };
  }

  @override
  Widget build(BuildContext context) {
    final m = NewsMessages.of(context);
    final common = CommonMessages.of(context);
    final prefs = _prefs;
    if (prefs == null) {
      return Center(child: Text(_prefsFailed ? m.loadFailed : common.loading));
    }
    final chip = _chip;
    final children = <Widget>[
      Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Semantics(
                label: m.chipsLabel,
                container: true,
                child: Row(
                  children: [
                    for (var i = 0; i < prefs.chips.length; i++) ...[
                      if (prefs.chips[i].kind == 'national' && i > 0)
                        const SizedBox(
                          height: 24,
                          child: VerticalDivider(width: 16),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_chipLabel(prefs.chips[i])),
                          selected: identical(prefs.chips[i], chip),
                          onSelected: (_) => _choose(prefs.chips[i]),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          TextButton(onPressed: _openSettings, child: Text(m.settings)),
        ],
      ),
      if (_saveFailed)
        Text(
          common.somethingWentWrongTryAgain,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      if (prefs.kommuner.isEmpty && !_pickDismissed)
        SkinCard(
          skinMargin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.pickKommune),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: _openSettings,
                        child: Text(m.pickKommuneButton),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: m.hidePickKommune,
                  icon: const Icon(Icons.close),
                  onPressed: _hidePick,
                ),
              ],
            ),
          ),
        ),
    ];

    if (_sourceIds.isEmpty) {
      children.add(_message(m.allMuted));
    } else if (_listFailed && _items.isEmpty) {
      children.add(_message(m.loadFailed));
    } else if ((_loading && _items.isEmpty) || _sources == null) {
      children.add(
        const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    } else if (_items.isEmpty) {
      children.add(_message(m.empty));
    } else {
      for (final item in _items) {
        NewsSource? from;
        for (final s in _sources!) {
          if (s.id == item.sourceId) from = s;
        }
        children.add(
          NewsCard(
            item: item,
            sourceName: from?.name ?? item.sourceId,
            sourceIcon: from?.iconUrl,
            police: from?.kind == 'police',
            onFewerFrom: () => _fewerFrom(item.sourceId),
          ),
        );
      }
    }
    if (_sourceIds.isNotEmpty && _hasMore) {
      children.add(
        Center(
          child: OutlinedButton(
            onPressed: _loading ? null : _loadMore,
            child: Text(_loading ? common.loading : common.showMore),
          ),
        ),
      );
    }
    if (_listFailed && _items.isNotEmpty) {
      children.add(_message(m.loadFailed));
    }

    return LayoutBuilder(
      builder: (context, c) {
        final side = c.maxWidth > 760 ? (c.maxWidth - 760) / 2 : 0.0;
        return RefreshIndicator(
          onRefresh: () async => _reloadList(force: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16 + side, 8, 16 + side, 24),
            children: children,
          ),
        );
      },
    );
  }

  Widget _message(String text) => SkinCard(
    skinMargin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

/// A headline (NewsCard), or a police report (PoliceCard: no picture or
/// share, "Opdateret" when it was updated).
class NewsCard extends StatelessWidget {
  const NewsCard({
    super.key,
    required this.item,
    required this.sourceName,
    this.sourceIcon,
    this.police = false,
    required this.onFewerFrom,
  });

  final NewsItem item;
  final String sourceName;
  final String? sourceIcon;
  final bool police;
  final VoidCallback onFewerFrom;

  String _updatedLabel(BuildContext context, DateTime t) {
    final now = DateTime.now();
    final tag = appLocaleOf(context).intlTag;
    final today =
        t.year == now.year && t.month == now.month && t.day == now.day;
    return today
        ? DateFormat('HH.mm', tag).format(t)
        : DateFormat('d. MMM HH.mm', tag).format(t);
  }

  @override
  Widget build(BuildContext context) {
    final m = NewsMessages.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final when = item.updatedAt ?? item.publishedAt;
    final header = <String>[
      sourceName,
      if (police) m.police else m.newsLabel,
      if (!police && when != null) relativeTime(when),
      if (police && item.updatedAt == null && item.publishedAt != null)
        relativeTime(item.publishedAt!),
    ].join(' · ');
    return SkinCard(
      clipBehavior: Clip.antiAlias,
      skinMargin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => openLink(item.url),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!police && item.imageUrl != null)
              AspectRatio(aspectRatio: 16 / 9, child: NetImage(item.imageUrl)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (sourceIcon != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: NetImage(sourceIcon, width: 18, height: 18),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          header,
                          style: muted,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: CommonMessages.of(context).showMore,
                        icon: const Icon(Icons.more_horiz),
                        onSelected: (v) {
                          if (v == 'fewer') onFewerFrom();
                          if (v == 'share') {
                            showShareNewsDialog(context, item, sourceName);
                          }
                        },
                        itemBuilder: (_) => [
                          if (!police)
                            PopupMenuItem(
                              value: 'share',
                              child: Text(m.shareInGroup),
                            ),
                          PopupMenuItem(
                            value: 'fewer',
                            child: Text(m.fewerFrom(sourceName)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(item.title, style: theme.textTheme.titleMedium),
                  if (police && item.updatedAt != null)
                    Text(
                      m.updatedAt(_updatedLabel(context, item.updatedAt!)),
                      style: muted,
                    ),
                  if (!police &&
                      item.summary != null &&
                      item.summary!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.summary!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Del i en gruppe": pick one of my groups where I may post; its composer
/// opens with the article's address.
Future<void> showShareNewsDialog(
  BuildContext context,
  NewsItem item,
  String sourceName,
) async {
  final slug = await showDialog<String>(
    context: context,
    builder: (_) => _ShareNewsDialog(sourceName: sourceName),
  );
  if (slug == null || !context.mounted) return;
  // The web puts the url in the composer's saved draft; here it rides along
  // as `extra` (see docs/dev/requests/groups.md).
  context.push('/grupper/$slug/skriv', extra: {'text': item.url});
}

class _ShareNewsDialog extends StatefulWidget {
  const _ShareNewsDialog({required this.sourceName});

  final String sourceName;

  @override
  State<_ShareNewsDialog> createState() => _ShareNewsDialogState();
}

class _ShareNewsDialogState extends State<_ShareNewsDialog> {
  List<Group>? _groups;
  Object? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final g = await AppScope.api(context).fetchMyGroups();
        if (mounted) setState(() => _groups = g);
      } on ApiException catch (e) {
        if (mounted) setState(() => _error = e);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = NewsMessages.of(context);
    final common = CommonMessages.of(context);
    final groups = _groups;
    final postable = [
      for (final g in groups ?? const <Group>[])
        if (g.can['createPost'] == true) g,
    ];
    Widget body;
    if (_error != null) {
      body = Text(common.somethingWentWrongTryAgain);
    } else if (groups == null) {
      body = Text(m.loadingGroups);
    } else if (groups.isEmpty) {
      body = Text(m.noGroups);
    } else if (postable.isEmpty) {
      body = Text(m.noPostableGroups);
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final g in postable)
            ListTile(
              title: Text(g.name),
              onTap: () => Navigator.pop(context, g.slug),
            ),
        ],
      );
    }
    return AlertDialog(
      title: Text(m.shareInGroup),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(m.shareIntro(widget.sourceName)),
              const SizedBox(height: 12),
              body,
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(common.cancel),
        ),
      ],
    );
  }
}

/// "Indstil Nyheder": the kommuner and the outlets, edited as a draft and
/// saved whole.
class _NewsSettingsDialog extends StatefulWidget {
  const _NewsSettingsDialog({
    required this.prefs,
    required this.sources,
    required this.onSave,
  });

  final NewsPrefs prefs;
  final List<NewsSource> sources;
  final Future<void> Function(List<String> kommuner, List<String> muted) onSave;

  @override
  State<_NewsSettingsDialog> createState() => _NewsSettingsDialogState();
}

class _NewsSettingsDialogState extends State<_NewsSettingsDialog> {
  late final _kommuner = [...widget.prefs.kommuner];
  late final _muted = {...widget.prefs.mutedSourceIds};
  bool _saving = false;
  bool _failed = false;

  List<String> get _allAreas {
    final tokens = [
      for (final k in kDkLocations.keys)
        if (k.startsWith('kommune:')) k,
      _greenland,
    ];
    tokens.sort(
      (a, b) => newsAreaName(context, a).compareTo(newsAreaName(context, b)),
    );
    return tokens;
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.onSave(_kommuner, _muted.toList());
      if (mounted) Navigator.pop(context);
    } on ApiException {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = NewsMessages.of(context);
    final common = CommonMessages.of(context);
    final theme = Theme.of(context);
    Iterable<Widget> outlets(String heading, bool Function(NewsSource) test) {
      final list = widget.sources.where(test).toList();
      if (list.isEmpty) return const [];
      return [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(heading, style: theme.textTheme.titleSmall),
        ),
        for (final s in list)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(s.name),
            value: !_muted.contains(s.id),
            onChanged: (on) => setState(() {
              if (on == true) {
                _muted.remove(s.id);
              } else {
                _muted.add(s.id);
              }
            }),
          ),
      ];
    }

    final available = [
      for (final t in _allAreas)
        if (!_kommuner.contains(t)) t,
    ];
    return AlertDialog(
      title: Text(m.settingsTitle),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(m.myKommuner, style: theme.textTheme.titleSmall),
              Text(m.myKommunerHint, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              if (_kommuner.isEmpty) Text(m.noKommuner),
              Wrap(
                spacing: 8,
                children: [
                  for (final k in _kommuner)
                    InputChip(
                      label: Text(newsAreaName(context, k)),
                      deleteButtonTooltipMessage: m.removeKommune(
                        newsAreaName(context, k),
                      ),
                      onDeleted: () => setState(() => _kommuner.remove(k)),
                    ),
                ],
              ),
              DropdownButton<String>(
                isExpanded: true,
                hint: Text(m.addKommune),
                value: null,
                items: [
                  for (final t in available)
                    DropdownMenuItem(
                      value: t,
                      child: Text(newsAreaName(context, t)),
                    ),
                ],
                onChanged: (t) {
                  if (t != null) setState(() => _kommuner.add(t));
                },
              ),
              const SizedBox(height: 12),
              Text(m.outlets, style: theme.textTheme.titleMedium),
              ...outlets(
                m.national,
                (s) => s.kind == 'press' && s.coverage == 'national',
              ),
              ...outlets(m.police, (s) => s.kind == 'police'),
              ...outlets(
                m.local,
                (s) => s.kind == 'press' && s.coverage == 'local',
              ),
              if (_failed)
                Text(
                  common.somethingWentWrongTryAgain,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(common.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? common.saving : common.save),
        ),
      ],
    );
  }
}

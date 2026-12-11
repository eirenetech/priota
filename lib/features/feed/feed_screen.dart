// `/feed` (and `/feed/nyheder`): the home feed (upstream app/feed/
// FeedClient.tsx). The posts of the reader's groups in two orders, a "Nye
// opslag" pill while the order stands still, one card at the top (welcome,
// profile nudge or empty feed), the aside in wide windows, and the news
// experiment's tabs for readers who have it.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:priota/features/posts/post_actions.dart';
import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/events/nearby.dart';
import 'package:priota/features/feed/feed_api.dart';
import 'package:priota/features/feed/feed_aside.dart';
import 'package:priota/features/feed/feed_studio.dart';
import 'package:priota/features/feed/news_screen.dart';
import 'package:priota/features/feed/profile_nudge.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/widgets.dart' show messageText;
import 'package:priota/l10n/app/feed.dart';
import 'package:priota/l10n/app/skins_feed.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/feed.dart';
import 'package:priota/features/settings/updates_screen.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/post_card.dart';
import 'package:priota/ui/skin_parts.dart';
import 'package:priota/theme/skin_widgets.dart';

/// The feed's orders (`popular` exists in the API but the web hides it).
const feedSorts = ['newest', 'recent_comments'];

/// From this width the aside stands beside the posts.
const double kFeedAsideBreakpoint = 1100;

const _welcomeDismissedKey = 'welcome_guide_dismissed';

/// True when the signed-in reader has switched the news experiment on.
bool newsExperimentActive(Me? me) {
  final e = me?.raw['enabledExperiments'];
  return e is List && e.contains('news');
}

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key, this.news = false});

  /// Opened at `/feed/nyheder`: the Nyheder tab chosen.
  final bool news;

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late bool _newsTab = widget.news;
  String _sort = 'newest';
  final _feed = GlobalKey<_GroupsFeedState>();

  @override
  Widget build(BuildContext context) {
    final m = FeedMessages.of(context);
    final g = GroupsMessages.of(context);
    final news = NewsMessages.of(context);
    final experiment = newsExperimentActive(AppScope.of(context).me);
    if (widget.news && !experiment && AppScope.of(context).me != null) {
      // `NewsRoute`: without the experiment, Nyheder is the feed.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/feed');
      });
    }
    final showNews = experiment && _newsTab;
    final sortLabel = _sort == 'recent_comments'
        ? g.sortRecentComments
        : g.sortNewest;
    // The studio skins show the title as the page heading and the sort
    // beside "Fra dine grupper" (GroupsFeed).
    final studio = !context.skin.isClassic;
    return Scaffold(
      appBar: AppBar(
        title: studio ? null : Text(m.title),
        actions: [
          // The studio skins have "Nyt opslag" beside their heading.
          if (!showNews && !studio)
            IconButton(
              tooltip: SkinsFeedMessages.of(context).newPost,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => startNewPost(context),
            ),
          if (!showNews && !studio)
            PopupMenuButton<String>(
              tooltip: g.sortPostsBy(sortLabel),
              icon: const Icon(Icons.sort),
              initialValue: _sort,
              onSelected: (s) {
                if (s == _sort) return;
                setState(() => _sort = s);
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'newest', child: Text(g.sortNewest)),
                PopupMenuItem(
                  value: 'recent_comments',
                  child: Text(g.sortRecentComments),
                ),
              ],
            ),
          DesktopRefreshButton(onPressed: () => _feed.currentState?.refresh()),
          const ProfileButton(),
        ],
      ),
      body: Column(
        children: [
          if (experiment)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Semantics(
                label: news.tabsLabel,
                child: SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: false, label: Text(news.groupsTab)),
                    ButtonSegment(value: true, label: Text(news.newsTab)),
                  ],
                  selected: {_newsTab},
                  onSelectionChanged: (s) => setState(() => _newsTab = s.first),
                ),
              ),
            ),
          Expanded(
            // The posts stay mounted while Nyheder shows, so coming back
            // finds them in the order and pages they were left with.
            child: IndexedStack(
              index: showNews ? 1 : 0,
              children: [
                GroupsFeed(
                  key: _feed,
                  sort: _sort,
                  onSort: (s) {
                    if (s == _sort) return;
                    setState(() => _sort = s);
                  },
                ),
                // Like upstream's NewsPanel: Nyheder mounts only while chosen.
                if (showNews) const NewsTab() else const SizedBox.shrink(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The posts of the reader's groups, with the slot above them.
class GroupsFeed extends StatefulWidget {
  const GroupsFeed({super.key, required this.sort, this.onSort});

  final String sort;

  /// The sort control the studio skins put beside "Fra dine grupper".
  final ValueChanged<String>? onSort;

  @override
  State<GroupsFeed> createState() => _GroupsFeedState();
}

class _GroupsFeedState extends State<GroupsFeed> {
  final _entries = <FeedEntry>[];
  String? _cursor;
  bool _hasMore = true;
  bool _loading = false;
  ApiException? _error;
  int _pages = 0;
  int _generation = 0;
  bool _loadedOnce = false;

  // Polling page 1 (`ifChanged`) and the frozen order (OSO-622): new posts
  // are counted in the pill, not slipped in above what is being read.
  String? _state;
  Timer? _poll;
  Duration _pollAfter = const Duration(seconds: 10);
  DateTime _frozenAt = DateTime.now();
  FeedPage? _livePage;
  final _pending = <int>{};

  // The slot: welcome card, nudge or nothing.
  List<Group>? _myGroups;
  bool _groupsSettled = false;
  bool? _welcomeDismissed;
  bool _dismissedThisLoad = false;

  final _scroll = ScrollController();

  // The studio skins' featured event and the right column (Klassisk reads
  // them only for its right column, in wide windows).
  bool _studioRequested = false;
  List<GroupEventItem>? _events;
  List<Group>? _suggested;

  ApiClient get _api => AppScope.api(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Skins can be switched while the feed is open.
    if (!context.skin.isClassic) _requestStudio();
  }

  void _requestStudio() {
    if (_studioRequested) return;
    _studioRequested = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadStudio());
  }

  Future<void> _loadStudio() async {
    if (!mounted) return;
    final api = _api;
    try {
      // Near the reader first, not the next event anywhere in Denmark.
      final place = await loadEventsPlace(api, AppScope.read(context).me?.id);
      final events = await api.fetchFeedEvents(place);
      if (mounted) setState(() => _events = events);
    } on ApiException {
      if (mounted) setState(() => _events = const []);
    }
    try {
      final groups = await api.fetchSuggestedGroups();
      if (mounted) setState(() => _suggested = groups);
    } on ApiException {
      if (mounted) setState(() => _suggested = const []);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMore();
      _loadSlot();
    });
  }

  @override
  void didUpdateWidget(GroupsFeed old) {
    super.didUpdateWidget(old);
    if (old.sort != widget.sort) refresh();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadSlot() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(
      () => _welcomeDismissed = prefs.getBool(_welcomeDismissedKey) ?? false,
    );
    try {
      final groups = await _api.fetchMyGroups();
      if (mounted) setState(() => _myGroups = groups);
    } on ApiException {
      // Unknown: no welcome card.
    } finally {
      if (mounted) setState(() => _groupsSettled = true);
    }
  }

  Future<void> _dismissWelcome() async {
    setState(() {
      _welcomeDismissed = true;
      _dismissedThisLoad = true;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_welcomeDismissedKey, true);
  }

  /// Back to the first page in the current order.
  Future<void> refresh() async {
    _generation++;
    _poll?.cancel();
    setState(() {
      _entries.clear();
      _cursor = null;
      _hasMore = true;
      _loading = false;
      _error = null;
      _pages = 0;
      _state = null;
      _pending.clear();
      _livePage = null;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    final gen = _generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _api.fetchFeed(sort: widget.sort, cursor: _cursor);
      if (!mounted || gen != _generation) return;
      setState(() {
        final seen = {for (final e in _entries) e.post.id};
        _entries.addAll(page.entries.where((e) => seen.add(e.post.id)));
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
        _loadedOnce = true;
        _pages++;
        if (_pages == 1) {
          _state = page.state;
          _frozenAt = _latest(page.entries);
          if (page.pollAfterMs != null && page.pollAfterMs! > 0) {
            _pollAfter = Duration(milliseconds: page.pollAfterMs!);
          }
        }
      });
      _schedulePoll();
    } on ApiException catch (e) {
      if (!mounted || gen != _generation) return;
      setState(() {
        _error = e;
        _loading = false;
        _loadedOnce = true;
        _hasMore = false;
      });
    }
  }

  DateTime _latest(List<FeedEntry> entries) {
    var t = DateTime.now();
    for (final e in entries) {
      if (e.sortedAt.isAfter(t)) t = e.sortedAt;
    }
    return t;
  }

  /// Polls page 1 while at most one page is loaded (OSO-622).
  void _schedulePoll() {
    _poll?.cancel();
    if (_pages > 1 || !mounted) return;
    _poll = Timer(_pollAfter, _pollOnce);
  }

  Future<void> _pollOnce() async {
    if (!mounted || _pages > 1) return;
    final gen = _generation;
    try {
      final page = await _api.fetchFeed(sort: widget.sort, ifChanged: _state);
      if (!mounted || gen != _generation) return;
      if (page.pollAfterMs != null && page.pollAfterMs! > 0) {
        _pollAfter = Duration(milliseconds: page.pollAfterMs!);
      }
      if (!page.unchanged) {
        _state = page.state;
        final shown = {for (final e in _entries) e.post.id};
        setState(() {
          // Posts already shown take their fresh copy in place.
          for (final e in page.entries) {
            final i = _entries.indexWhere((x) => x.post.id == e.post.id);
            if (i >= 0) _entries[i] = e;
          }
          for (final e in page.entries) {
            if (!shown.contains(e.post.id) &&
                e.post.createdAt.isAfter(_frozenAt)) {
              _pending.add(e.post.id);
            }
          }
          _livePage = page;
        });
      }
    } on ApiException {
      // Try again at the next tick.
    }
    _schedulePoll();
  }

  /// The pill: take the newest order and go to the top.
  void _reveal() {
    final page = _livePage;
    if (page == null) return;
    setState(() {
      _entries
        ..clear()
        ..addAll(page.entries);
      _cursor = page.nextCursor;
      _hasMore = page.hasMore && page.nextCursor != null;
      _pages = 1;
      _pending.clear();
      _frozenAt = _latest(page.entries);
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _more(PostCard post) async {
    final changed = await showPostActions(context, post);
    if (changed == null || !mounted) return;
    final i = _entries.indexWhere((e) => e.post.id == post.id);
    if (i < 0) return;
    setState(() {
      if (changed.wasRemoved) {
        _entries.removeAt(i);
      } else {
        _entries[i] = FeedEntry(sortedAt: _entries[i].sortedAt, post: changed);
      }
    });
  }

  Future<void> _react(PostCard post, String emoji, bool mine) async {
    try {
      final r = await _api.toggleReaction(post.id, emoji, mine: mine);
      final i = _entries.indexWhere((e) => e.post.id == post.id);
      if (i >= 0 && mounted) {
        setState(
          () => _entries[i] = FeedEntry(
            sortedAt: _entries[i].sortedAt,
            post: post.withReactions(r),
          ),
        );
      }
    } on ApiException catch (e) {
      if (mounted) showError(context, e);
    }
  }

  bool get _slotSettled =>
      _welcomeDismissed != null && _groupsSettled && _loadedOnce;

  bool get _showWelcome =>
      _welcomeDismissed == false && (_myGroups?.isEmpty ?? false);

  @override
  Widget build(BuildContext context) {
    final m = FeedMessages.of(context);
    final studio = !context.skin.isClassic;
    final emptySlot =
        _slotSettled && _entries.isEmpty && !_hasMore && !_showWelcome;
    final top = <Widget>[
      const UpdateNudge(),
      if (studio) ..._studioTop(context),
      if (_slotSettled)
        if (_showWelcome)
          _WelcomeCard(onDismiss: _dismissWelcome)
        else if (!_dismissedThisLoad && !emptySlot)
          const ProfileNudge(),
    ];
    final items = <Widget Function(BuildContext)>[
      for (final w in top) (_) => w,
      for (final e in _entries) (ctx) => _postTile(ctx, e.post),
      (ctx) => _footer(ctx, emptySlot),
    ];

    final list = LayoutBuilder(
      builder: (context, c) => RefreshIndicator(
        onRefresh: refresh,
        child: ListView.builder(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: readablePadding(c.maxWidth, vertical: 8),
          itemCount: items.length,
          itemBuilder: (context, i) {
            if (i >= items.length - 4 &&
                _hasMore &&
                !_loading &&
                _error == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _loadMore();
              });
            }
            return items[i](context);
          },
        ),
      ),
    );

    final withPill = Stack(
      children: [
        list,
        if (_pending.isNotEmpty)
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: Center(
              child: Semantics(
                liveRegion: true,
                child: FilledButton.icon(
                  icon: const Icon(Icons.arrow_upward, size: 18),
                  label: Text(m.newPosts(_pending.length)),
                  onPressed: _reveal,
                ),
              ),
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, c) {
        if (studio) return _studioLayout(context, c, withPill);
        if (c.maxWidth < kFeedAsideBreakpoint) return withPill;
        _requestStudio();
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: withPill),
            SizedBox(
              width: 320,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(0, 8, 16, 16),
                // Klassisk has no featured event: the column starts with
                // the first one.
                child: FeedStudioColumn(
                  events: _events?.take(3).toList(),
                  groups: _suggested,
                  below: const FeedAside(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _postTile(BuildContext context, PostCard post) => SkinListItem(
    child: PostCardView(
      post: post,
      onTap: () => openPost(context, post.id, initial: post),
      onGroupTap: () =>
          openGroup(context, post.group.slug, title: post.group.name),
      onReact: (emoji, mine) => _react(post, emoji, mine),
      onMore: () => _more(post),
    ),
  );

  /// The studio skins' top of the feed: the heading with "Nyt opslag", the
  /// featured event, and "Fra dine grupper" with the sort.
  List<Widget> _studioTop(BuildContext context) {
    final m = FeedMessages.of(context);
    final s = SkinsFeedMessages.of(context);
    final g = GroupsMessages.of(context);
    final inset = skinListInset(context);
    final narrow = MediaQuery.sizeOf(context).width < 720;
    final featured = _events?.firstOrNull;
    final sortLabel = widget.sort == 'recent_comments'
        ? g.sortRecentComments
        : g.sortNewest;
    return [
      Padding(
        padding: inset.copyWith(top: narrow ? 14 : 23),
        child: SkinPageHeading(m.title, action: const FeedNewPostButton()),
      ),
      if (featured != null)
        Padding(
          padding: inset.copyWith(top: 4, bottom: narrow ? 16 : 22),
          child: FeedFeaturedEvent(event: featured),
        ),
      Padding(
        padding: inset.copyWith(bottom: 12),
        child: SkinSectionTitle(
          s.fromYourGroups,
          trailing: SkinSortButton<String>(
            value: widget.sort,
            tooltip: g.sortPostsBy(sortLabel),
            icon: widget.sort == 'recent_comments'
                ? Icons.forum_outlined
                : Icons.schedule,
            items: [
              ('newest', g.sortNewest),
              ('recent_comments', g.sortRecentComments),
            ],
            onSelected: (v) => widget.onSort?.call(v),
          ),
        ),
      ),
    ];
  }

  /// The studio skins' layout: the posts, and from 1180 px the right column
  /// with the calendar, the groups to explore, the tip and the feedback.
  Widget _studioLayout(BuildContext context, BoxConstraints c, Widget posts) {
    final wide =
        MediaQuery.sizeOf(context).width >= kFeedStudioColumnBreakpoint &&
        c.maxWidth >= 900;
    if (!wide) return posts;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: posts),
        SizedBox(
          width: kFeedStudioColumnWidth + 24,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(0, 24, 24, 24),
            child: FeedStudioColumn(
              events: _events?.skip(1).take(3).toList(),
              groups: _suggested,
              below: const FeedAside(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _footer(BuildContext context, bool emptySlot) {
    final m = FeedMessages.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    if (_loading || (_hasMore && _error == null)) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            if (_entries.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(m.loadingMore, style: muted),
            ],
          ],
        ),
      );
    }
    if (_error != null) {
      return _StateCard(
        heading: m.loadFailed,
        body: Text(m.reloadHint, style: muted, textAlign: TextAlign.center),
        action: TextButton(
          onPressed: refresh,
          child: Text(GroupsMessages.of(context).tryAgain),
        ),
      );
    }
    if (emptySlot) {
      return _StateCard(
        heading: m.emptyHeading,
        body: messageText(
          m.emptyHint((String t) => RichSpan.link(t, '/grupper')),
          style: muted,
          align: TextAlign.center,
        ),
      );
    }
    return const SizedBox(height: 24);
  }
}

class _StateCard extends StatelessWidget {
  const _StateCard({required this.heading, required this.body, this.action});

  final String heading;
  final Widget body;
  final Widget? action;

  @override
  Widget build(BuildContext context) => SkinCard(
    margin: const EdgeInsets.all(16),
    skinMargin: skinListInset(context).copyWith(bottom: 14),
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            heading,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          body,
          ?action,
        ],
      ),
    ),
  );
}

/// "Du er ikke med i nogen grupper": three ways in.
class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final m = FeedMessages.of(context);
    final me = AppScope.of(context).me;
    final theme = Theme.of(context);
    // `/grupper` is a tab of the shell: go to it rather than push it.
    Widget row(IconData icon, String title, String hint, String path) =>
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(hint),
          onTap: () =>
              path == '/grupper' ? context.go(path) : context.push(path),
        );
    return SkinCard(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      skinMargin: skinListInset(context).copyWith(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.noGroupsHeading,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(m.noGroupsIntro),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: m.hideWelcome,
                  icon: const Icon(Icons.close),
                  onPressed: onDismiss,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (me != null)
              row(
                Icons.person_outline,
                m.editProfile,
                m.editProfileHint,
                '/profil/${me.id}?rediger=1',
              ),
            row(
              Icons.groups_outlined,
              m.exploreGroups,
              m.exploreGroupsHint,
              '/grupper',
            ),
            row(
              Icons.add_circle_outline,
              m.createGroup,
              m.createGroupHint,
              '/grupper/opret',
            ),
          ],
        ),
      ),
    );
  }
}

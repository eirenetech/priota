import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/messages/messages_api.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/features/messages/participants.dart';
import 'package:priota/features/messages/widgets/conversation_row.dart';
import 'package:priota/features/messages/widgets/time_text.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/c_unread.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';
import 'package:priota/features/messages/conversation_screen.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/theme/skin_widgets.dart';

/// Whether the inbox and the open conversation stand side by side: the
/// studio skins from [kRailBreakpoint] (the prototype's two panes). Klassisk
/// and narrow windows push the conversation over the inbox.
bool messagesTwoPane(BuildContext context) =>
    !context.skin.isClassic &&
    MediaQuery.sizeOf(context).width >= kRailBreakpoint;

/// `/beskeder`: the inbox, requests among it (`MessengerLayout`'s list
/// upstream). Alle / Ulæste and a name search are the server's filters
/// (`?unreadOnly=`, `?q=`); the same words also search the messages' text
/// (`GET /conversations/search`) below the conversations.
///
/// In two panes ([messagesTwoPane]) the conversation [selectedId] stands to
/// the right; `/beskeder/:id` builds this screen then, and choosing another
/// row replaces that route, so the address follows the selection.
class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({
    super.key,
    this.initialQuery,
    this.pollInterval = const Duration(seconds: 20),
    this.selectedId,
    this.selectedInitial,
    this.afterSend,
    this.findMessageId,
    this.threadPollInterval,
  });

  /// `?q=`; read from the route when null.
  final String? initialQuery;
  final Duration pollInterval;

  /// The open conversation in two panes (`/beskeder/:id`).
  final int? selectedId;

  /// Its inbox row, shown at once.
  final Conversation? selectedInitial;

  final ConversationAfterSend? afterSend;

  /// `?besked=`: the message to open the conversation at.
  final int? findMessageId;

  /// Overrides the open conversation's poll pace (tests).
  final Duration? threadPollInterval;

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  Timer? _debounce;
  Timer? _poll;
  bool _unreadOnly = false;
  String _query = '';

  final _items = <Conversation>[];
  String? _cursor;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  ApiException? _error;
  int _generation = 0;

  // The words in the messages (OSO-815).
  final _hits = <MessageSearchHit>[];
  String? _hitsCursor;
  bool _hitsMore = false;
  bool _hitsLoading = false;
  bool _hitsFailed = false;
  bool _hitsFurtherFailed = false;
  bool _hitsFurther = false;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      var q = widget.initialQuery;
      if (q == null) {
        try {
          q = GoRouterState.of(context).uri.queryParameters['q'];
        } catch (_) {}
      }
      if (q != null && q.trim().isNotEmpty) {
        _search.text = q;
        _query = q.trim();
      }
      _reload();
      _poll = Timer.periodic(widget.pollInterval, (_) => _quietRefresh());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _poll?.cancel();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    if (p.pixels >= p.maxScrollExtent - 300) _loadMore();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      final q = v.trim();
      if (q == _query) return;
      setState(() => _query = q);
      _reload();
    });
  }

  Future<void> _reload() async {
    final gen = ++_generation;
    setState(() {
      _loading = true;
      _error = null;
      _cursor = null;
      _hasMore = false;
    });
    _searchMessages(gen);
    try {
      final page = await _api.inbox(
        unreadOnly: _unreadOnly,
        query: _query.isEmpty ? null : _query,
      );
      if (!mounted || gen != _generation) return;
      setState(() {
        _items
          ..clear()
          ..addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || gen != _generation) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  /// The first page again, without a spinner, while only it is shown.
  Future<void> _quietRefresh() async {
    if (!mounted || _loading || _loadingMore || _error != null) return;
    if (_items.length > 30) return;
    final gen = _generation;
    try {
      final page = await _api.inbox(
        unreadOnly: _unreadOnly,
        query: _query.isEmpty ? null : _query,
      );
      if (!mounted || gen != _generation) return;
      setState(() {
        _items
          ..clear()
          ..addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
      });
    } on ApiException {
      // The next tick tries again.
    }
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore || _cursor == null) return;
    final gen = _generation;
    setState(() => _loadingMore = true);
    try {
      final page = await _api.inbox(
        cursor: _cursor,
        unreadOnly: _unreadOnly,
        query: _query.isEmpty ? null : _query,
      );
      if (!mounted || gen != _generation) return;
      setState(() {
        final known = _items.map((c) => c.id).toSet();
        _items.addAll(page.items.where((c) => !known.contains(c.id)));
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loadingMore = false;
      });
    } on ApiException {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  bool get _messageSearchOn => _query.isNotEmpty && !_unreadOnly;

  Future<void> _searchMessages(int gen, {bool further = false}) async {
    if (!_messageSearchOn) {
      setState(() {
        _hits.clear();
        _hitsMore = false;
        _hitsLoading = false;
        _hitsFailed = false;
      });
      return;
    }
    setState(() {
      if (further) {
        _hitsFurther = true;
        _hitsFurtherFailed = false;
      } else {
        _hits.clear();
        _hitsCursor = null;
        _hitsLoading = true;
        _hitsFailed = false;
      }
    });
    try {
      final page = await _api.searchMessages(
        _query,
        cursor: further ? _hitsCursor : null,
      );
      if (!mounted || gen != _generation) return;
      setState(() {
        _hits.addAll(page.items);
        _hitsCursor = page.nextCursor;
        _hitsMore = page.hasMore && page.nextCursor != null;
        _hitsLoading = false;
        _hitsFurther = false;
      });
    } on ApiException {
      if (!mounted || gen != _generation) return;
      setState(() {
        if (further) {
          _hitsFurtherFailed = true;
          _hitsFurther = false;
        } else {
          _hitsFailed = true;
          _hitsLoading = false;
        }
      });
    }
  }

  /// A row chosen: in two panes it opens on the right (the route is replaced
  /// when a conversation is open there already, else pushed); otherwise the
  /// conversation's page is pushed over the inbox.
  void _select(Conversation c, {int? messageId}) {
    final location = messageId == null
        ? '/beskeder/${c.id}'
        : '/beskeder/${c.id}?besked=$messageId';
    final extra = messageId == null ? c : null;
    if (messagesTwoPane(context) && widget.selectedId != null) {
      context.replace(location, extra: extra);
    } else {
      _open(location, extra: extra);
    }
  }

  Future<void> _open(String location, {Object? extra}) async {
    final auth = AppScope.read(context);
    await context.push(location, extra: extra);
    if (!mounted) return;
    _quietRefresh();
    auth.refreshMe();
  }

  List<Widget> _actions(BuildContext context) => [
    IconButton(
      tooltip: DmsMessages.of(context).newMessage,
      icon: const Icon(Icons.edit_square),
      onPressed: () => _open('/beskeder/ny'),
    ),
    DesktopRefreshButton(onPressed: _reload),
    const ProfileButton(),
  ];

  @override
  Widget build(BuildContext context) {
    final t = DmsMessages.of(context);
    if (context.skin.isClassic) {
      return Scaffold(
        appBar: AppBar(title: Text(t.heading), actions: _actions(context)),
        body: LayoutBuilder(
          builder: (context, constraints) => RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: readablePadding(constraints.maxWidth),
              children: [..._filters(context), ..._body(context)],
            ),
          ),
        ),
      );
    }

    // Studio skins: the page heading (with the actions) over the inbox; in
    // two panes the inbox panel and the open conversation side by side.
    final heading = SkinPageHeading(
      t.heading,
      action: Row(mainAxisSize: MainAxisSize.min, children: _actions(context)),
    );
    // The open thread can sit in a different navigator from the previous tab.
    final appBar = widget.selectedId != null || context.canPop()
        ? AppBar(
            leading: routeBackButton(context, '/beskeder'),
            toolbarHeight: 44,
          )
        : null;
    if (!messagesTwoPane(context)) {
      return Scaffold(
        appBar: appBar,
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) => RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: pagePadding(context, constraints.maxWidth),
                children: [
                  heading,
                  ..._filters(context),
                  const SizedBox(height: 8),
                  ..._body(context, panels: true),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final side = width >= 1100 ? 32.0 : 18.0;
            final inboxWidth = ((width - 2 * side) * .34).clamp(220.0, 330.0);
            return Padding(
              padding: EdgeInsets.fromLTRB(side, 14, side, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  heading,
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(width: inboxWidth, child: _inboxPane()),
                        const SizedBox(width: 14),
                        Expanded(child: _threadPane()),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// The left pane: the filters and the rows in one panel.
  Widget _inboxPane() => SkinPanel(
    fold: false,
    child: RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 6),
        children: [
          ..._filters(context),
          const SizedBox(height: 4),
          ..._body(context),
        ],
      ),
    ),
  );

  /// The right pane: the open conversation, or a word to choose one.
  Widget _threadPane() {
    final id = widget.selectedId;
    if (id == null) {
      return SkinPanel(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              DmsMessages.of(context).pickConversation,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.skinPalette.muted),
            ),
          ),
        ),
      );
    }
    return SkinPanel(
      child: ConversationScreen(
        key: ValueKey('$id:${widget.findMessageId}'),
        conversationId: id,
        initial: widget.selectedInitial?.id == id
            ? widget.selectedInitial
            : _items.where((c) => c.id == id).firstOrNull,
        findMessageId: widget.findMessageId,
        afterSend: widget.afterSend,
        pollInterval: widget.threadPollInterval,
        embedded: true,
      ),
    );
  }

  /// The name search and Alle / Ulæste.
  List<Widget> _filters(BuildContext context) {
    final t = DmsMessages.of(context);
    final tu = CUnreadMessages.of(context);
    final classic = context.skin.isClassic;
    final h = classic ? 16.0 : (messagesTwoPane(context) ? 12.0 : 0.0);
    return [
      Padding(
        padding: EdgeInsets.fromLTRB(h, classic ? 12 : 6, h, 4),
        child: TextField(
          controller: _search,
          onChanged: _onSearch,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: t.searchNamesLabel,
            border: classic ? const OutlineInputBorder() : null,
            isDense: true,
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: CommonMessages.of(context).close,
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _search.clear();
                      _onSearch('');
                    },
                  ),
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: h, vertical: 4),
        child: Align(
          alignment: Alignment.centerLeft,
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: false, label: Text(tu.showAll)),
              ButtonSegment(value: true, label: Text(tu.showUnread)),
            ],
            selected: {_unreadOnly},
            onSelectionChanged: (s) {
              setState(() => _unreadOnly = s.first);
              _reload();
            },
          ),
        ),
      ),
    ];
  }

  /// The rows; with [panels] (studio skins, one column) each row is its own
  /// panel with a gap.
  List<Widget> _body(BuildContext context, {bool panels = false}) {
    final t = DmsMessages.of(context);
    final theme = Theme.of(context);
    if (_loading) return const [LoadingView()];
    if (_error != null) {
      return [
        ErrorView(
          error: ApiException(0, 'inboxFailed', t.inboxFailed),
          onRetry: _reload,
        ),
      ];
    }
    final messagesSpeak =
        _messageSearchOn &&
        (_hitsLoading || _hitsFailed || _hits.isNotEmpty || _hitsMore);
    final out = <Widget>[];
    if (_items.isEmpty && !messagesSpeak) {
      out.add(
        EmptyView(
          text: _query.isNotEmpty
              ? t.noMatches
              : _unreadOnly
              ? t.noUnread
              : t.noMessagesYet,
          icon: Icons.chat_bubble_outline,
        ),
      );
    }
    if (_messageSearchOn && _items.isNotEmpty) {
      out.add(_SectionLabel(t.searchPeople));
    }
    for (final c in _items) {
      final row = ConversationRow(
        conversation: c,
        selected: c.id == widget.selectedId,
        onTap: () => _select(c),
        onChanged: _quietRefresh,
      );
      out.add(panels ? PanelItem(child: row) : row);
    }
    if (_loadingMore) {
      out.add(
        const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    } else if (_hasMore) {
      out.add(
        Center(
          child: TextButton(
            onPressed: _loadMore,
            child: Text(CommonMessages.of(context).showMore),
          ),
        ),
      );
    }
    if (_messageSearchOn) {
      if (_hitsLoading) {
        out.add(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 8),
                Text(t.searchingMessages),
              ],
            ),
          ),
        );
      } else if (_hitsFailed) {
        out.add(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(t.searchFailed),
                TextButton(
                  onPressed: () => _searchMessages(_generation),
                  child: Text(CommonMessages.of(context).tryAgain),
                ),
              ],
            ),
          ),
        );
      } else if (_hits.isNotEmpty || _hitsMore) {
        out.add(_SectionLabel(t.searchMessages));
        for (final hit in _hits) {
          final row = _HitRow(
            hit: hit,
            onTap: () => _select(hit.conversation, messageId: hit.messageId),
          );
          out.add(panels ? PanelItem(child: row) : row);
        }
        if (_hitsMore) {
          if (_hitsFurtherFailed) {
            out.add(Text(t.searchFailed, textAlign: TextAlign.center));
          }
          out.add(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton(
                onPressed: _hitsFurther
                    ? null
                    : () => _searchMessages(_generation, further: true),
                child: Text(
                  _hitsFurther ? t.searchingMessages : t.searchFurther,
                ),
              ),
            ),
          );
        }
      }
    }
    out.add(const _BlockedUsers());
    out.add(SizedBox(height: theme.useMaterial3 ? 24 : 16));
    return out;
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium,
    ),
  );
}

/// One message that holds the searched words, its words marked.
class _HitRow extends StatelessWidget {
  const _HitRow({required this.hit, required this.onTap});

  final MessageSearchHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = DmsMessages.of(context);
    final theme = Theme.of(context);
    final c = hit.conversation;
    final title = conversationTitle(c, t);
    final ex = hit.excerpt;
    final start = hit.matchStart.clamp(0, ex.length);
    final end = (hit.matchStart + hit.matchLength).clamp(start, ex.length);
    final marked = TextSpan(
      children: [
        TextSpan(text: ex.substring(0, start)),
        TextSpan(
          text: ex.substring(start, end),
          style: TextStyle(
            backgroundColor: theme.colorScheme.tertiaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
        TextSpan(text: ex.substring(end)),
      ],
    );
    final String? prefix = hit.isMine
        ? null
        : c.isGroup && hit.author != null
        ? '${firstName(personName(hit.author, t))}: '
        : c.isGroup && hit.importedAuthorName != null
        ? '${hit.importedAuthorName}: '
        : null;
    final line = hit.isMine
        ? Text(
            msgText(t.mineExcerpt(RichSpan.text(ex))),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          )
        : Text.rich(
            TextSpan(
              children: [
                if (prefix != null) TextSpan(text: prefix),
                marked,
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          );
    return ListTile(
      onTap: onTap,
      leading: UserAvatar(avatar: c.avatar, name: title, size: 44),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: line,
      trailing: Text(
        timeAgo(context, hit.createdAt),
        style: theme.textTheme.labelSmall,
      ),
    );
  }
}

/// "Blokerede personer (n)", folded, with Fjern blokering (`BlockedUsers`).
class _BlockedUsers extends StatefulWidget {
  const _BlockedUsers();

  @override
  State<_BlockedUsers> createState() => _BlockedUsersState();
}

class _BlockedUsersState extends State<_BlockedUsers> {
  final _blocked = <BlockedUser>[];
  String? _cursor;
  bool _hasMore = false;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({bool more = false}) async {
    setState(() => _loadingMore = more);
    try {
      final page = await AppScope.api(context)
          .blocks(cursor: more ? _cursor : null, limit: 50);
      if (!mounted) return;
      setState(() {
        if (!more) _blocked.clear();
        _blocked.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _unblock(int userId) async {
    final t = DmsMessages.of(context);
    setState(() => _error = null);
    try {
      await AppScope.api(context).unblockUser(userId);
      if (!mounted) return;
      setState(() => _blocked.removeWhere((b) => b.user.id == userId));
    } catch (_) {
      if (mounted) setState(() => _error = t.unblockFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_blocked.isEmpty) return const SizedBox.shrink();
    final t = DmsMessages.of(context);
    return ExpansionTile(
      title: Text(t.blockedPeople(_blocked.length, _hasMore)),
      children: [
        for (final b in _blocked)
          ListTile(
            leading: UserAvatar(
              avatar: b.user.avatar,
              name: personName(b.user, t),
              size: 32,
            ),
            title: Text(personName(b.user, t)),
            trailing: TextButton(
              onPressed: () => _unblock(b.user.id),
              child: Text(t.unblock),
            ),
          ),
        if (_hasMore)
          TextButton(
            onPressed: _loadingMore ? null : () => _load(more: true),
            child: Text(
              _loadingMore ? t.fetching : CommonMessages.of(context).showMore,
            ),
          ),
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}

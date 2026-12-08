// `/grupper/[slug]`: the group's posts (upstream (diskussion)/page.tsx and
// GroupFeedClient), under the group header, with the info column beside them
// in wide windows.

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
import 'package:priota/features/groups/group_frame.dart';
import 'package:priota/features/groups/group_sidebar.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/features/groups/widgets.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/c_group.dart';
import 'package:priota/l10n/theta/group_share.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/post_card.dart';
import 'package:priota/ui/states.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/ui/skin_parts.dart';

/// From this width the info column stands beside the posts.
const double kGroupSidebarBreakpoint = 1100;

class GroupScreen extends StatelessWidget {
  const GroupScreen({super.key, required this.groupRef, this.initial});

  /// The slug (or id) from the path.
  final String groupRef;
  final Group? initial;

  @override
  Widget build(BuildContext context) => GroupFrame(
    slug: groupRef,
    initial: initial,
    tab: GroupTab.discussion,
    builder: (context, group, header) => LayoutBuilder(
      builder: (context, c) {
        final body = group.canReadContent
            ? GroupFeed(group: group, header: header)
            : GroupTabListView(
                header: header,
                children: [
                  _LockCard(group: group),
                  if (c.maxWidth < kGroupSidebarBreakpoint)
                    GroupInfoSidebar(group: group),
                ],
              );
        if (c.maxWidth < kGroupSidebarBreakpoint) return body;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: body),
            SizedBox(
              width: 340,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(0, 8, 16, 16),
                children: [GroupInfoSidebar(group: group)],
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// "Privat gruppe": what a non-member sees instead of the posts.
class _LockCard extends StatelessWidget {
  const _LockCard({required this.group});

  final Group group;

  @override
  Widget build(BuildContext context) {
    final m = GroupsMessages.of(context);
    return SectionCard(
      children: [
        const Icon(Icons.lock_outline, size: 32),
        const SizedBox(height: 8),
        Text(
          m.privateGroup,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          group.isPending ? m.requestPending : m.requestToSee,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// The group's posts: sort, pinned first (the server's order), infinite
/// scroll, and the welcome card after the last page.
class GroupFeed extends StatefulWidget {
  const GroupFeed({super.key, required this.group, required this.header});

  final Group group;
  final Widget header;

  @override
  State<GroupFeed> createState() => _GroupFeedState();
}

/// The orders the web offers (`popular` exists in the API, not in the menu).
const groupFeedSorts = ['newest', 'recent_comments'];

class _GroupFeedState extends State<GroupFeed> {
  String _sort = 'newest';
  final _posts = <PostCard>[];
  String? _cursor;
  bool _hasMore = true;
  bool _loading = false;
  ApiException? _error;
  int _generation = 0;
  bool _inviteCardHidden = true;

  ApiClient get _api => AppScope.api(context);
  Group get g => widget.group;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMore();
      _readInviteCard();
    });
  }

  String get _inviteKey => 'invite_people_card_hidden:${g.id}';

  Future<void> _readInviteCard() async {
    if (!g.canAdminister || g.memberCount >= 5) return;
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _inviteCardHidden = prefs.getBool(_inviteKey) ?? false);
    }
  }

  Future<void> _hideInviteCard() async {
    setState(() => _inviteCardHidden = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_inviteKey, true);
  }

  Future<void> _refresh() async {
    _generation++;
    setState(() {
      _posts.clear();
      _cursor = null;
      _hasMore = true;
      _loading = false;
      _error = null;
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
      final page = await _api.fetchGroupPosts(
        g.slug,
        cursor: _cursor,
        sort: _sort,
      );
      if (!mounted || gen != _generation) return;
      setState(() {
        final seen = {for (final p in _posts) p.id};
        _posts.addAll(page.items.where((p) => !seen.contains(p.id)));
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

  Future<void> _more(PostCard post) async {
    final changed = await showPostActions(context, post);
    if (changed == null || !mounted) return;
    final i = _posts.indexWhere((p) => p.id == post.id);
    if (i < 0) return;
    setState(() {
      if (changed.wasRemoved) {
        _posts.removeAt(i);
      } else {
        _posts[i] = changed;
      }
    });
  }

  Future<void> _react(PostCard post, String emoji, bool mine) async {
    try {
      final r = await _api.toggleReaction(post.id, emoji, mine: mine);
      final i = _posts.indexWhere((p) => p.id == post.id);
      if (i >= 0 && mounted) setState(() => _posts[i] = post.withReactions(r));
    } on ApiException catch (e) {
      if (mounted) showError(context, e);
    }
  }

  void _setSort(String s) {
    if (s == _sort) return;
    _sort = s;
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final items = <Widget Function(BuildContext)>[
      (_) => widget.header,
      (_) => _top(context),
      for (final p in _posts) (ctx) => _postTile(ctx, p),
      (ctx) => _footer(ctx),
    ];
    return LayoutBuilder(
      builder: (context, c) => RefreshIndicator(
        onRefresh: () async {
          await context.findAncestorStateOfType<GroupFrameState>()?.reload();
          await _refresh();
        },
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: readablePadding(c.maxWidth),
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
  }

  Widget _postTile(BuildContext context, PostCard post) => SkinListItem(
    child: PostCardView(
      post: post,
      showGroup: false,
      onTap: () => openPost(context, post.id, initial: post),
      onReact: (emoji, mine) => _react(post, emoji, mine),
      onMore: () => _more(post),
    ),
  );

  Widget _top(BuildContext context) {
    final m = GroupsMessages.of(context);
    final share = GroupShareMessages.of(context);
    final canPost = g.can['createPost'] == true;
    final sortLabel = _sort == 'recent_comments'
        ? m.sortRecentComments
        : m.sortNewest;
    final studio = !context.skin.isClassic;
    return Padding(
      padding: studio
          ? skinListInset(context).copyWith(top: 4, bottom: 12)
          : const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_inviteCardHidden)
            SectionCard(
              title: share.title,
              children: [
                Text(share.cardBody),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton(
                      onPressed: () =>
                          context.push('/grupper/${g.slug}/inviter'),
                      child: Text(share.share),
                    ),
                    TextButton(
                      onPressed: _hideInviteCard,
                      child: Text(share.cardHide),
                    ),
                  ],
                ),
              ],
            ),
          if (canPost)
            SkinCard(
              margin: const EdgeInsets.symmetric(vertical: 6),
              skinMargin: const EdgeInsets.symmetric(vertical: 7),
              child: ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(m.writePostTitle),
                onTap: () => context.push('/grupper/${g.slug}/skriv'),
              ),
            ),
          if (studio)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: SkinSortButton<String>(
                  value: _sort,
                  tooltip: m.sortPostsBy(sortLabel),
                  icon: _sort == 'recent_comments'
                      ? Icons.forum_outlined
                      : Icons.schedule,
                  items: [
                    ('newest', m.sortNewest),
                    ('recent_comments', m.sortRecentComments),
                  ],
                  onSelected: _setSort,
                ),
              ),
            )
          else
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: PopupMenuButton<String>(
                tooltip: m.sortPostsBy(sortLabel),
                initialValue: _sort,
                onSelected: _setSort,
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'newest', child: Text(m.sortNewest)),
                  PopupMenuItem(
                    value: 'recent_comments',
                    child: Text(m.sortRecentComments),
                  ),
                ],
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sort, size: 18),
                      const SizedBox(width: 6),
                      Text(sortLabel),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context) {
    final m = GroupsMessages.of(context);
    if (_error != null) {
      return ErrorView(error: _error!, onRetry: _loadMore);
    }
    if (_loading || _hasMore) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            if (_posts.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(m.loadingMorePosts),
            ],
          ],
        ),
      );
    }
    return Padding(
      padding: context.skin.isClassic
          ? const EdgeInsets.all(16)
          : skinListInset(context).copyWith(bottom: 16),
      child: GroupWelcomeCard(group: g),
    );
  }
}

/// The group's welcome card, after the last post (upstream GroupWelcomeCard).
class GroupWelcomeCard extends StatelessWidget {
  const GroupWelcomeCard({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context) {
    final g = group;
    final m = CGroupMessages.of(context);
    final theme = Theme.of(context);
    final description = groupDescriptionText(g);
    Widget body;
    if (g.welcomeGreeting == null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(m.defaultGreeting),
          if (g.canAdminister) ...[
            const SizedBox(height: 8),
            messageText(
              m.noDescriptionYet(
                (String label) => RichSpan.link(
                  label,
                  '/grupper/${g.slug}/admin/indstillinger',
                ),
              ),
            ),
          ],
        ],
      );
    } else if (description.isNotEmpty) {
      body = Text(description);
    } else {
      body = Text(g.welcomeGreeting!);
    }
    return SkinCard(
      margin: EdgeInsets.zero,
      skinMargin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GroupSquare(
                  id: g.id,
                  name: g.name,
                  url: g.coverSquareUrl ?? g.coverImageUrl,
                  size: 36,
                  round: true,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(g.name, style: theme.textTheme.titleSmall),
                ),
                Chip(
                  label: Text(m.welcomeGreeting),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(m.welcomeTo(g.name), style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            body,
          ],
        ),
      ),
    );
  }
}

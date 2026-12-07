import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/models.dart';
import '../api/theta_api.dart';
import '../auth/auth_controller.dart';
import '../util/desktop.dart';
import '../util/format.dart';
import '../widgets/body_blocks.dart';
import '../widgets/net_image.dart';
import '../widgets/paged_list.dart';
import '../widgets/post_card.dart';
import 'post_screen.dart';

/// A group: cover, description, membership, and its posts.
class GroupScreen extends StatefulWidget {
  const GroupScreen({super.key, required this.groupRef, this.title});

  /// Group id or slug.
  final String groupRef;
  final String? title;

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  Group? _group;
  ApiException? _error;
  bool _busy = false;
  final _list = GlobalKey<PagedListViewState<PostCard>>();

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    try {
      final g = await _api.group(widget.groupRef);
      if (mounted) setState(() => _group = g);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _join() async {
    setState(() => _busy = true);
    try {
      await _api.joinGroup(widget.groupRef);
      await _load();
      _list.currentState?.refresh();
    } on ApiException catch (e) {
      _toast(e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _leave() async {
    final g = _group!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          g.canWithdraw ? 'Træk ansøgning tilbage?' : 'Forlad ${g.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annullér'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(g.canWithdraw ? 'Træk tilbage' : 'Forlad'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      await _api.leaveGroup(widget.groupRef);
      await _load();
    } on ApiException catch (e) {
      _toast(e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _react(PostCard post, String emoji, bool mine) async {
    try {
      final r = await _api.toggleReaction(post.id, emoji, mine: mine);
      _list.currentState?.replaceWhere(
        (p) => p.id == post.id,
        post.withReactions(r),
      );
    } on ApiException catch (e) {
      _toast(e.message);
    }
  }

  void _toast(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = _group;
    return Scaffold(
      appBar: AppBar(
        title: Text(g?.name ?? widget.title ?? 'Gruppe'),
        actions: [
          DesktopRefreshButton(
            onPressed: () {
              _load();
              _list.currentState?.refresh();
            },
          ),
        ],
      ),
      body: g == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : Text(
                      _error!.code == 'notFound'
                          ? 'Gruppen findes ikke, eller du har ikke adgang.'
                          : _error!.message,
                    ),
            )
          : g.canReadContent
          ? PagedListView<PostCard>(
              key: _list,
              header: _header(g),
              load: (cursor) =>
                  _api.groupPosts(widget.groupRef, cursor: cursor),
              emptyText: 'Der er ingen opslag i gruppen endnu.',
              itemBuilder: (context, post, _) => PostCardView(
                post: post,
                showGroup: false,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PostScreen(postId: post.id, initial: post),
                  ),
                ),
                onReact: (emoji, mine) => _react(post, emoji, mine),
              ),
            )
          : ListView(
              padding: readablePadding(MediaQuery.sizeOf(context).width),
              children: [
                _header(g),
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Bliv medlem for at se gruppens opslag.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _header(Group g) {
    final theme = Theme.of(context);
    final status = g.membershipStatus;
    String? statusText = switch (status) {
      'active' => switch (g.membershipRole) {
        'admin' => 'Du er administrator',
        'moderator' => 'Du er moderator',
        _ => 'Du er medlem',
      },
      'pending' => 'Din ansøgning venter på godkendelse',
      'invited' => 'Du er inviteret',
      'banned' => 'Du er udelukket fra gruppen',
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (g.coverImageUrl != null)
          AspectRatio(aspectRatio: 3, child: NetImage(g.coverImageUrl)),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(g.name, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                '${g.privacyLabel} · ${plural(g.memberCount, 'medlem', 'medlemmer')}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (statusText != null) ...[
                const SizedBox(height: 4),
                Text(statusText, style: theme.textTheme.labelLarge),
              ],
              if (g.descriptionBlocks != null ||
                  (g.description?.isNotEmpty ?? false)) ...[
                const SizedBox(height: 12),
                BodyBlocksView(
                  blocks: g.descriptionBlocks,
                  fallbackText: g.description ?? '',
                  maxBlocks: 4,
                ),
              ],
              const SizedBox(height: 12),
              if (g.canJoin)
                FilledButton(
                  onPressed: _busy ? null : _join,
                  child: Text(
                    g.requiresApproval ? 'Ansøg om medlemskab' : 'Bliv medlem',
                  ),
                )
              else if (g.canLeave || g.canWithdraw)
                OutlinedButton(
                  onPressed: _busy ? null : _leave,
                  child: Text(
                    g.canWithdraw ? 'Træk ansøgning tilbage' : 'Forlad gruppen',
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/models.dart';
import '../api/theta_api.dart';
import '../auth/auth_controller.dart';
import '../util/desktop.dart';
import '../util/format.dart';
import '../widgets/body_blocks.dart';
import '../widgets/net_image.dart';
import '../widgets/post_card.dart';
import '../widgets/post_parts.dart';
import 'group_screen.dart';

/// One post with its whole comment thread (depth-first, indented by depth),
/// reactions, and a composer for comments and replies.
class PostScreen extends StatefulWidget {
  const PostScreen({super.key, required this.postId, this.initial});

  final int postId;
  final PostCard? initial;

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  PostCard? _post;
  final _comments = <Comment>[];
  // Reaction summaries the server returned after a toggle, by comment id.
  final _commentReactions = <int, ReactionSummary>{};
  String? _cursor;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  ApiException? _error;

  Comment? _replyTo;
  final _composer = TextEditingController();
  final _focus = FocusNode();
  bool _sending = false;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    _post = widget.initial;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
      _api.markPostRead(widget.postId).catchError((_) {});
    });
  }

  @override
  void dispose() {
    _composer.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _api.getPost(widget.postId),
        _api.comments(widget.postId),
      ]);
      if (!mounted) return;
      final page = results[1] as Paged<Comment>;
      setState(() {
        _post = results[0] as PostCard;
        _comments
          ..clear()
          ..addAll(page.items);
        _commentReactions.clear();
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _api.comments(widget.postId, cursor: _cursor);
      if (!mounted) return;
      setState(() {
        _comments.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loadingMore = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
      _toast(e.message);
    }
  }

  Future<void> _send() async {
    final text = _composer.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await _api.addComment(_replyTo?.id ?? widget.postId, text);
      _composer.clear();
      _replyTo = null;
      _focus.unfocus();
      await _load();
    } on ApiException catch (e) {
      _toast(e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _reactPost(String emoji, bool mine) async {
    final post = _post;
    if (post == null) return;
    try {
      final r = await _api.toggleReaction(post.id, emoji, mine: mine);
      if (mounted) setState(() => _post = post.withReactions(r));
    } on ApiException catch (e) {
      _toast(e.message);
    }
  }

  Future<void> _reactComment(Comment c, String emoji, bool mine) async {
    try {
      final r = await _api.toggleReaction(c.id, emoji, mine: mine);
      if (mounted) setState(() => _commentReactions[c.id] = r);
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
    final post = _post;
    return Scaffold(
      appBar: AppBar(
        title: Text(post?.group.name ?? 'Opslag'),
        actions: [
          DesktopRefreshButton(onPressed: _load),
          if (post?.permalink != null)
            IconButton(
              tooltip: 'Åbn i browseren',
              icon: const Icon(Icons.open_in_browser),
              onPressed: () => openLink(post!.permalink!),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _body(post)),
          if (post != null && post.canComment) _composerBar(),
        ],
      ),
    );
  }

  Widget _body(PostCard? post) {
    if (post == null) {
      if (_error != null) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!.code == 'notFound'
                    ? 'Opslaget findes ikke længere.'
                    : _error!.message,
              ),
              TextButton(onPressed: _load, child: const Text('Prøv igen')),
            ],
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: readablePadding(MediaQuery.sizeOf(context).width),
        children: [
          PostCardView(
            post: post,
            full: true,
            onReact: _reactPost,
            onGroupTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => GroupScreen(
                  groupRef: post.group.slug,
                  title: post.group.name,
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              plural(post.replyCount, 'kommentar', 'kommentarer'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          if (_loading && _comments.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_error != null && _comments.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_error!.message),
            ),
          for (final c in _comments)
            _CommentTile(
              comment: c,
              reactions: _commentReactions[c.id] ?? c.reactions,
              onReply: c.canReply && post.canComment
                  ? () {
                      setState(() => _replyTo = c);
                      _focus.requestFocus();
                    }
                  : null,
              onReact: c.canReact
                  ? (emoji, mine) => _reactComment(c, emoji, mine)
                  : null,
            ),
          if (_hasMore)
            Center(
              child: TextButton(
                onPressed: _loadingMore ? null : _loadMore,
                child: Text(
                  _loadingMore ? 'Indlæser…' : 'Vis flere kommentarer',
                ),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _composerBar() {
    final theme = Theme.of(context);
    return Material(
      elevation: 3,
      color: theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kReadableWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_replyTo != null)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Svarer ${_replyTo!.authorName}',
                            style: theme.textTheme.labelMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Annullér svar',
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => setState(() => _replyTo = null),
                        ),
                      ],
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: SubmitOnEnter(
                          onSubmit: _send,
                          child: TextField(
                            controller: _composer,
                            focusNode: _focus,
                            minLines: 1,
                            maxLines: 5,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText: isDesktop
                                  ? 'Skriv en kommentar… (Enter sender)'
                                  : 'Skriv en kommentar…',
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Send',
                        onPressed: _sending ? null : _send,
                        icon: _sending
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.reactions,
    this.onReply,
    this.onReact,
  });

  final Comment comment;
  final ReactionSummary reactions;
  final VoidCallback? onReply;
  final void Function(String emoji, bool mine)? onReact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final indent = 16.0 + 20.0 * math.min(comment.depth, 4);

    if (comment.isRemoved || comment.isHidden) {
      return Padding(
        padding: EdgeInsets.fromLTRB(indent, 8, 16, 8),
        child: Text(
          comment.isRemoved
              ? 'Kommentaren er fjernet.'
              : 'Kommentaren er skjult.',
          style: muted,
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(indent, 10, 16, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(
            avatar: comment.isAnonymous ? null : comment.author?.avatar,
            name: comment.authorName,
            size: 30,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: comment.authorName,
                        style: theme.textTheme.labelLarge,
                      ),
                      TextSpan(
                        text:
                            '  ${relativeTime(comment.createdAt)}${comment.editedAt != null ? ' · redigeret' : ''}',
                        style: muted,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                BodyBlocksView(
                  blocks: comment.bodyBlocks,
                  fallbackText: stripHtml(comment.bodyHtml),
                ),
                if (comment.attachments.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  AttachmentsView(attachments: comment.attachments),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: ReactionBar(
                        reactions: reactions,
                        onToggle: onReact,
                      ),
                    ),
                    if (onReply != null)
                      TextButton(onPressed: onReply, child: const Text('Svar')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

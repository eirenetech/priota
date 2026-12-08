import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/posts/composer/comment_composer.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/posts_api.dart';
import 'package:priota/features/posts/widgets/comment_item.dart';
import 'package:priota/l10n/app/posts.dart';
import 'package:priota/l10n/theta/c_comments.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/states.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/ui/skin_parts.dart';

/// Replies of one top-level comment, loaded on demand.
class _Branch {
  List<Comment>? replies;
  bool expanded = false;
  bool loading = false;
  Object? error;
}

/// The comment thread under a post (Theta's `CommentThread`). Top-level
/// comments come a page at a time (`?depth=1`, oldest first); a branch's
/// replies load when opened (`GET /posts/{commentId}/comments`, its whole
/// subtree depth-first) and are drawn one level in, as on the web.
class CommentThread extends StatefulWidget {
  const CommentThread({
    super.key,
    required this.post,
    this.allowAnonymous,
    this.ownAnonymousPost = false,
    this.highlightIds = const {},
    this.onLoaded,
  });

  final PostCard post;
  final bool? allowAnonymous;
  final bool ownAnonymousPost;

  /// `#kommentar-9,7` from the link: tinted.
  final Set<int> highlightIds;

  /// The comments now on screen (the page marks the newest as read).
  final ValueChanged<List<Comment>>? onLoaded;

  @override
  State<CommentThread> createState() => CommentThreadState();
}

class CommentThreadState extends State<CommentThread> {
  final _top = <Comment>[];
  final _branches = <int, _Branch>{};
  String? _cursor;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  int? _replyingTo;
  int? _replyRoot;

  static const _pageSize = 50;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => reload());
  }

  ApiClient get _api => AppScope.api(context);

  Future<void> reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _api.fetchComments(
        widget.post.id,
        directOnly: true,
        limit: _pageSize,
      );
      if (!mounted) return;
      final open = {
        for (final e in _branches.entries)
          if (e.value.expanded) e.key,
      };
      setState(() {
        _top
          ..clear()
          ..addAll(page.items);
        _branches.clear();
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
      });
      for (final id in open) {
        if (_top.any((c) => c.id == id)) _expand(id);
      }
      _report();
    } catch (e) {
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
      final page = await _api.fetchComments(
        widget.post.id,
        directOnly: true,
        cursor: _cursor,
        limit: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        final known = _top.map((c) => c.id).toSet();
        _top.addAll(page.items.where((c) => !known.contains(c.id)));
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loadingMore = false;
      });
      _report();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
      showError(context, e);
    }
  }

  Future<void> _expand(int rootId) async {
    final b = _branches.putIfAbsent(rootId, _Branch.new);
    setState(() {
      b.expanded = true;
      b.loading = true;
      b.error = null;
    });
    try {
      final all = <Comment>[];
      String? cursor;
      for (var i = 0; i < 10; i++) {
        final page = await _api.fetchComments(rootId, cursor: cursor);
        all.addAll(page.items);
        if (!page.hasMore || page.nextCursor == null) break;
        cursor = page.nextCursor;
      }
      if (!mounted) return;
      setState(() {
        b.replies = all;
        b.loading = false;
      });
      _report();
    } catch (e) {
      if (mounted) {
        setState(() {
          b.loading = false;
          b.error = e;
        });
      }
    }
  }

  void _report() {
    widget.onLoaded?.call([
      ..._top,
      for (final b in _branches.values) ...?b.replies,
    ]);
  }

  /// A new top-level comment from the page's composer.
  void added(Comment c) {
    setState(() => _top.add(c));
    _report();
  }

  void _replace(Comment updated) {
    setState(() {
      final i = _top.indexWhere((c) => c.id == updated.id);
      if (i >= 0) {
        _top[i] = updated;
        return;
      }
      for (final b in _branches.values) {
        final r = b.replies;
        if (r == null) continue;
        final j = r.indexWhere((c) => c.id == updated.id);
        if (j >= 0) r[j] = updated;
      }
    });
  }

  void _removed(Comment c, {required bool keepTombstone}) {
    if (keepTombstone) {
      _replace(Comment.fromJson({...c.raw, 'state': 'removed', 'can': {}}));
      return;
    }
    setState(() {
      _top.removeWhere((x) => x.id == c.id);
      _branches.remove(c.id);
      for (final b in _branches.values) {
        // A hidden or deleted reply takes its own replies with it.
        final r = b.replies;
        if (r == null) continue;
        final i = r.indexWhere((x) => x.id == c.id);
        if (i < 0) continue;
        var end = i + 1;
        while (end < r.length && r[end].depth > c.depth) {
          end++;
        }
        r.removeRange(i, end);
      }
    });
  }

  void _replied(int rootId, Comment c) {
    setState(() {
      _replyingTo = null;
      _replyRoot = null;
    });
    final b = _branches.putIfAbsent(rootId, _Branch.new);
    _replace(
      Comment.fromJson({
        ..._top.firstWhere((x) => x.id == rootId).raw,
        'replyCount': (_top.firstWhere((x) => x.id == rootId).replyCount) + 1,
      }),
    );
    // Open the branch and read it again: the reply's place depends on its
    // parent, which the server knows.
    if (!b.loading) _expand(rootId);
  }

  @override
  Widget build(BuildContext context) {
    final cc = CCommentsMessages.of(context);
    final post = widget.post;
    if (_loading && _top.isEmpty) {
      return post.replyCount > 0
          ? Semantics(label: cc.loadingComments, child: const LoadingView())
          : const SizedBox.shrink();
    }
    if (_error != null && _top.isEmpty) {
      return ErrorView(error: _error!, onRetry: reload);
    }
    final remaining = post.topLevelCommentCount - _top.length;
    final children = <Widget>[];
    for (final c in _top) {
      children.add(_item(c, c.id, 0));
      final b = _branches[c.id];
      if (b != null && b.expanded) {
        if (b.loading && b.replies == null) {
          children.add(const LoadingView());
        } else if (b.error != null && b.replies == null) {
          children.add(
            ErrorView(error: b.error!, onRetry: () => _expand(c.id)),
          );
        }
        for (final r in b.replies ?? const <Comment>[]) {
          children.add(_item(r, c.id, 1));
        }
      } else if (c.replyCount > 0) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(left: 58),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => _expand(c.id),
                child: Text(cc.gapReplies(c.replyCount)),
              ),
            ),
          ),
        );
      }
      if (_replyRoot == c.id && _replyingTo != null) {
        final target = _replyingTo == c.id
            ? c
            : (b?.replies ?? const <Comment>[]).firstWhere(
                (x) => x.id == _replyingTo,
                orElse: () => c,
              );
        final me = AppScope.read(context).me?.id;
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(58, 4, 16, 8),
            child: CommentComposer(
              key: ValueKey('reply-${target.id}'),
              postId: post.id,
              parentId: target.id,
              groupId: post.group.id,
              allowAnonymous: widget.allowAnonymous,
              ownAnonymousPost: widget.ownAnonymousPost,
              replyTo: target.isAnonymous || target.author?.id == me
                  ? null
                  : target.author,
              autofocus: true,
              onCancel: () => setState(() {
                _replyingTo = null;
                _replyRoot = null;
              }),
              onSent: (sent) => _replied(c.id, sent),
            ),
          ),
        );
      }
    }
    if (_hasMore) {
      children.add(
        Center(
          child: TextButton(
            onPressed: _loadingMore ? null : _loadMore,
            child: Text(
              remaining > 0
                  ? cc.gapComments(remaining)
                  : PostsAppMessages.of(context).moreComments,
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              cc.commentsHeading(post.replyCount),
              style: context.skin.isClassic
                  ? Theme.of(context).textTheme.titleSmall
                  : skinSectionStyle(context, size: 16),
            ),
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _item(Comment c, int rootId, int indent) => CommentItem(
    key: ValueKey('comment-${c.id}'),
    comment: c,
    post: widget.post,
    indent: indent,
    highlighted: widget.highlightIds.contains(c.id),
    onChanged: _replace,
    onRemoved: (x, {required keepTombstone}) =>
        _removed(x, keepTombstone: keepTombstone),
    onReply: widget.post.canComment
        ? () => setState(() {
            _replyingTo = c.id;
            _replyRoot = rootId;
          })
        : null,
  );
}

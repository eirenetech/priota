import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/posts/composer/comment_composer.dart';
import 'package:priota/features/posts/post_actions.dart';
import 'package:priota/features/posts/posts_api.dart';
import 'package:priota/features/posts/text_utils.dart';
import 'package:priota/features/posts/widgets/comment_thread.dart';
import 'package:priota/features/posts/widgets/moderation_dialogs.dart';
import 'package:priota/features/posts/widgets/post_view.dart';
import 'package:priota/features/posts/widgets/reactions.dart';
import 'package:priota/l10n/app/posts.dart';
import 'package:priota/l10n/theta/c_anonymous_author.dart';
import 'package:priota/l10n/theta/c_post.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/l10n/theta/lib.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/rich_content.dart' show openLink;
import 'package:priota/ui/states.dart';
import 'package:priota/ui/skin_parts.dart';
import 'package:priota/theme/skin_widgets.dart';

/// `/opslag/:id` and `/grupper/:slug/opslag/:id`: one post with its comment
/// thread (Theta's `SinglePostClient` with `PostCard variant="detail"`).
class PostScreen extends StatefulWidget {
  const PostScreen({
    super.key,
    required this.postId,
    this.slug,
    this.initial,
    this.focusComposer = false,
    this.highlightIds = const {},
  });

  /// Null when the path's id is not a post id (`7e2`): "findes ikke".
  final int? postId;
  final String? slug;
  final PostCard? initial;

  /// `?fokus=1`: the comment box gets focus.
  final bool focusComposer;

  /// `#kommentar-9,7`.
  final Set<int> highlightIds;

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  PostCard? _post;
  Group? _group;
  ApiException? _error;
  bool _loading = true;
  final _threadKey = GlobalKey<CommentThreadState>();
  final _composerFocus = FocusNode();
  DateTime? _markedThrough;
  bool _notificationsRead = false;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    _post = widget.initial;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _composerFocus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final id = widget.postId;
    if (id == null) {
      setState(() {
        _loading = false;
        _error = ApiException(404, 'notFound', '');
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final groupFuture = widget.slug == null
          ? null
          : _api
                .group(widget.slug!)
                .then<Group?>((g) => g, onError: (_) => null);
      final post = await _api.fetchPost(id);
      final group =
          await (groupFuture ??
              _api
                  .group(post.group.slug)
                  .then<Group?>((g) => g, onError: (_) => null));
      if (!mounted) return;
      setState(() {
        _post = post;
        _group = group;
        _loading = false;
      });
      _markRead([]);
      if (widget.focusComposer) _composerFocus.requestFocus();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
        if (e.code == 'notFound') _post = null;
      });
    }
  }

  Future<void> _refresh() async {
    await _load();
    await _threadKey.currentState?.reload();
  }

  /// Marks the post read through the newest server time on screen, and its
  /// notifications once.
  void _markRead(List<Comment> comments) {
    final post = _post;
    if (post == null || AppScope.read(context).me == null) return;
    var seen = post.created;
    for (final c in comments) {
      if (c.createdAt.isAfter(seen)) seen = c.createdAt;
    }
    if (_markedThrough == null || seen.isAfter(_markedThrough!)) {
      _markedThrough = seen;
      _api.markRead(post.id, seen).catchError((Object _) {});
    }
    if (!_notificationsRead) {
      _notificationsRead = true;
      _api.markPostNotificationsRead(post.id).catchError((Object _) {});
    }
  }

  Future<void> _toggleReaction(String emoji, String? url) async {
    final post = _post;
    if (post == null) return;
    final add = !isMine(post.reactions, emoji);
    // The author of an anonymous post confirms the first named reaction.
    if (add &&
        post.isAnonymous &&
        post.can['edit'] == true &&
        !_namedReactionOk.contains(post.id)) {
      final m = CAnonymousAuthorMessages.of(context);
      final ok = await showConfirmDialog(
        context,
        title: m.reactTitle,
        body: m.reactBody,
        confirmLabel: m.reactConfirm,
      );
      if (!ok || !mounted) return;
      _namedReactionOk.add(post.id);
    }
    final before = post.reactions;
    setState(
      () => _post = post.withReactions(
        optimisticToggle(before, emoji, add: add, url: url),
      ),
    );
    try {
      final r = await _api.setReaction(post.id, emoji, add: add);
      if (mounted) setState(() => _post = _post!.withReactions(r));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _post = _post!.withReactions(before));
      showError(context, e);
    }
  }

  Future<void> _react() async {
    final post = _post;
    if (post == null) return;
    final picked = await showEmojiPicker(context, groupRef: '${post.group.id}');
    if (picked != null && mounted) _toggleReaction(picked.emoji, picked.url);
  }

  Future<void> _actions() async {
    final post = _post;
    if (post == null) return;
    final changed = await showPostActions(
      context,
      post,
      group: _group,
      onPostPage: true,
    );
    if (changed == null || !mounted) return;
    if (changed.wasRemoved) {
      _leave(post);
      return;
    }
    setState(() => _post = changed);
    // Pin, make public and the like answer with `Post`; read the card again
    // for the fields only `PostCard` has.
    _load();
  }

  void _leave(PostCard post) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/grupper/${post.group.slug}');
    }
  }

  Future<void> _removeFailedVideo() async {
    final post = _post;
    if (post == null) return;
    final attachments = post.allAttachments;
    final empties =
        attachments.every((a) => a.status == 'failed') &&
        htmlToPlainText(post.bodyHtml ?? '').isEmpty &&
        post.polls.isEmpty;
    if (empties) {
      final ok = await showRemoveContentDialog(
        context,
        kind: ContentKind.post,
        delete: true,
        moderating: false,
        groupRef: '${post.group.id}',
        remove: (ruleId) => _api.deletePost(post.id, ruleId: ruleId),
      );
      if (ok && mounted) _leave(post);
      return;
    }
    try {
      await _api.updatePost(
        post.id,
        attachments: [
          for (final a in attachments)
            if (a.status != 'failed') AttachmentInput(a.uploadId),
        ],
      );
      if (mounted) _load();
    } on ApiException {
      if (mounted) {
        showToast(context, LibMessages.of(context).removeVideoFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = _post;
    final app = PostsAppMessages.of(context);
    final g = GroupsMessages.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: routeBackButton(context, '/feed'),
        title: Text(post?.group.name ?? _group?.name ?? ''),
        actions: [
          if (isDesktop)
            IconButton(
              tooltip: app.refresh,
              icon: const Icon(Icons.refresh),
              onPressed: _refresh,
            ),
          if (post?.permalink != null)
            IconButton(
              tooltip: app.openInBrowser,
              icon: const Icon(Icons.open_in_browser),
              onPressed: () => openLink(post!.permalink!),
            ),
          if (post != null)
            IconButton(
              tooltip: CPostMessages.of(context).postActions(
                post.isAnonymous
                    ? CPostMessages.of(context).anonymous
                    : (post.author?.name ?? ''),
              ),
              icon: const Icon(Icons.more_vert),
              onPressed: _actions,
            ),
        ],
      ),
      body: _body(post, g),
      bottomNavigationBar: post != null && _canWrite(post)
          ? _composerBar(post)
          : null,
    );
  }

  bool get _commentsLocked => _group?.can['readContent'] == false;

  bool _canWrite(PostCard post) =>
      post.canComment && !post.isPending && !_commentsLocked;

  Widget _body(PostCard? post, GroupsMessages g) {
    if (post == null) {
      final err = _error;
      if (err != null && err.code == 'notFound') {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(g.postNotFound),
              if (widget.slug != null)
                TextButton(
                  onPressed: () => openGroup(context, widget.slug!),
                  child: Text(_group?.name ?? g.backToDiscussion),
                ),
            ],
          ),
        );
      }
      if (err != null) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(g.postLoadFailedHeading),
              Text(g.checkConnection),
              TextButton(onPressed: _load, child: Text(g.tryAgain)),
            ],
          ),
        );
      }
      return const LoadingView();
    }
    final me = AppScope.of(context).me;
    final ownAnonymous =
        post.isAnonymous &&
        (post.can['edit'] == true || post.author?.id == me?.id);
    // Klassisk: one sheet with a divider; the studio skins: the post and
    // its comments on panels of their own.
    final studio = !context.skin.isClassic;
    Widget panel(Widget child) => studio
        ? Padding(
            padding: skinListInset(context).copyWith(bottom: 16),
            child: SkinPanel(child: child),
          )
        : child;
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: readablePadding(
          MediaQuery.sizeOf(context).width,
          vertical: studio ? 8 : 0,
        ),
        children: [
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          panel(
            PostView(
              post: post,
              onToggleReaction: _toggleReaction,
              onReact: _react,
              onComment: () => _composerFocus.requestFocus(),
              onRemoveFailedVideo: _removeFailedVideo,
            ),
          ),
          if (!studio) const Divider(height: 1),
          if (post.isPending)
            const SizedBox.shrink()
          else if (_commentsLocked)
            panel(
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(CPostMessages.of(context).joinToReadComments),
                    TextButton(
                      onPressed: () => openGroup(context, post.group.slug),
                      child: Text(CPostMessages.of(context).goToGroup),
                    ),
                  ],
                ),
              ),
            )
          else
            panel(
              CommentThread(
                key: _threadKey,
                post: post,
                allowAnonymous: _group?.raw['allowAnonymousPosts'] as bool?,
                ownAnonymousPost: ownAnonymous,
                highlightIds: widget.highlightIds,
                onLoaded: _markRead,
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _composerBar(PostCard post) {
    final me = AppScope.of(context).me;
    final ownAnonymous =
        post.isAnonymous &&
        (post.can['edit'] == true || post.author?.id == me?.id);
    final composer = CommentComposer(
      postId: post.id,
      groupId: post.group.id,
      focusNode: _composerFocus,
      allowAnonymous: _group?.raw['allowAnonymousPosts'] as bool?,
      ownAnonymousPost: ownAnonymous,
      onSent: (c) => _threadKey.currentState?.added(c),
    );
    if (!context.skin.isClassic) {
      // The studio skins: the comment box on its own panel over the desk.
      return SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kReadableWidth),
            child: Padding(
              padding: skinListInset(context).copyWith(
                top: 6,
                bottom: 10 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: SkinPanel(
                fold: false,
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                child: composer,
              ),
            ),
          ),
        ),
      );
    }
    return Material(
      elevation: 3,
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kReadableWidth),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                12,
                8,
                8,
                8 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: composer,
            ),
          ),
        ),
      ),
    );
  }
}

/// Posts whose anonymous author confirmed a named reaction this session.
final _namedReactionOk = <int>{};

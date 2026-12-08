import 'package:material_ui/material_ui.dart';

import 'package:priota/modules/modules.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/posts/composer/comment_composer.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/post_actions.dart' show filableFiles;
import 'package:priota/features/posts/posts_api.dart';
import 'package:priota/features/posts/text_utils.dart';
import 'package:priota/features/posts/widgets/link_preview_card.dart';
import 'package:priota/features/posts/widgets/media.dart';
import 'package:priota/features/posts/widgets/moderation_dialogs.dart';
import 'package:priota/features/posts/widgets/post_view.dart';
import 'package:priota/features/posts/widgets/reactions.dart';
import 'package:priota/features/posts/widgets/time_ago.dart';
import 'package:priota/l10n/theta/c_comments.dart';
import 'package:priota/l10n/theta/c_time.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/connected_apps.dart';
import 'package:priota/l10n/theta/group_documents.dart';
import 'package:priota/l10n/theta/lib.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/rich_content.dart';

enum _CommentAction { edit, addToDocuments, hide, unhide, report, delete }

/// One comment (Theta's `CommentItem`): author, body, media, reactions,
/// React/Reply, and its "⋮" menu (edit, documents, hide, show again,
/// report, delete), each as `comment.can` allows.
class CommentItem extends StatefulWidget {
  const CommentItem({
    super.key,
    required this.comment,
    required this.post,
    required this.onChanged,
    required this.onRemoved,
    this.onReply,
    this.indent = 0,
    this.highlighted = false,
  });

  final Comment comment;
  final PostCard post;
  final int indent;
  final bool highlighted;

  /// The comment as the server now has it.
  final ValueChanged<Comment> onChanged;

  /// Deleted or hidden: [keepTombstone] when it has replies (the thread
  /// reloads to get the server's tombstone).
  final void Function(Comment, {required bool keepTombstone}) onRemoved;
  final VoidCallback? onReply;

  @override
  State<CommentItem> createState() => _CommentItemState();
}

class _CommentItemState extends State<CommentItem> {
  Json? _editing;
  bool _loadingEdit = false;
  late ReactionSummary _reactions = widget.comment.reactions;

  @override
  void didUpdateWidget(CommentItem old) {
    super.didUpdateWidget(old);
    if (old.comment != widget.comment) _reactions = widget.comment.reactions;
  }

  Comment get c => widget.comment;
  String get _groupRef => '${widget.post.group.id}';

  bool get _hasReplies => c.replyCount > 0;

  Future<void> _toggle(String emoji, String? url) async {
    final add = !isMine(_reactions, emoji);
    final before = _reactions;
    setState(
      () => _reactions = optimisticToggle(before, emoji, add: add, url: url),
    );
    try {
      final r = await AppScope.api(context).setReaction(c.id, emoji, add: add);
      if (mounted) setState(() => _reactions = r);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _reactions = before);
      showError(context, e);
    }
  }

  Future<void> _react() async {
    final picked = await showEmojiPicker(context, groupRef: _groupRef);
    if (picked != null && mounted) _toggle(picked.emoji, picked.url);
  }

  Future<void> _startEdit() async {
    final lib = LibMessages.of(context);
    setState(() => _loadingEdit = true);
    try {
      final res = await AppScope.api(context).get('/posts/${c.id}');
      if (!mounted) return;
      setState(() {
        _editing = res.data as Json;
        _loadingEdit = false;
      });
    } on ApiException {
      if (!mounted) return;
      setState(() => _loadingEdit = false);
      showToast(context, lib.editLoadFailed('comment'));
    }
  }

  Future<void> _menu() async {
    final cc = CCommentsMessages.of(context);
    final common = CommonMessages.of(context);
    final can = c.can;
    final filable = filableFiles(c.allAttachments);
    final reportOpen =
        (can['flag'] == true || can['reportIllegal'] == true) &&
        !reportedAll(
          context,
          c.id,
          canFlag: can['flag'] == true,
          canReportIllegal: can['reportIllegal'] == true,
        );
    final moduleActions = ModuleScope.commentActionsOf(context, c);
    final choice = await showActionSheet<Object>(
      context,
      title: cc.actionsFor(_name(context)),
      actions: [
        if (can['edit'] == true)
          SheetAction(
            value: _CommentAction.edit,
            label: common.edit,
            icon: Icons.edit,
          ),
        if (can['addToDocuments'] == true && filable.isNotEmpty)
          SheetAction(
            value: _CommentAction.addToDocuments,
            label: GroupDocumentsMessages.of(context).addToDocumentsAction,
            icon: Icons.drive_folder_upload_outlined,
          ),
        if (can['hide'] == true)
          SheetAction(
            value: _CommentAction.hide,
            label: common.hide_,
            icon: Icons.visibility_off_outlined,
          ),
        if (can['unhide'] == true)
          SheetAction(
            value: _CommentAction.unhide,
            label: cc.showAgain,
            icon: Icons.visibility_outlined,
          ),
        if (reportOpen)
          SheetAction(
            value: _CommentAction.report,
            label: cc.report,
            icon: Icons.flag_outlined,
          ),
        if (can['delete'] == true)
          SheetAction(
            value: _CommentAction.delete,
            label: common.delete,
            icon: Icons.delete_outline,
            destructive: true,
          ),
        for (final a in moduleActions)
          SheetAction<Object>(value: a, label: a.label, icon: a.icon),
      ],
    );
    if (choice == null || !mounted) return;
    if (choice is ModuleAction) {
      await choice.onSelected(context);
      return;
    }
    final api = AppScope.api(context);
    switch (choice as _CommentAction) {
      case _CommentAction.edit:
        await _startEdit();
      case _CommentAction.addToDocuments:
        await showAddToDocumentsDialog(
          context,
          groupRef: _groupRef,
          groupSlug: widget.post.group.slug,
          files: filable,
        );
      case _CommentAction.hide:
        final ok = await showRemoveContentDialog(
          context,
          kind: ContentKind.comment,
          delete: false,
          moderating: can['removalNotifiesAuthor'] == true,
          groupRef: _groupRef,
          remove: (ruleId) => api.hidePost(c.id, ruleId: ruleId),
        );
        if (ok) widget.onRemoved(c, keepTombstone: false);
      case _CommentAction.unhide:
        try {
          final r = await api.unhidePost(c.id);
          widget.onChanged(
            r.isEmpty
                ? Comment.fromJson({...c.raw, 'isHidden': false})
                : Comment.fromJson({...c.raw, ...r}),
          );
        } on ApiException {
          if (mounted) {
            showToast(context, LibMessages.of(context).unhideFailed('comment'));
          }
        }
      case _CommentAction.report:
        await showContentReportDialog(
          context,
          id: c.id,
          kind: ContentKind.comment,
          canFlag: can['flag'] == true,
          canReportIllegal: can['reportIllegal'] == true,
          groupRef: _groupRef,
        );
        if (mounted) setState(() {});
      case _CommentAction.delete:
        await _delete();
    }
  }

  Future<void> _delete() async {
    final api = AppScope.api(context);
    final ok = await showRemoveContentDialog(
      context,
      kind: ContentKind.comment,
      delete: true,
      moderating: c.can['removalNotifiesAuthor'] == true,
      groupRef: _groupRef,
      remove: (ruleId) => api.deletePost(c.id, ruleId: ruleId),
    );
    if (ok) widget.onRemoved(c, keepTombstone: _hasReplies);
  }

  Future<void> _removeFailedVideo(bool empties) async {
    if (empties) return _delete();
    final kept = [
      for (final a in c.allAttachments)
        if (a.status != 'failed') AttachmentInput(a.uploadId),
    ];
    try {
      final r = await AppScope.api(context).updatePost(c.id, attachments: kept);
      widget.onChanged(Comment.fromJson({...c.raw, ...r}));
    } on ApiException {
      if (mounted) {
        showToast(context, LibMessages.of(context).removeVideoFailed);
      }
    }
  }

  String _name(BuildContext context) {
    final cc = CCommentsMessages.of(context);
    if (c.isAnonymous) return cc.anonymous;
    final app = c.viaApp;
    if (app != null && app.postedAsApp) return app.name;
    return c.author?.name ?? cc.anonymous;
  }

  @override
  Widget build(BuildContext context) {
    final cc = CCommentsMessages.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final left = 16.0 + widget.indent * 40.0;

    if (c.isRemoved) {
      return Padding(
        padding: EdgeInsets.fromLTRB(left + 42, 8, 16, 8),
        child: Text(
          cc.commentDeleted,
          style: muted?.copyWith(fontStyle: FontStyle.italic),
        ),
      );
    }

    final editing = _editing;
    final attachments = c.allAttachments;
    final failed = attachments.any((a) => a.status == 'failed');
    final empties =
        failed &&
        attachments.every((a) => a.status == 'failed') &&
        htmlToPlainText(c.bodyHtml).isEmpty;
    final link = firstLinkInHtml(c.bodyHtml);
    final showPreview =
        link != null &&
        !(c.dismissedLinkPreviewUrl != null &&
            sameLinkTarget(c.dismissedLinkPreviewUrl!, link));
    final can = c.can;
    final hasMenu =
        can['edit'] == true ||
        can['delete'] == true ||
        can['hide'] == true ||
        can['unhide'] == true ||
        can['flag'] == true ||
        can['reportIllegal'] == true ||
        (can['addToDocuments'] == true &&
            filableFiles(attachments).isNotEmpty) ||
        ModuleScope.commentActionsOf(context, c).isNotEmpty;
    final reported = reportedAll(
      context,
      c.id,
      canFlag: can['flag'] == true,
      canReportIllegal: can['reportIllegal'] == true,
    );
    final me = AppScope.read(context).me;
    final deAnonymised =
        c.isAnonymous && c.author != null && c.author!.id != me?.id;

    return Container(
      color: widget.highlighted ? scheme.secondaryContainer : null,
      padding: EdgeInsets.fromLTRB(left, 10, 8, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthorAvatar(
            author: c.author,
            anonymous: c.isAnonymous,
            app: c.viaApp,
            size: 32,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (c.viaApp?.postedAsApp == true)
                            Tooltip(
                              message: ConnectedAppsMessages.of(context)
                                  .commentedByApp(c.viaApp!.name),
                              child: Text(
                                c.viaApp!.name,
                                style: theme.textTheme.labelLarge,
                              ),
                            )
                          else
                            Text(
                              _name(context),
                              style: theme.textTheme.labelLarge,
                            ),
                          if (deAnonymised)
                            Tooltip(
                              message: cc.onlyVisibleToYou,
                              child: Text(
                                '(${c.author!.name ?? ''})',
                                style: muted,
                              ),
                            ),
                          if (c.byAnonymousPostAuthor) const PostAuthorChip(),
                        ],
                      ),
                    ),
                    if (hasMenu && editing == null)
                      reported &&
                              !(can['edit'] == true ||
                                  can['delete'] == true ||
                                  can['hide'] == true ||
                                  can['unhide'] == true)
                          ? Text(cc.reported, style: muted)
                          : IconButton(
                              tooltip: cc.actionsFor(_name(context)),
                              visualDensity: VisualDensity.compact,
                              icon: _loadingEdit
                                  ? const SizedBox.square(
                                      dimension: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.more_vert, size: 18),
                              onPressed: _loadingEdit ? null : _menu,
                            ),
                  ],
                ),
                const SizedBox(height: 2),
                if (editing != null)
                  CommentEditor(
                    comment: editing,
                    groupId: widget.post.group.id,
                    onCancel: () => setState(() => _editing = null),
                    onSaved: (updated) {
                      setState(() => _editing = null);
                      widget.onChanged(
                        Comment.fromJson({...c.raw, ...updated}),
                      );
                    },
                  )
                else ...[
                  BodyBlocksView(
                    blocks: c.bodyBlocks,
                    fallbackText: htmlToPlainText(c.bodyHtml),
                  ),
                  if (showPreview) LinkPreviewCard(url: link),
                  if (attachments.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    MediaGrid(
                      attachments: attachments,
                      onRemoveFailedVideo:
                          (empties ? can['delete'] : can['edit']) == true
                          ? () => _removeFailedVideo(empties)
                          : null,
                      removeFailedLabel: empties
                          ? cc.deleteComment
                          : cc.removeVideo,
                    ),
                    AttachedFiles(attachments: attachments),
                  ],
                ],
                const SizedBox(height: 4),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    TimeAgoText(c.createdAt, style: muted),
                    if (c.editedAt != null)
                      Text(CTimeMessages.of(context).edited, style: muted),
                    if (c.isHidden) const HiddenChip(),
                    if (c.isPending)
                      Text(
                        failed
                            ? (empties
                                  ? cc.videoFailedOnly
                                  : cc.videoFailedRemove)
                            : cc.publishedWhenVideoReady,
                        style: muted,
                      ),
                    if (!c.isPending && (c.canReact || c.isOptimistic))
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: c.isOptimistic ? null : _react,
                        icon: const Icon(Icons.add_reaction_outlined, size: 16),
                        label: Text(cc.react),
                      ),
                    if (!c.isPending &&
                        (c.canReply || c.isOptimistic) &&
                        widget.onReply != null)
                      TextButton(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: c.isOptimistic ? null : widget.onReply,
                        child: Text(cc.reply),
                      ),
                  ],
                ),
                if (!c.isPending)
                  ReactionChips(
                    reactions: _reactions,
                    onToggle: c.canReact ? _toggle : null,
                    onShowWho: (emoji) => showWhoReacted(
                      context,
                      postId: c.id,
                      reactions: _reactions,
                      initialEmoji: emoji,
                      onToggle: c.canReact ? _toggle : null,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

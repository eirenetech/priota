import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/text_utils.dart';
import 'package:priota/features/posts/widgets/app_card_view.dart';
import 'package:priota/features/posts/widgets/link_preview_card.dart';
import 'package:priota/features/posts/widgets/media.dart';
import 'package:priota/features/posts/widgets/poll_view.dart';
import 'package:priota/features/posts/widgets/reactions.dart';
import 'package:priota/features/posts/widgets/time_ago.dart';
import 'package:priota/l10n/theta/c_anonymous_author.dart';
import 'package:priota/l10n/theta/c_hidden.dart';
import 'package:priota/l10n/theta/c_post.dart';
import 'package:priota/l10n/theta/c_time.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/connected_apps.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/post_parts.dart' show EventBox;
import 'package:priota/ui/rich_content.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/ui/skin_parts.dart';

/// The "Skjult" chip; a tap explains who sees hidden content and why
/// (Theta's `HiddenChip`).
class HiddenChip extends StatelessWidget {
  const HiddenChip({super.key});

  @override
  Widget build(BuildContext context) {
    final m = CHiddenMessages.of(context);
    return ActionChip(
      avatar: const Icon(Icons.visibility_off_outlined, size: 16),
      label: Text(m.hidden),
      visualDensity: VisualDensity.compact,
      onPressed: () => showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(m.whyTitle),
          content: Text('${m.whoSees}\n\n${m.why}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(CommonMessages.of(ctx).close),
            ),
          ],
        ),
      ),
    );
  }
}

/// The author's avatar: anonymous, an app's logo, or the person (a tap
/// opens their profile).
class AuthorAvatar extends StatelessWidget {
  const AuthorAvatar({
    super.key,
    required this.author,
    required this.anonymous,
    this.app,
    this.size = 36,
  });

  final UserSummary? author;
  final bool anonymous;
  final ViaApp? app;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (anonymous && author == null) {
      return CircleAvatar(
        radius: size / 2,
        child: Icon(Icons.person_outline, size: size * 0.6),
      );
    }
    if (app != null && app!.postedAsApp) {
      return ClipOval(
        child: NetImage(app!.logoUrl, width: size, height: size),
      );
    }
    final a = author;
    final avatar = UserAvatar(avatar: a?.avatar, name: a?.name, size: size);
    if (a == null || anonymous) return avatar;
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: () => context.push('/profil/${a.id}'),
      child: avatar,
    );
  }
}

/// A post on its own page (Theta's `PostCard` with `variant="detail"`):
/// header, title, body, link preview, app card, media, files, polls, the
/// reactions and the React/Comment row.
class PostView extends StatelessWidget {
  const PostView({
    super.key,
    required this.post,
    this.onToggleReaction,
    this.onReact,
    this.onComment,
    this.onRemoveFailedVideo,
  });

  final PostCard post;

  /// Adds or removes one of the viewer's reactions (`can.react`).
  final void Function(String emoji, String? url)? onToggleReaction;

  /// Opens the emoji picker.
  final VoidCallback? onReact;

  /// Focuses the comment box.
  final VoidCallback? onComment;

  /// Drops failed videos (or deletes the post when nothing else is left).
  final VoidCallback? onRemoveFailedVideo;

  @override
  Widget build(BuildContext context) {
    final m = CPostMessages.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final attachments = post.allAttachments;
    final link = firstLinkInHtml(post.bodyHtml);
    final showPreview =
        link != null &&
        !(post.dismissedLinkPreviewUrl != null &&
            sameLinkTarget(post.dismissedLinkPreviewUrl!, link));
    final failed = attachments.any((a) => a.status == 'failed');
    final failedEmpties =
        failed &&
        attachments.every((a) => a.status == 'failed') &&
        htmlToPlainText(post.bodyHtml ?? '').isEmpty &&
        post.polls.isEmpty;
    final title = post.title;
    final showTitle =
        title != null &&
        title.trim().isNotEmpty &&
        !post.excerpt.startsWith(title.trim());

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            label: m.postByTitled(_authorName(context), title),
            child: const SizedBox.shrink(),
          ),
          if (post.broadcastParent != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Tooltip(
                message: m.broadcastFrom(post.broadcastParent!.name),
                child: ActionChip(
                  label: Text(m.fromGroup(post.broadcastParent!.name)),
                  onPressed: () =>
                      openGroup(context, post.broadcastParent!.slug),
                ),
              ),
            ),
          _header(context, muted),
          if (showTitle) ...[
            const SizedBox(height: 10),
            Text(
              title,
              style: context.skin.isClassic
                  ? theme.textTheme.titleMedium
                  : skinSectionStyle(context, size: 22),
            ),
          ],
          const SizedBox(height: 8),
          BodyBlocksView(
            blocks: post.bodyBlocks,
            fallbackText: post.bodyHtml != null
                ? htmlToPlainText(post.bodyHtml!)
                : post.excerpt,
            style: theme.textTheme.bodyLarge,
          ),
          if (showPreview) LinkPreviewCard(url: link),
          if (post.appCard != null)
            AppCardView(postId: post.id, card: post.appCard!),
          if (post.event != null) ...[
            const SizedBox(height: 10),
            EventBox(event: post.event!),
          ],
          if (attachments.isNotEmpty) ...[
            const SizedBox(height: 10),
            MediaGrid(
              attachments: attachments,
              onRemoveFailedVideo: failedEmpties
                  ? (post.can['delete'] == true ? onRemoveFailedVideo : null)
                  : (post.can['edit'] == true ? onRemoveFailedVideo : null),
              removeFailedLabel: failedEmpties ? m.deletePost : m.removeVideo,
            ),
            AttachedFiles(attachments: attachments),
          ],
          for (final p in post.fullPolls) PollView(postId: post.id, poll: p),
          const SizedBox(height: 10),
          if (post.isPending)
            Text(
              failed
                  ? (failedEmpties
                        ? m.videoFailedNothingElse
                        : m.videoFailedRemoveIt)
                  : m.pendingVideo,
              style: muted,
            )
          else ...[
            ReactionChips(
              reactions: post.reactions,
              onToggle: post.canReact ? onToggleReaction : null,
              onShowWho: (emoji) => showWhoReacted(
                context,
                postId: post.id,
                reactions: post.reactions,
                initialEmoji: emoji,
                onToggle: post.canReact ? onToggleReaction : null,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                TextButton.icon(
                  onPressed: post.canReact ? onReact : null,
                  icon: const Icon(Icons.add_reaction_outlined),
                  label: Text(m.react),
                ),
                TextButton.icon(
                  onPressed: post.canComment ? onComment : null,
                  icon: const Icon(Icons.mode_comment_outlined),
                  label: Text(m.comment),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _authorName(BuildContext context) {
    final m = CPostMessages.of(context);
    final me = AppScope.read(context).me;
    if (post.isAnonymous) {
      if (post.author == null) return m.anonymous;
      return post.author!.id == me?.id ? m.youAnonymous : m.anonymous;
    }
    final app = post.viaApp;
    if (app != null && app.postedAsApp) return app.name;
    return post.author?.name ?? m.anonymous;
  }

  Widget _header(BuildContext context, TextStyle? muted) {
    final m = CPostMessages.of(context);
    final theme = Theme.of(context);
    final me = AppScope.read(context).me;
    final deAnonymised =
        post.isAnonymous && post.author != null && post.author!.id != me?.id;
    final app = post.viaApp;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthorAvatar(
          author: post.author,
          anonymous: post.isAnonymous,
          app: app,
          size: context.skin.isClassic ? 36 : 43,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                children: [
                  if (app != null && app.postedAsApp)
                    Tooltip(
                      message: ConnectedAppsMessages.of(context)
                          .postedByApp(app.name),
                      child: Text(app.name, style: theme.textTheme.titleSmall),
                    )
                  else
                    Text(
                      _authorName(context),
                      style: theme.textTheme.titleSmall,
                    ),
                  if (deAnonymised)
                    Tooltip(
                      message: m.onlyVisibleToYou,
                      child: Text('(${post.author!.name ?? ''})', style: muted),
                    ),
                  if (app != null && !app.postedAsApp)
                    Text(
                      ConnectedAppsMessages.of(context).via(app.name),
                      style: muted,
                    ),
                ],
              ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: [
                  InkWell(
                    onTap: () => openGroup(context, post.group.slug),
                    child: Text(
                      post.group.name,
                      style: muted?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text('·', style: muted),
                  TimeAgoText(post.created, style: muted),
                  if (post.editedAt != null) ...[
                    Text('·', style: muted),
                    Text(CTimeMessages.of(context).edited, style: muted),
                  ],
                ],
              ),
              Wrap(
                spacing: 6,
                children: [
                  if (post.isHidden) const HiddenChip(),
                  if (post.isPublic)
                    Tooltip(
                      message: m.publicBadgeHint,
                      child: Chip(
                        avatar: const Icon(Icons.public, size: 16),
                        label: Text(m.publicBadge),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  if (post.isPinned)
                    Chip(
                      avatar: const Icon(Icons.push_pin_outlined, size: 16),
                      label: Text(m.pinned),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Forfatter" next to a comment by the anonymous post's own author.
class PostAuthorChip extends StatelessWidget {
  const PostAuthorChip({super.key});

  @override
  Widget build(BuildContext context) => Chip(
    label: Text(CAnonymousAuthorMessages.of(context).postAuthor),
    visualDensity: VisualDensity.compact,
  );
}

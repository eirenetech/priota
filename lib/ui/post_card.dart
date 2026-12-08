import 'package:material_ui/material_ui.dart';

import 'package:priota/l10n/theta/c_time.dart';
import 'package:priota/l10n/app/core.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/util/format.dart';
import 'package:priota/ui/rich_content.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/post_parts.dart';
import 'package:priota/ui/skin_parts.dart';
import 'package:priota/theme/skin.dart';

/// A post: author, group, title, body, media, polls, event and reactions.
/// [full] shows the whole body (post screen); otherwise a preview (feed).
class PostCardView extends StatelessWidget {
  const PostCardView({
    super.key,
    required this.post,
    this.full = false,
    this.showGroup = true,
    this.onTap,
    this.onGroupTap,
    this.onReact,
    this.onMore,
  });

  final PostCard post;
  final bool full;
  final bool showGroup;
  final VoidCallback? onTap;
  final VoidCallback? onGroupTap;
  final void Function(String emoji, bool mine)? onReact;

  /// The post's "…" menu (`showPostActions` from the posts area).
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final studio = !context.skin.isClassic;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final when = [
      relativeTime(post.createdAt),
      if (post.editedAt != null) CTimeMessages.of(context).edited,
    ].join(' · ');

    final content = Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              UserAvatar(
                avatar: post.isAnonymous ? null : post.author?.avatar,
                name: post.authorName,
                size: studio ? 43 : 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: studio
                    ? _studioByline(context, when)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.authorName,
                            style: theme.textTheme.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                if (showGroup) ...[
                                  TextSpan(
                                    text: post.group.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const TextSpan(text: ' · '),
                                ],
                                TextSpan(text: relativeTime(post.createdAt)),
                                if (post.editedAt != null)
                                  TextSpan(
                                    text:
                                        ' · ${CTimeMessages.of(context).edited}',
                                  ),
                              ],
                            ),
                            style: muted,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
              ),
              if (post.isPinned)
                Icon(
                  Icons.push_pin_outlined,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              if (showGroup && onGroupTap != null)
                IconButton(
                  tooltip: CoreAppMessages.of(context)
                      .goToGroup(post.group.name),
                  icon: const Icon(Icons.groups_outlined),
                  onPressed: onGroupTap,
                ),
              // The studio skins keep the menu in the byline row.
              if (studio && onMore != null)
                IconButton(
                  tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
                  icon: const Icon(Icons.more_horiz),
                  onPressed: onMore,
                ),
            ],
          ),
          if (post.title != null && post.title!.isNotEmpty) ...[
            SizedBox(height: studio ? 11 : 10),
            Text(
              post.title!,
              style: studio
                  ? skinSectionStyle(context, size: 20)
                  : theme.textTheme.titleMedium,
            ),
            if (onMore != null && !studio)
              IconButton(
                tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
                icon: const Icon(Icons.more_horiz),
                onPressed: onMore,
              ),
          ],
          const SizedBox(height: 8),
          if (full)
            BodyBlocksView(
              blocks: post.bodyBlocks,
              fallbackText: post.excerpt,
              style: theme.textTheme.bodyLarge,
            )
          else if (post.excerpt.isNotEmpty)
            Text(
              post.excerpt,
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
              style: studio
                  ? theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      height: 1.44,
                    )
                  : theme.textTheme.bodyMedium,
            ),
          if (post.event != null) ...[
            const SizedBox(height: 10),
            EventBox(event: post.event!),
          ],
          if (post.attachments.isNotEmpty) ...[
            const SizedBox(height: 10),
            AttachmentsView(attachments: post.attachments),
          ],
          if (post.polls.isNotEmpty) PollsView(polls: post.polls),
          const SizedBox(height: 10),
          if (studio) ...[const Divider(height: 1), const SizedBox(height: 8)],
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: ReactionBar(
                  reactions: post.reactions,
                  onToggle: post.canReact ? onReact : null,
                ),
              ),
              if (!full) ...[
                Icon(
                  Icons.mode_comment_outlined,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text('${post.replyCount}', style: muted),
                if (post.unreadCommentCount > 0) ...[
                  const SizedBox(width: 6),
                  Badge(
                    label: Text(
                      CoreAppMessages.of(context)
                          .newCount(post.unreadCommentCount),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ],
      ),
    );

    return onTap == null ? content : InkWell(onTap: onTap, child: content);
  }

  /// The studio skins' byline (Design/lib/feed.dart): the group in bold
  /// over "author · time"; without the group, the author over the time.
  Widget _studioByline(BuildContext context, String when) {
    final top = showGroup ? post.group.name : post.authorName;
    final below = showGroup ? '${post.authorName} · $when' : when;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          top,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: context.skin.font,
            color: context.skinPalette.ink,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          below,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: skinMutedStyle(context, size: 12),
        ),
      ],
    );
  }
}

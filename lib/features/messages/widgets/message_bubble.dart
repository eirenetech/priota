import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/features/messages/participants.dart';
import 'package:priota/features/messages/widgets/time_text.dart';
import 'package:priota/l10n/app/messages.dart';
import 'package:priota/l10n/theta/c_time.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/l10n/theta/dms_bubble.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/post_card.dart';
import 'package:priota/ui/post_parts.dart';
import 'package:priota/ui/rich_content.dart';
import 'package:priota/theme/skin_widgets.dart';

/// What can be done to one message, from its ⋮ menu or a long press.
enum MessageAction { react, reply, copy, edit, delete, report, reactors }

/// A system line's sentence (`SMALL_ACTION_TEXT` upstream): who left, came
/// back, was added or removed, renamed the conversation.
String systemLine(Message m, DmsBubbleMessages t, DmsMessages td) {
  final name = personName(m.author, td);
  final text = m.actionText;
  return switch (m.actionCode) {
    'user_left' => t.systemLeft(name),
    'user_rejoined' => t.systemRejoined(name),
    'removed_user' => t.systemRemoved(name),
    'participant_removed' =>
      text != null && text.isNotEmpty
          ? t.systemRemovedBy(name, text)
          : t.systemUpdated(name),
    'joined_via_link' => t.systemJoinedViaLink(name),
    'invited_user' => t.systemAdded(name),
    'renamed_conversation' =>
      text != null && text.isNotEmpty
          ? t.systemRenamed(name, text)
          : t.systemNameCleared(name),
    _ => t.systemUpdated(name),
  };
}

/// A call in the history (`callItemText` in the calls experiment).
String callLine(
  MessageCall call,
  int? viewerId,
  MessagesAppMessages t,
  String starter,
) {
  final mine = call.createdBy != null && call.createdBy == viewerId;
  final media = call.media;
  if (call.kind == 'group') {
    if (call.state == 'ended') return t.callGroupEnded;
    if (mine) return t.callYouStarted;
    return t.callSomeoneStarted(starter);
  }
  return switch (call.endReason) {
    'declined' => mine ? t.callUnanswered(media) : t.callYouDeclined(media),
    'cancelled' => mine ? t.callOutgoing(media) : t.callMissed(media),
    'missed' ||
    'busy' ||
    'unanswered' ||
    'failed' => mine ? t.callUnanswered(media) : t.callMissed(media),
    _ => mine ? t.callOutgoing(media) : t.callIncoming(media),
  };
}

/// One message in the thread: a bubble, a system line, a call line or a
/// shared post's card (`MessageBubble` upstream).
class MessageBubble extends StatefulWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.showAuthor,
    required this.showTimestamp,
    required this.canReport,
    this.selfId,
    this.highlighted = false,
    this.editing = false,
    this.onAction,
    this.onToggleReaction,
    this.onSaveEdit,
    this.onCancelEdit,
  });

  final Message message;
  final bool showAuthor;
  final bool showTimestamp;
  final bool canReport;
  final int? selfId;

  /// The search hit this thread was opened at.
  final bool highlighted;
  final bool editing;
  final void Function(Message message, MessageAction action)? onAction;
  final void Function(Message message, String emoji, bool mine)?
  onToggleReaction;

  /// Resolves when saved; throws to keep the editor open.
  final Future<void> Function(Message message, String text)? onSaveEdit;
  final VoidCallback? onCancelEdit;

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  TextEditingController? _edit;
  bool _saving = false;
  bool _saveFailed = false;

  @override
  void didUpdateWidget(MessageBubble old) {
    super.didUpdateWidget(old);
    if (!widget.editing && _edit != null) {
      _edit!.dispose();
      _edit = null;
      _saveFailed = false;
    }
  }

  @override
  void dispose() {
    _edit?.dispose();
    super.dispose();
  }

  Message get m => widget.message;

  List<MessageAction> _actions() {
    final pending = !m.isPublished;
    return [
      if (!pending && m.canDo('react')) MessageAction.react,
      if (!pending && m.canDo('quote')) MessageAction.reply,
      if (m.plainText.isNotEmpty) MessageAction.copy,
      if (m.reactions.counts.isNotEmpty) MessageAction.reactors,
      if (m.canDo('edit') && !widget.editing) MessageAction.edit,
      if (m.canDo('delete')) MessageAction.delete,
      if (widget.canReport && !m.isMine && !pending) MessageAction.report,
    ];
  }

  String _label(MessageAction a) {
    final t = DmsBubbleMessages.of(context);
    final c = CommonMessages.of(context);
    return switch (a) {
      MessageAction.react => t.reactShort,
      MessageAction.reply => t.reply,
      MessageAction.copy => MessagesAppMessages.of(context).copyText,
      MessageAction.reactors => MessagesAppMessages.of(context).whoReacted,
      MessageAction.edit => t.edit,
      MessageAction.delete => c.delete,
      MessageAction.report => t.report,
    };
  }

  IconData _icon(MessageAction a) => switch (a) {
    MessageAction.react => Icons.add_reaction_outlined,
    MessageAction.reply => Icons.reply,
    MessageAction.copy => Icons.copy,
    MessageAction.reactors => Icons.people_outline,
    MessageAction.edit => Icons.edit_outlined,
    MessageAction.delete => Icons.delete_outline,
    MessageAction.report => Icons.flag_outlined,
  };

  Future<void> _openMenu() async {
    final actions = _actions();
    if (actions.isEmpty || widget.onAction == null) return;
    final t = DmsBubbleMessages.of(context);
    final td = DmsMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    final chosen = await showModalBottomSheet<MessageAction>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                m.isMine
                    ? t.yourActions
                    : t.actionsFor(personName(m.author, td)),
                style: Theme.of(ctx).textTheme.titleSmall,
              ),
            ),
            for (final a in actions)
              ListTile(
                leading: Icon(
                  _icon(a),
                  color: a == MessageAction.delete ? scheme.error : null,
                ),
                title: Text(
                  _label(a),
                  style: a == MessageAction.delete
                      ? TextStyle(color: scheme.error)
                      : null,
                ),
                onTap: () => Navigator.pop(ctx, a),
              ),
          ],
        ),
      ),
    );
    if (chosen != null && mounted) widget.onAction!(m, chosen);
  }

  Future<void> _save() async {
    final text = _edit?.text.trim() ?? '';
    if (text.isEmpty && m.attachments.isEmpty) return;
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await widget.onSaveEdit?.call(m, text);
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = DmsBubbleMessages.of(context);
    final td = DmsMessages.of(context);

    if (m.kind == 'post_card') {
      final post = m.post;
      if (post == null) return const SizedBox.shrink();
      final shared = m.sharedBy;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (shared != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  personName(shared, td),
                  style: theme.textTheme.labelSmall,
                ),
              ),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: PostCardView(
                post: post,
                onTap: () => openPost(context, post.id, initial: post),
                onGroupTap: () => openGroup(context, post.group.slug),
              ),
            ),
          ],
        ),
      );
    }

    if (m.kind == 'system') {
      final call = m.call;
      final text = call != null
          ? callLine(
              call,
              widget.selfId,
              MessagesAppMessages.of(context),
              personName(m.author, td),
            )
          : systemLine(m, t, td);
      final line = Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            context.skin.isClassic ? line : _SystemChip(child: line),
            if (call != null && call.state != 'ended')
              Text(
                MessagesAppMessages.of(context).callsOnWeb,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall,
              ),
          ],
        ),
      );
    }

    return _regular(context);
  }

  Widget _regular(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final t = DmsBubbleMessages.of(context);
    final td = DmsMessages.of(context);
    final mine = m.isMine;
    final pending = !m.isPublished;
    final failed = pending && m.attachments.any((a) => a.status == 'failed');
    final skin = context.skin;
    final fg = !skin.isClassic
        ? skin.palette.ink
        : mine
        ? scheme.onPrimaryContainer
        : scheme.onSurface;
    final bg = widget.highlighted
        ? scheme.tertiaryContainer
        : mine
        ? scheme.primaryContainer
        : scheme.surfaceContainerHighest;
    final textStyle = theme.textTheme.bodyMedium!.copyWith(color: fg);
    final authorName = m.author != null
        ? personName(m.author, td)
        : (m.importedAuthorName ?? personName(null, td));

    Widget body;
    if (widget.editing) {
      _edit ??= TextEditingController(text: m.bodyMarkdown ?? m.plainText);
      final c = CommonMessages.of(context);
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): () =>
                  widget.onCancelEdit?.call(),
            },
            child: SubmitOnEnter(
              onSubmit: _save,
              child: TextField(
                controller: _edit,
                autofocus: true,
                minLines: 1,
                maxLines: 8,
                decoration: InputDecoration(
                  labelText: t.editLabel,
                  isDense: true,
                ),
              ),
            ),
          ),
          if (_saveFailed)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(t.saveFailed, style: TextStyle(color: scheme.error)),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _saving ? null : widget.onCancelEdit,
                child: Text(c.cancel),
              ),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? c.saving : c.save),
              ),
            ],
          ),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (m.attachments.isNotEmpty) ...[
            AttachmentsView(attachments: m.attachments),
            const SizedBox(height: 4),
          ],
          if (m.bodyBlocks != null || (m.bodyMarkdown?.isNotEmpty ?? false))
            BodyBlocksView(
              blocks: m.bodyBlocks,
              fallbackText: m.bodyMarkdown ?? m.plainText,
              style: textStyle,
            ),
          if (pending)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                failed
                    ? t.videoFailed
                    : t.awaitingVideo(
                        m.attachments.where((a) => a.kind == 'video').length,
                      ),
                style: textStyle.copyWith(fontSize: 12),
              ),
            ),
        ],
      );
    }

    final meta = <String>[
      if (widget.showTimestamp) sentTime(context, m.createdAt),
      if (m.editedAt != null) CTimeMessages.of(context).edited,
    ].join(' · ');

    final actions = _actions();
    final menuButton = actions.isEmpty || widget.onAction == null
        ? null
        : IconButton(
            tooltip: mine ? t.yourActions : t.actionsFor(authorName),
            visualDensity: VisualDensity.compact,
            iconSize: 18,
            icon: const Icon(Icons.more_vert),
            onPressed: _openMenu,
          );

    final bubble = GestureDetector(
      onLongPress: _openMenu,
      onSecondaryTap: _openMenu,
      child: skin.isClassic
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: body,
            )
          : _SkinBubble(
              mine: mine,
              highlighted: widget.highlighted,
              child: body,
            ),
    );

    final column = Column(
      crossAxisAlignment: mine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showAuthor && !mine)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 6, bottom: 2),
            child: Text(authorName, style: theme.textTheme.labelSmall),
          ),
        if (m.replyToMessageId != null)
          _QuoteBlock(message: m, selfId: widget.selfId),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (mine && menuButton != null) menuButton,
            Flexible(child: bubble),
            if (!mine && menuButton != null) menuButton,
          ],
        ),
        if (m.reactions.counts.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 2),
            child: ReactionBar(
              reactions: m.reactions,
              onToggle: m.canDo('react') && widget.onToggleReaction != null
                  ? (emoji, isMine) =>
                        widget.onToggleReaction!(m, emoji, isMine)
                  : null,
            ),
          ),
        if (meta.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(meta, style: theme.textTheme.labelSmall),
          ),
      ],
    );

    final showAvatar = widget.showAuthor && !mine;
    return Opacity(
      opacity: pending && !failed ? 0.6 : 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisAlignment: mine
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!mine)
              SizedBox(
                width: 36,
                child: showAvatar
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: UserAvatar(
                          avatar: m.author?.avatar,
                          name: authorName,
                          size: 28,
                        ),
                      )
                    : null,
              ),
            Flexible(
              child: LayoutBuilder(
                builder: (context, constraints) => ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * 0.85,
                  ),
                  child: column,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A bubble in a studio skin: a small paper cut-out (mine on the tint, the
/// others' on the surface, no fold) or a glass bubble (mine on the accent
/// tint, the others' translucent), as in the prototype's conversation.
class _SkinBubble extends StatelessWidget {
  const _SkinBubble({
    required this.mine,
    required this.highlighted,
    required this.child,
  });

  final bool mine;
  final bool highlighted;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final p = skin.palette;
    final inner = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: child,
    );
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(15),
      topRight: const Radius.circular(15),
      bottomLeft: Radius.circular(mine ? 15 : 5),
      bottomRight: Radius.circular(mine ? 5 : 15),
    );
    if (context.skinSolid) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: mine || highlighted ? p.tint : p.surface,
          borderRadius: skin.isPaper ? BorderRadius.circular(4) : radius,
          border: Border.all(color: p.ink, width: 1.4),
        ),
        child: inner,
      );
    }
    if (skin.isPaper) {
      final Color color;
      final Color backing;
      if (highlighted) {
        color = Color.lerp(p.tint, p.lime, .25)!;
        backing = p.line;
      } else if (mine) {
        color = skin.builtIn ? const Color(0xffffdf93) : p.tint;
        backing = skin.builtIn ? const Color(0xffdfb675) : p.line;
      } else {
        color = skin.builtIn
            ? const Color(0xfffff5df)
            : Color.lerp(p.surface, Colors.white, .2)!;
        backing = skin.builtIn ? const Color(0xffd5bd98) : p.line;
      }
      return PaperSurface(
        color: color,
        backing: backing,
        fold: false,
        child: inner,
      );
    }
    final Color fill;
    if (highlighted) {
      fill = p.lime.withValues(alpha: .35);
    } else if (mine) {
      fill = skin.builtIn
          ? const Color(0xaf6a4f9d)
          : Color.lerp(p.tint, p.accent, .25)!.withValues(alpha: .75);
    } else {
      fill = skin.builtIn
          ? const Color(0x4fa9bee8)
          : p.surface.withValues(alpha: .5);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: Border.all(
          color: skin.builtIn
              ? const Color(0x567faacb)
              : p.line.withValues(alpha: .7),
        ),
      ),
      child: inner,
    );
  }
}

/// A system or call line in a studio skin: a quiet label on the desk.
class _SystemChip extends StatelessWidget {
  const _SystemChip({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final p = skin.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: skin.isPaper
            ? p.soft.withValues(alpha: .9)
            : p.surface.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(skin.isPaper ? 3 : 20),
        border: Border.all(
          color: context.skinSolid ? p.ink : p.line.withValues(alpha: .6),
        ),
      ),
      child: child,
    );
  }
}

/// What a reply quotes, above its bubble (`QuotedMessage` upstream).
class _QuoteBlock extends StatelessWidget {
  const _QuoteBlock({required this.message, this.selfId});

  final Message message;
  final int? selfId;

  @override
  Widget build(BuildContext context) {
    final t = DmsMessages.of(context);
    final theme = Theme.of(context);
    final m = message;
    String nameOf(UserSummary? u, String? imported) =>
        u == null && imported != null ? imported : firstName(personName(u, t));
    final from = nameOf(m.author, m.importedAuthorName);
    final quote = m.replyTo;
    String line;
    String excerpt;
    if (quote == null) {
      line = m.isMine ? t.repliedGoneYou : t.repliedGone(from);
      excerpt = t.quoteGone;
    } else {
      final qAuthor = m.replyToAuthor;
      final qImported = m.replyToImportedAuthorName;
      final self = (m.author != null || qAuthor != null)
          ? m.author?.id != null && m.author?.id == qAuthor?.id
          : m.importedAuthorName != null && m.importedAuthorName == qImported;
      final toYou =
          (m.isMine && self) || (selfId != null && qAuthor?.id == selfId);
      final to = nameOf(qAuthor, qImported);
      line = m.isMine
          ? (self ? t.repliedYouSelf : t.repliedYouTo(to))
          : self
          ? t.repliedSelf(from)
          : toYou
          ? t.repliedToYou(from)
          : t.repliedTo(from, to);
      final kind = m.replyToAttachmentKind;
      excerpt = quote.excerpt.isNotEmpty
          ? quote.excerpt
          : kind != null
          ? msgText(t.attachmentKind(kind))
          : t.quoteNoWords;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Column(
        crossAxisAlignment: m.isMine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(line, style: theme.textTheme.labelSmall),
          Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border(
                left: BorderSide(color: theme.colorScheme.outline, width: 3),
              ),
            ),
            child: Text(
              excerpt,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

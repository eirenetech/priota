import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/messages/messages_api.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/features/messages/participants.dart';
import 'package:priota/features/messages/widgets/conversation_actions.dart';
import 'package:priota/features/messages/widgets/request_view.dart';
import 'package:priota/features/messages/widgets/time_text.dart';
import 'package:priota/l10n/app/messages.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/c_unread.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/l10n/theta/dms_bubble.dart';
import 'package:priota/l10n/theta/dms_menu.dart';
import 'package:priota/ui/net_image.dart';

IconData attachmentIcon(String? kind) => switch (kind) {
  'image' => Icons.image_outlined,
  'video' => Icons.videocam_outlined,
  'audio' => Icons.mic_none,
  _ => Icons.attach_file,
};

/// An inbox line's text (`LastMessagePreview` upstream): "Du: …" when
/// yours, a group sender's first name, the words or the attachment's kind,
/// or the sentence for someone leaving or coming back.
String lastMessagePreview(BuildContext context, Conversation c) {
  final t = DmsMessages.of(context);
  final tb = DmsBubbleMessages.of(context);
  final last = c.lastMessage;
  if (last == null) return t.noMessages;
  final code = c.lastActionCode;
  if (code != null) {
    final name = last.author != null
        ? personName(last.author, t)
        : t.deletedPerson;
    return switch (code) {
      'user_left' => tb.systemLeft(name),
      'user_rejoined' => tb.systemRejoined(name),
      'joined_via_link' => tb.systemJoinedViaLink(name),
      'call_missed' =>
        last.isMine
            ? MessagesAppMessages.of(context).unansweredCallPreview
            : MessagesAppMessages.of(context).missedCallPreview,
      _ => tb.systemUpdated(name),
    };
  }
  final kind = last.attachmentKind;
  final text = kind != null && last.excerpt.isEmpty
      ? msgText(t.attachmentKind(kind))
      : last.excerpt;
  if (last.isMine) return msgText(t.mineExcerpt(RichSpan.text(text)));
  if (c.isGroup && last.author != null) {
    return '${firstName(personName(last.author, t))}: $text';
  }
  return text;
}

/// One inbox row (`ConversationRow` upstream): face, title, the last line,
/// when, unread, muted, and its ⋮ (read/unread, mute, leave).
class ConversationRow extends StatelessWidget {
  const ConversationRow({
    super.key,
    required this.conversation,
    required this.onTap,
    required this.onChanged,
    this.selected = false,
  });

  final Conversation conversation;
  final VoidCallback onTap;

  /// The conversation open beside the inbox (two panes, studio skins).
  final bool selected;

  /// Something in the ⋮ changed the row (or removed it).
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final c = conversation;
    final t = DmsMessages.of(context);
    final theme = Theme.of(context);
    final unread = c.isUnread;
    final title = conversationTitle(c, t);
    final muted = c.isMuted;
    final excerpt = c.isRequest
        ? t.requestExcerpt
        : lastMessagePreview(context, c);
    final kind = c.lastMessage?.attachmentKind;
    final shared = c.sharedGroups;
    final skin = context.skin;

    return ListTile(
      onTap: onTap,
      selected: selected,
      selectedColor: skin.isClassic ? null : skin.palette.ink,
      selectedTileColor: skin.isClassic
          ? null
          : skin.isPaper
          ? skin.palette.tint
          : skin.palette.tint.withValues(alpha: .7),
      leading: UserAvatar(avatar: c.avatar, name: title, size: 44),
      title: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: title,
                    style: TextStyle(
                      fontWeight: skin.isClassic
                          ? (unread ? FontWeight.w700 : FontWeight.w500)
                          : FontWeight.w800,
                      color: selected && !skin.isClassic
                          ? skin.palette.accent
                          : null,
                    ),
                  ),
                  if (c.isGroup)
                    TextSpan(
                      text: ' · ${c.participantCount}',
                      style: theme.textTheme.labelSmall,
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (muted)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Icon(
                Icons.notifications_off_outlined,
                size: 14,
                semanticLabel: t.muted,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (!c.isRequest && kind != null && c.lastActionCode == null)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(attachmentIcon(kind), size: 14),
                ),
              Expanded(
                child: Text(
                  excerpt,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: c.isRequest
                      ? TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        )
                      : unread
                      ? const TextStyle(fontWeight: FontWeight.w600)
                      : null,
                ),
              ),
            ],
          ),
          if (c.isRequest && shared.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: SharedGroupChips(groups: shared, max: 3),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (c.lastMessageAt != null)
                Text(
                  timeAgo(context, c.lastMessageAt!),
                  style: theme.textTheme.labelSmall,
                ),
              if (unread)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: c.unreadCount > 0
                      ? Badge(
                          label: Text('${c.unreadCount}'),
                          backgroundColor: muted
                              ? theme.colorScheme.outline
                              : null,
                        )
                      : Badge(
                          smallSize: 10,
                          backgroundColor: muted
                              ? theme.colorScheme.outline
                              : theme.colorScheme.primary,
                        ),
                ),
            ],
          ),
          _RowMenu(conversation: c, title: title, onChanged: onChanged),
        ],
      ),
    );
  }
}

enum _RowAction { markRead, markUnread, mute, unmute, leave }

class _RowMenu extends StatelessWidget {
  const _RowMenu({
    required this.conversation,
    required this.title,
    required this.onChanged,
  });

  final Conversation conversation;
  final String title;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final c = conversation;
    final t = DmsMenuMessages.of(context);
    final tu = CUnreadMessages.of(context);
    final unmute = unmuteLabel(context, c);
    final unread = c.isUnread;
    final items = <PopupMenuEntry<_RowAction>>[
      if (!c.isRequest && unread && c.canDo('markRead'))
        PopupMenuItem(value: _RowAction.markRead, child: Text(tu.markRead)),
      if (!c.isRequest && !unread && c.canDo('markUnread'))
        PopupMenuItem(value: _RowAction.markUnread, child: Text(tu.markUnread)),
      if (c.canDo('mute'))
        unmute != null
            ? PopupMenuItem(value: _RowAction.unmute, child: Text(unmute))
            : PopupMenuItem(value: _RowAction.mute, child: Text(t.mute)),
      if (c.canDo('leave'))
        PopupMenuItem(
          value: _RowAction.leave,
          child: Text(t.leaveConversation),
        ),
    ];
    if (items.isEmpty) return const SizedBox(width: 48);
    return PopupMenuButton<_RowAction>(
      tooltip: t.rowActions(title),
      itemBuilder: (_) => items,
      onSelected: (a) async {
        final api = AppScope.api(context);
        final auth = AppScope.read(context);
        var changed = false;
        switch (a) {
          case _RowAction.markRead:
            try {
              await api.markRead(c.id, null);
              changed = true;
            } catch (_) {}
          case _RowAction.markUnread:
            try {
              await api.markUnread(c.id);
              changed = true;
            } catch (_) {}
          case _RowAction.mute:
            changed = await pickMuteAndApply(context, c);
          case _RowAction.unmute:
            changed = await unmuteAndReport(context, c);
          case _RowAction.leave:
            changed = await confirmAndLeave(context, c);
        }
        if (changed) {
          onChanged();
          auth.refreshMe();
        }
      },
    );
  }
}

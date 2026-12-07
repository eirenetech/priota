import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/core/util/format.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/paged_list.dart';
import 'package:priota/app/nav.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  final _list = GlobalKey<PagedListViewState<Conversation>>();

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context);
    final api = auth.api;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beskeder'),
        actions: [
          DesktopRefreshButton(onPressed: () => _list.currentState?.refresh()),
          const ProfileButton(),
        ],
      ),
      body: PagedListView<Conversation>(
        key: _list,
        load: (cursor) => api.conversations(cursor: cursor),
        emptyText: 'Ingen beskeder endnu.',
        itemBuilder: (context, c, _) {
          final theme = Theme.of(context);
          final last = c.lastMessage;
          final preview = last == null
              ? ''
              : '${last.isMine ? 'Du: ' : (c.isGroup && last.author != null ? '${last.author!.displayName}: ' : '')}'
                    '${last.excerpt.isNotEmpty ? last.excerpt : _attachmentLabel(last.attachmentKind)}';
          final bold = c.isUnread
              ? const TextStyle(fontWeight: FontWeight.w700)
              : null;
          return ListTile(
            leading: UserAvatar(avatar: c.avatar, name: c.title, size: 44),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    c.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bold,
                  ),
                ),
                if (c.lastMessageAt != null)
                  Text(
                    relativeTime(c.lastMessageAt!),
                    style: theme.textTheme.labelSmall,
                  ),
              ],
            ),
            subtitle: Row(
              children: [
                if (c.isRequest) ...[
                  Text(
                    'Anmodning · ',
                    style: TextStyle(color: theme.colorScheme.primary),
                  ),
                ],
                Expanded(
                  child: Text(
                    preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bold,
                  ),
                ),
                if (c.unreadCount > 0) Badge(label: Text('${c.unreadCount}')),
              ],
            ),
            onTap: () async {
              await context.push('/beskeder/${c.id}', extra: c);
              _list.currentState?.refresh();
              auth.refreshMe();
            },
          );
        },
      ),
    );
  }

  String _attachmentLabel(String? kind) => switch (kind) {
    'image' => 'Billede',
    'video' => 'Video',
    'audio' => 'Lydbesked',
    'file' => 'Fil',
    _ => '',
  };
}

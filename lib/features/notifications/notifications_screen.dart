import 'package:flutter/material.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/core/util/format.dart';
import 'package:priota/ui/rich_content.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/paged_list.dart';
import 'package:priota/app/nav.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _list = GlobalKey<PagedListViewState<AppNotification>>();
  final _readHere = <int>{};

  Future<void> _markAll() async {
    final auth = AppScope.read(context);
    try {
      await auth.api.markAllNotificationsRead();
      _readHere.clear();
      await _list.currentState?.refresh();
      auth.refreshMe();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _open(AppNotification n) async {
    final auth = AppScope.read(context);
    if (!n.isRead && !_readHere.contains(n.id)) {
      setState(() => _readHere.add(n.id));
      auth.api
          .markNotificationsRead(n.groupedIds)
          .then((_) => auth.refreshMe())
          .catchError((_) {});
    }
    if (n.postId != null) {
      await openPost(context, n.postId!);
    } else if (n.group != null) {
      await openGroup(context, n.group!.slug, title: n.group!.name);
    } else if (n.href.isNotEmpty) {
      await openLink(n.href);
    }
  }

  @override
  Widget build(BuildContext context) {
    final api = AppScope.api(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikationer'),
        actions: [
          DesktopRefreshButton(onPressed: () => _list.currentState?.refresh()),
          IconButton(
            tooltip: 'Markér alle som læst',
            icon: const Icon(Icons.done_all),
            onPressed: _markAll,
          ),
          const ProfileButton(),
        ],
      ),
      body: PagedListView<AppNotification>(
        key: _list,
        load: (cursor) => api.notifications(cursor: cursor),
        emptyText: 'Ingen notifikationer.',
        itemBuilder: (context, n, _) {
          final theme = Theme.of(context);
          final unread = !n.isRead && !_readHere.contains(n.id);
          return Material(
            color: unread
                ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35)
                : Colors.transparent,
            child: ListTile(
              leading: UserAvatar(
                avatar: n.actor?.avatar,
                name: n.actor?.displayName ?? n.group?.name,
                size: 40,
              ),
              title: Text(
                n.text,
                style: unread
                    ? const TextStyle(fontWeight: FontWeight.w600)
                    : null,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (n.excerpt != null && n.excerpt!.isNotEmpty)
                    Text(
                      n.excerpt!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  Text(
                    relativeTime(n.createdAt),
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
              trailing: unread
                  ? Icon(
                      Icons.circle,
                      size: 10,
                      color: theme.colorScheme.primary,
                    )
                  : null,
              onTap: () => _open(n),
            ),
          );
        },
      ),
    );
  }
}

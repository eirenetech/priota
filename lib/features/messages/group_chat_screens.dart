import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/messages/conversation_screen.dart';
import 'package:priota/features/messages/messages_api.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/l10n/app/messages.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/l10n/theta/groups_admin.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/paged_list.dart';
import 'package:priota/ui/states.dart';

/// `/gruppe-kanal`: the viewer's groups, each opening its group chat.
///
/// Upstream this path is the channel-mode experiment (a Slack-like stream of
/// a group's posts, `experiments/channels/`); Priota uses it for a group's own
/// chat (`GET /groups/{ref}/chat`, OSO-1016), see docs/dev/status/messages.md.
class GroupChatsScreen extends StatefulWidget {
  const GroupChatsScreen({super.key});

  @override
  State<GroupChatsScreen> createState() => _GroupChatsScreenState();
}

class _GroupChatsScreenState extends State<GroupChatsScreen> {
  final key = GlobalKey<PagedListViewState<Group>>();

  @override
  Widget build(BuildContext context) {
    final ta = GroupsAdminMessages.of(context);
    final api = AppScope.api(context);
    return Scaffold(
      appBar: AppBar(
        leading: routeBackButton(context, '/beskeder'),
        title: Text(ta.groupChat),
        actions: [
          DesktopRefreshButton(onPressed: () => key.currentState?.refresh()),
        ],
      ),
      body: PagedListView<Group>(
        key: key,
        load: (cursor) => api.groups(cursor: cursor),
        emptyText: MessagesAppMessages.of(context).noGroups,
        itemBuilder: (context, g, _) => ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox.square(
              dimension: 40,
              child: NetImage(g.coverSquareUrl),
            ),
          ),
          title: Text(g.name),
          trailing: const Icon(Icons.chevron_right),
          onTap: () =>
              context.push('/gruppe-kanal/${Uri.encodeComponent(g.slug)}'),
        ),
      ),
    );
  }
}

/// `/gruppe-kanal/:slug`: the group's chat, the conversation behind
/// `GET /groups/{ref}/chat`. Without one, an admin may turn it on.
class GroupChatScreen extends StatefulWidget {
  const GroupChatScreen({super.key, required this.slug});

  final String slug;

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  GroupChat? _chat;
  Group? _group;
  Object? _error;
  bool _loading = true;
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final api = AppScope.api(context);
    try {
      final results = await Future.wait([
        api.group(widget.slug),
        api.groupChat(widget.slug),
      ]);
      if (!mounted) return;
      setState(() {
        _group = results[0] as Group;
        _chat = results[1] as GroupChat;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _create() async {
    final ta = GroupsAdminMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: ta.groupChatOnTitle,
      body: ta.groupChatDescription,
      confirmLabel: ta.groupChatOn,
    );
    if (!ok || !mounted) return;
    setState(() => _creating = true);
    try {
      final chat = await AppScope.api(context).createGroupChat(widget.slug);
      if (!mounted) return;
      setState(() {
        _chat = chat;
        _creating = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _creating = false);
      showToast(context, ta.groupChatFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = _chat?.conversationId;
    if (!_loading && _error == null && id != null) {
      return ConversationScreen(key: ValueKey(id), conversationId: id);
    }
    final tg = GroupsMessages.of(context);
    final ta = GroupsAdminMessages.of(context);
    final app = MessagesAppMessages.of(context);
    final err = _error;
    Widget body;
    if (_loading) {
      body = const LoadingView();
    } else if (err != null) {
      final notFound =
          err is ApiException && (err.code == 'notFound' || err.status == 404);
      body = notFound
          ? EmptyView(text: tg.groupNotFound)
          : ErrorView(error: err, onRetry: _load);
    } else if (_group?.membershipStatus != 'active' &&
        !(_chat?.canCreate ?? false)) {
      body = EmptyView(text: app.notAMember, icon: Icons.lock_outline);
    } else if (_chat?.canCreate ?? false) {
      body = EmptyView(
        text: ta.groupChatDescription,
        icon: Icons.forum_outlined,
        action: FilledButton(
          onPressed: _creating ? null : _create,
          child: Text(ta.groupChatOn),
        ),
      );
    } else {
      body = EmptyView(text: app.groupHasNoChat, icon: Icons.forum_outlined);
    }
    return Scaffold(
      appBar: AppBar(
        leading: routeBackButton(context, '/beskeder'),
        title: Text(_group?.name ?? ta.groupChat),
      ),
      body: body,
    );
  }
}

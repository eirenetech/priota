import 'package:flutter/material.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/ui/paged_list.dart';
import 'package:priota/ui/post_card.dart';
import 'package:priota/app/nav.dart';

const _sorts = {
  'newest': 'Nyeste',
  'recent_comments': 'Seneste kommentarer',
  'popular': 'Populære',
};

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  String _sort = 'newest';
  final _list = GlobalKey<PagedListViewState<PostCard>>();

  Future<void> _react(PostCard post, String emoji, bool mine) async {
    try {
      final r = await AppScope.api(
        context,
      ).toggleReaction(post.id, emoji, mine: mine);
      _list.currentState?.replaceWhere(
        (p) => p.id == post.id,
        post.withReactions(r),
      );
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final api = AppScope.api(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feed'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Sortering',
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (s) {
              setState(() => _sort = s);
              _list.currentState?.refresh();
            },
            itemBuilder: (_) => [
              for (final e in _sorts.entries)
                PopupMenuItem(value: e.key, child: Text(e.value)),
            ],
          ),
          DesktopRefreshButton(onPressed: () => _list.currentState?.refresh()),
          const ProfileButton(),
        ],
      ),
      body: PagedListView<PostCard>(
        key: _list,
        load: (cursor) => api.feed(cursor: cursor, sort: _sort),
        emptyText: 'Dit feed er tomt. Bliv medlem af nogle grupper.',
        itemBuilder: (context, post, _) => PostCardView(
          post: post,
          onTap: () => openPost(context, post.id, initial: post),
          onGroupTap: () =>
              openGroup(context, post.group.slug, title: post.group.name),
          onReact: (emoji, mine) => _react(post, emoji, mine),
        ),
      ),
    );
  }
}

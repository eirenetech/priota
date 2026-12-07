// `/grupper/[slug]/medier`: the group's images and videos (upstream
// app/grupper/[slug]/medier/page.tsx), with a lightbox.

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/format.dart';
import 'package:priota/features/groups/documents_api.dart';
import 'package:priota/features/groups/group_frame.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/l10n/theta/c_image.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/rich_content.dart' show openLink;
import 'package:priota/ui/states.dart';

class GroupMediaScreen extends StatelessWidget {
  const GroupMediaScreen({super.key, required this.slug, this.initial});

  final String slug;
  final Group? initial;

  @override
  Widget build(BuildContext context) => GroupFrame(
    slug: slug,
    initial: initial,
    tab: GroupTab.gallery,
    builder: (context, group, header) =>
        _MediaBody(group: group, header: header),
  );
}

class _MediaBody extends StatefulWidget {
  const _MediaBody({required this.group, required this.header});

  final Group group;
  final Widget header;

  @override
  State<_MediaBody> createState() => _MediaBodyState();
}

class _MediaBodyState extends State<_MediaBody> {
  final _items = <GroupMedia>[];
  String? _cursor;
  bool _hasMore = false;
  bool _loading = true;
  ApiException? _error;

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
    try {
      final page = await AppScope.api(context)
          .fetchGroupMedia(widget.group.slug, cursor: _cursor);
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items.where((a) => a.isShowable));
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _open(int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => MediaLightbox(
          items: _items,
          initialIndex: index,
          slug: widget.group.slug,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupsMessages.of(context);
    final children = <Widget>[
      Text(m.galleryIntro),
      const SizedBox(height: 12),
      if (_error != null && _items.isEmpty)
        ErrorView(error: _error!, onRetry: _load)
      else if (_loading && _items.isEmpty)
        const LoadingView()
      else if (_items.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(m.noMediaYet, textAlign: TextAlign.center),
        )
      else ...[
        LayoutBuilder(
          builder: (context, c) {
            final columns = (c.maxWidth / 200).floor().clamp(2, 5);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.8,
              ),
              itemCount: _items.length,
              itemBuilder: (context, i) => _Tile(
                media: _items[i],
                index: i,
                total: _items.length,
                onTap: () => _open(i),
              ),
            );
          },
        ),
        if (_hasMore)
          ShowMoreButton(
            loading: _loading,
            onPressed: _load,
            label: m.showMore,
          ),
      ],
    ];
    return GroupTabListView(header: widget.header, children: children);
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.media,
    required this.index,
    required this.total,
    required this.onTap,
  });

  final GroupMedia media;
  final int index;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final m = GroupsMessages.of(context);
    final img = CImageMessages.of(context);
    final theme = Theme.of(context);
    final a = media;
    final label = a.isVideo
        ? m.playVideo(a.filename)
        : [img.showImage(index + 1, total), ?a.altText].join(' ');
    final Widget picture = a.isVideo
        ? Stack(
            fit: StackFit.expand,
            children: [
              if (a.posterUrl != null)
                NetImage(a.posterUrl)
              else
                Container(color: theme.colorScheme.surfaceContainerHighest),
              const Center(
                child: Icon(
                  Icons.play_circle_fill,
                  size: 48,
                  color: Colors.white70,
                ),
              ),
            ],
          )
        : NetImage(a.grid ?? a.url);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: label,
            excludeSemantics: true,
            child: InkWell(
              onTap: onTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: picture,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            UserAvatar(
              avatar: a.author?.avatar,
              // UserAvatar needs a name: it reads `name!` (lib/ui).
              name: a.author?.name ?? m.anonymous,
              size: 20,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                a.author?.name ?? m.anonymous,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ),
            if (a.createdAt != null)
              Text(
                relativeTime(a.createdAt!),
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
      ],
    );
  }
}

/// The gallery's items one at a time: the picture, who and when, the post's
/// title and a link to the post. A video opens in the browser or the
/// system player (no in-app player on Linux).
class MediaLightbox extends StatefulWidget {
  const MediaLightbox({
    super.key,
    required this.items,
    required this.initialIndex,
    required this.slug,
  });

  final List<GroupMedia> items;
  final int initialIndex;
  final String slug;

  @override
  State<MediaLightbox> createState() => _MediaLightboxState();
}

class _MediaLightboxState extends State<MediaLightbox> {
  late final _controller = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int i) => _controller.animateToPage(
    i,
    duration: const Duration(milliseconds: 200),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final img = CImageMessages.of(context);
    final m = GroupsMessages.of(context);
    final theme = Theme.of(context);
    final a = widget.items[_index];
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(img.position(_index + 1, widget.items.length)),
        leading: IconButton(
          tooltip: img.closeViewer,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: img.previous,
            icon: const Icon(Icons.chevron_left),
            onPressed: _index > 0 ? () => _go(_index - 1) : null,
          ),
          IconButton(
            tooltip: img.next,
            icon: const Icon(Icons.chevron_right),
            onPressed: _index < widget.items.length - 1
                ? () => _go(_index + 1)
                : null,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.items.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final item = widget.items[i];
                if (item.isVideo) {
                  return Center(
                    child: IconButton(
                      tooltip: img.playVideo(i + 1, widget.items.length),
                      iconSize: 72,
                      color: Colors.white,
                      icon: const Icon(Icons.play_circle_outline),
                      onPressed: () => openLink(item.url!),
                    ),
                  );
                }
                return InteractiveViewer(
                  child: NetImage(
                    item.display ?? item.url,
                    fit: BoxFit.contain,
                    semanticLabel: item.altText,
                  ),
                );
              },
            ),
          ),
          Container(
            color: theme.colorScheme.surface,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                UserAvatar(
                  avatar: a.author?.avatar,
                  name: a.author?.name ?? m.anonymous,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.author?.name ?? m.anonymous),
                      if (a.createdAt != null)
                        Text(
                          relativeTime(a.createdAt!),
                          style: theme.textTheme.bodySmall,
                        ),
                      if (a.postTitle != null && a.postTitle!.isNotEmpty)
                        Text(a.postTitle!, style: theme.textTheme.titleSmall),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final router = GoRouter.of(context);
                    Navigator.pop(context);
                    router.push('/grupper/${widget.slug}/opslag/${a.postId}');
                  },
                  child: Text(m.goToPost),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

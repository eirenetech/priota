import 'package:material_ui/material_ui.dart';

import 'package:priota/l10n/theta/c_polls.dart';
import 'package:priota/l10n/theta/c_composer.dart';
import 'package:priota/l10n/theta/c_attachments.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/util/format.dart';
import 'package:priota/ui/rich_content.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/skin_parts.dart';
import 'package:priota/theme/skin.dart';

const kQuickEmojis = ['👍', '❤️', '😂', '😮', '😢', '🎉'];

/// Reaction chips. With [onToggle], tapping a chip adds or removes the
/// viewer's reaction, and a "+" chip offers a few common emoji.
class ReactionBar extends StatelessWidget {
  const ReactionBar({super.key, required this.reactions, this.onToggle});

  final ReactionSummary reactions;
  final void Function(String emoji, bool mine)? onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (reactions.counts.isEmpty && onToggle == null) {
      return const SizedBox.shrink();
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final r in reactions.counts)
          _Chip(
            selected: r.mine,
            onTap: onToggle == null ? null : () => onToggle!(r.emoji, r.mine),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (r.url != null)
                  NetImage(
                    r.url,
                    width: 18,
                    height: 18,
                    fit: BoxFit.contain,
                    semanticLabel: r.emoji,
                  )
                else
                  Text(r.emoji, style: const TextStyle(fontSize: 15)),
                const SizedBox(width: 4),
                Text('${r.count}'),
              ],
            ),
          ),
        if (onToggle != null)
          _Chip(
            selected: false,
            onTap: () async {
              final emoji = await showModalBottomSheet<String>(
                context: context,
                builder: (context) => SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      children: [
                        for (final e in kQuickEmojis)
                          IconButton(
                            onPressed: () => Navigator.pop(context, e),
                            icon: Text(e, style: const TextStyle(fontSize: 30)),
                          ),
                      ],
                    ),
                  ),
                ),
              );
              if (emoji != null) {
                final mine = reactions.counts.any(
                  (r) => r.emoji == emoji && r.mine,
                );
                onToggle!(emoji, mine);
              }
            },
            child: Icon(
              Icons.add_reaction_outlined,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.selected, required this.child, this.onTap});

  final bool selected;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final skin = context.skin;
    if (!skin.isClassic) {
      // The prototype's chips: quiet fill, the skin's line, the accent when
      // it is the reader's own; paper chips are cut square.
      final p = skin.palette;
      final ShapeBorder shape = skin.isPaper
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
              side: BorderSide(
                color: selected ? p.accent : p.line.withValues(alpha: .7),
                width: selected ? 1.6 : 1.2,
              ),
            )
          : StadiumBorder(
              side: BorderSide(
                color: selected ? p.accent : p.line.withValues(alpha: .8),
              ),
            );
      return Material(
        color: selected
            ? p.tint
            : p.soft.withValues(alpha: skin.isPaper ? 1 : .55),
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: p.ink, fontWeight: FontWeight.w700),
              child: child,
            ),
          ),
        ),
      );
    }
    return Material(
      color: selected
          ? scheme.primaryContainer
          : scheme.surfaceContainerHighest,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? scheme.primary : Colors.transparent),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: child,
        ),
      ),
    );
  }
}

/// Images in a grid (up to four, "+N" on the last), other files as rows.
class AttachmentsView extends StatelessWidget {
  const AttachmentsView({super.key, required this.attachments});

  final List<Attachment> attachments;

  @override
  Widget build(BuildContext context) {
    if (attachments.isEmpty) return const SizedBox.shrink();
    final images = attachments
        .where((a) => a.isImage || (a.kind == 'video' && a.posterUrl != null))
        .toList();
    final files = attachments.where((a) => !images.contains(a)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (images.isNotEmpty) _ImageGrid(images: images),
        for (final f in files)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            leading: Icon(switch (f.kind) {
              'video' => Icons.movie_outlined,
              'audio' => Icons.audiotrack_outlined,
              _ => Icons.insert_drive_file_outlined,
            }),
            title: Text(
              f.filename,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: f.status == 'processing'
                ? Text('${CAttachmentsMessages.of(context).processing}…')
                : null,
            onTap: f.url == null ? null : () => openLink(f.url!),
          ),
      ],
    );
  }
}

class _ImageGrid extends StatelessWidget {
  const _ImageGrid({required this.images});

  final List<Attachment> images;

  @override
  Widget build(BuildContext context) {
    Widget tile(Attachment a, {String? overlay}) => GestureDetector(
      onTap: () => _openViewer(context, a),
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetImage(
            a.kind == 'video' ? a.posterUrl : (a.thumb ?? a.bestImage),
            semanticLabel: a.altText,
          ),
          if (a.kind == 'video')
            const Center(
              child: Icon(
                Icons.play_circle_fill,
                size: 44,
                color: Colors.white70,
              ),
            ),
          if (overlay != null)
            ColoredBox(
              color: Colors.black45,
              child: Center(
                child: Text(
                  overlay,
                  style: const TextStyle(color: Colors.white, fontSize: 22),
                ),
              ),
            ),
        ],
      ),
    );

    final radius = BorderRadius.circular(8);
    if (images.length == 1) {
      final a = images.first;
      final ratio = (a.width != null && a.height != null && a.height! > 0)
          ? (a.width! / a.height!).clamp(0.6, 2.0)
          : 4 / 3;
      return SkinPhotoFrame(
        classicRadius: radius,
        child: AspectRatio(aspectRatio: ratio, child: tile(a)),
      );
    }
    final shown = images.take(4).toList();
    return SkinPhotoFrame(
      classicRadius: radius,
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 0; i < shown.length; i++)
            tile(
              shown[i],
              overlay: i == 3 && images.length > 4
                  ? '+${images.length - 4}'
                  : null,
            ),
        ],
      ),
    );
  }

  void _openViewer(BuildContext context, Attachment a) {
    if (a.kind == 'video') {
      if (a.url != null) openLink(a.url!);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          body: InteractiveViewer(
            child: Center(
              child: NetImage(
                a.bestImage,
                fit: BoxFit.contain,
                semanticLabel: a.altText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PollsView extends StatelessWidget {
  const PollsView({super.key, required this.polls});

  final List<Poll> polls;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in polls)
          Card(
            margin: const EdgeInsets.only(top: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.poll_outlined, size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          p.name.isEmpty
                              ? CComposerMessages.of(context).poll
                              : p.name,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (final o in p.options)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Expanded(child: Text(stripHtml(o.html))),
                          if (o.voteCount != null)
                            Text(
                              '${o.voteCount}',
                              style: theme.textTheme.labelMedium,
                            ),
                        ],
                      ),
                    ),
                  if (p.voterCount != null)
                    Text(
                      CPollsMessages.of(context).votes(p.voterCount!),
                      style: theme.textTheme.labelSmall,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class EventBox extends StatelessWidget {
  const EventBox({super.key, required this.event});

  final FeedEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.event_outlined),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: theme.textTheme.titleSmall),
                if (event.startsAt != null)
                  Text(formatEventTime(event.startsAt!)),
                if (event.location != null)
                  Text(event.location!, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

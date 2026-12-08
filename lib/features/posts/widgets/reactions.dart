import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/posts_api.dart';
import 'package:priota/features/posts/session_cache.dart';
import 'package:priota/l10n/theta/c_emoji.dart';
import 'package:priota/l10n/theta/c_reactions.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/ui/skin_parts.dart';

/// Theta's quick reactions (`REACTION_EMOJI`): like, love, haha, wow, sad,
/// angry.
const kReactionEmoji = ['👍', '❤️', '😂', '😮', '😢', '😡'];

/// A small standard set for the picker and the composer. Theta ships the
/// whole Unicode catalogue; Priota has no emoji data file yet.
const kStandardEmoji = [
  '👍', '👎', '❤️', '😂', '😮', '😢', '😡', '🎉', '🙏', '👏', //
  '😀', '😃', '😄', '😁', '😅', '🤣', '😊', '😇', '🙂', '😉', //
  '😍', '🥰', '😘', '😋', '😎', '🤔', '🤗', '🤩', '😴', '😬', //
  '🙄', '😏', '😔', '😭', '😱', '🥳', '🤝', '💪', '👌', '✌️', //
  '👋', '🙌', '🔥', '⭐', '✨', '💯', '✅', '❌', '⚠️', '❓', //
  '☀️', '🌧️', '❄️', '🌈', '🌳', '🌻', '🐶', '🐱', '☕', '🍰', //
];

/// A group's custom emoji, read once per session.
Future<List<CustomEmoji>> cachedGroupEmojis(ApiClient api, String groupRef) =>
    sessionCached(
      api,
      'emojis:$groupRef',
      () => api.groupEmojis(groupRef),
    ).then((v) => v, onError: (Object _) => <CustomEmoji>[]);

/// The emoji a picker returns: a Unicode character, or a custom emoji's
/// bare shortcode with its image [url].
class PickedEmoji {
  const PickedEmoji(this.emoji, [this.url]);

  final String emoji;
  final String? url;

  bool get isCustom => url != null;
}

/// Picks one emoji: the quick ones, the group's own, then a standard set.
Future<PickedEmoji?> showEmojiPicker(
  BuildContext context, {
  String? groupRef,
  String? title,
}) {
  final api = AppScope.api(context);
  final custom = groupRef == null
      ? Future.value(<CustomEmoji>[])
      : cachedGroupEmojis(api, groupRef);
  return showModalBottomSheet<PickedEmoji>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => _EmojiPickerSheet(custom: custom, title: title),
  );
}

class _EmojiPickerSheet extends StatefulWidget {
  const _EmojiPickerSheet({required this.custom, this.title});

  final Future<List<CustomEmoji>> custom;
  final String? title;

  @override
  State<_EmojiPickerSheet> createState() => _EmojiPickerSheetState();
}

class _EmojiPickerSheetState extends State<_EmojiPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final m = CEmojiMessages.of(context);
    final theme = Theme.of(context);
    Widget emojiButton(String e) => IconButton(
      tooltip: e,
      onPressed: () => Navigator.pop(context, PickedEmoji(e)),
      icon: Text(e, style: const TextStyle(fontSize: 26)),
    );
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.title ?? m.chooseEmoji,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: InputDecoration(
                  hintText: m.searchEmoji,
                  labelText: m.searchEmojiLabel,
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                ),
                onChanged: (v) =>
                    setState(() => _query = v.trim().toLowerCase()),
              ),
              const SizedBox(height: 8),
              if (_query.isEmpty)
                Wrap(
                  children: [for (final e in kReactionEmoji) emojiButton(e)],
                ),
              FutureBuilder<List<CustomEmoji>>(
                future: widget.custom,
                builder: (context, snap) {
                  final list = (snap.data ?? const <CustomEmoji>[])
                      .where((e) => e.shortcode.contains(_query))
                      .toList();
                  if (list.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text(m.groupEmojis, style: theme.textTheme.labelLarge),
                      Wrap(
                        children: [
                          for (final e in list)
                            IconButton(
                              tooltip: ':${e.shortcode}:',
                              onPressed: () => Navigator.pop(
                                context,
                                PickedEmoji(e.shortcode, e.url),
                              ),
                              icon: NetImage(
                                e.url,
                                width: 26,
                                height: 26,
                                fit: BoxFit.contain,
                                semanticLabel: ':${e.shortcode}:',
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
              if (_query.isEmpty) ...[
                const SizedBox(height: 8),
                Text(m.standard, style: theme.textTheme.labelLarge),
                Wrap(
                  children: [for (final e in kStandardEmoji) emojiButton(e)],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Toggles [emoji] on post or comment [id] with an optimistic count; returns
/// the server's summary, or throws (the caller reverts and shows the error).
ReactionSummary optimisticToggle(
  ReactionSummary current,
  String emoji, {
  required bool add,
  String? url,
}) {
  final counts = <Reaction>[];
  var found = false;
  for (final r in current.counts) {
    if (r.emoji == emoji) {
      found = true;
      final n = r.count + (add ? 1 : -1);
      if (n > 0) {
        counts.add(Reaction(emoji: r.emoji, count: n, url: r.url, mine: add));
      }
    } else {
      counts.add(r);
    }
  }
  if (!found && add) {
    counts.add(Reaction(emoji: emoji, count: 1, url: url, mine: true));
  }
  return ReactionSummary(counts);
}

bool isMine(ReactionSummary s, String emoji) =>
    s.counts.any((r) => r.emoji == emoji && r.mine);

/// The reaction chips under a post or comment. A tap shows who reacted; a
/// double tap adds or removes the viewer's own (as on the web).
class ReactionChips extends StatefulWidget {
  const ReactionChips({
    super.key,
    required this.reactions,
    this.onToggle,
    this.onShowWho,
  });

  final ReactionSummary reactions;
  final void Function(String emoji, String? url)? onToggle;
  final void Function(String emoji)? onShowWho;

  @override
  State<ReactionChips> createState() => _ReactionChipsState();
}

class _ReactionChipsState extends State<ReactionChips> {
  static const _batch = 24;
  int _shown = _batch;

  @override
  Widget build(BuildContext context) {
    final m = CReactionsMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    final counts = widget.reactions.counts.where((r) => r.count > 0).toList();
    if (counts.isEmpty) return const SizedBox.shrink();
    final visible = counts.take(_shown).toList();
    final hidden = counts.length - visible.length;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final r in visible)
          Tooltip(
            message: r.mine
                ? '${m.reactionChip(r.emoji, r.count)} · ${m.yours}'
                : m.reactionChip(r.emoji, r.count),
            child: Material(
              color:
                  skinChipStyle(context, selected: r.mine)?.color ??
                  (r.mine
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHighest),
              shape:
                  skinChipStyle(context, selected: r.mine)?.shape ??
                  StadiumBorder(
                    side: BorderSide(
                      color: r.mine ? scheme.primary : Colors.transparent,
                    ),
                  ),
              child: InkWell(
                customBorder:
                    skinChipStyle(context, selected: r.mine)?.shape ??
                    const StadiumBorder(),
                onTap: widget.onShowWho == null
                    ? (widget.onToggle == null
                          ? null
                          : () => widget.onToggle!(r.emoji, r.url))
                    : () => widget.onShowWho!(r.emoji),
                onDoubleTap: widget.onToggle == null
                    ? null
                    : () => widget.onToggle!(r.emoji, r.url),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      EmojiGlyph(emoji: r.emoji, url: r.url, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '${r.count}',
                        style: skinChipStyle(context, selected: r.mine) == null
                            ? null
                            : TextStyle(
                                color: context.skinPalette.ink,
                                fontWeight: FontWeight.w700,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (hidden > 0)
          TextButton(
            onPressed: () => setState(() => _shown += _batch),
            child: Text(
              m.showMoreReactions(hidden),
              semanticsLabel: m.showMoreReactions(hidden),
            ),
          ),
      ],
    );
  }
}

/// A Unicode emoji, or a custom one's image.
class EmojiGlyph extends StatelessWidget {
  const EmojiGlyph({super.key, required this.emoji, this.url, this.size = 18});

  final String emoji;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) => url != null
      ? NetImage(
          url,
          width: size,
          height: size,
          fit: BoxFit.contain,
          semanticLabel: ':$emoji:',
        )
      : Text(emoji, style: TextStyle(fontSize: size * 0.85));
}

/// Who reacted to post or comment [postId]: one tab per emoji, paged.
/// [onToggle] adds or removes the viewer's own from the "You" row.
Future<void> showWhoReacted(
  BuildContext context, {
  required int postId,
  required ReactionSummary reactions,
  String? initialEmoji,
  void Function(String emoji, String? url)? onToggle,
}) {
  final counts = reactions.counts.where((r) => r.count > 0).toList();
  if (counts.isEmpty) return Future.value();
  final initial = counts.indexWhere((r) => r.emoji == initialEmoji);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => SizedBox(
      height: MediaQuery.sizeOf(ctx).height * 0.6,
      child: DefaultTabController(
        length: counts.length,
        initialIndex: initial < 0 ? 0 : initial,
        child: Column(
          children: [
            Text(
              CReactionsMessages.of(ctx).reactions,
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
            TabBar(
              isScrollable: true,
              tabs: [
                for (final r in counts)
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        EmojiGlyph(emoji: r.emoji, url: r.url, size: 20),
                        const SizedBox(width: 4),
                        Text('${r.count}'),
                      ],
                    ),
                  ),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  for (final r in counts)
                    _ReactorList(
                      postId: postId,
                      reaction: r,
                      onToggle: onToggle == null
                          ? null
                          : () {
                              Navigator.pop(ctx);
                              onToggle(r.emoji, r.url);
                            },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ReactorList extends StatefulWidget {
  const _ReactorList({
    required this.postId,
    required this.reaction,
    this.onToggle,
  });

  final int postId;
  final Reaction reaction;
  final VoidCallback? onToggle;

  @override
  State<_ReactorList> createState() => _ReactorListState();
}

class _ReactorListState extends State<_ReactorList> {
  final _rows = <Reactor>[];
  String? _cursor;
  bool _hasMore = true;
  bool _loading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await AppScope.api(context).whoReacted(
        widget.postId,
        emoji: widget.reaction.emoji,
        cursor: _cursor,
      );
      if (!mounted) return;
      final me = AppScope.read(context).me?.id;
      setState(() {
        _rows.addAll(page.items.where((r) => r.user.id != me));
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = CReactionsMessages.of(context);
    final r = widget.reaction;
    return ListView(
      children: [
        if (r.mine)
          ListTile(
            leading: EmojiGlyph(emoji: r.emoji, url: r.url, size: 24),
            title: Text(m.you),
            trailing: widget.onToggle == null
                ? null
                : TextButton(
                    onPressed: widget.onToggle,
                    child: Text(m.removeYours),
                  ),
          )
        else if (widget.onToggle != null)
          ListTile(
            leading: EmojiGlyph(emoji: r.emoji, url: r.url, size: 24),
            title: Text(m.addYours),
            onTap: widget.onToggle,
          ),
        for (final row in _rows)
          ListTile(
            leading: UserAvatar(
              avatar: row.user.avatar,
              name: row.user.name,
              size: 32,
            ),
            title: Text(row.user.name ?? m.unknownName),
          ),
        if (_error != null)
          ListTile(
            title: Text(CommonMessages.of(context).somethingWentWrongTryAgain),
            onTap: _load,
          )
        else if (_loading)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_hasMore)
          TextButton(
            onPressed: _load,
            child: Text(CommonMessages.of(context).showMore),
          )
        else if (_rows.isEmpty && !r.mine)
          ListTile(title: Text(m.noNames)),
      ],
    );
  }
}

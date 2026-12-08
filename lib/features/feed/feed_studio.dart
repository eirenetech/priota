// The feed's pieces in the studio skins (Futuristisk, Tegneserie; the
// prototype's Design/lib/feed.dart): the featured event, the "Nyt opslag"
// button, and the right column's "På kalenderen" and "Fællesskaber at
// udforske". Klassisk has "Nyt opslag" in its app bar ([startNewPost]) and
// the right column as plain cards in wide windows, but no featured event.

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/feed/feed_api.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/widgets.dart'
    show GroupGlyph, memberCountLabel;
import 'package:priota/l10n/app/feed.dart';
import 'package:priota/l10n/app/skins_feed.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/events.dart';
import 'package:priota/theme/skin_widgets.dart';
import 'package:priota/ui/skin_parts.dart';

/// From this window width the studio skins put the calendar and the groups
/// to explore beside the posts (the prototype's `Breakpoints.context`).
const double kFeedStudioColumnBreakpoint = 1180;

/// The right column's width.
const double kFeedStudioColumnWidth = 300;

/// "Tor. 10. december · 17.00".
String featuredDate(BuildContext context, DateTime t) {
  final text = DateFormat(
    'EEE d. MMMM · HH.mm',
    appLocaleOf(context).intlTag,
  ).format(t);
  return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

/// The next event as the prototype's featured card (Design/lib/feed.dart
/// `_FeaturedEvent`): the skin's illustration behind a fading backdrop, the
/// label, the title, the date and "Se begivenhed". It grows with its text
/// (a long title, a narrow phone, large text), where [SkinHero] has a fixed
/// height; in high contrast it is a plain panel.
class FeedFeaturedEvent extends StatelessWidget {
  const FeedFeaturedEvent({super.key, required this.event});

  final GroupEventItem event;

  @override
  Widget build(BuildContext context) {
    final m = SkinsFeedMessages.of(context);
    final start = event.startsAt;
    final action = SkinActionButton(
      onPressed: () => context.push('/begivenheder/${event.id}'),
      label: m.seeEvent,
      icon: Icons.arrow_forward,
      iconAfter: true,
      featured: true,
    );
    final skin = context.skin;
    if (skin.heroAsset == null || context.skinSolid) {
      return SkinHero(
        label: m.featuredEvent,
        title: event.title,
        subtitle: start == null ? null : featuredDate(context, start),
        action: action,
      );
    }
    final p = skin.palette;
    final paper = skin.isPaper;
    final backdrop = skin.builtIn
        ? (paper ? const Color(0xffffd66f) : const Color(0xff221332))
        : (paper ? p.action : p.canvas);
    final ink = paper ? p.ink : const Color(0xfffbf4ff);
    final labelRow = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.event_outlined, size: 13, color: p.lime),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              m.featuredEvent,
              style: TextStyle(
                color: p.lime,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    final poster = LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 500;
        return Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: backdrop)),
            Positioned.fill(
              left: compact ? 6 : constraints.maxWidth * .10,
              child: ExcludeSemantics(
                child: Image.asset(
                  skin.heroAsset!,
                  fit: BoxFit.cover,
                  alignment: Alignment(compact ? .77 : .45, -.06),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      backdrop,
                      backdrop.withValues(alpha: .98),
                      backdrop.withValues(alpha: compact ? .73 : .48),
                      backdrop.withValues(alpha: 0),
                    ],
                    stops: compact
                        ? const [0, .22, .52, .87]
                        : const [0, .145, .49, .85],
                  ),
                ),
              ),
            ),
            if (!paper)
              const Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0x3aa6bdff),
                          Colors.transparent,
                          Color(0x307b6ef2),
                        ],
                        stops: [0, .51, 1],
                      ),
                    ),
                  ),
                ),
              ),
            Container(
              constraints: BoxConstraints(minHeight: compact ? 230 : 245),
              padding: EdgeInsets.fromLTRB(compact ? 17 : 25, 19, 16, 20),
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: compact ? 220 : 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (paper)
                      Transform.rotate(
                        angle: -.045,
                        child: PaperSurface(
                          color: const Color(0xfffff0b5),
                          backing: const Color(0xffd69a58),
                          fold: false,
                          child: DefaultTextStyle.merge(
                            style: TextStyle(color: p.lime),
                            child: labelRow,
                          ),
                        ),
                      )
                    else
                      GlassSurface(
                        radius: 8,
                        blur: 7,
                        tint: const Color(0x723b493d),
                        child: labelRow,
                      ),
                    const SizedBox(height: 12),
                    Semantics(
                      header: true,
                      child: Text(
                        event.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: skin.font,
                          color: ink,
                          fontSize: compact ? 33 : 44,
                          height: 1.02,
                          fontWeight: FontWeight.w800,
                          letterSpacing: paper ? -.75 : -1.65,
                        ),
                      ),
                    ),
                    if (start != null) ...[
                      const SizedBox(height: 9),
                      Text(
                        featuredDate(context, start),
                        style: TextStyle(
                          color: ink,
                          fontSize: 13,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 13),
                    action,
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
    if (paper) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          PaperSurface(
            color: const Color(0xffffd67f),
            backing: const Color(0xffcb783f),
            fold: false,
            child: poster,
          ),
          const Positioned(
            top: -6,
            right: 12,
            child: PaperTape(color: Color(0xff9ec6b2), angle: .24),
          ),
        ],
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(23),
        boxShadow: const [BoxShadow(color: Color(0x497e43ba), blurRadius: 28)],
      ),
      child: GlassSurface(radius: 23, blur: 8, child: poster),
    );
  }
}

/// "Nyt opslag": asks which group (of those the reader may post in) and
/// opens its composer.
Future<void> startNewPost(BuildContext context) async {
  final slug = await showDialog<String>(
    context: context,
    builder: (_) => const _ChooseGroupDialog(),
  );
  if (slug == null || !context.mounted) return;
  context.push('/grupper/${Uri.encodeComponent(slug)}/skriv');
}

/// The studio skins' "Nyt opslag" button ([startNewPost]).
class FeedNewPostButton extends StatelessWidget {
  const FeedNewPostButton({super.key});

  @override
  Widget build(BuildContext context) {
    final m = SkinsFeedMessages.of(context);
    if (MediaQuery.sizeOf(context).width < 365) {
      return IconButton.filled(
        tooltip: m.newPost,
        onPressed: () => startNewPost(context),
        icon: const Icon(Icons.add),
      );
    }
    return SkinActionButton(
      onPressed: () => startNewPost(context),
      label: m.newPost,
      icon: Icons.add,
    );
  }
}

class _ChooseGroupDialog extends StatefulWidget {
  const _ChooseGroupDialog();

  @override
  State<_ChooseGroupDialog> createState() => _ChooseGroupDialogState();
}

class _ChooseGroupDialogState extends State<_ChooseGroupDialog> {
  List<Group>? _groups;
  Object? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final g = await AppScope.api(context).fetchMyGroups();
        if (mounted) setState(() => _groups = g);
      } on ApiException catch (e) {
        if (mounted) setState(() => _error = e);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = SkinsFeedMessages.of(context);
    final news = NewsMessages.of(context);
    final common = CommonMessages.of(context);
    final groups = _groups;
    final postable = [
      for (final g in groups ?? const <Group>[])
        if (g.can['createPost'] == true) g,
    ];
    Widget body;
    if (_error != null) {
      body = Text(common.somethingWentWrongTryAgain);
    } else if (groups == null) {
      body = Text(news.loadingGroups);
    } else if (groups.isEmpty) {
      body = Text(news.noGroups);
    } else if (postable.isEmpty) {
      body = Text(news.noPostableGroups);
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final g in postable)
            ListTile(
              leading: GroupGlyph(group: g, size: 36),
              title: Text(g.name),
              onTap: () => Navigator.pop(context, g.slug),
            ),
        ],
      );
    }
    return AlertDialog(
      title: Text(m.newPost),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [Text(m.chooseGroup), const SizedBox(height: 12), body],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(common.cancel),
        ),
      ],
    );
  }
}

/// The feed's right column: the coming events and a few groups to explore,
/// as panels (cards in Klassisk); [below] follows them (the tip and feedback
/// cards).
class FeedStudioColumn extends StatelessWidget {
  const FeedStudioColumn({
    super.key,
    required this.events,
    required this.groups,
    this.below,
  });

  /// Null while loading.
  final List<GroupEventItem>? events;
  final List<Group>? groups;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final m = SkinsFeedMessages.of(context);
    final skin = context.skin;
    final builtInPaper = skin.isPaper && skin.builtIn;
    final events = this.events;
    final groups = this.groups;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkinPanel(
          classic: ClassicPanel.card,
          paperColor: builtInPaper ? const Color(0xffffe8a7) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PanelHeading(m.onTheCalendar, Icons.calendar_today_outlined),
              if (events == null)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (events.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(17, 0, 17, 8),
                  child: Text(
                    EventsMessages.of(context).noUpcomingHeading,
                    style: _muted(context),
                  ),
                )
              else
                for (final e in events) FeedEventTile(event: e),
              const Padding(
                padding: EdgeInsets.fromLTRB(17, 7, 17, 0),
                child: Divider(height: 1),
              ),
              _PanelLink(
                label: m.allEvents,
                onTap: () => context.push('/begivenheder'),
              ),
            ],
          ),
        ),
        if (groups == null || groups.isNotEmpty) ...[
          const SizedBox(height: 16),
          SkinPanel(
            classic: ClassicPanel.card,
            paperColor: builtInPaper ? const Color(0xffdce9d5) : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PanelHeading(m.groupsToExplore, Icons.explore_outlined),
                if (groups == null)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  for (final g in groups)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      horizontalTitleGap: 11,
                      dense: true,
                      leading: GroupGlyph(group: g, size: 43),
                      title: Text(
                        g.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        memberCountLabel(context, g.memberCount),
                        style: _muted(context, size: 12),
                      ),
                      trailing: Icon(
                        Icons.chevron_right,
                        size: 19,
                        color: _muted(context).color,
                      ),
                      onTap: () => openGroup(context, g.slug, title: g.name),
                    ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(17, 7, 17, 0),
                  child: Divider(height: 1),
                ),
                // `/grupper` is a tab of the shell: go to it.
                _PanelLink(
                  label: m.findGroups,
                  onTap: () => context.go('/grupper'),
                ),
              ],
            ),
          ),
        ],
        if (below != null) ...[const SizedBox(height: 16), below!],
      ],
    );
  }
}

/// An event row: the date chip, the title, when and where.
class FeedEventTile extends StatelessWidget {
  const FeedEventTile({super.key, required this.event});

  final GroupEventItem event;

  @override
  Widget build(BuildContext context) {
    final tag = appLocaleOf(context).intlTag;
    final start = event.startsAt;
    final when = start == null
        ? null
        : DateFormat('d. MMM · EEEE HH.mm', tag).format(start);
    final place = event.location ?? event.address;
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: start == null
          ? null
          : SkinDateChip(
              day: '${start.day}',
              month: DateFormat('MMM', tag).format(start).replaceAll('.', ''),
            ),
      minLeadingWidth: 47,
      horizontalTitleGap: 12,
      title: Text(
        event.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
      ),
      subtitle: Text(
        [?when, ?place].join('\n'),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: _muted(context, size: 12),
      ),
      trailing: Icon(
        Icons.chevron_right,
        size: 19,
        color: _muted(context).color,
      ),
      onTap: () => context.push('/begivenheder/${event.id}'),
    );
  }
}

/// Quiet secondary text: the skin's, or the Material theme's in Klassisk
/// (whose skin palette is light only).
TextStyle _muted(BuildContext context, {double size = 13}) =>
    context.skin.isClassic
    ? TextStyle(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontSize: size,
        height: 1.35,
      )
    : skinMutedStyle(context, size: size);

class _PanelHeading extends StatelessWidget {
  const _PanelHeading(this.label, this.icon);

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final Widget title;
    if (context.skin.isClassic) {
      final theme = Theme.of(context);
      title = Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(label, style: theme.textTheme.titleSmall),
            ),
          ),
        ],
      );
    } else {
      title = SkinSectionTitle(label, icon: icon);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 17, 16, 11),
      child: title,
    );
  }
}

class _PanelLink extends StatelessWidget {
  const _PanelLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      child: TextButton.icon(
        label: Text(label),
        iconAlignment: IconAlignment.end,
        icon: const Icon(Icons.arrow_forward, size: 15),
        onPressed: onTap,
      ),
    ),
  );
}

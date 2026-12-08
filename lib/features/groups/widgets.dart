// Small widgets and helpers shared by the groups pages.

import 'package:material_ui/material_ui.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_group.dart';
import 'package:priota/l10n/theta/format.dart';
import 'package:priota/theme/skin_widgets.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/skin_parts.dart';

/// `1234` -> `1.234` in the UI language's number format.
String formatCount(BuildContext context, num n) =>
    NumberFormat.decimalPattern(appLocaleOf(context).intlTag).format(n);

/// "9. dec. 2026 14.30" (upstream `formatShortDateTime`).
String shortDateTime(BuildContext context, DateTime t) =>
    DateFormat('d. MMM y HH.mm', appLocaleOf(context).intlTag).format(t);

/// "9. dec. 2026" (upstream `formatDocumentDate`).
String shortDate(BuildContext context, DateTime t) =>
    DateFormat('d. MMM y', appLocaleOf(context).intlTag).format(t);

/// "1.234 medlemmer" (upstream `memberCountLabel`).
String memberCountLabel(BuildContext context, int n) {
  final f = FormatMessages.of(context);
  return f.count(formatCount(context, n), f.member(n));
}

/// "Offentlig", "Privat", "Skjult".
String privacyLabel(BuildContext context, String level) =>
    CGroupMessages.of(context).privacy(level);

/// Shows a message that is a plain string, or a [RichMsg] once its function
/// message is ported to return one (sentences with a link in them).
Widget messageText(Object? message, {TextStyle? style, TextAlign? align}) {
  if (message is RichMsg) {
    return RichMessageText(message, style: style, textAlign: align);
  }
  return Text('${message ?? ''}', style: style, textAlign: align);
}

/// Strips tags from the server's small HTML snippets (descriptions).
String plainFromHtml(String? html) {
  if (html == null) return '';
  return html
      .replaceAll(RegExp(r'<br\s*/?>|</p>|</li>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

/// The group's short description as plain text: `descriptionHtml`, else the
/// plain `description`.
String groupDescriptionText(Group g) {
  final fromHtml = plainFromHtml(g.descriptionHtml);
  return fromHtml.isNotEmpty ? fromHtml : (g.description ?? '').trim();
}

/// "A › B": the ancestors' names, root first.
String ancestorPath(Group g) => g.ancestors.map((a) => a.name).join(' › ');

/// Initials on a colour derived from the group, for a group without a picture
/// (upstream `GroupInitial`).
class GroupInitial extends StatelessWidget {
  const GroupInitial({
    super.key,
    required this.id,
    required this.name,
    this.size,
    this.fontSize = 18,
  });

  final int id;
  final String name;
  final double? size;
  final double fontSize;

  static const _colors = [
    Color(0xFF5B7FDB),
    Color(0xFF3E9E7E),
    Color(0xFFC0724A),
    Color(0xFF8E62C4),
    Color(0xFFB8527A),
    Color(0xFF4F8FA8),
    Color(0xFF7D8A3A),
  ];

  @override
  Widget build(BuildContext context) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final initials = words.take(2).map((w) => w.characters.first).join();
    final color =
        _colors[(id + name.codeUnits.fold<int>(0, (a, b) => a + b)) %
            _colors.length];
    return Container(
      width: size,
      height: size,
      color: color,
      alignment: Alignment.center,
      child: Text(
        initials.toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// A square group picture (rounded), or its initials.
class GroupSquare extends StatelessWidget {
  const GroupSquare({
    super.key,
    required this.id,
    required this.name,
    this.url,
    this.size = 48,
    this.round = false,
  });

  final int id;
  final String name;
  final String? url;
  final double size;
  final bool round;

  @override
  Widget build(BuildContext context) {
    final child = url == null
        ? GroupInitial(id: id, name: name, size: size, fontSize: size / 2.8)
        : NetImage(url, width: size, height: size);
    return ClipRRect(
      borderRadius: BorderRadius.circular(round ? size / 2 : 8),
      child: SizedBox(width: size, height: size, child: child),
    );
  }
}

/// The studio skins' group tile (the prototype's `GroupGlyph`): the square
/// picture or the initials on a rounded tile, with an ink outline on paper.
class GroupGlyph extends StatelessWidget {
  const GroupGlyph({super.key, required this.group, this.size = 42});

  final Group group;
  final double size;

  @override
  Widget build(BuildContext context) {
    final g = group;
    final url = g.coverSquareUrl ?? g.coverImageUrl;
    final radius = BorderRadius.circular(size * .28);
    final tile = ClipRRect(
      borderRadius: radius,
      child: SizedBox.square(
        dimension: size,
        child: url == null
            ? GroupInitial(
                id: g.id,
                name: g.name,
                size: size,
                fontSize: size / 2.6,
              )
            : NetImage(url, width: size, height: size),
      ),
    );
    if (!context.skin.isPaper) return ExcludeSemantics(child: tile);
    return ExcludeSemantics(
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: context.skinPalette.line, width: 1.4),
        ),
        child: tile,
      ),
    );
  }
}

/// The 3:1 cover, or initials.
class GroupCover extends StatelessWidget {
  const GroupCover({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 3,
    child: group.coverImageUrl == null
        ? GroupInitial(id: group.id, name: group.name, fontSize: 36)
        : NetImage(group.coverImageUrl, semanticLabel: group.name),
  );
}

/// A group in a list: square picture, name, a subtitle line. Opens the group.
class GroupListTile extends StatelessWidget {
  const GroupListTile({
    super.key,
    required this.group,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final Group group;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final g = group;
    if (!context.skin.isClassic) {
      // The prototype's group row: a glyph tile, the name, the count.
      return ListTile(
        leading: GroupGlyph(group: g),
        contentPadding: const EdgeInsets.fromLTRB(13, 3, 10, 3),
        title: Text(
          g.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: skinSectionStyle(context, size: 16),
        ),
        subtitle: Text(
          subtitle ?? memberCountLabel(context, g.memberCount),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: skinMutedStyle(context),
        ),
        trailing: trailing,
        onTap: onTap ?? () => openGroup(context, g.slug, title: g.name),
      );
    }
    return ListTile(
      leading: GroupSquare(
        id: g.id,
        name: g.name,
        url: g.coverSquareUrl ?? g.coverImageUrl,
      ),
      title: Text(g.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        subtitle ?? memberCountLabel(context, g.memberCount),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: trailing,
      onTap: onTap ?? () => openGroup(context, g.slug, title: g.name),
    );
  }
}

/// A group as the explore grid shows it (upstream `GroupCard`): cover,
/// ancestor path, name, member badge, member count · privacy, description.
class GroupCardView extends StatelessWidget {
  const GroupCardView({super.key, required this.group, this.extraLine});

  final Group group;

  /// A line under the name, e.g. the distance in "Nærmest".
  final String? extraLine;

  @override
  Widget build(BuildContext context) {
    final g = group;
    final theme = Theme.of(context);
    final m = CGroupMessages.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final description = groupDescriptionText(g);
    final path = ancestorPath(g);
    if (!context.skin.isClassic) {
      return _studio(context, description, path);
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => openGroup(context, g.slug, title: g.name),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GroupCover(group: g),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (path.isNotEmpty)
                    Semantics(
                      label: m.subGroupOf(path),
                      excludeSemantics: true,
                      child: Text(
                        path,
                        style: muted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          g.name,
                          style: theme.textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (g.isDirectMember)
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Chip(
                            label: Text(m.member),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${memberCountLabel(context, g.memberCount)} · '
                    '${privacyLabel(context, g.privacyLevel)}',
                    style: muted,
                  ),
                  if (extraLine != null) Text(extraLine!, style: muted),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on GroupCardView {
  /// The studio skins' card: a panel with the glyph tile, like the
  /// prototype's group rows, and the same lines as the Klassisk card.
  Widget _studio(BuildContext context, String description, String path) {
    final g = group;
    final m = CGroupMessages.of(context);
    final muted = skinMutedStyle(context);
    return SkinPanel(
      child: InkWell(
        onTap: () => openGroup(context, g.slug, title: g.name),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(13, 12, 10, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GroupGlyph(group: g),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (path.isNotEmpty)
                      Semantics(
                        label: m.subGroupOf(path),
                        excludeSemantics: true,
                        child: Text(
                          path,
                          style: muted,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            g.name,
                            style: skinSectionStyle(context, size: 16),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (g.isDirectMember)
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Chip(
                              label: Text(m.member),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${memberCountLabel(context, g.memberCount)} · '
                      '${privacyLabel(context, g.privacyLevel)}',
                      style: muted,
                    ),
                    if (extraLine != null) Text(extraLine!, style: muted),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: context.skinPalette.ink,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 10, left: 4),
                child: Icon(
                  Icons.chevron_right,
                  size: 19,
                  color: context.skinPalette.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A titled section card, as on the group sidebar and the Om page.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SkinCard(
    margin: const EdgeInsets.symmetric(vertical: 6),
    skinMargin: const EdgeInsets.symmetric(vertical: 7),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: context.skin.isClassic
                  ? Theme.of(context).textTheme.titleMedium
                  : skinSectionStyle(context, size: 16),
            ),
            const SizedBox(height: 8),
          ],
          ...children,
        ],
      ),
    ),
  );
}

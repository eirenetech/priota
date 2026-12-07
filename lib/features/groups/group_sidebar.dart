// The group's info column (upstream GroupInfoSidebar): description, the
// admins' info cards, the rules, and the facts.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/groups/group_actions.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/locations.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/features/groups/widgets.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_group.dart';
import 'package:priota/l10n/theta/c_hidden.dart';
import 'package:priota/l10n/theta/group_sidebar_cards.dart';
import 'package:priota/ui/rich_content.dart';

class GroupInfoSidebar extends StatefulWidget {
  const GroupInfoSidebar({super.key, required this.group});

  final Group group;

  @override
  State<GroupInfoSidebar> createState() => _GroupInfoSidebarState();
}

class _GroupInfoSidebarState extends State<GroupInfoSidebar> {
  List<GroupRule>? _rules;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRules());
  }

  Future<void> _loadRules() async {
    try {
      final rules = await AppScope.api(context).fetchRules(widget.group.slug);
      if (mounted) setState(() => _rules = rules);
    } on ApiException {
      // No rules card.
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.group;
    final m = CGroupMessages.of(context);
    final hidden = CHiddenMessages.of(context);
    final cardsM = GroupSidebarCardsMessages.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final description = groupDescriptionText(g);
    final created = g.createdAt;
    final place = tokenLabel(context, g.baseLocation);
    final rules = _rules ?? const <GroupRule>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (description.isNotEmpty ||
            (g.descriptionBlocks?.isNotEmpty ?? false))
          SectionCard(
            title: m.about,
            children: [_Description(group: g, plain: description)],
          ),
        for (final card in g.sidebarCards)
          SectionCard(
            title: card.title,
            children: [
              if (card.kind != 'text' && card.groups != null)
                if (card.groups!.isEmpty)
                  Text(cardsM.emptyList, style: muted)
                else
                  for (final sg in card.groups!)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(sg.name),
                      onTap: () => openGroup(context, sg.slug, title: sg.name),
                    )
              else
                BodyBlocksView(
                  blocks: card.bodyBlocks,
                  fallbackText: card.body,
                ),
            ],
          ),
        if (rules.isNotEmpty)
          SectionCard(
            title: m.rules,
            children: [
              for (final r in rules)
                r.body == null || r.body!.trim().isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text('${r.position}. ${r.title}'),
                      )
                    : ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text('${r.position}. ${r.title}'),
                        expandedAlignment: Alignment.centerLeft,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(r.body!),
                          ),
                        ],
                      ),
            ],
          ),
        SectionCard(
          title: m.info,
          children: [
            _Fact(
              icon: g.privacyLevel == 'public_group'
                  ? Icons.public
                  : Icons.lock_outline,
              text: privacyLabel(context, g.privacyLevel),
            ),
            if (g.moderationMode == 'approval_mode')
              _Fact(
                icon: Icons.fact_check_outlined,
                text: hidden.approvalGroup,
                detail: hidden.approvalGroupHelp,
              ),
            _Fact(
              icon: Icons.people_outline,
              text: memberCountLabel(context, g.memberCount),
            ),
            if (created != null)
              _Fact(
                icon: Icons.event_outlined,
                text: m.created(
                  DateFormat(
                    'MMMM y',
                    appLocaleOf(context).intlTag,
                  ).format(created),
                ),
              ),
            if (place != null) _Fact(icon: Icons.place_outlined, text: place),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.link),
              label: Text(m.shareLink),
              onPressed: () => shareGroupLink(context, g),
            ),
            if (g.privacyLevel == 'secret_group')
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(m.hiddenLinkNote, style: muted),
              ),
          ],
        ),
      ],
    );
  }
}

/// The description, clamped to four lines past 220 characters with "Vis
/// mere" opening the whole text (upstream GroupDescription).
class _Description extends StatelessWidget {
  const _Description({required this.group, required this.plain});

  final Group group;
  final String plain;

  @override
  Widget build(BuildContext context) {
    final long = plain.length > 220;
    final full = BodyBlocksView(
      blocks: group.descriptionBlocks,
      fallbackText: plain,
    );
    if (!long) return full;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(plain, maxLines: 4, overflow: TextOverflow.ellipsis),
        TextButton(
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(group.name),
              content: SingleChildScrollView(child: full),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(MaterialLocalizations.of(ctx).closeButtonLabel),
                ),
              ],
            ),
          ),
          child: Text(CGroupMessages.of(context).showMoreText),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text, this.detail});

  final IconData icon;
  final String text;
  final String? detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text),
              if (detail != null)
                Text(detail!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    ),
  );
}

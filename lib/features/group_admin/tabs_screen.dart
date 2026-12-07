import 'package:material_ui/material_ui.dart';

import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/features/group_admin/setting_saves.dart';
import 'package:priota/l10n/theta/group_emojis.dart';
import 'package:priota/l10n/theta/groups_admin.dart';

/// `/grupper/:slug/admin/faner` (upstream `TabsBody`): which of the group's
/// tabs show (`hiddenTabs`), and its own emoji. Administrators only.
class TabsScreen extends StatelessWidget {
  const TabsScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) => AdminGroupPage(
    slug: slug,
    title: (c) => GroupsAdminMessages.of(c).tabs,
    allowed: AdminGroupPage.administers,
    builder: (context, scope) => TabsBody(scope: scope),
  );
}

class TabsBody extends StatefulWidget {
  const TabsBody({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<TabsBody> createState() => _TabsBodyState();
}

class _TabsBodyState extends State<TabsBody> with SettingSaves {
  @override
  AdminGroupScope get saveScope => widget.scope;

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdminMessages.of(context);
    final te = GroupEmojisMessages.of(context);
    final g = widget.scope.group;
    final hidden = List<String>.from(
      shown<List<dynamic>>('hiddenTabs', g.hiddenTabs),
    );
    final emojisOn = shown<bool>('customEmojisEnabled', g.customEmojisEnabled);
    final whoCanAdd = shown<String>(
      'customEmojisWhoCanAdd',
      g.customEmojisWhoCanAdd,
    );
    final tabs = [
      ('begivenheder', t.tabEvents, t.tabEventsDescription),
      ('medlemmer', t.tabMembers, t.tabMembersDescription),
      ('medier', t.tabGallery, t.tabGalleryDescription),
      ('dokumenter', t.tabDocuments, t.tabDocumentsDescription),
      // Only where the group may have, or has, sub-groups.
      if ((g.can['createSubGroup'] ?? false) || g.subGroupCount > 0)
        ('undergrupper', t.tabSubGroups, t.tabSubGroupsDescription),
    ];
    void toggle(String key) {
      final next = hidden.contains(key)
          ? hidden.where((k) => k != key).toList()
          : [...hidden, key];
      save({'hiddenTabs': next});
    }

    return AdminListView(
      onRefresh: widget.scope.reload,
      children: [
        AdminCard(
          children: [
            for (final (key, label, help) in tabs)
              SwitchRow(
                key: ValueKey('tab-$key'),
                label: label,
                help: help,
                value: !hidden.contains(key),
                onChanged: (_) => toggle(key),
              ),
            const Divider(),
            SwitchRow(
              label: t.tabEmojis,
              help: t.tabEmojisDescription,
              value: emojisOn,
              onChanged: (_) => save({'customEmojisEnabled': !emojisOn}),
            ),
            if (emojisOn) ...[
              const SizedBox(height: 8),
              Text(te.whoCanAdd, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              ChoiceRow<String>(
                options: [
                  ('admins_only', te.adminsOnly),
                  ('members', te.allMembers),
                ],
                value: whoCanAdd,
                onChanged: (v) {
                  if (v != whoCanAdd) save({'customEmojisWhoCanAdd': v});
                },
              ),
            ],
            if (failed) AlertText(t.settingSaveFailed),
            const SizedBox(height: 12),
            Text(t.tabsFootnote, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ],
    );
  }
}

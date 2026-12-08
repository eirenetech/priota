import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/l10n/theta/c_group_admin.dart';

/// One admin page in the overview and its section: upstream's `NavItem`.
class AdminNavItem {
  const AdminNavItem(
    this.path,
    this.requires,
    this.icon,
    this.label,
    this.description,
  );

  /// The path segment after `/admin/`.
  final String path;

  /// The `group.can` key the page demands: `moderate` or `administer`.
  final String requires;
  final IconData icon;
  final String Function(CGroupAdminMessages t) label;
  final String Function(CGroupAdminMessages t) description;
}

class AdminSection {
  const AdminSection(this.title, this.items);
  final String Function(CGroupAdminMessages t) title;
  final List<AdminNavItem> items;
}

/// THE GROUP'S ADMIN PAGES, IN FOUR SECTIONS (upstream `ADMIN_SECTIONS`).
final List<AdminSection> adminSections = [
  AdminSection((t) => t.sectionMembers, [
    AdminNavItem(
      'anmodninger',
      'moderate',
      Icons.schedule,
      (t) => t.navRequests,
      (t) => t.descRequests,
    ),
    AdminNavItem(
      'medlemmer',
      'moderate',
      Icons.group_outlined,
      (t) => t.navMembers,
      (t) => t.descMembers,
    ),
    AdminNavItem(
      'invitationer',
      'administer',
      Icons.mail_outline,
      (t) => t.navInvitations,
      (t) => t.descInvitations,
    ),
  ]),
  AdminSection((t) => t.sectionContent, [
    AdminNavItem(
      'moderering',
      'moderate',
      Icons.shield_outlined,
      (t) => t.navModeration,
      (t) => t.descModeration,
    ),
    AdminNavItem(
      'spam',
      'moderate',
      Icons.flag_outlined,
      (t) => t.navSpam,
      (t) => t.descSpam,
    ),
    AdminNavItem(
      'massepost',
      'administer',
      Icons.campaign_outlined,
      (t) => t.navBroadcast,
      (t) => t.descBroadcast,
    ),
  ]),
  AdminSection((t) => t.sectionGroup, [
    AdminNavItem(
      'indstillinger',
      'administer',
      Icons.settings_outlined,
      (t) => t.navSettings,
      (t) => t.descSettings,
    ),
    AdminNavItem(
      'faner',
      'administer',
      Icons.tab_outlined,
      (t) => t.navTabs,
      (t) => t.descTabs,
    ),
    AdminNavItem(
      'gruppechat',
      'administer',
      Icons.forum_outlined,
      (t) => t.navGroupChat,
      (t) => t.descGroupChat,
    ),
    AdminNavItem(
      'undergrupper',
      'administer',
      Icons.account_tree_outlined,
      (t) => t.navSubgroups,
      (t) => t.descSubgroups,
    ),
  ]),
  AdminSection((t) => t.sectionTools, [
    AdminNavItem(
      'statistik',
      'administer',
      Icons.bar_chart,
      (t) => t.navStats,
      (t) => t.descStats,
    ),
    AdminNavItem(
      'bot',
      'administer',
      Icons.smart_toy_outlined,
      (t) => t.navBot,
      (t) => t.descBot,
    ),
    AdminNavItem(
      'messenger',
      'administer',
      Icons.chat_bubble_outline,
      (t) => t.navMessenger,
      (t) => t.descMessenger,
    ),
  ]),
];

/// The pending count shown on an item, keyed by its path.
int? _countFor(String path, PendingCounts? counts) => switch (path) {
  'anmodninger' => counts?.requests,
  'moderering' => counts?.flags,
  'spam' => counts?.spamReports,
  _ => null,
};

/// The sections this viewer may open (upstream `adminSectionsFor`): Massepost
/// only for a top-level group with sub-groups, Undergrupper while the group
/// may have or has sub-groups, Bot and Messenger only in those experiments.
List<AdminSection> adminSectionsFor(
  Group group, {
  bool botAvailable = false,
  bool messengerAvailable = false,
}) {
  bool shown(AdminNavItem item) =>
      (item.path != 'massepost' ||
          (group.depth == 1 && group.subGroupCount > 0)) &&
      (item.path != 'undergrupper' ||
          (group.can['createSubGroup'] ?? false) ||
          group.subGroupCount > 0) &&
      (item.path != 'bot' || botAvailable) &&
      (item.path != 'messenger' || messengerAvailable);
  return [
    for (final s in adminSections)
      AdminSection(s.title, [
        for (final i in s.items)
          if (shown(i) && (group.can[i.requires] ?? false)) i,
      ]),
  ].where((s) => s.items.isNotEmpty).toList();
}

/// WHAT IS WAITING, ADDED UP (upstream `adminWaitingFor`): requests, flags
/// and spam reports on the pages this viewer may open. For the groups area's
/// "Administrér" button badge.
int adminWaitingFor(Group group) => [
  for (final s in adminSectionsFor(group))
    for (final i in s.items) _countFor(i.path, group.pendingCounts) ?? 0,
].fold(0, (a, b) => a + b);

/// `/grupper/:slug/admin`: every admin page this viewer may open, with what
/// is waiting behind each.
class AdminOverviewScreen extends StatelessWidget {
  const AdminOverviewScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    return AdminGroupPage(
      slug: slug,
      title: (c) => CGroupAdminMessages.of(c).administration,
      allowed: AdminGroupPage.moderates,
      builder: (context, scope) => _Overview(scope: scope),
    );
  }
}

class _Overview extends StatefulWidget {
  const _Overview({required this.scope});
  final AdminGroupScope scope;

  @override
  State<_Overview> createState() => _OverviewState();
}

class _OverviewState extends State<_Overview> {
  bool _bot = false;
  bool _messenger = false;

  @override
  void initState() {
    super.initState();
    _askExperiments();
  }

  /// `GET /groups/{ref}/bot` and `…/messenger-import` ARE the tests for the
  /// two experiments (404 outside them); asked only of an administrator.
  Future<void> _askExperiments() async {
    final g = widget.scope.group;
    if (!(g.can['administer'] ?? false)) return;
    final api = AppScope.api(context);
    api.groupBot(g.slug).then((_) {
      if (mounted) setState(() => _bot = true);
    }, onError: (_) {});
    api.messengerImport(g.slug).then((_) {
      if (mounted) setState(() => _messenger = true);
    }, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final t = CGroupAdminMessages.of(context);
    final g = widget.scope.group;
    final sections = adminSectionsFor(
      g,
      botAvailable: _bot,
      messengerAvailable: _messenger,
    );
    final counts = g.pendingCounts;
    return AdminListView(
      onRefresh: widget.scope.reload,
      children: [
        for (final section in sections) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
            child: Text(
              section.title(t).toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          PanelCard(
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                for (final item in section.items)
                  _OverviewLink(
                    item: item,
                    count: _countFor(item.path, counts),
                    onTap: () => context.push(
                      '/grupper/${Uri.encodeComponent(g.slug)}/admin/${item.path}',
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _OverviewLink extends StatelessWidget {
  const _OverviewLink({required this.item, this.count, required this.onTap});

  final AdminNavItem item;
  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = CGroupAdminMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    final n = count ?? 0;
    return Semantics(
      label: n > 0 ? '${item.label(t)}, ${t.waiting(n)}' : null,
      child: ListTile(
        leading: Icon(item.icon, color: scheme.primary),
        title: Text(item.label(t)),
        subtitle: Text(item.description(t)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (n > 0)
              Badge(
                label: Text(n > 99 ? '99+' : '$n'),
                backgroundColor: scheme.primary,
                textColor: scheme.onPrimary,
              ),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

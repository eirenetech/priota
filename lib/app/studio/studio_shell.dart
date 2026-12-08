// The studio shell of the glass and paper skins (Design/lib/shell.dart):
// a side menu with the brand, the four tabs, group shortcuts and events; a
// top bar with search (⌘K/Ctrl+K), the bell and the account menu; on phones
// a slim brand bar and the bottom tabs. Klassisk keeps HomeShell's own
// layout.

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/app/studio/studio_api.dart';
import 'package:priota/app/studio/studio_chrome.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/l10n/app/studio.dart';
import 'package:priota/l10n/theta/c_site_header.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/feed.dart';
import 'package:priota/theme/skin_widgets.dart';
import 'package:priota/ui/net_image.dart';

/// From this width the side menu shows labels and group shortcuts; between
/// [kRailBreakpoint] and this it is a rail of icons.
const double kStudioSidebarBreakpoint = 1080;

/// The tabs' shell in the glass and paper skins. [body] is the tabs'
/// navigators (kept by HomeShell under a GlobalKey), [currentIndex] the tab
/// shown and [onSelect] switches tabs.
class StudioShell extends StatefulWidget {
  const StudioShell({
    super.key,
    required this.body,
    required this.currentIndex,
    required this.onSelect,
  });

  final Widget body;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  State<StudioShell> createState() => _StudioShellState();
}

class _StudioShellState extends State<StudioShell> with WidgetsBindingObserver {
  StudioGroups? _groups;
  bool _groupsLoading = false;
  bool _groupsFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _groups != null) _loadGroups();
  }

  /// The group shortcuts, read when the full side menu first shows.
  Future<void> _loadGroups() async {
    if (_groupsLoading) return;
    _groupsLoading = true;
    try {
      final groups = await AppScope.api(context).fetchStudioGroups();
      if (!mounted) return;
      setState(() {
        _groups = groups;
        _groupsFailed = false;
      });
    } catch (_) {
      // The menu keeps "Alle mine grupper"; the shortcuts wait for a resume.
      if (mounted) setState(() => _groupsFailed = true);
    } finally {
      _groupsLoading = false;
    }
  }

  void _search() => context.push('/soeg');

  @override
  Widget build(BuildContext context) {
    final tabs = _studioTabs(context);

    // The tabs' own app bars leave search and the account to the shell; the
    // shell's bars carry the status bar's inset.
    final body = StudioChrome(
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: widget.body,
      ),
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _search,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): _search,
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            if (width < kRailBreakpoint) {
              return Scaffold(
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TopBar(
                      mobile: true,
                      onHome: () => widget.onSelect(0),
                      onSearch: _search,
                      notifications: tabs[3],
                      onNotifications: () => widget.onSelect(3),
                    ),
                    Expanded(child: body),
                  ],
                ),
                bottomNavigationBar: _BottomTabs(
                  tabs: tabs,
                  currentIndex: widget.currentIndex,
                  onSelect: widget.onSelect,
                ),
              );
            }
            final expanded = width >= kStudioSidebarBreakpoint;
            if (expanded && _groups == null && !_groupsFailed) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _loadGroups();
              });
            }
            return Scaffold(
              body: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SideMenu(
                    expanded: expanded,
                    tabs: tabs,
                    currentIndex: widget.currentIndex,
                    onSelect: widget.onSelect,
                    groups: _groups,
                    groupsLoading: _groups == null && !_groupsFailed,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _TopBar(
                          mobile: false,
                          onHome: () => widget.onSelect(0),
                          onSearch: _search,
                          notifications: tabs[3],
                          onNotifications: () => widget.onSelect(3),
                        ),
                        Expanded(child: body),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A tab of the shell.
class _Dest {
  const _Dest(
    this.label,
    this.icon,
    this.activeIcon, {
    this.count = 0,
    this.dot = false,
    this.unread,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int count;
  final bool dot;

  /// The label with the unread count, for screen readers.
  final String? unread;

  String get semanticLabel => count > 0 && unread != null ? unread! : label;
}

String _countText(int n) => n > 99 ? '99+' : '$n';

/// The bars and the side menu: glass without a rim, or plain paper; solid
/// in high contrast.
class _Chrome extends StatelessWidget {
  const _Chrome({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final p = skin.palette;
    if (context.skinSolid) return Material(color: p.rail, child: child);
    if (skin.isPaper) {
      return Material(
        color: skin.builtIn ? const Color(0xffffebc7) : p.rail,
        child: child,
      );
    }
    return GlassSurface(
      radius: 0,
      rim: false,
      tint: skin.builtIn
          ? const Color(0xb01a152c)
          : p.rail.withValues(alpha: .69),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

/// The brand, which goes to the feed.
class _BrandButton extends StatelessWidget {
  const _BrandButton({
    required this.onTap,
    this.wordmark = true,
    this.subtitle = false,
    this.size = 40,
  });

  final VoidCallback onTap;
  final bool wordmark;
  final bool subtitle;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: StudioAppMessages.of(context).brandHome,
    button: true,
    excludeSemantics: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
        child: PriotaBrand(wordmark: wordmark, subtitle: subtitle, size: size),
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.mobile,
    required this.onHome,
    required this.onSearch,
    required this.notifications,
    required this.onNotifications,
  });

  final bool mobile;
  final VoidCallback onHome;
  final VoidCallback onSearch;
  final _Dest notifications;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    final p = context.skinPalette;
    return _Chrome(
      child: SafeArea(
        bottom: false,
        child: Container(
          constraints: BoxConstraints(minHeight: mobile ? 58 : 70),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: p.line)),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: mobile ? 12 : 28,
            vertical: mobile ? 4 : 10,
          ),
          child: Row(
            children: [
              if (mobile) ...[
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _BrandButton(onTap: onHome, size: 34),
                  ),
                ),
                IconButton(
                  tooltip: CommonMessages.of(context).search,
                  onPressed: onSearch,
                  icon: const Icon(Icons.search),
                ),
              ] else ...[
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 380),
                      child: _SearchField(onTap: onSearch),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  tooltip: notifications.semanticLabel,
                  onPressed: onNotifications,
                  icon: _NavIcon(notifications, selected: false),
                ),
              ],
              const SizedBox(width: 6),
              AccountMenuButton(size: mobile ? 32 : 34),
            ],
          ),
        ),
      ),
    );
  }
}

/// The top bar's search: opens `/soeg`, with the keyboard shortcut.
class _SearchField extends StatelessWidget {
  const _SearchField({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final p = skin.palette;
    final s = StudioAppMessages.of(context);
    final platform = Theme.of(context).platform;
    final hint =
        platform == TargetPlatform.macOS || platform == TargetPlatform.iOS
        ? s.shortcutMac
        : s.shortcutOther;
    final muted = TextStyle(color: p.muted, fontSize: 13);
    Widget field = InkWell(
      borderRadius: BorderRadius.circular(skin.isPaper ? 4 : 11),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 9, 8, 9),
        child: Row(
          children: [
            Icon(Icons.search, size: 19, color: p.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                CSiteHeaderMessages.of(context).searchPlaceholder,
                style: muted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            ExcludeSemantics(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: p.line),
                  borderRadius: BorderRadius.circular(5),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                child: Text(hint, style: muted.copyWith(fontSize: 11)),
              ),
            ),
          ],
        ),
      ),
    );
    if (context.skinSolid) {
      field = DecoratedBox(
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(skin.isPaper ? 4 : 11),
          border: Border.all(color: p.ink, width: 1.4),
        ),
        child: Material(type: MaterialType.transparency, child: field),
      );
    }
    return Tooltip(
      message: s.searchShortcut(hint),
      child: Semantics(
        button: true,
        label: CommonMessages.of(context).search,
        child: SkinControlSurface(child: field),
      ),
    );
  }
}

/// The four tabs with their unread counts (side menu and bottom tabs).
List<_Dest> _studioTabs(BuildContext context) {
  final badges = AppScope.of(context).me?.badges;
  final header = CSiteHeaderMessages.of(context);
  final dms = badges?.unreadConversationCount ?? 0;
  final dmDot = badges?.hasUnseenDmActivity ?? false;
  final notes = badges?.unreadNotificationCount ?? 0;
  return [
    _Dest(
      FeedMessages.of(context).title,
      Icons.home_outlined,
      Icons.home_rounded,
    ),
    _Dest(header.groups, Icons.groups_outlined, Icons.groups_rounded),
    _Dest(
      header.messages,
      Icons.chat_bubble_outline,
      Icons.chat_bubble_rounded,
      count: dms,
      dot: dmDot,
      unread: header.messagesUnread(dms),
    ),
    _Dest(
      header.notifications,
      Icons.notifications_none,
      Icons.notifications_rounded,
      count: notes,
      unread: header.notificationsUnread(notes),
    ),
  ];
}

/// The group shortcuts, read once per client and shared by the shell and the
/// pages pushed over it.
final _studioGroupsCache = Expando<Future<StudioGroups>>();

/// A page pushed over the tabs (a post, a conversation, a group, settings…)
/// keeps the side menu in the glass and paper skins from [kRailBreakpoint],
/// as every page of the prototype does. Klassisk, narrow windows and the
/// signed-out pages get the page alone.
class StudioPageFrame extends StatefulWidget {
  const StudioPageFrame({super.key, required this.child});

  final Widget child;

  @override
  State<StudioPageFrame> createState() => _StudioPageFrameState();
}

class _StudioPageFrameState extends State<StudioPageFrame> {
  StudioGroups? _groups;
  bool _failed = false;
  bool _asked = false;

  void _load() {
    if (_asked) return;
    _asked = true;
    final api = AppScope.api(context);
    (_studioGroupsCache[api] ??= api.fetchStudioGroups()).then(
      (g) {
        if (mounted) setState(() => _groups = g);
      },
      onError: (Object _) {
        _studioGroupsCache[api] = null;
        if (mounted) setState(() => _failed = true);
      },
    );
  }

  static const _tabPaths = [
    '/feed',
    '/grupper',
    '/beskeder',
    '/notifikationer',
  ];

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context);
    if (context.skin.isClassic || auth.status != AuthStatus.loggedIn) {
      return widget.child;
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width < kRailBreakpoint) return widget.child;
        final expanded = width >= kStudioSidebarBreakpoint;
        if (expanded) _load();
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SideMenu(
              expanded: expanded,
              tabs: _studioTabs(context),
              currentIndex: -1,
              onSelect: (i) => context.go(_tabPaths[i]),
              groups: _groups,
              groupsLoading: _groups == null && !_failed,
            ),
            Expanded(child: widget.child),
          ],
        );
      },
    );
  }
}

class _SideMenu extends StatelessWidget {
  const _SideMenu({
    required this.expanded,
    required this.tabs,
    required this.currentIndex,
    required this.onSelect,
    required this.groups,
    required this.groupsLoading,
  });

  final bool expanded;
  final List<_Dest> tabs;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final StudioGroups? groups;
  final bool groupsLoading;

  @override
  Widget build(BuildContext context) {
    final p = context.skinPalette;
    final s = StudioAppMessages.of(context);
    final header = CSiteHeaderMessages.of(context);
    final side = expanded ? 13.0 : 8.0;
    final muted = TextStyle(color: p.muted, fontSize: 12);
    return SizedBox(
      width: expanded ? 240 : 76,
      child: _Chrome(
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(right: BorderSide(color: p.line)),
          ),
          child: SafeArea(
            right: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  constraints: const BoxConstraints(minHeight: 77),
                  padding: EdgeInsets.symmetric(
                    horizontal: expanded ? 17 : 6,
                    vertical: 6,
                  ),
                  alignment: expanded ? Alignment.centerLeft : Alignment.center,
                  child: _BrandButton(
                    onTap: () => onSelect(0),
                    wordmark: expanded,
                    subtitle: expanded,
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(side, 12, side, 12),
                    children: [
                      for (var i = 0; i < tabs.length; i++)
                        _SideLink(
                          tabs[i],
                          selected: i == currentIndex,
                          expanded: expanded,
                          onTap: () => onSelect(i),
                        ),
                      if (expanded) ...[
                        const Padding(
                          padding: EdgeInsets.fromLTRB(9, 15, 9, 7),
                          child: Divider(height: 1),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(9, 7, 9, 8),
                          child: Semantics(
                            header: true,
                            child: Text(
                              s.groupShortcuts,
                              style: muted.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        if (groupsLoading)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(9, 4, 9, 8),
                            child: Text(header.fetching, style: muted),
                          ),
                        for (final g in groups?.shortcuts ?? const <Group>[])
                          _GroupLink(g),
                        _AllGroupsLink(total: groups?.total),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: expanded ? 15 : 10),
                  child: const Divider(height: 1),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(side, 7, side, 12),
                  child: _SideLink(
                    _Dest(header.events, Icons.event_outlined, Icons.event),
                    selected: false,
                    expanded: expanded,
                    onTap: () => context.push('/begivenheder'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SideLink extends StatelessWidget {
  const _SideLink(
    this.dest, {
    required this.selected,
    required this.expanded,
    required this.onTap,
  });

  final _Dest dest;
  final bool selected;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final p = skin.palette;
    final color = selected ? p.accent : p.muted;
    final radius = BorderRadius.circular(skin.isPaper ? 6 : 10);
    final link = Semantics(
      label: dest.semanticLabel,
      button: true,
      selected: selected,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? p.tint : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected && skin.isPaper && !skin.builtIn
              ? BorderSide(color: p.line)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            constraints: const BoxConstraints(minHeight: 45),
            padding: EdgeInsets.symmetric(
              horizontal: expanded ? 12 : 4,
              vertical: 7,
            ),
            child: expanded
                ? Row(
                    children: [
                      Icon(
                        selected ? dest.activeIcon : dest.icon,
                        color: color,
                        size: 21,
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          dest.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: selected
                                ? (skin.isPaper ? p.accent : p.ink)
                                : p.muted,
                            fontSize: 14,
                            fontWeight: selected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      if (dest.count > 0)
                        Badge(
                          label: Text(_countText(dest.count)),
                          backgroundColor: selected ? p.accent : p.soft,
                          textColor: selected ? p.onAccent : p.ink,
                        )
                      else if (dest.dot)
                        Badge(backgroundColor: p.accent),
                    ],
                  )
                : Center(child: _NavIcon(dest, selected: selected)),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: expanded
          ? link
          : Tooltip(message: dest.semanticLabel, child: link),
    );
  }
}

/// A tab's icon with its unread count.
class _NavIcon extends StatelessWidget {
  const _NavIcon(this.dest, {required this.selected});

  final _Dest dest;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.skinPalette;
    return Badge(
      isLabelVisible: dest.count > 0 || dest.dot,
      label: dest.count > 0 ? Text(_countText(dest.count)) : null,
      child: Icon(
        selected ? dest.activeIcon : dest.icon,
        color: selected ? p.accent : p.muted,
        size: 22,
      ),
    );
  }
}

class _GroupLink extends StatelessWidget {
  const _GroupLink(this.group);

  final Group group;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final p = skin.palette;
    final name = group.name.trim();
    final picture = ClipRRect(
      borderRadius: BorderRadius.circular(skin.isPaper ? 4 : 8),
      child: SizedBox.square(
        dimension: 30,
        child: group.coverSquareUrl != null
            ? NetImage(group.coverSquareUrl, width: 30, height: 30)
            : ColoredBox(
                color: p.tint,
                child: Center(
                  child: Text(
                    name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                    style: TextStyle(
                      color: skin.isPaper ? p.ink : p.accent,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
      ),
    );
    return ListTile(
      dense: true,
      minTileHeight: 44,
      minLeadingWidth: 30,
      horizontalTitleGap: 9,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(skin.isPaper ? 6 : 10),
      ),
      leading: ExcludeSemantics(child: picture),
      title: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: p.ink,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      onTap: () => openGroup(context, group.slug),
    );
  }
}

class _AllGroupsLink extends StatelessWidget {
  const _AllGroupsLink({this.total});

  final int? total;

  @override
  Widget build(BuildContext context) {
    final p = context.skinPalette;
    return ListTile(
      dense: true,
      minTileHeight: 44,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      leading: Icon(Icons.groups_outlined, size: 20, color: p.accent),
      minLeadingWidth: 22,
      horizontalTitleGap: 8,
      title: Text(
        StudioAppMessages.of(context).allMyGroups,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: p.ink, fontSize: 13),
      ),
      trailing: total == null
          ? null
          : Text('$total', style: TextStyle(color: p.muted, fontSize: 11)),
      onTap: () => context.push('/grupper/mine'),
    );
  }
}

/// The phone's four tabs at the bottom, in the skin's colours (the theme's
/// navigation bar), under a line.
class _BottomTabs extends StatelessWidget {
  const _BottomTabs({
    required this.tabs,
    required this.currentIndex,
    required this.onSelect,
  });

  final List<_Dest> tabs;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    Widget badged(_Dest t, bool selected) => Badge(
      isLabelVisible: t.count > 0 || t.dot,
      label: t.count > 0 ? Text(_countText(t.count)) : null,
      child: Icon(selected ? t.activeIcon : t.icon),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.skinPalette.line)),
      ),
      child: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onSelect,
        destinations: [
          for (final t in tabs)
            NavigationDestination(
              icon: badged(t, false),
              selectedIcon: badged(t, true),
              label: t.label,
              tooltip: t.semanticLabel,
            ),
        ],
      ),
    );
  }
}

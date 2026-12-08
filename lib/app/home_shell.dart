import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/studio/studio_shell.dart';
import 'package:priota/l10n/theta/feed.dart';
import 'package:priota/l10n/theta/c_site_header.dart';
import 'package:priota/l10n/app/core.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/theme/skin.dart';

const _extendedRailBreakpoint = 1100.0;

/// The four tabs: a bottom bar on narrow screens, a side rail in wide
/// windows (desktop, tablets); in the glass and paper skins the studio shell
/// (lib/app/studio/studio_shell.dart) instead. Each tab keeps its state while another is
/// shown, and the unread badges come from `GET /me`, refreshed every minute,
/// on resume and on tab change. ⌘K / Ctrl+K opens search in every skin.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.shell, this.onTabSelected});

  /// The tabs' navigators, kept by go_router (lib/app/router.dart).
  final StatefulNavigationShell shell;
  final ValueChanged<int>? onTabSelected;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  Timer? _timer;
  final _tabsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _refreshBadges(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !AppScope.read(context).tokenNotSaved) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 8),
          content: Text(CoreAppMessages.of(context).tokenNotSaved),
        ),
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshBadges();
  }

  void _refreshBadges() {
    if (mounted) AppScope.read(context).refreshMe();
  }

  void _select(int i) {
    // Tapping the current tab again goes back to its root.
    widget.shell.goBranch(i, initialLocation: i == widget.shell.currentIndex);
    widget.onTabSelected?.call(i);
    _refreshBadges();
  }

  void _search() => context.push('/soeg');

  @override
  Widget build(BuildContext context) {
    // The GlobalKey moves the tabs (and their state) between the layouts
    // when the window is resized across a breakpoint or the skin changes.
    final body = KeyedSubtree(key: _tabsKey, child: widget.shell);

    // Glass and paper skins: the studio shell (side menu, top bar).
    if (!context.skin.isClassic) {
      return StudioShell(
        body: body,
        currentIndex: widget.shell.currentIndex,
        onSelect: _select,
      );
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _search,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): _search,
      },
      child: Focus(autofocus: true, child: _classic(body)),
    );
  }

  /// Klassisk's own layout: the bottom bar, or the rail in wide windows.
  Widget _classic(Widget body) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= kRailBreakpoint;
        if (!wide) {
          return Scaffold(
            body: body,
            bottomNavigationBar: NavigationBar(
              selectedIndex: widget.shell.currentIndex,
              onDestinationSelected: _select,
              destinations: [
                for (final t in _classicTabs(context))
                  NavigationDestination(
                    icon: t.icon,
                    selectedIcon: t.selected,
                    label: t.label,
                  ),
              ],
            ),
          );
        }
        return Scaffold(
          body: Row(
            children: [
              _ClassicTabRail(
                selectedIndex: widget.shell.currentIndex,
                onSelect: _select,
                extended: constraints.maxWidth >= _extendedRailBreakpoint,
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}

/// Keeps the main destinations available beside signed-in Classic pages.
class ClassicDetailFrame extends StatelessWidget {
  const ClassicDetailFrame({
    super.key,
    required this.onSelect,
    required this.child,
  });

  final ValueChanged<int> onSelect;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Row(
      children: [
        if (constraints.maxWidth >= kRailBreakpoint) ...[
          _ClassicTabRail(
            onSelect: onSelect,
            extended: constraints.maxWidth >= _extendedRailBreakpoint,
          ),
          const VerticalDivider(width: 1),
        ],
        Expanded(key: const ValueKey('detail'), child: child),
      ],
    ),
  );
}

class _ClassicTabRail extends StatelessWidget {
  const _ClassicTabRail({
    this.selectedIndex,
    required this.onSelect,
    required this.extended,
  });

  final int? selectedIndex;
  final ValueChanged<int> onSelect;
  final bool extended;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: NavigationRail(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelect,
      extended: extended,
      labelType: extended
          ? NavigationRailLabelType.none
          : NavigationRailLabelType.all,
      // Begivenheder is no tab, but as close at hand as in the studio
      // skins' side menu.
      trailing: _RailLink(
        icon: Icons.event_outlined,
        label: CSiteHeaderMessages.of(context).events,
        extended: extended,
        onTap: () => context.push('/begivenheder'),
      ),
      destinations: [
        for (final tab in _classicTabs(context))
          NavigationRailDestination(
            icon: tab.icon,
            selectedIcon: tab.selected,
            label: Text(tab.label),
          ),
      ],
    ),
  );
}

/// A link under the rail's tabs, drawn like one of them.
class _RailLink extends StatelessWidget {
  const _RailLink({
    required this.icon,
    required this.label,
    required this.extended,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    // The rail's own label style (Material 3: labelMedium, like its tabs).
    final text = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurface,
    );
    final Widget content;
    if (extended) {
      // The extended rail's width, so the icon and label line up with the
      // tabs' above.
      content = SizedBox(
        width: 256,
        height: 56,
        child: Row(
          children: [
            const SizedBox(width: 28),
            Icon(icon, color: color),
            const SizedBox(width: 28),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text,
              ),
            ),
          ],
        ),
      );
    } else {
      content = SizedBox(
        width: 80,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: text,
              ),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: extended ? 224 : 56,
            child: const Divider(height: 17),
          ),
          Semantics(
            button: true,
            label: label,
            excludeSemantics: true,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: content,
            ),
          ),
        ],
      ),
    );
  }
}

List<({String label, Widget icon, Widget selected})> _classicTabs(
  BuildContext context,
) {
  final badges = AppScope.of(context).me?.badges;
  final header = CSiteHeaderMessages.of(context);
  final dms = badges?.unreadConversationCount ?? 0;
  final dmDot = badges?.hasUnseenDmActivity ?? false;
  final notes = badges?.unreadNotificationCount ?? 0;

  Widget badged(IconData icon, int count, {bool dot = false}) => Badge(
    isLabelVisible: count > 0 || dot,
    label: count > 0 ? Text(count > 99 ? '99+' : '$count') : null,
    child: Icon(icon),
  );

  return [
    (
      label: FeedMessages.of(context).title,
      icon: const Icon(Icons.home_outlined),
      selected: const Icon(Icons.home),
    ),
    (
      label: header.groups,
      icon: const Icon(Icons.groups_outlined),
      selected: const Icon(Icons.groups),
    ),
    (
      label: header.messages,
      icon: badged(Icons.chat_bubble_outline, dms, dot: dmDot),
      selected: badged(Icons.chat_bubble, dms, dot: dmDot),
    ),
    (
      label: header.notifications,
      icon: badged(Icons.notifications_outlined, notes),
      selected: badged(Icons.notifications, notes),
    ),
  ];
}

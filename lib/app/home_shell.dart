import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';

/// The four tabs: a bottom bar on narrow screens, a side rail in wide
/// windows (desktop, tablets). Each tab keeps its state while another is
/// shown, and the unread badges come from `GET /me`, refreshed every minute,
/// on resume and on tab change.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.shell});

  /// The tabs' navigators, kept by go_router (lib/app/router.dart).
  final StatefulNavigationShell shell;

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
        const SnackBar(
          duration: Duration(seconds: 8),
          content: Text(
            'Dit login kunne ikke gemmes i systemets nøglering, '
            'så du skal logge ind igen næste gang.',
          ),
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
    _refreshBadges();
  }

  @override
  Widget build(BuildContext context) {
    final badges = AppScope.of(context).me?.badges;
    final dms = badges?.unreadConversationCount ?? 0;
    final dmDot = badges?.hasUnseenDmActivity ?? false;
    final notes = badges?.unreadNotificationCount ?? 0;

    Widget badged(IconData icon, int count, {bool dot = false}) => Badge(
      isLabelVisible: count > 0 || dot,
      label: count > 0 ? Text(count > 99 ? '99+' : '$count') : null,
      child: Icon(icon),
    );

    final tabs = [
      (
        label: 'Feed',
        icon: const Icon(Icons.home_outlined),
        selected: const Icon(Icons.home),
      ),
      (
        label: 'Grupper',
        icon: const Icon(Icons.groups_outlined),
        selected: const Icon(Icons.groups),
      ),
      (
        label: 'Beskeder',
        icon: badged(Icons.chat_bubble_outline, dms, dot: dmDot),
        selected: badged(Icons.chat_bubble, dms, dot: dmDot),
      ),
      (
        label: 'Notifikationer',
        icon: badged(Icons.notifications_outlined, notes),
        selected: badged(Icons.notifications, notes),
      ),
    ];

    // The GlobalKey moves the tabs (and their state) between the two
    // layouts when the window is resized across the breakpoint.
    final body = KeyedSubtree(key: _tabsKey, child: widget.shell);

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
                for (final t in tabs)
                  NavigationDestination(
                    icon: t.icon,
                    selectedIcon: t.selected,
                    label: t.label,
                  ),
              ],
            ),
          );
        }
        final extended = constraints.maxWidth >= 1100;
        return Scaffold(
          body: Row(
            children: [
              SafeArea(
                child: NavigationRail(
                  selectedIndex: widget.shell.currentIndex,
                  onDestinationSelected: _select,
                  extended: extended,
                  labelType: extended
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  destinations: [
                    for (final t in tabs)
                      NavigationRailDestination(
                        icon: t.icon,
                        selectedIcon: t.selected,
                        label: Text(t.label),
                      ),
                  ],
                ),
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

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Gives the first page of a nested navigator a way back to what lies
/// behind its shell.
///
/// Detail pages live in a [ShellRoute] over the tabs, so the first of them
/// is alone in its navigator: its [AppBar] sees nothing to pop and shows no
/// back arrow (Indstillinger → Udseende opened from the account menu, say).
/// This observer adds a [LocalHistoryEntry] to that page while the outer
/// navigator has something below the shell. The app bar then shows its back
/// arrow, and removing the entry (the arrow, Android's back, Esc) pops the
/// shell through the router.
class ShellBackObserver extends NavigatorObserver {
  final _entries = Expando<LocalHistoryEntry>();

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _later(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute != null) _later(newRoute);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) _later(previousRoute);
  }

  /// Once the navigator has settled: whether [route] is now first is only
  /// known when a replaced page has gone.
  void _later(Route<dynamic> route) =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _sync(route));

  void _sync(Route<dynamic> route) {
    if (route is! ModalRoute || !route.isActive || !route.isFirst) return;
    if (_entries[route] != null) return;
    final nav = route.navigator;
    if (nav == null || !nav.mounted) return;
    // The navigator holding the shell (`Navigator.maybeOf(nav.context)`
    // would be [nav] itself).
    final outer = nav.context.findAncestorStateOfType<NavigatorState>();
    if (outer == null || !outer.canPop()) return;
    late final LocalHistoryEntry entry;
    entry = LocalHistoryEntry(
      onRemove: () {
        if (_entries[route] != entry) return;
        _entries[route] = null;
        // After the nested navigator has finished its own pop.
        Future.microtask(() {
          if (!nav.mounted) return;
          final router = GoRouter.maybeOf(nav.context);
          if (router != null && router.canPop()) {
            router.pop();
          } else if (outer.mounted) {
            outer.maybePop();
          }
        });
      },
    );
    _entries[route] = entry;
    route.addLocalHistoryEntry(entry);
  }
}

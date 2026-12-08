import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/modules/module.dart';
import 'package:priota/modules/read_aloud/read_aloud_module.dart';

/// The modules Priota has, which of them are switched on (saved on this
/// device) and which work here; and the slots' contributions of the active
/// ones (switched on and available).
class ModuleRegistry extends ChangeNotifier {
  ModuleRegistry(List<PriotaModule> modules, {this._platform})
    : modules = List.unmodifiable(modules) {
    assert(
      modules.map((m) => m.id).toSet().length == modules.length,
      'Two modules share an id.',
    );
  }

  /// Priota's own modules.
  factory ModuleRegistry.standard() => ModuleRegistry([ReadAloudModule()]);

  static const prefsPrefix = 'priota_module_';

  final List<PriotaModule> modules;
  final TargetPlatform? _platform;

  /// The platform the app runs on (fixed in tests).
  TargetPlatform get platform => _platform ?? defaultTargetPlatform;

  final _enabled = <String, bool>{};
  final _available = <String, bool>{};
  Future<void>? _loading;
  bool _loaded = false;
  bool _disposed = false;

  /// Saved choices read and availability checked.
  bool get loaded => _loaded;

  /// Reads the saved choices and asks each module whether it works here.
  /// Safe to call more than once: later calls wait for the first.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final m in modules) {
        final saved = prefs.getBool('$prefsPrefix${m.id}');
        if (saved != null) _enabled[m.id] = saved;
      }
    } catch (_) {
      // Unreadable preferences: the defaults.
    }
    for (final m in modules) {
      var ok = false;
      if (supportsPlatform(m)) {
        try {
          ok = await m.checkAvailable();
        } catch (_) {
          ok = false;
        }
      }
      _available[m.id] = ok;
    }
    _loaded = true;
    if (!_disposed) notifyListeners();
  }

  PriotaModule? byId(String id) => modules.where((m) => m.id == id).firstOrNull;

  bool supportsPlatform(PriotaModule m) => m.platforms.contains(platform);

  /// Works on this device (false until [load] has checked).
  bool isAvailable(PriotaModule m) =>
      supportsPlatform(m) && (_available[m.id] ?? false);

  /// Switched on: the saved choice, else on unless experimental.
  bool isEnabled(PriotaModule m) => _enabled[m.id] ?? !m.experimental;

  bool isActive(PriotaModule m) => isEnabled(m) && isAvailable(m);

  Iterable<PriotaModule> get active => modules.where(isActive);

  Future<void> setEnabled(PriotaModule m, bool on) async {
    if (isEnabled(m) == on) return;
    _enabled[m.id] = on;
    if (!on) m.deactivate();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('$prefsPrefix${m.id}', on);
    } catch (_) {
      // On for this run; saved next time.
    }
  }

  // ---- slots ----

  List<ModuleAction> postActions(BuildContext context, PostCard post) => [
    for (final m in active) ...m.postActions(context, post),
  ];

  List<ModuleAction> commentActions(BuildContext context, Comment comment) => [
    for (final m in active) ...m.commentActions(context, comment),
  ];

  List<ModuleAction> composerTools(BuildContext context, ComposerHost host) => [
    for (final m in active) ...m.composerTools(context, host),
  ];

  @override
  void dispose() {
    _disposed = true;
    for (final m in modules) {
      m.deactivate();
    }
    super.dispose();
  }
}

/// Makes the [ModuleRegistry] available below the app root.
///
/// The static slot helpers return nothing without a scope, so a screen
/// shown without one (a test) simply has no module entries.
class ModuleScope extends InheritedNotifier<ModuleRegistry> {
  const ModuleScope({
    super.key,
    required ModuleRegistry registry,
    required super.child,
  }) : super(notifier: registry);

  static ModuleRegistry of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ModuleScope>()!.notifier!;

  static ModuleRegistry? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ModuleScope>()?.notifier;

  /// Without listening (in callbacks).
  static ModuleRegistry? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ModuleScope>()?.notifier;

  /// The modules' entries for a post's "…" menu.
  static List<ModuleAction> postActionsOf(
    BuildContext context,
    PostCard post,
  ) => read(context)?.postActions(context, post) ?? const [];

  /// The modules' entries for a comment's "…" menu.
  static List<ModuleAction> commentActionsOf(
    BuildContext context,
    Comment comment,
  ) => read(context)?.commentActions(context, comment) ?? const [];
}

/// The modules' buttons for a composer toolbar: icon buttons in a row, or
/// nothing when no active module has one. Rebuilds when modules change.
class ModuleComposerTools extends StatelessWidget {
  const ModuleComposerTools({super.key, required this.host});

  final ComposerHost host;

  @override
  Widget build(BuildContext context) {
    final tools =
        ModuleScope.maybeOf(context)?.composerTools(context, host) ?? const [];
    if (tools.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final t in tools)
          IconButton(
            tooltip: t.label,
            icon: Icon(t.icon),
            onPressed: () => t.onSelected(context),
          ),
      ],
    );
  }
}

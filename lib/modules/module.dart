// A Priota module: an optional feature a person switches on under
// Indstillinger → Moduler (docs/plan/moduler.md). A module adds to the app
// only through slots, the few places that ask the enabled modules for
// contributions:
//
//   postActions     entries in a post's "…" menu
//   commentActions  entries in a comment's "…" menu
//   composerTools   buttons in a text editor's toolbar (dictation, later)
//   settingsTile    the module's own settings, under its switch
//
// The registry (registry.dart) asks only modules that are switched on and
// work on this device.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/models.dart';

/// One contribution to a menu or a toolbar: a post or comment action, or a
/// composer button (whose [label] is its tooltip).
class ModuleAction {
  const ModuleAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.onSelected,
  });

  /// Unique across modules, `<module id>.<action>` (`read_aloud.speak`).
  final String id;
  final String label;
  final IconData icon;

  /// Runs once the menu has closed, with the context of whoever opened it.
  final FutureOr<void> Function(BuildContext context) onSelected;

  @override
  String toString() => 'ModuleAction($id)';
}

/// The text editor, as a composer tool sees it.
abstract interface class ComposerHost {
  /// The editor's text right now.
  String get text;

  /// Inserts [text] at the cursor (replacing a selection), or at the end
  /// when the editor has no cursor.
  void insertText(String text);
}

/// A [ComposerHost] over a plain [TextEditingController] (the composers'
/// `ComposerController` is one).
class TextEditingComposerHost implements ComposerHost {
  const TextEditingComposerHost(this.controller);

  final TextEditingController controller;

  @override
  String get text => controller.text;

  @override
  void insertText(String insert) {
    final value = controller.value;
    final t = value.text;
    final sel = value.selection;
    final start = sel.isValid ? sel.start.clamp(0, t.length) : t.length;
    final end = sel.isValid ? sel.end.clamp(start, t.length) : t.length;
    controller.value = TextEditingValue(
      text: t.replaceRange(start, end, insert),
      selection: TextSelection.collapsed(offset: start + insert.length),
    );
  }
}

/// An optional feature. Subclass it and add it to
/// `ModuleRegistry.standard()` (modules.dart).
abstract class PriotaModule {
  PriotaModule();

  /// Stable: the saved on/off choice is kept under it.
  String get id;

  String name(BuildContext context);
  String description(BuildContext context);
  IconData get icon;

  /// Experimental modules start switched off and carry a badge.
  bool get experimental => false;

  /// The platforms the module can work on at all.
  Set<TargetPlatform> get platforms;

  /// Whether it works on this machine (a program installed, a permission).
  /// Asked once by the registry, only on a platform in [platforms].
  Future<bool> checkAvailable() async => true;

  /// An extra line under the platform note on the settings page, e.g. what
  /// to install, or why it does not work on phones.
  String? availabilityNote(
    BuildContext context, {
    required TargetPlatform platform,
    required bool available,
  }) => null;

  // ---- slots ----

  List<ModuleAction> postActions(BuildContext context, PostCard post) =>
      const [];

  List<ModuleAction> commentActions(BuildContext context, Comment comment) =>
      const [];

  List<ModuleAction> composerTools(BuildContext context, ComposerHost host) =>
      const [];

  /// The module's own settings, shown under its switch while it is on.
  Widget? settingsTile(BuildContext context) => null;

  /// Switched off, or the app is closing: stop whatever runs.
  void deactivate() {}
}

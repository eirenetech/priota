import 'package:flutter/widgets.dart';

/// Put around the tabs by the studio shell (glass and paper skins), whose
/// top bar already carries search, the bell and the account menu: the tabs'
/// own [ProfileButton]s step aside so they are not shown twice.
///
/// Klassisk has no studio shell, so there every tab keeps its own buttons.
class StudioChrome extends InheritedWidget {
  const StudioChrome({super.key, required super.child});

  /// Whether [context] is inside the studio shell's tabs.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StudioChrome>() != null;

  @override
  bool updateShouldNotify(StudioChrome oldWidget) => false;
}

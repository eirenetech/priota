import 'package:priota/l10n/app/core.dart';

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// macOS, Linux or Windows: mouse and keyboard, resizable windows.
final bool isDesktop =
    !kIsWeb && (Platform.isMacOS || Platform.isLinux || Platform.isWindows);

/// The widest a column of posts or messages gets before it is centred.
const double kReadableWidth = 760;

/// From this window width the tabs move to a side rail.
const double kRailBreakpoint = 720;

/// Horizontal padding that centres a column of at most [kReadableWidth] in a
/// scroll view that still spans the whole window (so the wheel works anywhere
/// and the scrollbar sits at the edge).
EdgeInsets readablePadding(double width, {double vertical = 0}) {
  final side = width > kReadableWidth ? (width - kReadableWidth) / 2 : 0.0;
  return EdgeInsets.fromLTRB(side, vertical, side, vertical);
}

/// A refresh button for app bars on desktop, where pull-to-refresh needs a
/// touch screen. Empty on phones.
class DesktopRefreshButton extends StatelessWidget {
  const DesktopRefreshButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (!isDesktop) return const SizedBox.shrink();
    return IconButton(
      tooltip: CoreAppMessages.of(context).refresh,
      icon: const Icon(Icons.refresh),
      onPressed: onPressed,
    );
  }
}

/// On desktop, Enter in [child]'s text field calls [onSubmit] and
/// Shift+Enter inserts a line break. On phones the keyboard's return key
/// keeps inserting line breaks and the send button sends.
class SubmitOnEnter extends StatelessWidget {
  const SubmitOnEnter({super.key, required this.onSubmit, required this.child});

  final VoidCallback onSubmit;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!isDesktop) return child;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) {
        final isEnter =
            event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.numpadEnter;
        if (event is KeyDownEvent &&
            isEnter &&
            !HardwareKeyboard.instance.isShiftPressed) {
          onSubmit();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: child,
    );
  }
}

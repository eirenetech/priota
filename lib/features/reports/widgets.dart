import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/features/settings/panels.dart';
import 'package:priota/theme/skin_widgets.dart';
import 'package:priota/l10n/rich.dart';

/// A function message that returns a plain `String` today and a [RichMsg]
/// once the i18n agents port it (upstream returns JSX): shows either.
class MsgText extends StatelessWidget {
  const MsgText(this.message, {super.key, this.style});

  final Object? message;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final m = message;
    if (m is RichMsg) return RichMessageText(m, style: style);
    return Text('${m ?? ''}', style: style);
  }
}

/// A task page's frame: a title bar and a readable column (`TaskPage`
/// upstream).
class TaskPage extends StatelessWidget {
  const TaskPage({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: barTitle(context, Text(title))),
      body: LayoutBuilder(
        builder: (context, constraints) => ListView(
          padding: listPadding(context, constraints.maxWidth),
          children: [
            SkinPageHeading(title),
            // Studio skins: the task on a panel of its own.
            PanelGroup(padding: const EdgeInsets.all(20), child: child),
          ],
        ),
      ),
    );
  }
}

/// Leaves a task page: back where the reader came from, or to [fallback]
/// when the page was opened from its address alone.
void leaveTaskPage(BuildContext context, String fallback) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}

/// One choice among several, as radio rows with a legend (`fieldset`).
class ChoiceGroup<T> extends StatelessWidget {
  const ChoiceGroup({
    super.key,
    required this.legend,
    required this.value,
    required this.onChanged,
    required this.options,
  });

  final String legend;
  final T? value;
  final ValueChanged<T> onChanged;

  /// Each option: its value, label and optional hint.
  final List<(T, String, String?)> options;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(legend, style: Theme.of(context).textTheme.titleSmall),
        RadioGroup<T>(
          groupValue: value,
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
          child: Column(
            children: [
              for (final (v, label, hint) in options)
                RadioListTile<T>(
                  value: v,
                  contentPadding: EdgeInsets.zero,
                  title: Text(label),
                  subtitle: hint == null ? null : Text(hint),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A short line in the muted colour, or the error colour for [error].
class NoteText extends StatelessWidget {
  const NoteText(this.text, {super.key, this.error = false});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: error
            ? theme.colorScheme.error
            : theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:priota/features/posts/posts_api.dart';
import 'package:priota/features/posts/widgets/time_ago.dart';
import 'package:priota/l10n/theta/c_composer.dart';
import 'package:priota/l10n/theta/c_polls.dart';
import 'package:priota/l10n/theta/common.dart';

/// What is wrong with a poll, or null (Theta's `PollBuilder` rules).
String? pollIssue(
  CPollsMessages m, {
  required String question,
  required List<String> options,
  required String results,
  DateTime? closeAt,
  DateTime? now,
}) {
  final filled = options.map((o) => o.trim()).where((o) => o.isNotEmpty);
  if (question.trim().isEmpty || filled.length < 2) return '';
  if (filled.toSet().length != filled.length) return m.duplicateOptions;
  if (results == 'on_close' && closeAt == null) return m.issueCloseAtRequired;
  if (closeAt != null && !closeAt.isAfter(now ?? DateTime.now())) {
    return m.issueCloseAtPast;
  }
  return null;
}

/// Builds one poll: question, 2–20 options, multiple choice, anonymous,
/// who sees the results and when it closes. [onSave] gets the finished poll.
class PollBuilder extends StatefulWidget {
  const PollBuilder({super.key, required this.onSave, required this.onClose});

  final ValueChanged<PollInput> onSave;
  final VoidCallback onClose;

  @override
  State<PollBuilder> createState() => _PollBuilderState();
}

class _PollBuilderState extends State<PollBuilder> {
  final _question = TextEditingController();
  final _options = [TextEditingController(), TextEditingController()];
  bool _multiple = false;
  bool _anonymous = false;
  String _results = 'always';
  DateTime? _closeAt;
  bool _advanced = false;
  String? _issue;

  @override
  void dispose() {
    _question.dispose();
    for (final c in _options) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final m = CPollsMessages.of(context);
    final issue = pollIssue(
      m,
      question: _question.text,
      options: [for (final c in _options) c.text],
      results: _results,
      closeAt: _closeAt,
    );
    if (issue != null) {
      setState(() {
        _issue = issue.isEmpty ? null : issue;
        if (issue == m.issueCloseAtRequired || issue == m.issueCloseAtPast) {
          _advanced = true;
        }
      });
      return;
    }
    widget.onSave(
      PollInput(
        name: _question.text.trim(),
        options: [
          for (final c in _options)
            if (c.text.trim().isNotEmpty) c.text.trim(),
        ],
        multiple: _multiple,
        anonymous: _anonymous,
        results: _results,
        closeAt: _closeAt,
      ),
    );
  }

  Future<void> _pickClose() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 366)),
      initialDate: _closeAt ?? now.add(const Duration(days: 1)),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_closeAt ?? now),
    );
    if (time == null) return;
    setState(
      () => _closeAt = DateTime(
        day.year,
        day.month,
        day.day,
        time.hour,
        time.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = CPollsMessages.of(context);
    final common = CommonMessages.of(context);
    final theme = Theme.of(context);
    final results = {
      'always': m.resultsAlways,
      'on_vote': m.resultsOnVote,
      'on_close': m.resultsOnClose,
      'staff_only': m.resultsStaffOnly,
    };
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(m.createPoll, style: theme.textTheme.titleSmall),
                ),
                IconButton(
                  tooltip: m.closePoll,
                  icon: const Icon(Icons.close),
                  onPressed: widget.onClose,
                ),
              ],
            ),
            TextField(
              controller: _question,
              autofocus: true,
              decoration: InputDecoration(
                labelText: m.questionLabel,
                hintText: m.question,
              ),
            ),
            for (var i = 0; i < _options.length; i++)
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _options[i],
                      decoration: InputDecoration(labelText: m.option(i + 1)),
                    ),
                  ),
                  if (_options.length > 2)
                    IconButton(
                      tooltip: m.removeOption(i + 1),
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () =>
                          setState(() => _options.removeAt(i).dispose()),
                    ),
                ],
              ),
            if (_options.length < 20)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () =>
                      setState(() => _options.add(TextEditingController())),
                  icon: const Icon(Icons.add),
                  label: Text(m.addOption),
                ),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(m.multipleChoice),
              value: _multiple,
              onChanged: (v) => setState(() => _multiple = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(m.anonymous),
              value: _anonymous,
              onChanged: (v) => setState(() => _anonymous = v),
            ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              initiallyExpanded: _advanced,
              key: ValueKey('adv-$_advanced'),
              title: Text(m.advanced),
              subtitle: _closeAt == null
                  ? null
                  : Text(m.closesAt(fullDateTime(context, _closeAt!))),
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _results,
                  decoration: InputDecoration(labelText: m.whoSeesResults),
                  items: [
                    for (final e in results.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (v) => setState(() => _results = v ?? 'always'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _results == 'on_close'
                        ? m.closeThePoll
                        : '${m.closeThePoll} ${m.optionalSuffix}',
                  ),
                  subtitle: Text(
                    _closeAt == null
                        ? m.closeAtHint
                        : fullDateTime(context, _closeAt!),
                  ),
                  onTap: _pickClose,
                  trailing: _closeAt == null
                      ? const Icon(Icons.event)
                      : IconButton(
                          tooltip: common.remove,
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() => _closeAt = null),
                        ),
                ),
              ],
            ),
            if (_issue != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _issue!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(onPressed: _save, child: Text(m.addPoll)),
            ),
          ],
        ),
      ),
    );
  }
}

/// A saved poll in the composer, with ✕ to drop it.
class PollSummary extends StatelessWidget {
  const PollSummary({super.key, required this.poll, required this.onRemove});

  final PollInput poll;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = CComposerMessages.of(context);
    final common = CommonMessages.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.poll_outlined),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(poll.name, style: theme.textTheme.titleSmall),
                  for (final o in poll.options) Text('• $o'),
                  if (poll.multiple || poll.anonymous)
                    Text(
                      [
                        if (poll.multiple) c.multipleChoice,
                        if (poll.anonymous) c.anonymous,
                      ].join(' · '),
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: common.remove,
              icon: const Icon(Icons.close),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

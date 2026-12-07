import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/events/event_form_logic.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/l10n/theta/event_attendance_admin.dart';
import 'package:priota/l10n/theta/event_faq.dart';
import 'package:priota/l10n/theta/event_organizers.dart';
import 'package:priota/l10n/theta/groupless_events.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/l10n/l10n.dart';

/// One FAQ entry while it is being written.
class FaqDraft {
  FaqDraft({String question = '', String answer = ''})
    : question = TextEditingController(text: question),
      answer = TextEditingController(text: answer);

  final TextEditingController question;
  final TextEditingController answer;

  void dispose() {
    question.dispose();
    answer.dispose();
  }
}

List<FaqDraft> faqDrafts(List<EventFaqItem> faq) => [
  for (final f in faq) FaqDraft(question: f.question, answer: f.answer),
];

/// What a save sends: an entry left wholly blank is dropped.
List<Map<String, String>> faqBody(List<FaqDraft> drafts) => [
  for (final d in drafts)
    if (d.question.text.trim().isNotEmpty || d.answer.text.trim().isNotEmpty)
      {'question': d.question.text.trim(), 'answer': d.answer.text.trim()},
];

bool faqDiffers(List<Map<String, String>> a, List<EventFaqItem> b) =>
    a.length != b.length ||
    [
      for (var i = 0; i < a.length; i++)
        a[i]['question'] != b[i].question || a[i]['answer'] != b[i].answer,
    ].any((x) => x);

/// The FAQ part of the form (`EventFaqEditor`): add, remove and move.
class EventFaqEditor extends StatelessWidget {
  const EventFaqEditor({
    super.key,
    required this.drafts,
    required this.onChanged,
  });

  final List<FaqDraft> drafts;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final t = EventFaqMessages.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.editorHeading, style: theme.textTheme.titleSmall),
        Text(t.intro, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        for (var i = 0; i < drafts.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      TextField(
                        controller: drafts[i].question,
                        onChanged: (_) => onChanged(),
                        decoration: InputDecoration(
                          labelText: t.questionOf(i + 1),
                          hintText: t.questionPlaceholder,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: drafts[i].answer,
                        onChanged: (_) => onChanged(),
                        minLines: 2,
                        maxLines: 6,
                        decoration: InputDecoration(
                          labelText: t.answerOf(i + 1),
                          hintText: t.answerPlaceholder,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                      tooltip: t.moveUp(i + 1),
                      icon: const Icon(Icons.arrow_upward, size: 18),
                      onPressed: i == 0
                          ? null
                          : () {
                              final d = drafts.removeAt(i);
                              drafts.insert(i - 1, d);
                              onChanged();
                            },
                    ),
                    IconButton(
                      tooltip: t.moveDown(i + 1),
                      icon: const Icon(Icons.arrow_downward, size: 18),
                      onPressed: i == drafts.length - 1
                          ? null
                          : () {
                              final d = drafts.removeAt(i);
                              drafts.insert(i + 1, d);
                              onChanged();
                            },
                    ),
                    IconButton(
                      tooltip: t.remove(i + 1),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      onPressed: () {
                        drafts.removeAt(i).dispose();
                        onChanged();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () {
              drafts.add(FaqDraft());
              onChanged();
            },
            child: Text(t.add),
          ),
        ),
      ],
    );
  }
}

/// "Redaktører" (`EventEditorsField`): the co-editors, each removable at
/// once, and a member search to add one. Saved per change, not with the form.
class EventEditorsField extends StatefulWidget {
  const EventEditorsField({
    super.key,
    required this.event,
    required this.myGroups,
  });

  final ThetaEvent event;
  final List<Group> myGroups;

  @override
  State<EventEditorsField> createState() => _EventEditorsFieldState();
}

class _EventEditorsFieldState extends State<EventEditorsField> {
  late List<UserSummary> _editors = [...widget.event.editors];
  final _term = TextEditingController();
  Timer? _debounce;
  int? _groupId;
  List<UserSummary> _found = const [];
  List<UserSummary>? _candidates;
  bool _busy = false;
  String? _error;

  ThetaEvent get e => widget.event;

  int? get _searchGroup =>
      _groupId ??
      e.groups
          .where(
            (g) => widget.myGroups.any(
              (m) => m.id == g.id && m.membershipStatus == 'active',
            ),
          )
          .map((g) => g.id)
          .firstOrNull ??
      e.discussionGroupId ??
      e.groups.firstOrNull?.id;

  @override
  void dispose() {
    _debounce?.cancel();
    _term.dispose();
    super.dispose();
  }

  void _onTerm(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () => _search(q));
  }

  Future<void> _search(String q) async {
    final api = AppScope.api(context);
    final taken = {e.createdBy?.id, ..._editors.map((u) => u.id)};
    List<UserSummary> found;
    try {
      if (e.groupless) {
        _candidates ??= await api.eventMentionCandidates(e.id);
        final needle = q.trim().toLowerCase();
        found = _candidates!
            .where(
              (u) =>
                  needle.isEmpty ||
                  (u.name ?? '').toLowerCase().contains(needle),
            )
            .toList();
      } else {
        final g = _searchGroup;
        if (g == null || q.trim().isEmpty) {
          found = const [];
        } else {
          found = await api.searchGroupMembers(q.trim(), g);
        }
      }
    } catch (_) {
      found = const [];
    }
    if (!mounted || _term.text != q) return;
    setState(() => _found = found.where((u) => !taken.contains(u.id)).toList());
  }

  Future<void> _set(UserSummary u, {required bool editor}) async {
    final t = EventOrganizersMessages.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AppScope.api(context).setEventEditor(e.id, u.id, editor: editor);
      if (!mounted) return;
      setState(() {
        _busy = false;
        if (editor) {
          _editors = [..._editors, u];
          _term.clear();
          _found = const [];
        } else {
          _editors = _editors.where((x) => x.id != u.id).toList();
        }
      });
    } on ApiException catch (err) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = err.message.isNotEmpty ? err.message : t.editorFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = EventOrganizersMessages.of(context);
    final tg = GrouplessEventsMessages.of(context);
    final theme = Theme.of(context);
    final searchLabel = e.groupless ? tg.findAttendee : t.searchMembers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.editors, style: theme.textTheme.titleSmall),
        Text(t.editorsHelp, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        if (_editors.isEmpty)
          Text(t.noEditors, style: theme.textTheme.bodySmall)
        else
          for (final u in _editors)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: UserAvatar(avatar: u.avatar, name: u.name, size: 28),
              title: Text(u.displayName),
              trailing: TextButton(
                onPressed: _busy ? null : () => _set(u, editor: false),
                child: Semantics(
                  label: t.removeEditor(u.name ?? ''),
                  excludeSemantics: true,
                  child: Text(t.remove),
                ),
              ),
            ),
        if (e.groups.length > 1) ...[
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            isExpanded: true,
            initialValue: _searchGroup,
            decoration: InputDecoration(
              labelText: t.searchIn,
              border: const OutlineInputBorder(),
            ),
            items: [
              for (final g in e.groups)
                DropdownMenuItem(value: g.id, child: Text(g.name)),
            ],
            onChanged: (v) => setState(() => _groupId = v),
          ),
        ],
        const SizedBox(height: 8),
        TextField(
          controller: _term,
          onChanged: _onTerm,
          decoration: InputDecoration(
            labelText: searchLabel,
            prefixIcon: const Icon(Icons.person_search),
            border: const OutlineInputBorder(),
          ),
        ),
        for (final u in _found)
          ListTile(
            dense: true,
            leading: UserAvatar(avatar: u.avatar, name: u.name, size: 28),
            title: Text(u.displayName),
            onTap: _busy ? null : () => _set(u, editor: true),
            trailing: Tooltip(
              message: t.addEditor(u.name ?? ''),
              child: const Icon(Icons.add),
            ),
          ),
        if (_error != null)
          Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
      ],
    );
  }
}

/// The invitation list of an event that already is invite-only
/// (`EventInviteListManager`): who has answered, and the list to edit and
/// save on its own.
class EventInviteListManager extends StatefulWidget {
  const EventInviteListManager({super.key, required this.eventId});

  final int eventId;

  @override
  State<EventInviteListManager> createState() => _EventInviteListManagerState();
}

class _EventInviteListManagerState extends State<EventInviteListManager> {
  InviteeList? _list;
  bool _failed = false;
  final _text = TextEditingController();
  bool _saving = false;
  String? _notice;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final l = await AppScope.api(context).eventInvitees(widget.eventId);
      if (!mounted) return;
      setState(() {
        _list = l;
        _text.text = l.invitees.map((i) => i.email).join('\n');
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _save() async {
    final t = EventAttendanceAdminMessages.of(context);
    final parsed = parseInviteEmails(_text.text);
    final problem = inviteListProblem(parsed);
    if (problem != null) {
      setState(
        () => _error = problem == 'invalid'
            ? t.fixInvalid
            : t.tooMany(_n(context, maxInvitees)),
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _notice = null;
    });
    try {
      final r = await AppScope.api(context)
          .replaceInvitees(widget.eventId, parsed.valid);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _list = r;
        _notice = t.savedList(r.added, r.removed, r.autoApproved);
      });
    } on ApiException catch (err) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = err.message.isNotEmpty ? err.message : t.listFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = EventAttendanceAdminMessages.of(context);
    final theme = Theme.of(context);
    final l = _list;
    if (_failed) return Text(t.listUnreadable);
    if (l == null) return Text(t.loadingList);
    final saved = l.invitees.map((i) => i.email).toSet();
    final parsed = parseInviteEmails(_text.text);
    final added = parsed.valid.where((e) => !saved.contains(e)).length;
    final removed = saved.where((e) => !parsed.valid.contains(e)).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.statusHeading, style: theme.textTheme.titleSmall),
        Text(t.attendingOf(_n(context, l.attending), _n(context, l.total))),
        Text(
          t.restCounts(_n(context, l.declined), _n(context, l.notResponded)),
        ),
        const SizedBox(height: 8),
        if (l.invitees.isEmpty)
          Text(t.noInvitees, style: theme.textTheme.bodySmall)
        else
          for (final i in l.invitees.take(50))
            Text(
              '${i.email} · ${switch (i.status) {
                'attending' => t.statusAttending,
                'declined' => t.statusDeclined,
                _ => t.statusNotResponded,
              }}',
              style: theme.textTheme.bodySmall,
            ),
        if (l.invitees.length > 50)
          Text(t.showMoreInvitees(_n(context, l.invitees.length - 50))),
        const SizedBox(height: 12),
        InviteListInput(controller: _text, onChanged: () => setState(() {})),
        const SizedBox(height: 6),
        Text(
          added == 0 && removed == 0 ? t.noChanges : t.diff(added, removed),
          semanticsLabel: t.diffLabel,
          style: theme.textTheme.bodySmall,
        ),
        if (_notice != null) Text(_notice!),
        if (_error != null)
          Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: _saving || (added == 0 && removed == 0) ? null : _save,
            child: Text(_saving ? t.savingList : t.saveList),
          ),
        ),
      ],
    );
  }
}

/// The pasted addresses with a live count of valid, invalid and repeated.
class InviteListInput extends StatelessWidget {
  const InviteListInput({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final t = EventAttendanceAdminMessages.of(context);
    final theme = Theme.of(context);
    final parsed = parseInviteEmails(controller.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          onChanged: (_) => onChanged(),
          minLines: 3,
          maxLines: 10,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            labelText: t.inviteListLabel,
            helperText: t.inviteListHelp,
            helperMaxLines: 3,
            border: const OutlineInputBorder(),
          ),
        ),
        if (controller.text.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              t.preview(
                parsed.valid.length,
                parsed.invalid.fold<int>(0, (n, l) => n + l.$2.length),
                parsed.duplicates.length,
              ),
              style: theme.textTheme.bodySmall,
            ),
          ),
        if (parsed.invalid.isNotEmpty) ...[
          Text(
            t.invalidEntries,
            style: TextStyle(color: theme.colorScheme.error),
          ),
          for (final (line, entries) in parsed.invalid)
            Text(
              '${t.lineN(line)}: ${entries.join(', ')}',
              style: TextStyle(color: theme.colorScheme.error),
            ),
        ],
        if (parsed.duplicates.isNotEmpty) ...[
          Text(t.duplicatesHeading, style: theme.textTheme.bodySmall),
          for (final (email, _, first) in parsed.duplicates)
            Text(
              '$email ${t.alsoOnLine(first)}',
              style: theme.textTheme.bodySmall,
            ),
        ],
      ],
    );
  }
}

/// Upstream passes these counts already formatted (`toLocaleString`).
String _n(BuildContext context, num n) =>
    NumberFormat.decimalPattern(appLocaleOf(context).intlTag).format(n);

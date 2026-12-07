import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/messages/messages_api.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/features/messages/participants.dart';
import 'package:priota/l10n/theta/c_search.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/l10n/theta/dms_compose.dart';
import 'package:priota/ui/net_image.dart';

/// "Til:" (`ParticipantPicker` upstream): the people picked as chips, a
/// field that searches the people the viewer may write to
/// (`GET /users?messageableBy=me`), and the matches under it.
class ParticipantPicker extends StatefulWidget {
  const ParticipantPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.excludeIds = const [],
    this.maxOthers = kMaxOthers,
    this.autofocus = false,
    this.inGroup,
    this.self,
  });

  final List<UserSummary> value;
  final ValueChanged<List<UserSummary>> onChanged;
  final List<int> excludeIds;
  final int maxOthers;
  final bool autofocus;

  /// A group's slug: only its members.
  final String? inGroup;

  /// The viewer, offered as a note to self while nobody else is picked.
  final UserSummary? self;

  @override
  State<ParticipantPicker> createState() => _ParticipantPickerState();
}

class _ParticipantPickerState extends State<ParticipantPicker> {
  final _term = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;
  List<UserSearchResult> _results = const [];
  bool _truncated = false;
  bool _searching = false;
  String? _failed;
  bool _limitHit = false;
  int _generation = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _term.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onTerm(String v) {
    _debounce?.cancel();
    final term = v.trim();
    if (term.isEmpty) {
      setState(() {
        _results = const [];
        _failed = null;
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    _debounce = Timer(const Duration(milliseconds: 250), () => _search(term));
  }

  Future<void> _search(String term) async {
    final gen = ++_generation;
    try {
      final page = await AppScope.api(context).searchRecipients(
        term,
        inGroup: widget.inGroup,
        includeSelf: widget.self != null,
      );
      if (!mounted || gen != _generation) return;
      setState(() {
        _results = page.items;
        _truncated = page.hasMore;
        _searching = false;
        _failed = null;
      });
    } on ApiException catch (e) {
      if (!mounted || gen != _generation) return;
      setState(() {
        _searching = false;
        _failed = e.isNetwork
            ? 'offline'
            : e.isUnauthenticated
            ? 'signedOut'
            : e.status == 403
            ? 'noAccess'
            : 'theta';
      });
    }
  }

  String _label(UserSummary u, DmsMessages t) =>
      widget.self != null && u.id == widget.self!.id
      ? yourselfLabel(u, t)
      : personName(u, t);

  void _add(UserSummary user) {
    if (widget.value.length >= widget.maxOthers) {
      setState(() => _limitHit = true);
      return;
    }
    setState(() {
      _limitHit = false;
      _results = const [];
    });
    _term.clear();
    widget.onChanged([
      ...widget.value.where((v) => v.id != widget.self?.id),
      user,
    ]);
    _focus.requestFocus();
  }

  void _remove(int id) {
    setState(() => _limitHit = false);
    widget.onChanged(widget.value.where((v) => v.id != id).toList());
  }

  @override
  Widget build(BuildContext context) {
    final t = DmsComposeMessages.of(context);
    final td = DmsMessages.of(context);
    final ts = CSearchMessages.of(context);
    final theme = Theme.of(context);
    final excluded = {...widget.excludeIds, ...widget.value.map((v) => v.id)};
    final visible = _results
        .where(
          (r) =>
              !excluded.contains(r.user.id) &&
              (r.user.id != widget.self?.id || widget.value.isEmpty),
        )
        .toList();
    final hasTerm = _term.text.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        InputDecorator(
          decoration: InputDecoration(
            labelText: t.to,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final u in widget.value)
                InputChip(
                  avatar: UserAvatar(
                    avatar: u.avatar,
                    name: personName(u, td),
                    size: 24,
                  ),
                  label: Text(_label(u, td)),
                  deleteButtonTooltipMessage: t.removePerson(_label(u, td)),
                  onDeleted: () => _remove(u.id),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 160, maxWidth: 400),
                child: IntrinsicWidth(
                  child: TextField(
                    controller: _term,
                    focusNode: _focus,
                    autofocus: widget.autofocus,
                    onChanged: _onTerm,
                    onSubmitted: (_) {
                      if (visible.isNotEmpty) _add(visible.first.user);
                    },
                    decoration: InputDecoration(
                      hintText: widget.value.isEmpty ? t.searchPlaceholder : '',
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_limitHit)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              t.tooMany,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        if (hasTerm)
          Card(
            margin: const EdgeInsets.only(top: 4),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView(
                shrinkWrap: true,
                children: [
                  if (_searching && visible.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_failed != null)
                    ListTile(title: Text(t.searchFailed(_failed!)))
                  else if (visible.isEmpty)
                    ListTile(title: Text(t.noneFound))
                  else
                    for (final r in visible)
                      ListTile(
                        dense: true,
                        leading: UserAvatar(
                          avatar: r.user.avatar,
                          name: personName(r.user, td),
                          size: 32,
                        ),
                        title: Text(_label(r.user, td)),
                        subtitle: r.sharedGroupTotal > 0
                            ? Text(
                                '${ts.sharedGroups(r.sharedGroupTotal)} · '
                                '${r.sharedGroupNames.join(', ')}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              )
                            : null,
                        onTap: () => _add(r.user),
                      ),
                  if (_truncated && !_searching)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(t.typeMore, style: theme.textTheme.bodySmall),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

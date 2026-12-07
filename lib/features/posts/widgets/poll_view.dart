import 'package:material_ui/material_ui.dart';

import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/format.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/posts_api.dart';
import 'package:priota/features/posts/widgets/time_ago.dart';
import 'package:priota/l10n/theta/c_polls.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';

/// A poll with voting (Theta's `PollDisplay`): single choice votes on tap,
/// multiple choice builds a selection and sends it with "Stem".
class PollView extends StatefulWidget {
  const PollView({super.key, required this.postId, required this.poll});

  final int postId;
  final PollData poll;

  @override
  State<PollView> createState() => _PollViewState();
}

class _PollViewState extends State<PollView> {
  late PollData _poll = widget.poll;
  List<String>? _draft;
  bool _pending = false;

  @override
  void didUpdateWidget(PollView old) {
    super.didUpdateWidget(old);
    if (!_pending && old.poll != widget.poll) _poll = widget.poll;
  }

  bool get _interactive => !_poll.isClosed && !_pending && _poll.canVote;

  Future<void> _send(Future<PollData> Function() call) async {
    setState(() => _pending = true);
    try {
      final p = await call();
      if (!mounted) return;
      setState(() {
        _poll = p;
        _draft = null;
      });
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  void _tap(PollOptionData o) {
    if (!_interactive) return;
    final api = AppScope.api(context);
    if (!_poll.isMultiple) {
      _send(() => api.votePoll(widget.postId, _poll.id, [o.digest]));
      return;
    }
    // Voted: "Skift svar" reopens the selection first.
    if (_draft == null && _poll.voted) return;
    final draft = [...?_draft];
    if (draft.contains(o.digest)) {
      draft.remove(o.digest);
    } else {
      if (_poll.max != null && draft.length >= _poll.max!) return;
      draft.add(o.digest);
    }
    setState(() => _draft = draft);
  }

  String? _withheldLine(CPollsMessages m) {
    if (_poll.voterCount != null) return null;
    return switch (_poll.results) {
      'on_close' =>
        _poll.closeAt != null
            ? m.resultsShownOnCloseAt(fullDateTime(context, _poll.closeAt!))
            : m.resultsShownOnClose,
      'staff_only' => m.resultsStaffOnlyLine,
      'on_vote' => m.resultsShownOnVote,
      _ => m.resultsHidden,
    };
  }

  @override
  Widget build(BuildContext context) {
    final m = CPollsMessages.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = _poll;
    final answered = p.isClosed || (p.voted && _draft == null);
    final showResults = answered && p.voterCount != null;
    final selection = _draft ?? p.myVotes;
    final withheld = _withheldLine(m);

    final footer = <String>[
      withheld ?? m.votes(p.voterCount ?? 0),
      if (p.isMultiple) m.chooseSeveral,
      if (p.votersVisible) m.votersVisible,
      if (_pending) m.updating,
      if (p.isClosed)
        m.pollClosed
      else if (p.closeAt != null &&
          !(p.results == 'on_close' && withheld != null))
        m.closesOn(fullDateTime(context, p.closeAt!)),
    ];

    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Semantics(
          label: p.isMultiple ? m.chooseSeveral : m.chooseOne,
          container: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(p.name, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              for (final o in p.options)
                _option(o, selection.contains(o.digest), showResults, m),
              const SizedBox(height: 6),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  if (p.isMultiple && _draft != null && _interactive)
                    FilledButton(
                      onPressed: _draft!.length < (p.min ?? 1)
                          ? null
                          : () => _send(
                              () =>
                                  AppScope.api(context)
                                      .votePoll(widget.postId, p.id, _draft!),
                            ),
                      child: Text(m.vote),
                    ),
                  if (p.isMultiple && p.voted && _draft == null && _interactive)
                    TextButton(
                      onPressed: () => setState(() => _draft = [...p.myVotes]),
                      child: Text(m.changeAnswer),
                    ),
                  if (p.voted && _draft == null && _interactive)
                    TextButton(
                      onPressed: () => _send(
                        () =>
                            AppScope.api(context)
                                .removePollVote(widget.postId, p.id),
                      ),
                      child: Text(m.removeVote),
                    ),
                ],
              ),
              Text(
                footer.join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _option(
    PollOptionData o,
    bool selected,
    bool showResults,
    CPollsMessages m,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final total = _poll.voterCount ?? 0;
    final pct = showResults && total > 0
        ? ((o.voteCount ?? 0) / total * 100).round()
        : null;
    final multiple = _poll.isMultiple;
    final control = Padding(
      padding: const EdgeInsets.all(6),
      child: Icon(
        multiple
            ? (selected ? Icons.check_box : Icons.check_box_outline_blank)
            : (selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked),
        size: 20,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: _interactive ? () => _tap(o) : null,
        child: Stack(
          children: [
            if (pct != null)
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: pct / 100,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                children: [
                  if (!showResults) control,
                  Expanded(child: Text(stripHtml(o.html))),
                  if (showResults && selected)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.check,
                        size: 16,
                        semanticLabel: m.yourVote,
                      ),
                    ),
                  if (showResults && _poll.votersVisible)
                    for (final u in o.voters.take(6))
                      Padding(
                        padding: const EdgeInsets.only(right: 2),
                        child: UserAvatar(
                          avatar: u.avatar,
                          name: u.name,
                          size: 20,
                        ),
                      ),
                  if (showResults &&
                      _poll.votersVisible &&
                      (o.voteCount ?? 0) > 6)
                    Text('+${(o.voteCount ?? 0) - 6} '),
                  if (pct != null) Text('$pct %'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

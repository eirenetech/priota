import 'package:material_ui/material_ui.dart';

import 'package:priota/app/links.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/format.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/c_hidden.dart';
import 'package:priota/l10n/theta/c_moderation.dart';
import 'package:priota/l10n/theta/c_wordlist.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/groups_admin.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';

/// `/grupper/:slug/admin/moderering` (upstream `ModerationBody`): the
/// moderation mode, the viewer's own flag notifications, the queue of
/// reported posts and comments, and the group's word list. `?fane=` picks
/// the queue's tab, as on the web.
class ModerationScreen extends StatelessWidget {
  const ModerationScreen({super.key, required this.slug, this.tab});

  final String slug;
  final String? tab;

  @override
  Widget build(BuildContext context) => AdminGroupPage(
    slug: slug,
    title: (c) => GroupsAdminMessages.of(c).moderationHeading,
    allowed: AdminGroupPage.moderates,
    builder: (context, scope) => _ModerationBody(scope: scope, tab: tab),
  );
}

class _ModerationBody extends StatelessWidget {
  const _ModerationBody({required this.scope, this.tab});
  final AdminGroupScope scope;
  final String? tab;

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdminMessages.of(context);
    return AdminListView(
      onRefresh: scope.reload,
      children: [
        ModerationModeCard(scope: scope),
        NotifyOnFlagsCard(scope: scope),
        AdminCard(
          children: [ModerationQueue(scope: scope, initialTab: tab)],
        ),
        AdminCard(
          title: t.wordlist,
          children: [WordlistManager(groupRef: scope.slug)],
        ),
      ],
    );
  }
}

class ModerationModeCard extends StatefulWidget {
  const ModerationModeCard({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<ModerationModeCard> createState() => _ModerationModeCardState();
}

class _ModerationModeCardState extends State<ModerationModeCard> {
  String? _saving;
  bool _failed = false;

  Future<void> _choose(String mode) async {
    final t = GroupsAdminMessages.of(context);
    final label = mode == 'flag_mode' ? t.flagMode : t.approvalMode;
    final help = mode == 'flag_mode' ? t.flagModeHelp : t.approvalModeHelp;
    final ok = await showConfirmDialog(
      context,
      title: t.switchToTitle(label),
      body: help,
      confirmLabel: t.switchTo,
    );
    if (!ok || !mounted) return;
    final api = AppScope.api(context);
    setState(() {
      _saving = mode;
      _failed = false;
    });
    try {
      final g = await api.updateGroup(widget.scope.slug, {
        'moderationMode': mode,
      });
      widget.scope.replace(g);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdminMessages.of(context);
    final g = widget.scope.group;
    final mode = _saving ?? g.moderationMode;
    final labels = {'flag_mode': t.flagMode, 'approval_mode': t.approvalMode};
    final helps = {
      'flag_mode': t.flagModeHelp,
      'approval_mode': t.approvalModeHelp,
    };
    return AdminCard(
      title: t.moderationMode,
      children: [
        if (g.can['administer'] ?? false)
          ChoiceRow<String>(
            options: [for (final e in labels.entries) (e.key, e.value)],
            value: mode,
            onChanged: _saving != null
                ? null
                : (m) {
                    if (m != mode) _choose(m);
                  },
          )
        else
          Text(labels[mode] ?? mode),
        const SizedBox(height: 8),
        for (final e in labels.entries)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${e.value}: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: helps[e.key]),
                ],
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        if (_failed) AlertText(t.moderationModeFailed),
      ],
    );
  }
}

/// The viewer's own "notify me of new reports", on their membership row. An
/// inherited admin has no row: the switch is replaced by a line saying so.
class NotifyOnFlagsCard extends StatefulWidget {
  const NotifyOnFlagsCard({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<NotifyOnFlagsCard> createState() => _NotifyOnFlagsCardState();
}

class _NotifyOnFlagsCardState extends State<NotifyOnFlagsCard> {
  bool? _notify;
  bool _hasRow = false;
  bool _loading = true;
  bool _saving = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final me = widget.scope.me;
    if (me == null || !widget.scope.group.hasViewerMembership) {
      setState(() => _loading = false);
      return;
    }
    try {
      final m = await AppScope.api(context)
          .getMembership(widget.scope.slug, me.id);
      if (!mounted) return;
      setState(() {
        _hasRow = true;
        _notify = m.notifyOnFlags;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      // `notFound`: no row of their own. Any other failure: keep the
      // switch, as upstream does, and default to on.
      setState(() {
        _hasRow = e.code != 'notFound' && e.status != 404;
        _loading = false;
      });
    }
  }

  Future<void> _flip() async {
    final next = !(_notify ?? true);
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      final m = await AppScope.api(context)
          .setNotifyOnFlags(widget.scope.slug, next);
      if (mounted) setState(() => _notify = m.notifyOnFlags);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdminMessages.of(context);
    return AdminCard(
      children: [
        if (_hasRow || _loading)
          SwitchRow(
            label: t.notifyOnFlags,
            help: t.notifyOnFlagsHelp,
            value: _notify ?? true,
            onChanged: _saving || _loading ? null : (_) => _flip(),
          )
        else
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.notifyOnFlags),
            subtitle: Text(t.notifyOnFlagsNoMembership),
          ),
        if (_failed) AlertText(t.settingSaveFailed),
      ],
    );
  }
}

const _flagTabs = [
  'pending',
  'dismissed',
  'post_hidden',
  'post_deleted',
  'all',
];

String _statusLabel(CModerationMessages t, String status) => switch (status) {
  'pending' => t.statusPending,
  'dismissed' => t.statusKept,
  'post_hidden' => t.statusHidden,
  'post_deleted' => t.statusDeleted,
  'all' => t.all,
  _ => status,
};

/// The reported posts and comments, by status, with a verdict on each.
class ModerationQueue extends StatefulWidget {
  const ModerationQueue({super.key, required this.scope, this.initialTab});
  final AdminGroupScope scope;
  final String? initialTab;

  @override
  State<ModerationQueue> createState() => _ModerationQueueState();
}

class _ModerationQueueState extends State<ModerationQueue> {
  late String _status = _flagTabs.contains(widget.initialTab)
      ? widget.initialTab!
      : 'pending';
  late PagedItems<Flag> _list = _listFor(_status);
  List<GroupRule> _rules = const [];
  bool _busy = false;
  bool _conflict = false;
  String? _error;

  PagedItems<Flag> _listFor(String status) => PagedItems(
    (cursor) =>
        AppScope.api(context)
            .groupFlags(widget.scope.slug, status, cursor: cursor),
  );

  @override
  void initState() {
    super.initState();
    _refresh();
    AppScope.api(context)
        .groupRules(widget.scope.slug)
        .then((r) {
          if (mounted) setState(() => _rules = r);
        })
        .catchError((_) {});
  }

  Future<void> _refresh() async {
    setState(() {});
    await _list.refresh();
    if (mounted) setState(() {});
  }

  void _choose(String status) {
    setState(() {
      _status = status;
      _list = _listFor(status);
    });
    _refresh();
  }

  Future<void> _verdict(
    Flag flag,
    String verdict,
    String? note,
    int? ruleId,
  ) async {
    final t = CModerationMessages.of(context);
    final tc = CommonMessages.of(context);
    if (verdict == 'delete-post') {
      final ok = await showConfirmDialog(
        context,
        title: t.deletePostTitle,
        body: t.deletePostBody,
        confirmLabel: tc.delete,
        destructive: true,
      );
      if (!ok || !mounted) return;
    }
    final api = AppScope.api(context);
    setState(() {
      _busy = true;
      _conflict = false;
      _error = null;
    });
    try {
      await api.flagVerdict(flag.id, verdict, note: note, ruleId: ruleId);
      if (!mounted) return;
      await _refresh();
      await widget.scope.reload();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.code == 'conflict') {
          _conflict = true;
        } else {
          _error = e.message;
        }
      });
    } catch (_) {
      if (mounted) setState(() => _error = t.actionFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CModerationMessages.of(context);
    final tc = CommonMessages.of(context);
    final flags = _list.items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceRow<String>(
          options: [for (final s in _flagTabs) (s, _statusLabel(t, s))],
          value: _status,
          onChanged: _choose,
        ),
        if (_conflict)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(t.alreadyHandled),
          ),
        if (_error != null) AlertText(_error!),
        const SizedBox(height: 8),
        if (!_list.loaded && _list.error == null)
          const LoadingView()
        else if (!_list.loaded)
          Column(
            children: [
              Text(t.queueLoadFailed),
              TextButton(onPressed: _refresh, child: Text(tc.tryAgain)),
            ],
          )
        else if (flags.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              _status == 'pending' ? t.nothingPending : t.noResults,
              textAlign: TextAlign.center,
            ),
          )
        else
          for (final f in flags)
            FlagCard(
              key: ValueKey(f.id),
              flag: f,
              rules: _rules,
              busy: _busy,
              onVerdict: (verdict, note, ruleId) =>
                  _verdict(f, verdict, note, ruleId),
            ),
        if (_list.hasMore)
          ShowMoreButton(
            label: tc.showMore,
            loadingLabel: t.loadingMore,
            loading: _list.loading,
            onPressed: () async {
              setState(() {});
              await _list.more();
              if (mounted) setState(() {});
            },
          ),
      ],
    );
  }
}

/// What a flag points at, read from `content` and `reportedCopy`
/// (upstream `describeContent`).
class _Described {
  _Described({
    required this.showAuthor,
    this.author,
    this.title,
    required this.body,
    this.isHidden = false,
    this.isComment = false,
    this.removed = false,
    required this.label,
    this.contextHref,
    this.copyNote,
    this.attachmentCount = 0,
  });

  final bool showAuthor;
  final UserSummary? author;
  final String? title;
  final String body;
  final bool isHidden;
  final bool isComment;
  final bool removed;
  final String label;
  final String? contextHref;
  final String? copyNote;
  final int attachmentCount;
}

_Described? _describe(Flag flag, CModerationMessages t) {
  final content = flag.content;
  final copy = flag.reportedCopy;
  String copyNote(bool isComment) {
    final because = copy?['because'];
    final what = because == 'deleted'
        ? t.copyDeleted(isComment)
        : because == 'edited'
        ? t.copyEdited(isComment)
        : t.copyUnavailable;
    return '$what ${t.copyTextOnly}';
  }

  if (content == null) {
    if (copy == null) return null;
    return _Described(
      showAuthor: false,
      title: copy['title'] as String?,
      body: stripHtml(copy['bodyHtml'] as String? ?? ''),
      removed: true,
      label: t.reportedContent,
      copyNote: copyNote(false),
    );
  }
  final state = content['state'];
  final container = content['container'] is Json
      ? content['container'] as Json
      : const <String, dynamic>{};
  final inEvent = container['type'] == 'event';
  Json part(String k) =>
      content[k] is Json ? content[k] as Json : const <String, dynamic>{};
  UserSummary? authorOf(Json j) =>
      j['author'] is Json ? UserSummary.fromJson(j['author'] as Json) : null;
  String slugOf(Json j) {
    final g = j['group'];
    return g is Json ? '${g['slug'] ?? g['id']}' : '';
  }

  late _Described base;
  if (state == 'post') {
    final p = part('post');
    base = _Described(
      showAuthor: true,
      author: authorOf(p),
      title: p['title'] as String?,
      body: stripHtml(p['bodyHtml'] as String? ?? ''),
      isHidden: p['isHidden'] == true,
      label: t.post,
      attachmentCount: (p['attachments'] as List?)?.length ?? 0,
      contextHref: inEvent
          ? '/begivenheder/${container['eventId']}/opslag/${p['id']}'
          : '/grupper/${slugOf(p)}/opslag/${p['id']}',
    );
  } else if (state == 'comment') {
    final c = part('comment');
    base = _Described(
      showAuthor: true,
      author: authorOf(c),
      body: stripHtml(c['bodyHtml'] as String? ?? ''),
      isHidden: c['isHidden'] == true,
      isComment: true,
      label: t.comment,
      attachmentCount: (c['attachments'] as List?)?.length ?? 0,
      contextHref: inEvent
          ? '/begivenheder/${container['eventId']}/opslag/${c['rootPostId']}#kommentar-${c['id']}'
          : '/grupper/${slugOf(c)}/opslag/${c['rootPostId']}#kommentar-${c['id']}',
    );
  } else {
    final r = part('removed');
    final isComment = r['isComment'] == true;
    base = _Described(
      showAuthor: true,
      author: authorOf(r),
      title: r['title'] as String?,
      body: stripHtml(r['bodyHtml'] as String? ?? ''),
      isHidden: true,
      isComment: isComment,
      removed: true,
      label: isComment ? t.deletedComment : t.deletedPost,
    );
  }
  if (copy == null) return base;
  return _Described(
    showAuthor: base.showAuthor,
    author: base.author,
    title: copy['title'] as String?,
    body: stripHtml(copy['bodyHtml'] as String? ?? ''),
    isHidden: base.isHidden,
    isComment: base.isComment,
    removed: base.removed,
    label: base.label,
    contextHref: base.contextHref,
    copyNote: copyNote(base.isComment),
  );
}

class FlagCard extends StatefulWidget {
  const FlagCard({
    super.key,
    required this.flag,
    required this.rules,
    required this.busy,
    required this.onVerdict,
  });

  final Flag flag;
  final List<GroupRule> rules;
  final bool busy;
  final void Function(String verdict, String? note, int? ruleId) onVerdict;

  @override
  State<FlagCard> createState() => _FlagCardState();
}

class _FlagCardState extends State<FlagCard> {
  bool _showNote = false;
  final _note = TextEditingController();
  late int? _ruleId = widget.flag.reportedRule?.id;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = CModerationMessages.of(context);
    final tc = CommonMessages.of(context);
    final theme = Theme.of(context);
    final flag = widget.flag;
    final content = _describe(flag, t);
    final citedRuleId = widget.rules.any((r) => r.id == _ruleId)
        ? _ruleId
        : null;
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    String? verdictName(String verb) => content?.showAuthor == true
        ? t.verdictOn(
            verb,
            content!.isComment,
            content.author?.name ?? t.anonymous,
          )
        : null;
    final reporter = flag.isAutomatic
        ? t.automatic
        : flag.reportedBy == null
        ? t.reportedByDeletedUser
        : t.reportedBy(flag.reportedBy!.name ?? t.anonymous);
    final tone = switch (flag.status) {
      'dismissed' => BadgeTone.success,
      'post_hidden' => BadgeTone.warning,
      'post_deleted' => BadgeTone.destructive,
      _ => BadgeTone.primary,
    };
    final canHideOrDelete =
        (flag.can['hidePost'] ?? false) || (flag.can['deletePost'] ?? false);
    final canAny = (flag.can['dismiss'] ?? false) || canHideOrDelete;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AdminBadge(_statusLabel(t, flag.status), tone: tone),
                Text(reporter, style: theme.textTheme.bodySmall),
                if (flag.reportedRule != null)
                  Text(
                    t.ruleRef(
                      flag.reportedRule!.position,
                      flag.reportedRule!.title,
                    ),
                    style: small,
                  ),
                if (flag.reason != null)
                  Text(flag.reason!, style: theme.textTheme.bodySmall),
                Text(timeAgo(context, flag.createdAt), style: small),
              ],
            ),
            if (content != null) ...[
              const SizedBox(height: 8),
              if (content.showAuthor)
                Row(
                  children: [
                    UserAvatar(
                      avatar: content.author?.avatar,
                      name: content.author?.name ?? t.anonymous,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        content.author?.name ?? t.anonymous,
                        style: theme.textTheme.labelLarge,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(content.label, style: small),
                    if (content.isHidden && !content.removed) ...[
                      const SizedBox(width: 8),
                      AdminBadge(CHiddenMessages.of(context).hidden),
                    ],
                  ],
                )
              else
                Text(content.label, style: small),
              if (content.copyNote != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(content.copyNote!, style: small),
                ),
              if (content.title != null && content.title!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    content.title!,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              if (content.body.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(content.body),
                )
              else if (content.removed && content.copyNote == null)
                Text(t.removedGone, style: small),
              if (content.contextHref != null)
                TextButton.icon(
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: Text(t.showInContext),
                  onPressed: () => openHref(context, content.contextHref!),
                ),
            ],
            if (flag.reviewedBy != null && flag.reviewedAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(
                  children: [
                    MsgText(
                      t.reviewedBy(
                        _statusLabel(t, flag.status),
                        RichSpan.bold(flag.reviewedBy!.name ?? t.aModerator),
                      ),
                      style: small,
                    ),
                    if (flag.rule != null)
                      Text(
                        ' ${t.ruleRef(flag.rule!.position, flag.rule!.title)}',
                        style: small,
                      ),
                    if (flag.reviewNote != null)
                      Text(' — ${flag.reviewNote}', style: small),
                  ],
                ),
              ),
            if (canAny) ...[
              const SizedBox(height: 8),
              if (canHideOrDelete && widget.rules.isNotEmpty)
                DropdownButtonFormField<int?>(
                  initialValue: citedRuleId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: t.citeRuleOnHideOrDelete,
                    isDense: true,
                  ),
                  items: [
                    DropdownMenuItem<int?>(
                      value: null,
                      child: Text(t.citeRuleOptional),
                    ),
                    for (final r in widget.rules)
                      DropdownMenuItem<int?>(
                        value: r.id,
                        child: Text(
                          '${r.position}. ${r.title}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _ruleId = v),
                ),
              if (_showNote)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextField(
                    controller: _note,
                    decoration: InputDecoration(
                      labelText: t.noteLabel,
                      hintText: t.noteOptional,
                      isDense: true,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (flag.can['dismiss'] ?? false)
                    Semantics(
                      label: verdictName(t.keep),
                      child: FilledButton.tonal(
                        onPressed: widget.busy
                            ? null
                            : () =>
                                  widget.onVerdict('dismiss', _note.text, null),
                        child: Text(t.keep),
                      ),
                    ),
                  if (flag.can['hidePost'] ?? false)
                    Semantics(
                      label: verdictName(tc.hide_),
                      child: OutlinedButton(
                        onPressed: widget.busy
                            ? null
                            : () => widget.onVerdict(
                                'hide-post',
                                _note.text,
                                citedRuleId,
                              ),
                        child: Text(tc.hide_),
                      ),
                    ),
                  if (flag.can['deletePost'] ?? false)
                    Semantics(
                      label: verdictName(tc.delete),
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: theme.colorScheme.error,
                          foregroundColor: theme.colorScheme.onError,
                        ),
                        onPressed: widget.busy
                            ? null
                            : () => widget.onVerdict(
                                'delete-post',
                                _note.text,
                                citedRuleId,
                              ),
                        child: Text(tc.delete),
                      ),
                    ),
                  if (!_showNote)
                    TextButton(
                      onPressed: () => setState(() => _showNote = true),
                      child: Text(t.addNote),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The group's banned words (upstream `WordlistManager`).
class WordlistManager extends StatefulWidget {
  const WordlistManager({super.key, required this.groupRef});
  final String groupRef;

  @override
  State<WordlistManager> createState() => _WordlistManagerState();
}

class _WordlistManagerState extends State<WordlistManager> {
  late final PagedItems<BannedWord> _words = PagedItems(
    (cursor) =>
        AppScope.api(context).bannedWords(widget.groupRef, cursor: cursor),
  );
  final _input = TextEditingController();
  bool _adding = false;
  bool _removing = false;
  String? _addError;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await _words.refresh();
    if (mounted) setState(() {});
  }

  Future<void> _add() async {
    final t = CWordlistMessages.of(context);
    final word = _input.text.trim();
    if (word.isEmpty || _adding) return;
    setState(() {
      _adding = true;
      _addError = null;
    });
    try {
      await AppScope.api(context).addBannedWord(widget.groupRef, word);
      _input.clear();
      await _refresh();
    } on ApiException catch (e) {
      if (mounted) {
        setState(
          () =>
              _addError = e.code == 'conflict' ? t.alreadyListed : t.addFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _remove(BannedWord w) async {
    setState(() => _removing = true);
    try {
      await AppScope.api(context).removeBannedWord(widget.groupRef, w.id);
      await _refresh();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _removing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CWordlistMessages.of(context);
    final tc = CommonMessages.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.intro, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _input,
                decoration: InputDecoration(
                  labelText: t.addWordLabel,
                  hintText: t.addWordPlaceholder,
                  isDense: true,
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _add(),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _adding || _input.text.trim().isEmpty ? null : _add,
              child: Text(tc.add),
            ),
          ],
        ),
        if (_addError != null) AlertText(_addError!),
        const SizedBox(height: 12),
        if (!_words.loaded && _words.error == null)
          const LoadingView()
        else if (_words.items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(t.empty, textAlign: TextAlign.center),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final w in _words.items)
                InputChip(
                  label: Text(w.word),
                  onDeleted: _removing || !(w.can['delete'] ?? false)
                      ? null
                      : () => _remove(w),
                  deleteButtonTooltipMessage: t.removeWord(w.word),
                ),
            ],
          ),
        if (_words.hasMore)
          ShowMoreButton(
            label: tc.showMore,
            loadingLabel: t.loadingDots,
            loading: _words.loading,
            onPressed: () async {
              setState(() {});
              await _words.more();
              if (mounted) setState(() {});
            },
          ),
      ],
    );
  }
}

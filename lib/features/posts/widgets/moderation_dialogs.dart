import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/posts_api.dart';
import 'package:priota/l10n/theta/c_flag.dart';
import 'package:priota/l10n/theta/c_moderation.dart';
import 'package:priota/l10n/theta/c_post.dart';
import 'package:priota/l10n/theta/c_report.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/group_documents.dart';
import 'package:priota/l10n/theta/illegal_report.dart';
import 'package:priota/l10n/theta/lib.dart';

/// Whether a dialog is about a post or a comment (upstream's `kind`).
enum ContentKind { post, comment }

/// Report routes already used this session, per user, post and route, so
/// "Anmeld" turns into "Anmeldt ✓" (Theta remembers it the same way).
final _reported = <String>{};

String _reportKey(BuildContext context, int id, String route) =>
    '${AppScope.read(context).me?.id}:$id:$route';

bool reportedAll(
  BuildContext context,
  int id, {
  required bool canFlag,
  required bool canReportIllegal,
}) {
  final rules =
      canFlag && !_reported.contains(_reportKey(context, id, 'rules'));
  final illegal =
      canReportIllegal &&
      !_reported.contains(_reportKey(context, id, 'illegal'));
  return (canFlag || canReportIllegal) && !rules && !illegal;
}

/// Delete or hide a post or comment (Theta's `RemoveContentDialog`). A
/// moderator removing someone else's content ([moderating]) may cite one of
/// the group's rules. [remove] does the request; its errors show in the
/// dialog. Returns true when it went through.
Future<bool> showRemoveContentDialog(
  BuildContext context, {
  required ContentKind kind,
  required bool delete,
  required bool moderating,
  required String groupRef,
  required Future<void> Function(int? ruleId) remove,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => _RemoveDialog(
      kind: kind,
      delete: delete,
      moderating: moderating,
      groupRef: groupRef,
      remove: remove,
    ),
  );
  return ok ?? false;
}

class _RemoveDialog extends StatefulWidget {
  const _RemoveDialog({
    required this.kind,
    required this.delete,
    required this.moderating,
    required this.groupRef,
    required this.remove,
  });

  final ContentKind kind;
  final bool delete;
  final bool moderating;
  final String groupRef;
  final Future<void> Function(int? ruleId) remove;

  @override
  State<_RemoveDialog> createState() => _RemoveDialogState();
}

class _RemoveDialogState extends State<_RemoveDialog> {
  Future<List<GroupRule>>? _rules;
  int? _ruleId;
  bool _pending = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.moderating && _rules == null) {
      _rules = AppScope.api(context).groupRules(widget.groupRef);
    }
  }

  Future<void> _confirm() async {
    final lib = LibMessages.of(context);
    final what = widget.kind.name;
    setState(() {
      _pending = true;
      _error = null;
    });
    try {
      await widget.remove(_ruleId);
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _pending = false;
        _error = e.status == 422 && e.message.isNotEmpty
            ? e.message
            : (widget.delete ? lib.deleteFailed(what) : lib.hideFailed(what));
        if (e.status == 422) {
          _ruleId = null;
          _rules = AppScope.api(context).groupRules(widget.groupRef);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = CModerationMessages.of(context);
    final common = CommonMessages.of(context);
    final post = widget.kind == ContentKind.post;
    final title = widget.delete
        ? (post ? m.deletePostTitle : m.deleteCommentTitle)
        : (post ? m.hidePostTitle : m.hideCommentTitle);
    final body = widget.delete
        ? (post ? m.deletePostBody : m.deleteCommentBody)
        : (post ? m.hidePostBody : m.hideCommentBody);
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(body),
            if (widget.moderating)
              FutureBuilder<List<GroupRule>>(
                future: _rules,
                builder: (context, snap) {
                  final loading = snap.connectionState != ConnectionState.done;
                  final rules = snap.data ?? const <GroupRule>[];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      Text(
                        loading || rules.isNotEmpty
                            ? '${m.authorIsNotified} ${m.youCanCiteRule}'
                            : m.authorIsNotified,
                      ),
                      if (loading)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(m.loadingRules),
                        )
                      else if (rules.isNotEmpty)
                        RuleSelect(
                          rules: rules,
                          value: _ruleId,
                          hint: m.citeARuleOptional,
                          label: m.whichRuleBroken,
                          onChanged: (v) => setState(() => _ruleId = v),
                        ),
                    ],
                  );
                },
              ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: scheme.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _pending ? null : () => Navigator.pop(context, false),
          child: Text(common.cancel),
        ),
        FilledButton(
          style: widget.delete
              ? FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                )
              : null,
          onPressed: _pending ? null : _confirm,
          child: Text(
            _pending
                ? (widget.delete ? m.deleting : m.hiding)
                : (widget.delete ? common.delete : common.hide_),
          ),
        ),
      ],
    );
  }
}

/// Theta's `FlagRuleSelect`: "{position}. {title}", optional.
class RuleSelect extends StatelessWidget {
  const RuleSelect({
    super.key,
    required this.rules,
    required this.value,
    required this.hint,
    required this.label,
    required this.onChanged,
  });

  final List<GroupRule> rules;
  final int? value;
  final String hint;
  final String label;
  final ValueChanged<int?>? onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: DropdownButtonFormField<int?>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      hint: Text(hint),
      items: [
        DropdownMenuItem<int?>(value: null, child: Text(hint)),
        for (final r in rules)
          DropdownMenuItem<int?>(
            value: r.id,
            child: Text(
              '${r.position}. ${r.title}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
    ),
  );
}

const illegalCategories = [
  'threats',
  'hate_speech',
  'child_sexual_material',
  'intimate_images',
  'fraud',
  'other',
];

/// "Anmeld" (Theta's `ContentReport`): to the group's moderators by a rule
/// (`POST /posts/{id}/flags`) or to Theta as illegal content
/// (`POST /posts/{id}/reports`). Returns true when a report was sent.
Future<bool> showContentReportDialog(
  BuildContext context, {
  required int id,
  required ContentKind kind,
  required bool canFlag,
  required bool canReportIllegal,
  required String groupRef,
}) async {
  final rules =
      canFlag && !_reported.contains(_reportKey(context, id, 'rules'));
  final illegal =
      canReportIllegal &&
      !_reported.contains(_reportKey(context, id, 'illegal'));
  if (!rules && !illegal) return false;
  final sent = await showDialog<String>(
    context: context,
    builder: (_) => _ReportDialog(
      id: id,
      kind: kind,
      rulesOpen: rules,
      illegalOpen: illegal,
      groupRef: groupRef,
    ),
  );
  if (sent != null && context.mounted) {
    _reported.add(_reportKey(context, id, sent));
  }
  return sent != null;
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog({
    required this.id,
    required this.kind,
    required this.rulesOpen,
    required this.illegalOpen,
    required this.groupRef,
  });

  final int id;
  final ContentKind kind;
  final bool rulesOpen;
  final bool illegalOpen;
  final String groupRef;

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  late String? _route = widget.rulesOpen && widget.illegalOpen
      ? null
      : (widget.rulesOpen ? 'rules' : 'illegal');
  Future<List<GroupRule>>? _rules;
  int? _ruleId;
  String? _category;
  final _text = TextEditingController();
  bool _pending = false;
  String? _error;
  bool _receipt = false;

  // One key per report, so a retry after a timeout is not a second report.
  final _key = const Uuid().v4();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.rulesOpen) {
      _rules ??= AppScope.api(context).groupRules(widget.groupRef);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _ready => switch (_route) {
    'rules' => true,
    'illegal' =>
      _category != null &&
          (_category != 'other' || _text.text.trim().isNotEmpty),
    _ => false,
  };

  Future<void> _send() async {
    final api = AppScope.api(context);
    final lib = LibMessages.of(context);
    final ir = IllegalReportMessages.of(context);
    setState(() {
      _pending = true;
      _error = null;
    });
    try {
      if (_route == 'rules') {
        await api.flagPost(
          widget.id,
          reason: _text.text,
          ruleId: _ruleId,
          idempotencyKey: _key,
        );
        if (mounted) Navigator.pop(context, 'rules');
      } else {
        await api.reportIllegal(
          widget.id,
          category: _category!,
          text: _text.text,
          idempotencyKey: _key,
        );
        if (mounted) {
          setState(() {
            _receipt = true;
            _pending = false;
          });
        }
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _pending = false;
        if (_route == 'illegal' && e.status == 409) {
          _error = ir.already;
        } else if (_route == 'illegal') {
          _error = e.message.isNotEmpty ? e.message : ir.failed;
        } else {
          _error = e.message.isNotEmpty ? e.message : lib.reportFailed;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final rep = CReportMessages.of(context);
    final ir = IllegalReportMessages.of(context);
    final cp = CPostMessages.of(context);
    final common = CommonMessages.of(context);
    final title = widget.kind == ContentKind.post
        ? rep.reportPost
        : rep.reportComment;
    if (_receipt) {
      return AlertDialog(
        title: Text(ir.thanks),
        content: Text(ir.receipt),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context, 'illegal'),
            child: Text(common.close),
          ),
        ],
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.rulesOpen && widget.illegalOpen) ...[
                Text(ir.routeLegend),
                _choice(
                  'rules',
                  _route,
                  ir.routeRules,
                  ir.routeRulesHint,
                  (v) => setState(() => _route = v),
                ),
                _choice(
                  'illegal',
                  _route,
                  ir.routeIllegal,
                  ir.routeIllegalHint,
                  (v) => setState(() => _route = v),
                ),
                const Divider(),
              ] else if (!widget.rulesOpen)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(ir.onlyIllegal),
                ),
              if (_route == 'rules') ..._rulesFields(cp),
              if (_route == 'illegal') ..._illegalFields(ir),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: TextStyle(color: scheme.error)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _pending ? null : () => Navigator.pop(context),
          child: Text(common.cancel),
        ),
        FilledButton(
          onPressed: _pending || !_ready ? null : _send,
          child: Text(_pending ? cp.sending : cp.sendReport),
        ),
      ],
    );
  }

  Widget _choice(
    String value,
    String? group,
    String label,
    String hint,
    ValueChanged<String> onPick,
  ) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(
      group == value
          ? Icons.radio_button_checked
          : Icons.radio_button_unchecked,
    ),
    title: Text(label),
    subtitle: Text(hint),
    onTap: () => onPick(value),
  );

  List<Widget> _rulesFields(CPostMessages cp) {
    final flag = CFlagMessages.of(context);
    return [
      FutureBuilder<List<GroupRule>>(
        future: _rules,
        builder: (context, snap) {
          final rules = snap.data ?? const <GroupRule>[];
          if (snap.connectionState == ConnectionState.done && rules.isEmpty) {
            return const SizedBox.shrink();
          }
          return RuleSelect(
            rules: rules,
            value: _ruleId,
            hint: flag.placeholder,
            label: flag.ariaLabel,
            onChanged: snap.connectionState == ConnectionState.done
                ? (v) => setState(() => _ruleId = v)
                : null,
          );
        },
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _text,
        minLines: 2,
        maxLines: 5,
        decoration: InputDecoration(
          labelText: cp.whatIsTheProblem,
          hintText: cp.optionalReason,
        ),
      ),
    ];
  }

  List<Widget> _illegalFields(IllegalReportMessages ir) => [
    Text(ir.categoryLegend),
    for (final c in illegalCategories)
      _choice(c, _category, ir.category(c), '', (v) {
        setState(() => _category = v);
      }),
    const SizedBox(height: 8),
    TextField(
      controller: _text,
      minLines: 2,
      maxLines: 5,
      maxLength: 1000,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: _category == 'other' ? ir.moreRequired : ir.more,
      ),
    ),
  ];
}

/// "Tilføj til dokumenter" (Theta's `AddToDocuments`): pick a file (when
/// there are several), then a folder; picking the folder files it.
Future<void> showAddToDocumentsDialog(
  BuildContext context, {
  required String groupRef,
  required String groupSlug,
  required List<PostAttachment> files,
}) => showDialog<void>(
  context: context,
  builder: (_) =>
      _AddToDocuments(groupRef: groupRef, groupSlug: groupSlug, files: files),
);

class _AddToDocuments extends StatefulWidget {
  const _AddToDocuments({
    required this.groupRef,
    required this.groupSlug,
    required this.files,
  });

  final String groupRef;
  final String groupSlug;
  final List<PostAttachment> files;

  @override
  State<_AddToDocuments> createState() => _AddToDocumentsState();
}

class _AddToDocumentsState extends State<_AddToDocuments> {
  late PostAttachment? _file = widget.files.length == 1
      ? widget.files.first
      : null;
  Future<List<DocumentFolder>>? _folders;
  bool _pending = false;
  String? _done;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _folders ??= AppScope.api(context).documentFolders(widget.groupRef);
  }

  Future<void> _fileInto(int? folderId) async {
    final m = GroupDocumentsMessages.of(context);
    setState(() {
      _pending = true;
      _error = null;
    });
    try {
      await AppScope.api(context)
          .addToDocuments(widget.groupRef, _file!.uploadId, folderId);
      if (mounted) setState(() => _done = m.addedToDocuments);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.status == 409) {
          _done = m.alreadyInDocuments;
        } else {
          _error = m.addToDocumentsFailed;
        }
      });
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupDocumentsMessages.of(context);
    final common = CommonMessages.of(context);
    final file = _file;
    Widget body;
    if (_done != null) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(file?.filename ?? ''),
          const SizedBox(height: 8),
          Text(_done!),
          TextButton(
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.pop(context);
              router.push('/grupper/${widget.groupSlug}/dokumenter');
            },
            child: Text(m.goToDocuments),
          ),
        ],
      );
    } else if (file == null) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(m.pickFileToFile),
          for (final f in widget.files)
            ListTile(
              leading: const Icon(Icons.insert_drive_file_outlined),
              title: Text(_label(f)),
              onTap: () => setState(() => _file = f),
            ),
        ],
      );
    } else {
      body = FutureBuilder<List<DocumentFolder>>(
        future: _folders,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final folders = snap.data ?? const <DocumentFolder>[];
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(m.pickFolderFor(_label(file))),
              ListTile(
                leading: const Icon(Icons.folder_off_outlined),
                title: Text(m.noFolder),
                enabled: !_pending,
                onTap: () => _fileInto(null),
              ),
              for (final f in folders)
                ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(f.name),
                  enabled: !_pending,
                  onTap: () => _fileInto(f.id),
                ),
              if (widget.files.length > 1)
                TextButton(
                  onPressed: () => setState(() => _file = null),
                  child: Text(m.pickAnotherFile),
                ),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          );
        },
      );
    }
    return AlertDialog(
      title: Text(m.addToDocumentsTitle),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: body)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(common.close),
        ),
      ],
    );
  }

  /// Duplicate filenames get their size, as upstream.
  String _label(PostAttachment f) {
    final same = widget.files.where((o) => o.filename == f.filename).length;
    if (same < 2) return f.filename;
    return '${f.filename} (${(f.filesize / 1024).round()} kB)';
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/reports/models.dart';
import 'package:priota/features/reports/reports_api.dart';
import 'package:priota/features/reports/widgets.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/c_flag.dart';
import 'package:priota/l10n/theta/c_post.dart';
import 'package:priota/l10n/theta/c_report.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/dms_report.dart';
import 'package:priota/l10n/theta/group_report.dart';
import 'package:priota/l10n/theta/illegal_report.dart';
import 'package:priota/l10n/theta/lib.dart';
import 'package:priota/ui/states.dart';

int? _id(String? raw) =>
    raw != null && RegExp(r'^\d+$').hasMatch(raw) ? int.parse(raw) : null;

/// `/anmeld`: one page for everything that is reported, by its address
/// (app/anmeld/page.tsx upstream):
///
///   /anmeld?opslag=5&gruppe=2               a post
///   /anmeld?kommentar=9[&gruppe=2]          a comment (the group, for its rules)
///   /anmeld?samtale=4&person=7[&bloker=1]   somebody in a conversation
///   /anmeld?gruppe=2                        the group itself, to Theta's team
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key, required this.query});

  final Map<String, String> query;

  @override
  Widget build(BuildContext context) {
    final samtale = _id(query['samtale']);
    if (samtale != null) {
      return PersonReportPage(
        conversationId: samtale,
        userId: _id(query['person']),
        defaultBlock: query['bloker'] == '1',
      );
    }
    final opslag = _id(query['opslag']);
    final kommentar = _id(query['kommentar']);
    final groupId = _id(query['gruppe']);
    final postId = opslag ?? kommentar;
    if (postId == null && groupId != null) {
      return GroupReportPage(groupId: groupId);
    }
    if (postId == null) {
      return TaskPage(
        title: CPostMessages.of(context).report,
        child: NoteText(CReportMessages.of(context).badLink),
      );
    }
    return ContentReportPage(
      postId: postId,
      groupId: groupId,
      isComment: opslag == null,
    );
  }
}

/// A failure that is not an answer: said, with "Prøv igen".
class _Failed extends StatelessWidget {
  const _Failed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tc = CommonMessages.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NoteText(tc.somethingWentWrong),
        TextButton(onPressed: onRetry, child: Text(tc.tryAgain)),
      ],
    );
  }
}

// ---- the group itself ----

class GroupReportPage extends StatefulWidget {
  const GroupReportPage({super.key, required this.groupId});

  final int groupId;

  @override
  State<GroupReportPage> createState() => _GroupReportPageState();
}

class _GroupReportPageState extends State<GroupReportPage> {
  late Future<String> _group = _load();

  /// A retry's future fails before the builder listens: marked handled here,
  /// the builder still gets the error.
  Future<String> _load() =>
      AppScope.api(context).group('${widget.groupId}').then((g) => g.name)
        ..ignore();

  @override
  Widget build(BuildContext context) {
    final t = GroupReportMessages.of(context);
    return TaskPage(
      title: t.reportGroup,
      child: FutureBuilder<String>(
        future: _group,
        builder: (context, snap) {
          final error = snap.error;
          if (error is ApiException && error.code == 'notFound') {
            // A group the reader cannot open is one they cannot report.
            return NoteText(CReportMessages.of(context).cannotReport);
          }
          if (error != null) {
            return _Failed(
              onRetry: () => setState(() {
                _group = _load();
              }),
            );
          }
          if (!snap.hasData) return const LoadingView();
          return GroupReportForm(
            groupId: widget.groupId,
            onDone: () => leaveTaskPage(context, '/grupper/${widget.groupId}'),
          );
        },
      ),
    );
  }
}

/// One fixed reason, an optional text, and the receipt once it went
/// (GroupReport.tsx upstream). A second report while one is open is `409`.
class GroupReportForm extends StatefulWidget {
  const GroupReportForm({
    super.key,
    required this.groupId,
    required this.onDone,
  });

  final int groupId;
  final VoidCallback onDone;

  @override
  State<GroupReportForm> createState() => _GroupReportFormState();
}

enum _SendState { form, sending, sent, already, failed }

class _GroupReportFormState extends State<GroupReportForm> {
  String? _reason;
  final _text = TextEditingController();
  var _state = _SendState.form;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _reason;
    if (reason == null) return;
    setState(() => _state = _SendState.sending);
    try {
      final text = _text.text.trim();
      await AppScope.api(context).reportGroup(
        '${widget.groupId}',
        reason: reason,
        text: text.isEmpty ? null : text,
      );
      if (mounted) setState(() => _state = _SendState.sent);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(
        () => _state = e.code == 'conflict'
            ? _SendState.already
            : _SendState.failed,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupReportMessages.of(context);
    final tc = CommonMessages.of(context);
    if (_state == _SendState.sent || _state == _SendState.already) {
      return _Receipt(
        thanks: _state == _SendState.sent ? t.thanks : null,
        body: _state == _SendState.sent ? t.receipt : t.already,
        closeLabel: tc.close,
        onClose: widget.onDone,
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NoteText(t.intro),
        const SizedBox(height: 12),
        ChoiceGroup<String>(
          legend: t.why,
          value: _reason,
          onChanged: (r) => setState(() => _reason = r),
          options: [for (final r in groupReportReasons) (r, t.reason(r), null)],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _text,
          maxLength: 1000,
          minLines: 3,
          maxLines: 6,
          decoration: InputDecoration(
            labelText: t.more,
            border: const OutlineInputBorder(),
          ),
        ),
        if (_state == _SendState.failed) NoteText(t.failed, error: true),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: _reason == null || _state == _SendState.sending
                ? null
                : _submit,
            child: Text(_state == _SendState.sending ? t.sending : t.send),
          ),
        ),
      ],
    );
  }
}

class _Receipt extends StatelessWidget {
  const _Receipt({
    required this.thanks,
    required this.body,
    required this.closeLabel,
    required this.onClose,
  });

  final String? thanks;
  final String body;
  final String closeLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (thanks != null)
                Text(thanks!, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              NoteText(body),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(onPressed: onClose, child: Text(closeLabel)),
        ),
      ],
    );
  }
}

// ---- a post or a comment ----

class ContentReportPage extends StatefulWidget {
  const ContentReportPage({
    super.key,
    required this.postId,
    required this.groupId,
    required this.isComment,
  });

  final int postId;
  final int? groupId;
  final bool isComment;

  @override
  State<ContentReportPage> createState() => _ContentReportPageState();
}

class _ContentReportPageState extends State<ContentReportPage> {
  /// Decided once, on the first answer: a form the reader is typing in is
  /// not taken away by a later read. A 404 is an answer (gone).
  ReportRoutes? _routes;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final post = await AppScope.api(context).getPost(widget.postId);
      if (!mounted) return;
      setState(
        () => _routes = ReportRoutes(
          rules: post.can['flag'] == true,
          illegal: post.can['reportIllegal'] == true,
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.code == 'notFound') {
          _routes = const ReportRoutes(rules: false, illegal: false);
        } else {
          _failed = true;
        }
      });
    }
  }

  String get _back => widget.isComment ? '/feed' : '/opslag/${widget.postId}';

  @override
  Widget build(BuildContext context) {
    final t = CReportMessages.of(context);
    final routes = _routes;
    return TaskPage(
      title: widget.isComment ? t.reportComment : t.reportPost,
      child: _failed
          ? _Failed(onRetry: _load)
          : routes == null
          ? const LoadingView()
          : routes.any
          ? ContentReportForm(
              postId: widget.postId,
              groupId: widget.groupId,
              routes: routes,
              onDone: () => leaveTaskPage(context, _back),
            )
          : NoteText(t.cannotReport),
    );
  }
}

/// The first choice (the group's rules or illegal content), then that
/// route's fields and the send button (ContentReport.tsx upstream). With one
/// route open there is no choice: its fields are the form.
class ContentReportForm extends StatefulWidget {
  const ContentReportForm({
    super.key,
    required this.postId,
    required this.groupId,
    required this.routes,
    required this.onDone,
  });

  final int postId;
  final int? groupId;
  final ReportRoutes routes;
  final VoidCallback onDone;

  @override
  State<ContentReportForm> createState() => _ContentReportFormState();
}

class _ContentReportFormState extends State<ContentReportForm> {
  String? _chosen;
  bool _receipt = false;

  @override
  Widget build(BuildContext context) {
    final ti = IllegalReportMessages.of(context);
    final t = CPostMessages.of(context);
    final offered = widget.routes;
    final route = offered.rules && offered.illegal
        ? _chosen
        : offered.rules
        ? 'rules'
        : 'illegal';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!_receipt && offered.rules && offered.illegal)
          ChoiceGroup<String>(
            legend: ti.routeLegend,
            value: route,
            onChanged: (r) => setState(() => _chosen = r),
            options: [
              ('rules', ti.routeRules, ti.routeRulesHint),
              ('illegal', ti.routeIllegal, ti.routeIllegalHint),
            ],
          ),
        if (!_receipt && !offered.rules) NoteText(ti.onlyIllegal),
        const SizedBox(height: 8),
        if (route == 'rules')
          _RuleReportFields(
            postId: widget.postId,
            groupId: widget.groupId,
            onDone: widget.onDone,
          ),
        if (route == 'illegal')
          _IllegalReportFields(
            postId: widget.postId,
            onDone: widget.onDone,
            onReceipt: () => setState(() => _receipt = true),
          ),
        if (route == null)
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(onPressed: null, child: Text(t.sendReport)),
          ),
      ],
    );
  }
}

/// The six categories, required text under "Andet ulovligt".
class IllegalCategoryFields extends StatelessWidget {
  const IllegalCategoryFields({
    super.key,
    required this.category,
    required this.onCategory,
  });

  final String? category;
  final ValueChanged<String> onCategory;

  @override
  Widget build(BuildContext context) {
    final ti = IllegalReportMessages.of(context);
    return ChoiceGroup<String>(
      legend: ti.categoryLegend,
      value: category,
      onChanged: onCategory,
      options: [
        for (final c in illegalContentCategories) (c, ti.category(c), null),
      ],
    );
  }
}

class _IllegalReportFields extends StatefulWidget {
  const _IllegalReportFields({
    required this.postId,
    required this.onDone,
    required this.onReceipt,
  });

  final int postId;
  final VoidCallback onDone;
  final VoidCallback onReceipt;

  @override
  State<_IllegalReportFields> createState() => _IllegalReportFieldsState();
}

class _IllegalReportFieldsState extends State<_IllegalReportFields> {
  String? _category;
  final _text = TextEditingController();
  var _state = _SendState.form;
  String? _error;
  final _key = const Uuid().v4();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final category = _category;
    if (category == null) return;
    final ti = IllegalReportMessages.of(context);
    setState(() => _state = _SendState.sending);
    try {
      final text = _text.text.trim();
      await AppScope.api(context).reportIllegalContent(
        widget.postId,
        category: category,
        text: text.isEmpty ? null : text,
        idempotencyKey: _key,
      );
      if (!mounted) return;
      setState(() => _state = _SendState.sent);
      widget.onReceipt();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'conflict') {
        setState(() => _state = _SendState.already);
        widget.onReceipt();
      } else {
        // The server's own words where it has them: the daily cap, a refusal.
        setState(() {
          _error = e.isNetwork ? ti.failed : e.message;
          _state = _SendState.failed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ti = IllegalReportMessages.of(context);
    final t = CPostMessages.of(context);
    if (_state == _SendState.sent || _state == _SendState.already) {
      return _Receipt(
        thanks: _state == _SendState.sent ? ti.thanks : null,
        body: _state == _SendState.sent ? ti.receipt : ti.already,
        closeLabel: CommonMessages.of(context).close,
        onClose: widget.onDone,
      );
    }
    final ready = illegalReportReady(_category, _text.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IllegalCategoryFields(
          category: _category,
          onCategory: (c) => setState(() => _category = c),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _text,
          maxLength: 1000,
          minLines: 3,
          maxLines: 6,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: _category == 'other' ? ti.moreRequired : ti.more,
            border: const OutlineInputBorder(),
          ),
        ),
        if (_state == _SendState.failed && _error != null)
          NoteText(_error!, error: true),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: !ready || _state == _SendState.sending ? null : _submit,
            child: Text(
              _state == _SendState.sending ? t.sending : t.sendReport,
            ),
          ),
        ),
      ],
    );
  }
}

/// "Bryder gruppens regler": the rule, the reason and the send button, to
/// the group's admins.
class _RuleReportFields extends StatefulWidget {
  const _RuleReportFields({
    required this.postId,
    required this.groupId,
    required this.onDone,
  });

  final int postId;
  final int? groupId;
  final VoidCallback onDone;

  @override
  State<_RuleReportFields> createState() => _RuleReportFieldsState();
}

class _RuleReportFieldsState extends State<_RuleReportFields> {
  List<GroupRule> _rules = const [];

  /// A failed read of the rules sends without one; no group means no rules.
  bool _rulesLoading = false;
  int? _ruleId;
  final _reason = TextEditingController();
  bool _pending = false;
  String? _error;
  final _key = const Uuid().v4();

  @override
  void initState() {
    super.initState();
    final groupId = widget.groupId;
    if (groupId != null) {
      _rulesLoading = true;
      AppScope.api(context)
          .groupRules('$groupId')
          .then((r) => r, onError: (_) => <GroupRule>[])
          .then((rules) {
            if (mounted) {
              setState(() {
                _rules = rules;
                _rulesLoading = false;
              });
            }
          });
    }
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final tl = LibMessages.of(context);
    setState(() {
      _pending = true;
      _error = null;
    });
    try {
      await AppScope.api(context).flagPost(
        widget.postId,
        reason: _reason.text.isEmpty ? null : _reason.text,
        ruleId: _ruleId,
        idempotencyKey: _key,
      );
      if (mounted) widget.onDone();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.isNetwork ? tl.reportFailed : e.message;
        _pending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CPostMessages.of(context);
    final tFlag = CFlagMessages.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_rulesLoading || _rules.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DropdownButtonFormField<int?>(
              initialValue: _ruleId,
              decoration: InputDecoration(
                labelText: tFlag.ariaLabel,
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem<int?>(child: Text(tFlag.placeholder)),
                for (final r in _rules)
                  DropdownMenuItem<int?>(
                    value: r.id,
                    child: Text('${r.position}. ${r.title}'),
                  ),
              ],
              onChanged: _rulesLoading
                  ? null
                  : (v) => setState(() => _ruleId = v),
            ),
          ),
        TextField(
          controller: _reason,
          minLines: 4,
          maxLines: 6,
          decoration: InputDecoration(
            labelText: t.whatIsTheProblem,
            hintText: t.optionalReason,
            border: const OutlineInputBorder(),
          ),
        ),
        if (_error != null) NoteText(_error!, error: true),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: _pending || _rulesLoading ? null : _submit,
            child: Text(_pending ? t.sending : t.sendReport),
          ),
        ),
      ],
    );
  }
}

// ---- somebody in a conversation ----

class PersonReportPage extends StatefulWidget {
  const PersonReportPage({
    super.key,
    required this.conversationId,
    this.userId,
    this.defaultBlock = false,
  });

  final int conversationId;
  final int? userId;
  final bool defaultBlock;

  @override
  State<PersonReportPage> createState() => _PersonReportPageState();
}

class _PersonReportPageState extends State<PersonReportPage> {
  late Future<ReportTargets> _targets = _load();
  int? _groupId;
  String? _route;
  String? _category;
  final _reason = TextEditingController();
  late bool _block = widget.defaultBlock;
  bool _sending = false;
  String? _error;
  final _key = const Uuid().v4();

  Future<ReportTargets> _load() =>
      AppScope.api(context)
          .reportTargets(widget.conversationId, userId: widget.userId)
        ..ignore();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit(
    ReportTargets data,
    int? groupId,
    String? category,
  ) async {
    final target = data.user;
    if (target == null) return;
    final t = DmsReportMessages.of(context);
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final reason = _reason.text.trim();
      final result = await AppScope.api(context).reportPerson(
        widget.conversationId,
        userId: target.id,
        groupId: groupId,
        reason: reason.isEmpty ? null : reason,
        block: _block,
        category: category,
        idempotencyKey: _key,
      );
      if (!mounted) return;
      if (result.blocked || result.declined) {
        // The conversation is gone: the inbox, in its place.
        context.go('/beskeder');
      } else {
        leaveTaskPage(context, '/beskeder/${widget.conversationId}');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.isNetwork ? t.sendFailed : e.message;
        _sending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = DmsReportMessages.of(context);
    return TaskPage(
      title: t.title,
      child: FutureBuilder<ReportTargets>(
        future: _targets,
        builder: (context, snap) {
          final error = snap.error;
          if (error != null) {
            final gone = error is ApiException && error.code == 'notFound';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NoteText(gone ? t.gone : t.prepareFailed, error: !gone),
                if (!gone)
                  TextButton(
                    onPressed: () => setState(() {
                      _targets = _load();
                    }),
                    child: Text(CommonMessages.of(context).tryAgain),
                  ),
              ],
            );
          }
          final data = snap.data;
          if (data == null) return NoteText(t.fetching);
          return _form(context, data);
        },
      ),
    );
  }

  Widget _form(BuildContext context, ReportTargets data) {
    final t = DmsReportMessages.of(context);
    final ti = IllegalReportMessages.of(context);
    final tc = CommonMessages.of(context);
    final targetName = data.user?.displayName;
    final reportedPlain = data.alreadyReported;
    final reportedIllegal = data.alreadyReportedIllegal;
    final toStaff = data.toStaff;
    final alreadyReported = reportedIllegal && (reportedPlain || toStaff);
    final nothingToReport =
        !alreadyReported && !data.canReport && !data.canReportIllegal;
    final close = Align(
      alignment: Alignment.centerRight,
      child: FilledButton.tonal(
        onPressed: () =>
            leaveTaskPage(context, '/beskeder/${widget.conversationId}'),
        child: Text(tc.close),
      ),
    );
    if (alreadyReported || nothingToReport) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            alreadyReported
                ? t.alreadyReported(targetName)
                : t.nothingToReport(targetName),
          ),
          const SizedBox(height: 12),
          close,
        ],
      );
    }
    // One route: it is the form, with no choice to make.
    final String? only = !toStaff && data.canReport && data.canReportIllegal
        ? null
        : data.canReportIllegal
        ? 'illegal'
        : 'rules';
    final groups = data.groups;
    final selectedGroupId =
        _groupId ?? (groups.length == 1 ? groups.first.id : null);
    final chosen = only ?? _route;
    final toTheta = toStaff || chosen == 'illegal';
    final category = chosen == 'illegal' ? _category : null;
    final ready =
        chosen != null &&
        (toTheta || selectedGroupId != null) &&
        (chosen == 'rules' || illegalReportReady(category, _reason.text));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MsgText(t.aboutToReport(RichSpan.bold(targetName ?? t.thePerson))),
        const SizedBox(height: 12),
        if (reportedPlain)
          NoteText(toStaff ? ti.dmReportedStaff : ti.dmReportedAdmins),
        if (reportedIllegal) NoteText(ti.dmReportedIllegal),
        if (!toStaff && only == null)
          ChoiceGroup<String>(
            legend: ti.routeLegend,
            value: _route,
            onChanged: (r) => setState(() => _route = r),
            options: [
              ('rules', ti.routeRules, ti.routeRulesHintDm),
              ('illegal', ti.routeIllegal, ti.routeIllegalHint),
            ],
          ),
        if (toStaff) ...[
          Text(t.sendToStaff, style: Theme.of(context).textTheme.titleSmall),
          NoteText(t.staffNote),
          const SizedBox(height: 8),
        ],
        if (chosen == 'illegal')
          IllegalCategoryFields(
            category: _category,
            onCategory: (c) => setState(() => _category = c),
          ),
        if (!toStaff && chosen == 'rules')
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DropdownButtonFormField<int?>(
              initialValue: selectedGroupId,
              decoration: InputDecoration(
                labelText: t.sendTo,
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem<int?>(child: Text(t.chooseGroup)),
                for (final g in groups)
                  DropdownMenuItem<int?>(value: g.id, child: Text(g.name)),
              ],
              onChanged: (v) => setState(() => _groupId = v),
            ),
          ),
        const SizedBox(height: 8),
        TextField(
          controller: _reason,
          minLines: 3,
          maxLines: 6,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: category == 'other' ? ti.moreRequired : t.reason,
            hintText: category == 'other' ? null : t.reasonPlaceholder,
            border: const OutlineInputBorder(),
          ),
        ),
        CheckboxListTile(
          value: _block,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(t.blockAndHide),
          onChanged: (v) => setState(() => _block = v ?? false),
        ),
        if (chosen != null)
          NoteText(toTheta ? t.staffSee(targetName) : t.adminsSee(targetName)),
        if (_error != null) NoteText(_error!, error: true),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: !ready || _sending
                ? null
                : () =>
                      _submit(data, toTheta ? null : selectedGroupId, category),
            child: Text(_sending ? t.sending : t.send),
          ),
        ),
      ],
    );
  }
}

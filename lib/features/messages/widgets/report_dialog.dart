import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/messages/messages_api.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/features/messages/participants.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/l10n/theta/dms_report.dart';
import 'package:priota/l10n/theta/illegal_report.dart';

const _illegalCategories = [
  'threats',
  'hate_speech',
  'child_sexual_material',
  'intimate_images',
  'fraud',
  'other',
];

/// Report a sender (`ReportDialog` upstream): to the admins of a group you
/// share, or to Theta; for breaking rules or illegal content; and block
/// them if you like. Returns the result once filed.
Future<DmReportResult?> showReportPersonDialog(
  BuildContext context, {
  required int conversationId,
  int? userId,
  required bool defaultBlock,
}) => showDialog<DmReportResult>(
  context: context,
  builder: (_) => ReportPersonDialog(
    conversationId: conversationId,
    userId: userId,
    defaultBlock: defaultBlock,
  ),
);

class ReportPersonDialog extends StatefulWidget {
  const ReportPersonDialog({
    super.key,
    required this.conversationId,
    this.userId,
    required this.defaultBlock,
  });

  final int conversationId;
  final int? userId;
  final bool defaultBlock;

  @override
  State<ReportPersonDialog> createState() => _ReportPersonDialogState();
}

class _ReportPersonDialogState extends State<ReportPersonDialog> {
  ReportTargets? _data;
  Object? _loadError;
  bool _loading = true;
  int? _groupId;
  String? _route; // 'rules' | 'illegal'
  String? _category;
  final _reason = TextEditingController();
  late bool _block = widget.defaultBlock;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final d = await AppScope.api(context)
          .reportTargets(widget.conversationId, userId: widget.userId);
      if (!mounted) return;
      setState(() {
        _data = d;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e;
        _loading = false;
      });
    }
  }

  ReportTargets? get d => _data;
  bool get _toStaff => d?.toStaff == true;
  bool get _alreadyReported =>
      d != null &&
      d!.alreadyReportedIllegal &&
      (d!.alreadyReported || _toStaff);
  bool get _nothing =>
      d != null && !_alreadyReported && !d!.canReport && !d!.canReportIllegal;

  /// The one route left, or null when the reader chooses.
  String? get _only => !_toStaff && d!.canReport && d!.canReportIllegal
      ? null
      : d!.canReportIllegal
      ? 'illegal'
      : 'rules';
  String? get _chosen => _only ?? _route;
  bool get _toTheta => _toStaff || _chosen == 'illegal';
  int? get _selectedGroup =>
      _groupId ?? (d!.groups.length == 1 ? d!.groups.first.id : null);
  bool get _ready =>
      _chosen != null &&
      (_toTheta || _selectedGroup != null) &&
      (_chosen == 'rules' ||
          (_category != null &&
              (_category != 'other' || _reason.text.trim().isNotEmpty)));

  Future<void> _submit() async {
    final data = d;
    if (data == null || !_ready || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final reason = _reason.text.trim();
      final result = await AppScope.api(context).reportSender(
        widget.conversationId,
        userId: data.user.id,
        groupId: _toTheta ? null : _selectedGroup,
        reason: reason.isEmpty ? null : reason,
        category: _chosen == 'illegal' ? _category : null,
        block: _block,
      );
      if (mounted) Navigator.pop(context, result);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = DmsReportMessages.of(context).sendFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = DmsReportMessages.of(context);
    final ti = IllegalReportMessages.of(context);
    final c = CommonMessages.of(context);
    final td = DmsMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    final name = d == null ? null : personName(d!.user, td);

    final children = <Widget>[];
    if (_loading) {
      children.add(Text(t.fetching));
    } else if (_loadError != null) {
      final gone =
          _loadError is ApiException &&
          ((_loadError as ApiException).code == 'notFound' ||
              (_loadError as ApiException).status == 404);
      children.add(
        Text(
          gone ? t.gone : t.prepareFailed,
          style: gone ? null : TextStyle(color: scheme.error),
        ),
      );
    } else if (_alreadyReported) {
      children.add(Text(t.alreadyReported(name)));
    } else if (_nothing) {
      children.add(Text(t.nothingToReport(name)));
    } else if (d != null) {
      children.add(
        msgWidget(t.aboutToReport(RichSpan.bold(name ?? t.thePerson))),
      );
      if (!_toStaff && _only == null) {
        children.addAll([
          const SizedBox(height: 12),
          Text(ti.routeLegend, style: Theme.of(context).textTheme.titleSmall),
          RadioGroup<String>(
            groupValue: _route,
            onChanged: (v) => setState(() => _route = v),
            child: Column(
              children: [
                RadioListTile<String>(
                  value: 'rules',
                  title: Text(ti.routeRules),
                  subtitle: Text(ti.routeRulesHintDm),
                ),
                RadioListTile<String>(
                  value: 'illegal',
                  title: Text(ti.routeIllegal),
                  subtitle: Text(ti.routeIllegalHint),
                ),
              ],
            ),
          ),
        ]);
      }
      if (_toStaff) {
        children.addAll([
          const SizedBox(height: 8),
          Text(t.sendToStaff, style: Theme.of(context).textTheme.titleSmall),
          Text(t.staffNote),
        ]);
      }
      if (_chosen == 'illegal') {
        children.addAll([
          const SizedBox(height: 12),
          Text(
            ti.categoryLegend,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          RadioGroup<String>(
            groupValue: _category,
            onChanged: (v) => setState(() => _category = v),
            child: Column(
              children: [
                for (final cat in _illegalCategories)
                  RadioListTile<String>(
                    value: cat,
                    title: Text(msgText(ti.category(cat))),
                  ),
              ],
            ),
          ),
        ]);
      }
      if (!_toStaff && _chosen == 'rules') {
        children.addAll([
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _selectedGroup,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.sendTo),
            hint: Text(t.chooseGroup),
            items: [
              for (final g in d!.groups)
                DropdownMenuItem(value: g.id, child: Text(g.name)),
            ],
            onChanged: (v) => setState(() => _groupId = v),
          ),
        ]);
      }
      children.addAll([
        const SizedBox(height: 12),
        TextField(
          controller: _reason,
          minLines: 2,
          maxLines: 4,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: _category == 'other' ? ti.moreRequired : t.reason,
            hintText: _category == 'other' ? null : t.reasonPlaceholder,
            border: const OutlineInputBorder(),
          ),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _block,
          onChanged: (v) => setState(() => _block = v ?? false),
          title: Text(t.blockAndHide),
          controlAffinity: ListTileControlAffinity.leading,
        ),
        if (_chosen != null)
          Text(_toTheta ? t.staffSee(name) : t.adminsSee(name)),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_error!, style: TextStyle(color: scheme.error)),
          ),
      ]);
    }

    final closeOnly = _alreadyReported || _nothing || _loadError != null;
    return AlertDialog(
      title: Text(t.title),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: children,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(closeOnly ? c.close : c.cancel),
        ),
        if (!closeOnly)
          FilledButton(
            onPressed: d != null && _ready && !_sending ? _submit : null,
            child: Text(_sending ? t.sending : t.send),
          ),
      ],
    );
  }
}

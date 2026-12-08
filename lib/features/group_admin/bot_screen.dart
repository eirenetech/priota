import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/l10n/app/group_admin.dart';
import 'package:priota/l10n/theta/c_bot.dart';
import 'package:priota/l10n/theta/groups_admin2.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';

/// `/grupper/:slug/admin/bot` (upstream `BotBody`): the group's bot, an
/// experiment. `GET /groups/{ref}/bot` answers 404 for a group outside it,
/// and then the page is not there for this group either.
class BotScreen extends StatelessWidget {
  const BotScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) => AdminGroupPage(
    slug: slug,
    title: (c) => GroupsAdmin2Messages.of(c).groupBot,
    allowed: AdminGroupPage.administers,
    builder: (context, scope) => BotBody(scope: scope),
  );
}

class BotBody extends StatefulWidget {
  const BotBody({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<BotBody> createState() => _BotBodyState();
}

class _BotBodyState extends State<BotBody> {
  GroupBot? _bot;
  bool _loading = true;
  bool _unavailable = false;
  final _name = TextEditingController();
  final _persona = TextEditingController();
  bool _saving = false;
  bool? _saved;
  bool _toggling = false;
  bool _tracesOpen = false;
  List<GroupBotTrace>? _traces;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _persona.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final bot = await AppScope.api(context).groupBot(widget.scope.slug);
      if (!mounted) return;
      _seed(bot);
      setState(() => _loading = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _unavailable = true;
        });
      }
    }
  }

  void _seed(GroupBot bot) {
    _bot = bot;
    _name.text = bot.user?.name ?? '';
    _persona.text = bot.persona ?? '';
  }

  Future<void> _save() async {
    final bot = _bot;
    final api = AppScope.api(context);
    final name = _name.text.trim();
    setState(() {
      _saving = true;
      _saved = null;
    });
    try {
      GroupBot? next;
      if (bot == null || !bot.configured) {
        next = await api.createGroupBot(widget.scope.slug, name, _persona.text);
      } else {
        final changes = <String, dynamic>{
          if (name != (bot.user?.name ?? '')) 'name': name,
          if (_persona.text != (bot.persona ?? '')) 'persona': _persona.text,
        };
        if (changes.isNotEmpty) {
          next = await api.updateGroupBot(widget.scope.slug, changes);
        }
      }
      if (!mounted) return;
      setState(() {
        if (next != null) _seed(next);
        _saved = true;
      });
    } catch (_) {
      if (mounted) setState(() => _saved = false);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _toggle() async {
    final bot = _bot!;
    setState(() => _toggling = true);
    try {
      final next = await AppScope.api(context)
          .setGroupBotEnabled(widget.scope.slug, !bot.enabled);
      if (mounted) setState(() => _bot = next);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _toggling = false);
    }
  }

  Future<void> _openTraces() async {
    setState(() => _tracesOpen = !_tracesOpen);
    if (!_tracesOpen) return;
    try {
      final traces = await AppScope.api(context)
          .groupBotTraces(widget.scope.slug);
      if (mounted) setState(() => _traces = traces);
    } catch (_) {
      if (mounted) setState(() => _traces = const []);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdmin2Messages.of(context);
    final theme = Theme.of(context);
    if (_loading) return const LoadingView();
    if (_unavailable) {
      return EmptyView(text: GroupAdminAppMessages.of(context).noAccess);
    }
    final bot = _bot!;
    return AdminListView(
      children: [
        Text(t.botIntro),
        const SizedBox(height: 12),
        AdminCard(
          children: [
            Row(
              children: [
                if (bot.user != null) ...[
                  UserAvatar(
                    avatar: bot.user!.avatar,
                    name: bot.user!.name ?? t.bot,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (bot.user != null)
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                bot.user!.name ?? '',
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            const SizedBox(width: 6),
                            AdminBadge(
                              CBotMessages.of(context).badge,
                              tone: BadgeTone.primary,
                            ),
                          ],
                        ),
                      Text(
                        bot.configured
                            ? (bot.enabled ? t.botOn : t.botOff)
                            : t.noBotYet,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (bot.configured)
                  Semantics(
                    label: t.botRepliesSwitch,
                    child: Switch(
                      value: bot.enabled,
                      onChanged: _toggling ? null : (_) => _toggle(),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              decoration: InputDecoration(
                labelText: t.botName,
                hintText: t.botNamePlaceholder,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _persona,
              minLines: 4,
              maxLines: 10,
              decoration: InputDecoration(
                labelText: t.persona,
                hintText: t.personaPlaceholder,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton(
                  onPressed: _saving || _name.text.trim().isEmpty
                      ? null
                      : _save,
                  child: Text(
                    _saving
                        ? t.saving
                        : bot.configured
                        ? t.saveChanges
                        : t.createBot,
                  ),
                ),
                if (_saved == true)
                  AdminBadge('✓ ${t.saved}', tone: BadgeTone.success),
                if (_saved == false) AlertText(t.couldNotSave),
              ],
            ),
          ],
        ),
        if (bot.tools.isNotEmpty)
          AdminCard(
            title: t.tools,
            subtitle: t.toolsHelp,
            children: [
              for (final tool in bot.tools)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(tool.label),
                  subtitle: Text('${tool.name}\n${tool.description}'),
                  isThreeLine: true,
                ),
            ],
          ),
        if (bot.configured)
          PanelCard(
            child: ExpansionTile(
              title: Text(t.recentAttempts),
              subtitle: Text(t.recentAttemptsHelp),
              initiallyExpanded: _tracesOpen,
              onExpansionChanged: (_) => _openTraces(),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                if (_traces == null)
                  const LoadingView()
                else if (_traces!.isEmpty)
                  Text(t.noAttemptsYet)
                else
                  for (final trace in _traces!) _TraceRow(trace: trace),
              ],
            ),
          ),
      ],
    );
  }
}

class _TraceRow extends StatelessWidget {
  const _TraceRow({required this.trace});
  final GroupBotTrace trace;

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdmin2Messages.of(context);
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Row(
        children: [
          AdminBadge(
            trace.succeeded ? t.traceOk : t.traceFailed,
            tone: trace.succeeded ? BadgeTone.success : BadgeTone.destructive,
          ),
          const SizedBox(width: 8),
          Text(trace.kind),
          const Spacer(),
          Text(
            timeAgo(context, trace.createdAt),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      children: [BotTranscript(transcript: trace.transcript)],
    );
  }
}

/// A trace's transcript as turns (upstream `BotTranscript`), or the raw
/// JSON when it is not the shape expected.
class BotTranscript extends StatelessWidget {
  const BotTranscript({super.key, required this.transcript});
  final Object? transcript;

  static List<Json>? _turns(Object? v) {
    if (v is! List || v.isEmpty) return null;
    final out = <Json>[];
    for (final raw in v) {
      if (raw is! Json || raw['role'] is! String) return null;
      out.add(raw);
    }
    return out;
  }

  static String _args(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) return '';
    try {
      return const JsonEncoder.withIndent('  ').convert(jsonDecode(raw));
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CBotMessages.of(context);
    final mono = Theme.of(context).textTheme.bodySmall
        ?.copyWith(fontFamily: 'monospace');
    final turns = _turns(transcript);
    if (turns == null) {
      return SelectableText(
        const JsonEncoder.withIndent('  ').convert(transcript),
        style: mono,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final turn in turns)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AdminBadge(
                      switch (turn['role']) {
                        'system' => t.roleSystem,
                        'user' => t.roleUser,
                        'assistant' => t.roleAssistant,
                        'tool' => t.roleTool,
                        _ => '${turn['role']}',
                      },
                      tone: turn['role'] == 'assistant'
                          ? BadgeTone.primary
                          : BadgeTone.neutral,
                    ),
                    if (turn['toolCallId'] is String) ...[
                      const SizedBox(width: 6),
                      Text(turn['toolCallId'] as String, style: mono),
                    ],
                  ],
                ),
                if (turn['content'] is String)
                  SelectableText(turn['content'] as String),
                for (final call
                    in (turn['toolCalls'] as List?)?.whereType<Json>() ??
                        const <Json>[]) ...[
                  Text(
                    '${t.calledTool} ${call['name'] is String ? call['name'] : '?'}',
                  ),
                  if (_args(call['arguments']).isNotEmpty)
                    SelectableText(_args(call['arguments']), style: mono),
                ],
                if (turn['content'] is! String &&
                    ((turn['toolCalls'] as List?)?.isEmpty ?? true))
                  Text(t.emptyReply),
              ],
            ),
          ),
      ],
    );
  }
}

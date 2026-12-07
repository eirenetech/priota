// `/grupper/[slug]/inviter`: "Inviter folk", the group's link and a text to
// send with it (upstream inviter/page.tsx, GroupShareView). Full screen, no
// group header. Admins only.

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/invite_api.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/features/groups/widgets.dart';
import 'package:priota/l10n/theta/group_share.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/states.dart';

class GroupInviteScreen extends StatefulWidget {
  const GroupInviteScreen({super.key, required this.slug});

  final String slug;

  @override
  State<GroupInviteScreen> createState() => _GroupInviteScreenState();
}

class _GroupInviteScreenState extends State<GroupInviteScreen> {
  Group? _group;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final g = await AppScope.api(context).fetchGroup(widget.slug);
      if (mounted) setState(() => _group = g);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupShareMessages.of(context);
    final gm = GroupsMessages.of(context);
    final g = _group;
    final e = _error;
    Widget body;
    if (g == null && e != null) {
      body = e.code == 'notFound'
          ? EmptyView(
              icon: Icons.search_off,
              text: '${gm.groupNotFound}\n${gm.linkOutdated}',
            )
          : ErrorView(error: e, onRetry: _load);
    } else if (g == null) {
      body = const LoadingView();
    } else {
      body = LayoutBuilder(
        builder: (context, c) => ListView(
          padding: readablePadding(c.maxWidth, vertical: 16),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    m.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(m.why),
                  const SizedBox(height: 16),
                  GroupCardView(group: g),
                  const SizedBox(height: 16),
                  if (g.canAdminister)
                    InviteShareTools(group: g)
                  else
                    Text(m.onlyAdmins),
                  const SizedBox(height: 24),
                  Center(
                    child: OutlinedButton(
                      onPressed: () => context.push('/grupper/${g.slug}'),
                      child: Text(m.goToGroup),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(m.title)),
      body: body,
    );
  }
}

/// The link, a text to send with it, and tips. Nothing is created until the
/// admin asks for a link.
class InviteShareTools extends StatefulWidget {
  const InviteShareTools({super.key, required this.group});

  final Group group;

  @override
  State<InviteShareTools> createState() => _InviteShareToolsState();
}

enum _LinkState { loading, none, making, failed, ready }

class _InviteShareToolsState extends State<InviteShareTools> {
  _LinkState _state = _LinkState.loading;
  String? _url;
  final _text = TextEditingController();
  final _link = TextEditingController();
  String? _copied;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _text.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _state = _LinkState.loading);
    try {
      final link = await _api.fetchInviteLink(widget.group.slug);
      if (!mounted) return;
      if (link == null) {
        setState(() => _state = _LinkState.none);
        return;
      }
      await _resolve(link);
    } on ApiException {
      if (mounted) setState(() => _state = _LinkState.failed);
    }
  }

  Future<void> _make() async {
    setState(() => _state = _LinkState.making);
    try {
      final link = await _api.createInviteLink(widget.group.slug);
      if (mounted) await _resolve(link);
    } on ApiException {
      if (mounted) setState(() => _state = _LinkState.failed);
    }
  }

  Future<void> _resolve(GroupInviteLink link) async {
    final url = await _api.inviteLinkUrl(link.id);
    if (!mounted) return;
    final me = AppScope.read(context).me;
    final first = (me?.raw['firstName'] as String?)?.trim();
    final signer =
        ((first != null && first.isNotEmpty) ? first : me?.name ?? '')
            .trim()
            .split(RegExp(r'\s+'))
            .first;
    setState(() {
      _url = url;
      _link.text = url;
      _text.text = GroupShareMessages.of(context)
          .draft(widget.group.name, url, signer);
      _state = _LinkState.ready;
    });
  }

  Future<void> _copy(String what, String key) async {
    final m = GroupShareMessages.of(context);
    try {
      await Clipboard.setData(ClipboardData(text: what));
      if (mounted) setState(() => _copied = key);
    } catch (_) {
      if (mounted) showToast(context, m.copyFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupShareMessages.of(context);
    final theme = Theme.of(context);
    final children = <Widget>[];
    switch (_state) {
      case _LinkState.loading:
        children.add(Text(m.fetchingLink));
      case _LinkState.none:
      case _LinkState.making:
        children.addAll([
          Text(m.noLink),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton(
              onPressed: _state == _LinkState.making ? null : _make,
              child: Text(m.makeLink),
            ),
          ),
        ]);
      case _LinkState.failed:
        children.addAll([
          Text(m.linkFailed, style: TextStyle(color: theme.colorScheme.error)),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(onPressed: _load, child: Text(m.retry)),
          ),
        ]);
      case _LinkState.ready:
        final url = _url!;
        children.addAll([
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              icon: const Icon(Icons.share_outlined),
              label: Text(m.share),
              onPressed: () => _copy(url, 'share'),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _link,
            readOnly: true,
            decoration: InputDecoration(
              labelText: m.linkLabel,
              suffixIcon: TextButton(
                onPressed: () => _copy(url, 'link'),
                child: Text(
                  _copied == 'link' || _copied == 'share' ? m.copied : m.copy,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _text,
            minLines: 4,
            maxLines: 10,
            decoration: InputDecoration(labelText: m.textLabel),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () => _copy(_text.text, 'text'),
              child: Text(_copied == 'text' ? m.copied : m.copy),
            ),
          ),
        ]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...children,
        const SizedBox(height: 24),
        Text(m.tipsTitle, style: theme.textTheme.titleMedium),
        for (final (i, (title, body)) in [
          (m.tip1Title, m.tip1),
          (m.tip2Title, m.tip2),
          (m.tip3Title, m.tip3),
        ].indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
            title: Text(title),
            subtitle: Text(body),
          ),
      ],
    );
  }
}

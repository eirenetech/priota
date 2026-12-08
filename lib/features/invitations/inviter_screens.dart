import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/auth/widgets.dart';
import 'package:priota/features/invitations/invitations_api.dart';
import 'package:priota/features/invitations/models.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/inviter.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/states.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/theme/skin_widgets.dart';

/// `/inviter/nyt-link?grupper=1,2` for [groupIds].
String newInviteLinkHref([List<int> groupIds = const []]) => groupIds.isEmpty
    ? '/inviter/nyt-link'
    : '/inviter/nyt-link?grupper=${groupIds.join(',')}';

/// `/inviter`: "Inviter til Theta", my personal invitation links (upstream
/// `app/inviter/InviterView.tsx`). Make one (when I may invite), copy its
/// URL (asked for on demand: the list carries none), say whether a sign-up
/// notifies me, deactivate.
class InviterScreen extends StatefulWidget {
  const InviterScreen({super.key});

  @override
  State<InviterScreen> createState() => _InviterScreenState();
}

class _InviterScreenState extends State<InviterScreen> {
  late Future<List<PersonalInviteLink>> _links = _load();
  bool _deactivateError = false;

  Future<List<PersonalInviteLink>> _load() =>
      AppScope.api(context).myInviteLinks();

  Future<void> _reload() async {
    setState(() {
      _links = _load();
    });
    try {
      await _links;
    } catch (_) {}
  }

  Future<void> _deactivate(PersonalInviteLink link) async {
    final tm = InviterMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: tm.deactivateTitle,
      body: tm.deactivateBody,
      confirmLabel: tm.deactivate,
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _deactivateError = false);
    try {
      await AppScope.api(context).deactivateMyInviteLink(link.id);
      if (!mounted) return;
      showToast(context, tm.deactivated);
      await _reload();
    } on ApiException {
      if (mounted) setState(() => _deactivateError = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tm = InviterMessages.of(context);
    final canInvite = AppScope.of(context).me?.can['invite'] ?? false;
    return Scaffold(
      appBar: AppBar(
        title: barTitle(context, Text(tm.title)),
        actions: [DesktopRefreshButton(onPressed: _reload)],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => RefreshIndicator(
          onRefresh: _reload,
          child: FutureBuilder<List<PersonalInviteLink>>(
            future: _links,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const LoadingView();
              }
              return ListView(
                padding: listPadding(context, constraints.maxWidth),
                children: [
                  SkinPageHeading(tm.title),
                  if (canInvite) const _InviteCard(),
                  if (_deactivateError) ...[
                    ErrorLine(tm.couldNotDeactivate),
                    gap12,
                  ],
                  if (snap.hasError)
                    Text(tm.couldNotLoad)
                  else if (snap.data!.isNotEmpty) ...[
                    Semantics(
                      header: true,
                      child: Text(
                        tm.myLinks,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    gap8,
                    for (final l in snap.data!)
                      _LinkRow(
                        key: ValueKey(l.id),
                        link: l,
                        canInvite: canInvite,
                        onDeactivate: () => _deactivate(l),
                      ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _InviteCard extends StatelessWidget {
  const _InviteCard();

  @override
  Widget build(BuildContext context) {
    final tm = InviterMessages.of(context);
    final steps = [
      (tm.step1Title, tm.step1Body),
      (tm.step2Title, tm.step2Body),
      (tm.step3Title, tm.step3Body),
    ];
    return PanelCard(
      margin: const EdgeInsets.only(bottom: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tm.heroTitle, style: Theme.of(context).textTheme.titleLarge),
            gap4,
            Text(tm.heroBody),
            gap16,
            for (final (i, (title, body)) in steps.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
                title: Text(title),
                subtitle: Text(body),
              ),
            gap12,
            FilledButton(
              onPressed: () => context.push(newInviteLinkHref()),
              child: Text(tm.createLink),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkRow extends StatefulWidget {
  const _LinkRow({
    super.key,
    required this.link,
    required this.canInvite,
    required this.onDeactivate,
  });

  final PersonalInviteLink link;
  final bool canInvite;
  final VoidCallback onDeactivate;

  @override
  State<_LinkRow> createState() => _LinkRowState();
}

class _LinkRowState extends State<_LinkRow> {
  late PersonalInviteLink _link = widget.link;
  String? _url;
  bool _minting = false;
  bool _mintError = false;
  bool _copied = false;
  bool _notifyError = false;

  Future<void> _copy() async {
    final tm = InviterMessages.of(context);
    var url = _url;
    if (url == null) {
      setState(() {
        _minting = true;
        _mintError = false;
      });
      try {
        url = await AppScope.api(context).myInviteLinkUrl(_link.id);
      } on ApiException catch (e) {
        if (!mounted) return;
        // A 404: deactivated elsewhere, and the row is about to go.
        setState(() {
          _minting = false;
          _mintError = e.code != 'notFound';
        });
        return;
      }
      if (!mounted) return;
      setState(() {
        _minting = false;
        _url = url;
      });
    }
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    setState(() => _copied = true);
    showToast(context, tm.copied);
  }

  Future<void> _setNotify(bool value) async {
    final before = _link;
    setState(() {
      _link = _link.copyWith(notifySignups: value);
      _notifyError = false;
    });
    try {
      final saved = await AppScope.api(context)
          .setInviteLinkNotify(_link.id, value);
      if (mounted) setState(() => _link = saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _link = before;
        _notifyError = e.code != 'notFound';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tm = InviterMessages.of(context);
    final theme = Theme.of(context);
    final groups = _link.groups.map((g) => g.name).join(', ');
    final created = _link.createdAt == null
        ? ''
        : DateFormat.yMd(appLocaleOf(context).intlTag).format(_link.createdAt!);
    return PanelCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_link.label ?? (groups.isNotEmpty ? groups : tm.noGroups)),
            if (_link.label != null && groups.isNotEmpty)
              Text(groups, style: theme.textTheme.bodySmall),
            Text(
              '${msgPlain(tm.signups(_link.signupCount))} · ${msgPlain(tm.createdOn(created))}',
              style: theme.textTheme.bodySmall,
            ),
            gap8,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (widget.canInvite)
                  OutlinedButton(
                    onPressed: _minting ? null : _copy,
                    child: Text(_copied ? tm.copied : tm.copyLink),
                  ),
                TextButton(
                  onPressed: widget.onDeactivate,
                  child: Text(tm.deactivate),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _link.notifySignups,
              onChanged: _setNotify,
              title: Text(tm.notifySignups),
              subtitle: Text(tm.notifySignupsHint),
            ),
            if (_notifyError) ErrorLine(tm.couldNotSaveNotify),
            if (_url != null && _copied) SelectableText(_url!),
            if (_mintError) ErrorLine(tm.couldNotFetch),
          ],
        ),
      ),
    );
  }
}

/// `/inviter/nyt-link?grupper=…`: make a personal invitation link (upstream
/// `NewInviteLinkForm`, as the phone's page). A name, the groups it
/// recommends (fixed for its life; members-only sub-groups cannot be
/// recommended), whether a sign-up notifies me; then its URL to copy.
class NewInviteLinkScreen extends StatefulWidget {
  const NewInviteLinkScreen({super.key, this.groupIds = const []});

  final List<int> groupIds;

  @override
  State<NewInviteLinkScreen> createState() => _NewInviteLinkScreenState();
}

const _maxGroups = 20;
const _maxLabel = 80;

class _NewInviteLinkScreenState extends State<NewInviteLinkScreen> {
  final _label = TextEditingController();
  late final Set<int> _ids = {...widget.groupIds};
  bool _notify = true;
  bool _busy = false;
  String? _error;
  bool _made = false;
  String? _url;
  late Future<List<Json>> _groups = _loadGroups();

  Future<List<Json>> _loadGroups() async {
    final api = AppScope.api(context);
    final all = <Json>[];
    String? cursor;
    do {
      final res = await api.get(
        '/groups',
        query: {
          'member': 'me',
          'sort': 'personal',
          'limit': 100,
          'cursor': cursor,
        },
      );
      final page = Paged.fromResponse(res, (j) => j);
      all.addAll(page.items);
      cursor = page.hasMore ? page.nextCursor : null;
    } while (cursor != null);
    return all;
  }

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final tm = InviterMessages.of(context);
    final api = AppScope.api(context);
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      final link = await api.createMyInviteLink(
        groupIds: _ids.toList(),
        label: _label.text.trim().isEmpty ? null : _label.text.trim(),
        notifySignups: _notify,
      );
      String? url;
      try {
        url = await api.myInviteLinkUrl(link.id);
      } on ApiException {
        url = null;
      }
      if (!mounted) return;
      setState(() {
        _made = true;
        _url = url;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = e.message.isNotEmpty && e.code != 'network'
            ? e.message
            : tm.couldNotCreate,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _leave() {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go('/inviter');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tm = InviterMessages.of(context);
    final tc = CommonMessages.of(context);
    final canInvite = AppScope.of(context).me?.can['invite'] ?? false;
    final children = <Widget>[];
    if (!canInvite) {
      children.add(Text(tm.cannotInvite));
    } else if (_made) {
      if (_url != null) {
        children.addAll([
          Text(tm.made),
          gap12,
          Row(
            children: [
              Expanded(
                child: SelectableText(_url!, semanticsLabel: tm.linkLabel),
              ),
              OutlinedButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: _url!));
                  if (context.mounted) showToast(context, tm.copied);
                },
                child: Text(tm.copy),
              ),
            ],
          ),
        ]);
      } else {
        children.add(Text(tm.madeNoUrl));
      }
      children.addAll([
        gap24,
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(onPressed: _leave, child: Text(tc.close)),
        ),
      ]);
    } else {
      children.addAll([
        LabeledField(
          controller: _label,
          label: tm.label,
          helperText: tm.labelPlaceholder,
          maxLength: _maxLabel,
        ),
        gap16,
        Text(tm.recommend, style: Theme.of(context).textTheme.titleSmall),
        FutureBuilder<List<Json>>(
          future: _groups,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const LoadingView();
            }
            if (snap.hasError) {
              return Row(
                children: [
                  Expanded(child: Text(tm.groupsFailed)),
                  TextButton(
                    onPressed: () => setState(() {
                      _groups = _loadGroups();
                    }),
                    child: Text(tc.tryAgain),
                  ),
                ],
              );
            }
            return Column(
              children: [
                for (final g in snap.data!) _groupTile(context, tm, g),
              ],
            );
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _notify,
          onChanged: (v) => setState(() => _notify = v),
          title: Text(tm.notifySignups),
          subtitle: Text(tm.notifySignupsHint),
        ),
        Text(tm.groupsFixed, style: Theme.of(context).textTheme.bodySmall),
        if (_error != null) ...[gap12, ErrorLine(_error!)],
        gap16,
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(_busy ? tm.creating : tm.create),
          ),
        ),
      ]);
    }
    return Scaffold(
      appBar: AppBar(
        title: barTitle(context, Text(_made ? tm.title : tm.createLink)),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => ListView(
          padding: listPadding(context, constraints.maxWidth),
          children: [
            SkinPageHeading(_made ? tm.title : tm.createLink),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _groupTile(BuildContext context, InviterMessages tm, Json g) {
    final id = g['id'] is int ? g['id'] as int : 0;
    final membersOnly = g['audience'] == 'members_only';
    final checked = _ids.contains(id);
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      value: checked,
      title: Text('${g['name'] ?? ''}'),
      subtitle: membersOnly ? Text(tm.membersOnly) : null,
      onChanged: membersOnly || (!checked && _ids.length >= _maxGroups)
          ? null
          : (v) => setState(() => v == true ? _ids.add(id) : _ids.remove(id)),
    );
  }
}

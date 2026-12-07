import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/config.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/messages/messages_api.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/features/messages/participants.dart';
import 'package:priota/features/messages/widgets/participant_picker.dart';
import 'package:priota/l10n/theta/c_post.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/l10n/theta/dms_compose.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';

/// What `?del=` may carry: one of Theta's own post or group addresses.
String? sharedPathFrom(String? raw) =>
    raw != null && RegExp(r'^/(?:opslag/\d+|grupper/[^/?#\s]+)$').hasMatch(raw)
    ? raw
    : null;

/// The shared link added to a draft, once, after a blank line.
String? draftWithLink(String draft, String link) {
  if (draft.split(RegExp(r'\s+')).contains(link)) return null;
  return draft.trim().isNotEmpty ? '${draft.trimRight()}\n\n$link ' : '$link ';
}

/// The people of the newest 1:1s, for "Seneste" (`recentPeople` upstream).
List<UserSummary> recentPeople(
  List<Conversation> convs, {
  bool offerSelf = false,
  int max = 12,
}) {
  final seen = <int>{};
  final out = <UserSummary>[];
  for (final c in convs) {
    if (c.isGroup || c.isRequest) continue;
    UserSummary? u;
    if (c.isSelfConversation) {
      if (offerSelf) u = c.self;
    } else {
      for (final p in c.participants) {
        if (!p.isSelf) {
          u = p.user;
          break;
        }
      }
    }
    if (u != null && seen.add(u.id)) out.add(u);
    if (out.length == max) break;
  }
  return out;
}

/// `/beskeder/send?del=/opslag/5[&blandt=haven]`: "Send som besked" as a
/// page (`SendPostForm` upstream): who to, the message with the link in it,
/// and Send. A members-only post is offered to its group's members only.
class SendScreen extends StatefulWidget {
  const SendScreen({super.key, this.query = const {}});

  final Map<String, String> query;

  @override
  State<SendScreen> createState() => _SendScreenState();
}

class _SendScreenState extends State<SendScreen> {
  late final String? _path = sharedPathFrom(widget.query['del']);
  late final String? _blandt = (widget.query['blandt'] ?? '').isEmpty
      ? null
      : widget.query['blandt'];
  final _text = TextEditingController();
  final _key = const Uuid().v4();

  bool _groupWaiting = false;
  Group? _members;
  List<UserSummary> _offered = const [];
  bool _offeredLoading = true;

  List<UserSummary> _to = [];
  int _gen = 0;
  bool _lookingUp = false;
  int? _current;
  int? _rejoinId;
  bool _rejoining = false;
  bool _sending = false;
  String? _error;

  String get _link => '$kThetaUrl$_path';

  @override
  void initState() {
    super.initState();
    if (_path != null) _text.text = draftWithLink('', _link) ?? _link;
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _boot() async {
    if (_path == null) return;
    final api = AppScope.api(context);
    final me = AppScope.read(context).me;
    if (_blandt != null) {
      setState(() => _groupWaiting = true);
      try {
        final g = await api.group(_blandt);
        if (!mounted) return;
        final active = g.membershipStatus == 'active';
        setState(() {
          _members = active ? g : null;
          _groupWaiting = false;
        });
        if (!active) return;
        final page = await api.groupRecipients(g.slug);
        if (!mounted) return;
        setState(() {
          _offered = page.items
              .map((r) => r.user)
              .where((u) => u.id != me?.id && !u.isBot)
              .toList();
          _offeredLoading = false;
        });
      } catch (_) {
        if (mounted) {
          setState(() {
            _groupWaiting = false;
            _offeredLoading = false;
          });
        }
      }
      return;
    }
    try {
      final page = await api.inbox();
      if (!mounted) return;
      setState(() {
        _offered = recentPeople(page.items, offerSelf: true);
        _offeredLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _offeredLoading = false);
    }
  }

  Future<void> _setTo(List<UserSummary> next) async {
    final gen = ++_gen;
    setState(() {
      _to = next;
      _current = null;
      _rejoinId = null;
      _lookingUp = next.isNotEmpty;
      _error = null;
    });
    if (next.isEmpty) return;
    final api = AppScope.api(context);
    try {
      int? current;
      int? left;
      if (next.length == 1) {
        final m = await api.userMessaging(next.first.id);
        current = m.conversationId;
        left = m.leftConversationId;
      } else {
        final w = await api.conversationsWith(next.map((u) => u.id).toList());
        current = w.conversationId;
        left = w.leftConversationId;
      }
      if (!mounted || gen != _gen) return;
      setState(() {
        _current = current;
        _rejoinId = current == null ? left : null;
        _lookingUp = false;
      });
    } on ApiException {
      if (mounted && gen == _gen) setState(() => _lookingUp = false);
    }
  }

  Future<void> _rejoin() async {
    final id = _rejoinId;
    if (id == null) return;
    setState(() => _rejoining = true);
    try {
      await AppScope.api(context).rejoinConversation(id);
      if (!mounted) return;
      setState(() {
        _current = id;
        _rejoinId = null;
        _rejoining = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _rejoining = false);
      showToast(context, DmsComposeMessages.of(context).rejoinFailed);
    }
  }

  Future<void> _send() async {
    if (_to.isEmpty || _lookingUp || _sending) return;
    final api = AppScope.api(context);
    final tp = CPostMessages.of(context);
    final td = DmsMessages.of(context);
    final me = AppScope.read(context).me;
    final body = _text.text.trim().isEmpty ? _link : _text.text.trim();
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      if (_current != null) {
        await api.postMessage(
          _current!,
          bodyMarkdown: body,
          idempotencyKey: _key,
        );
      } else {
        await api.startConversation(
          recipientUserIds: _to.map((u) => u.id).toList(),
          bodyMarkdown: body,
          idempotencyKey: _key,
        );
      }
      if (!mounted) return;
      final toSelf = _to.length == 1 && _to.first.id == me?.id;
      showToast(
        context,
        _to.length > 1
            ? tp.sentToMany(_to.length)
            : tp.sentTo(toSelf ? tp.yourself : personName(_to.first, td)),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/feed');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = e.message.isEmpty
            ? DmsComposeMessages.of(context).sendFailed
            : e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tp = CPostMessages.of(context);
    final t = DmsComposeMessages.of(context);
    final td = DmsMessages.of(context);
    final c = CommonMessages.of(context);
    final theme = Theme.of(context);
    final me = AppScope.of(context).me;
    final path = _path;
    final title = path != null && path.startsWith('/grupper/')
        ? tp.sendGroupAsMessage
        : tp.sendPostAsMessage;

    Widget body;
    if (path == null) {
      body = EmptyView(text: t.shareRefused);
    } else if (_groupWaiting) {
      body = const LoadingView();
    } else if (_blandt != null && _members == null) {
      body = EmptyView(text: t.membersOnlyUnavailable);
    } else {
      final self = me != null && _members == null
          ? UserSummary(id: me.id, name: me.name, avatar: me.avatar)
          : null;
      final picked = _to.map((u) => u.id).toSet();
      final listed = _offered
          .where(
            (u) => !picked.contains(u.id) && (u.id != self?.id || _to.isEmpty),
          )
          .toList();
      final sole = _to.length == 1 ? _to.first : null;
      final toSelf = sole != null && sole.id == me?.id;
      String nameOf(UserSummary u) =>
          u.id == self?.id ? yourselfLabel(u, td) : personName(u, td);

      body = LayoutBuilder(
        builder: (context, constraints) => ListView(
          padding: readablePadding(
            constraints.maxWidth,
            vertical: 12,
          ).add(const EdgeInsets.symmetric(horizontal: 16)),
          children: [
            ParticipantPicker(
              value: _to,
              onChanged: _setTo,
              excludeIds: me != null && self == null ? [me.id] : const [],
              self: self,
              inGroup: _members?.slug,
            ),
            if (_offeredLoading)
              const LoadingView()
            else if (listed.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                _members != null
                    ? t.groupMembers(_members!.name)
                    : tp.recentPeople,
                style: theme.textTheme.titleSmall,
              ),
              for (final u in listed)
                ListTile(
                  dense: true,
                  leading: UserAvatar(
                    avatar: u.avatar,
                    name: nameOf(u),
                    size: 32,
                  ),
                  title: Text(nameOf(u)),
                  onTap: () =>
                      _setTo([..._to.where((x) => x.id != self?.id), u]),
                ),
            ],
            const SizedBox(height: 16),
            if (_rejoinId != null)
              FilledButton(
                onPressed: _rejoining ? null : _rejoin,
                child: Text(t.returnToConversation),
              )
            else ...[
              SubmitOnEnter(
                onSubmit: _send,
                child: TextField(
                  controller: _text,
                  minLines: 3,
                  maxLines: 8,
                  decoration: InputDecoration(
                    labelText: tp.sendMessageLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: _to.isEmpty || _lookingUp || _sending
                      ? null
                      : _send,
                  child: Text(
                    sole != null
                        ? tp.sendToName(
                            toSelf
                                ? tp.yourself
                                : firstName(personName(sole, td)),
                          )
                        : c.send,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: body,
    );
  }
}

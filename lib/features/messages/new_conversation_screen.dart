import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/theme/skin_widgets.dart';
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
import 'package:priota/features/messages/widgets/add_participants.dart';
import 'package:priota/features/messages/widgets/composer.dart';
import 'package:priota/features/messages/widgets/participant_picker.dart';
import 'package:priota/l10n/theta/dm_invite.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/l10n/theta/dms_compose.dart';
import 'package:priota/l10n/theta/stranger_dms.dart';
import 'package:priota/l10n/theta/verification_gate.dart';
import 'package:priota/ui/states.dart';

/// What "Send som besked" and "Skriv til deltagerne" send: the note, then
/// the link; a blank note sends the bare link (`shareMessage` upstream).
String shareMessage(String link, String note) {
  final text = note.trim();
  return text.isEmpty ? link : '$text\n\n$link';
}

/// `/beskeder/ny` (`NewConversation` upstream): pick people, see whether a
/// conversation with exactly them exists (then go there, or rejoin it), and
/// write the first message.
///
///   ?til-id=7            one person picked to start with
///   ?til-ids=7,9         several
///   ?opslag=5            a post's participants, the post's link sent along
///   ?gruppe=haven        a group's members offered, "Vælg alle"
class NewConversationScreen extends StatefulWidget {
  const NewConversationScreen({super.key, this.query = const {}});

  final Map<String, String> query;

  @override
  State<NewConversationScreen> createState() => _NewConversationScreenState();
}

class _NewConversationScreenState extends State<NewConversationScreen> {
  List<UserSummary>? _chosen;
  List<UserSummary> _prefilled = const [];
  bool _resolving = false;

  int? _opslag;
  PostParticipants? _fromPost;
  Object? _fromPostError;
  bool _postPending = false;

  Group? _group;
  List<UserSummary> _groupMembers = const [];

  // What is known about the people picked.
  int _lookupGen = 0;
  bool _lookingUp = false;
  UserMessaging? _messaging;
  ConversationsWith? _with;
  List<String> _requestedNames = const [];
  bool _rejoining = false;

  bool get _severalPrefilled => widget.query.containsKey('til-ids');

  List<UserSummary> get _recipients =>
      _chosen ?? _fromPost?.users ?? _prefilled;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    final raw = widget.query['opslag'];
    _opslag = raw != null && RegExp(r'^\d+$').hasMatch(raw)
        ? int.parse(raw)
        : null;
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    final ids = _severalPrefilled
        ? parseRecipientIds(widget.query['til-ids']).take(kMaxOthers).toList()
        : parseRecipientIds(widget.query['til-id']).take(1).toList();
    final futures = <Future<void>>[];
    if (ids.isNotEmpty) {
      setState(() => _resolving = true);
      futures.add(() async {
        final found = <UserSummary>[];
        for (final id in ids) {
          try {
            found.add(await _api.userSummary(id));
          } catch (_) {}
        }
        if (!mounted) return;
        setState(() {
          _prefilled = found;
          _resolving = false;
        });
      }());
    }
    if (_opslag != null) {
      setState(() => _postPending = true);
      futures.add(() async {
        try {
          final p = await _api.postParticipants(_opslag!);
          if (!mounted) return;
          if (p.conversationId != null) {
            context.pushReplacement('/beskeder/${p.conversationId}');
            return;
          }
          setState(() {
            _fromPost = p;
            _postPending = false;
          });
        } catch (e) {
          if (mounted) {
            setState(() {
              _fromPostError = e;
              _postPending = false;
            });
          }
        }
      }());
    }
    final gruppe = widget.query['gruppe'];
    if (gruppe != null && gruppe.isNotEmpty) {
      futures.add(() async {
        try {
          final g = await _api.group(gruppe);
          if (!mounted || g.membershipStatus != 'active') return;
          setState(() => _group = g);
          if (g.memberCount <= kMaxParticipants) {
            final page = await _api.groupRecipients(g.slug);
            if (!mounted) return;
            setState(
              () => _groupMembers = page.items.map((r) => r.user).toList(),
            );
          }
        } catch (_) {}
      }());
    }
    await Future.wait(futures);
    if (mounted) _lookup(openAtOnce: true);
  }

  void _setChosen(List<UserSummary> v) {
    setState(() => _chosen = v);
    _lookup();
  }

  /// Ask whether a conversation with exactly these people exists.
  Future<void> _lookup({bool openAtOnce = false}) async {
    final gen = ++_lookupGen;
    final people = _recipients;
    final me = AppScope.read(context).me;
    final td = DmsMessages.of(context);
    setState(() {
      _messaging = null;
      _with = null;
      _requestedNames = const [];
      _lookingUp = people.isNotEmpty;
    });
    if (people.isEmpty) return;
    try {
      if (people.length == 1) {
        final m = await _api.userMessaging(people.first.id);
        if (!mounted || gen != _lookupGen) return;
        final toSelf = me != null && people.first.id == me.id;
        final opens =
            (openAtOnce && _chosen == null && !_severalPrefilled) || toSelf;
        if (opens && m.conversationId != null && _opslag == null) {
          context.pushReplacement('/beskeder/${m.conversationId}');
          return;
        }
        setState(() {
          _messaging = m;
          _lookingUp = false;
        });
      } else {
        final others = people.where((u) => u.id != me?.id).toList();
        final w = await _api.conversationsWith(
          people.map((u) => u.id).toList(),
        );
        final names = <String>[];
        for (final u in others) {
          try {
            final m = await _api.userMessaging(u.id);
            if (m.firstMessageIsRequest) {
              names.add(firstName(personName(u, td)));
            }
          } catch (_) {}
        }
        if (!mounted || gen != _lookupGen) return;
        setState(() {
          _with = w;
          _requestedNames = names;
          _lookingUp = false;
        });
      }
    } on ApiException {
      if (mounted && gen == _lookupGen) setState(() => _lookingUp = false);
    }
  }

  Future<void> _send(ComposedMessage composed) async {
    final t = DmsComposeMessages.of(context);
    final people = _recipients;
    if (people.isEmpty) throw ApiException(0, 'pickRecipient', t.pickRecipient);
    final postLink = _opslag != null ? '$kThetaUrl/opslag/$_opslag' : null;
    final body = postLink != null
        ? shareMessage(postLink, composed.text)
        : composed.text;
    try {
      final c = await _api.startConversation(
        recipientUserIds: people.map((u) => u.id).toList(),
        bodyMarkdown: body,
        idempotencyKey: const Uuid().v4(),
      );
      final group = _group;
      if (group != null && _allPicked) {
        try {
          await _api.renameConversation(c.id, group.name);
        } catch (_) {}
      }
      if (!mounted) return;
      unawaited(AppScope.read(context).refreshMe());
      context.pushReplacement(
        '/beskeder/${c.id}',
        extra: ConversationAfterSend(c, body),
      );
    } on ApiException catch (e) {
      throw ApiException(
        e.status,
        e.code,
        e.message.isEmpty ? t.sendFailed : e.message,
      );
    }
  }

  bool get _allPicked {
    final picked = _recipients.map((u) => u.id).toSet();
    return _group != null &&
        _groupMembers.isNotEmpty &&
        picked.length > 1 &&
        _groupMembers.every((u) => u.isBot || picked.contains(u.id));
  }

  Future<void> _rejoin(int id) async {
    setState(() => _rejoining = true);
    try {
      await _api.rejoinConversation(id);
      if (mounted) context.pushReplacement('/beskeder/$id');
    } catch (_) {
      if (!mounted) return;
      setState(() => _rejoining = false);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(DmsComposeMessages.of(context).rejoinFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = DmsComposeMessages.of(context);
    final td = DmsMessages.of(context);
    final ts = StrangerDmsMessages.of(context);
    final tv = VerificationGateMessages.of(context);
    final theme = Theme.of(context);
    final me = AppScope.of(context).me;
    final people = _recipients;
    final sole = people.length == 1 ? people.first : null;
    final soleName = sole == null ? '' : firstName(personName(sole, td));
    final toSelf = sole != null && me != null && sole.id == me.id;
    final m = _messaging;
    final refused = sole != null && m != null && !m.canMessage;
    final existing = sole != null ? m?.conversationId : _with?.conversationId;
    final left = existing == null
        ? (sole != null ? m?.leftConversationId : _with?.leftConversationId)
        : null;
    final awaiting = _resolving || _postPending || _lookingUp;
    final firstContact =
        sole != null && m != null && !toSelf && m.firstMessageIsRequest;
    final startWithLink =
        people.isEmpty &&
        _opslag == null &&
        (widget.query['gruppe'] ?? '').isEmpty &&
        !awaiting;
    final composing = left == null && existing == null && !refused && !awaiting;
    final picked = people.map((u) => u.id).toSet();
    final addable = people.length < kMaxOthers
        ? _groupMembers
              .where((u) => !u.isBot && !picked.contains(u.id))
              .toList()
        : const <UserSummary>[];
    final self = me != null && _group == null
        ? UserSummary(id: me.id, name: me.name, avatar: me.avatar)
        : null;

    final notes = <Widget>[];
    if (_opslag != null && _fromPostError != null) {
      notes.add(
        Text(
          _fromPostError is ApiException
              ? (_fromPostError as ApiException).message
              : td.threadFailed,
          style: TextStyle(color: theme.colorScheme.error),
        ),
      );
    } else if (_fromPost != null) {
      notes.add(
        Text(
          t.postParticipants(_fromPost!.total - _fromPost!.users.length),
          style: theme.textTheme.bodySmall,
        ),
      );
    } else if (_group != null) {
      notes.add(
        Text(t.groupMembers(_group!.name), style: theme.textTheme.bodySmall),
      );
    }

    Widget? state;
    if (startWithLink) {
      state = const _StartWithLink();
    } else if (left != null) {
      state = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FilledButton(
            onPressed: _rejoining ? null : () => _rejoin(left),
            child: Text(t.returnToConversation),
          ),
        ],
      );
    } else if (awaiting) {
      state = const LoadingView();
    } else if (existing != null) {
      state = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.alreadyHaveConversation),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => context.pushReplacement('/beskeder/$existing'),
            child: Text(t.goToConversation),
          ),
        ],
      );
    } else if (refused) {
      state = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.cantWriteTo(soleName), style: theme.textTheme.titleSmall),
          Text(
            m.reason == 'recipient_setting'
                ? ts.onlySharedGroups(soleName)
                : t.noSharedGroup,
          ),
        ],
      );
    } else if (sole != null && (m?.recipientReadOnly ?? false)) {
      state = Text(tv.recipientReadOnly(soleName));
    } else if (firstContact) {
      state = Text(t.requestNotice(soleName));
    } else if (composing && _requestedNames.isNotEmpty) {
      state = Text(t.groupRequestNotice(_requestedNames));
    }

    return Scaffold(
      appBar: AppBar(title: barTitle(context, Text(t.title))),
      body: LayoutBuilder(
        builder: (context, constraints) => Column(
          children: [
            Expanded(
              child: ListView(
                padding: listPadding(
                  context,
                  constraints.maxWidth,
                  vertical: 12,
                ),
                children: [
                  SkinPageHeading(t.title),
                  if (addable.isNotEmpty)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => _setChosen(
                          [...people, ...addable].take(kMaxOthers).toList(),
                        ),
                        child: Text(t.selectAll),
                      ),
                    ),
                  ParticipantPicker(
                    value: people,
                    onChanged: _setChosen,
                    autofocus:
                        !widget.query.containsKey('til-id') &&
                        !_severalPrefilled &&
                        _opslag == null,
                    inGroup: _group?.slug,
                    self: self,
                  ),
                  const SizedBox(height: 8),
                  ...notes,
                  if (state != null) ...[const SizedBox(height: 16), state],
                ],
              ),
            ),
            if (composing && !startWithLink)
              Material(
                elevation: 3,
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: kReadableWidth,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MessageComposerBar(
                              onSend: _send,
                              allowEmpty: _opslag != null,
                              autofocus: _prefilled.isNotEmpty,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                t.attachLater,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Nobody picked: a group conversation for people not on Theta yet, filled
/// by its invite link (`StartWithLink` upstream).
class _StartWithLink extends StatefulWidget {
  const _StartWithLink();

  @override
  State<_StartWithLink> createState() => _StartWithLinkState();
}

class _StartWithLinkState extends State<_StartWithLink> {
  final _name = TextEditingController();
  final _key = const Uuid().v4();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final ti = DmInviteMessages.of(context);
    try {
      final name = _name.text.trim();
      final c = await AppScope.api(context).startConversation(
        recipientUserIds: const [],
        startAsGroup: true,
        name: name.isEmpty ? null : name,
        idempotencyKey: _key,
      );
      if (!mounted) return;
      await showAddParticipants(
        context,
        c,
        linkAtOnce: true,
        closeLabel: ti.goToConversation,
      );
      if (mounted) context.pushReplacement('/beskeder/${c.id}');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message.isEmpty ? ti.newGroupFailed : e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ti = DmInviteMessages.of(context);
    final theme = Theme.of(context);
    return PanelCard(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(ti.newGroupTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(ti.newGroupBody),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              maxLength: 80,
              onSubmitted: (_) => _create(),
              decoration: InputDecoration(
                labelText: ti.newGroupName,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            if (_error != null)
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: _busy ? null : _create,
                child: Text(_busy ? ti.newGroupCreating : ti.newGroupCreate),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

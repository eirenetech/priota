import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/messages/messages_api.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/features/messages/participants.dart';
import 'package:priota/features/messages/thread_controller.dart';
import 'package:priota/features/messages/widgets/add_participants.dart';
import 'package:priota/features/messages/widgets/composer.dart';
import 'package:priota/features/messages/widgets/conversation_actions.dart';
import 'package:priota/features/messages/widgets/message_bubble.dart';
import 'package:priota/features/messages/widgets/report_dialog.dart';
import 'package:priota/features/messages/widgets/request_view.dart';
import 'package:priota/l10n/app/messages.dart';
import 'package:priota/l10n/theta/c_unread.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/l10n/theta/dms_bubble.dart';
import 'package:priota/l10n/theta/dms_menu.dart';
import 'package:priota/l10n/theta/verification_gate.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/post_parts.dart';
import 'package:priota/ui/states.dart';
import 'package:priota/theme/skin_widgets.dart';

/// A new timestamp shows after this long, even within one person's run.
const _timestampStale = Duration(minutes: 5);

bool _startsRun(Message? prev, Message m) =>
    prev == null ||
    prev.author?.id != m.author?.id ||
    prev.importedAuthorName != m.importedAuthorName ||
    prev.kind == 'system';

/// `/beskeder/:id`: one conversation (`ConversationThread` upstream).
///
/// Loads from the id alone; [initial] (the inbox row) shows at once. With
/// [findMessageId] (`?besked=`, a search hit) it opens at that message.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    super.key,
    required this.conversationId,
    this.initial,
    this.afterSend,
    this.findMessageId,
    this.pollInterval,
    this.embedded = false,
  });

  final int conversationId;
  final Conversation? initial;
  final ConversationAfterSend? afterSend;
  final int? findMessageId;

  /// Overrides the server's pace (tests).
  final Duration? pollInterval;

  /// Shown in the right pane beside the inbox (two panes, studio skins):
  /// a header row instead of a page with its own app bar.
  final bool embedded;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

enum _MenuItem {
  mute,
  unmute,
  postCardPush,
  rename,
  add,
  markUnread,
  block,
  unblock,
  report,
  leave,
}

class _ConversationScreenState extends State<ConversationScreen>
    with WidgetsBindingObserver {
  late Conversation? _c = widget.initial;
  Object? _convError;
  late final ThreadController _thread;
  final _scroll = ScrollController();
  final _composer = GlobalKey<MessageComposerBarState>();
  final _foundKey = GlobalKey();
  Message? _replyingTo;
  int? _editingId;
  int _lastMarked = 0;
  int _lastReactionTotal = 0;
  UserMessaging? _otherMessaging;
  bool? _blocked;
  bool _foundShown = false;

  ApiClient get _api => AppScope.api(context);
  int get _id => widget.conversationId;

  late bool _waitingForSentThread = widget.afterSend != null;
  bool _sentThreadLoadFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(_onScroll);
    _thread = ThreadController(
      api: AppScope.api(context),
      conversationId: _id,
      fallbackPoll: widget.pollInterval ?? const Duration(seconds: 3),
      recoverInitialRead: widget.afterSend != null,
    )..onRosterChanged = _reloadConversation;
    _thread.addListener(_onThread);
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _thread.removeListener(_onThread);
    _thread.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    if (state == AppLifecycleState.resumed) {
      if (!_waitingForSentThread || _sentThreadLoadFailed) {
        _thread.poll();
        _thread.start();
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _thread.stop();
    }
  }

  Future<void> _start() async {
    if (!mounted) return;
    if (_waitingForSentThread) {
      if (_sentThreadLoadFailed && _thread.loading) return;
      _thread.stop();
      setState(() => _sentThreadLoadFailed = false);
      final ready = await _loadSentThread();
      if (!mounted) return;
      setState(() {
        _waitingForSentThread = !ready;
        _sentThreadLoadFailed = !ready;
      });
      if (ready) _finishOpeningSentThread();
      if (!ready && !_thread.canRetryRead) return;
    } else {
      await _loadThread();
      if (!mounted) return;
      _checkOther();
    }
    _thread.start();
  }

  Future<void> _loadThread() => Future.wait([
    _reloadConversation(),
    widget.findMessageId != null
        ? _thread.openAround(widget.findMessageId!)
        : _thread.load(),
  ]);

  Future<bool> _loadSentThread() async {
    for (final delay in const [0, 250, 500, 1000]) {
      if (delay > 0) await Future<void>.delayed(Duration(milliseconds: delay));
      if (!mounted) return false;
      await _thread.load();
      if (!mounted) return false;
      if (_sentThreadReadable) return true;
      if (!_thread.canRetryRead) return false;
    }
    return false;
  }

  bool get _sentThreadReadable =>
      !_thread.loading &&
      _thread.error == null &&
      (_thread.messages.isNotEmpty || _c?.state == 'declined');

  void _finishOpeningSentThread() {
    // The creation response already supplies the conversation and its ID.
    _markRead();
    unawaited(_reloadConversation());
    unawaited(_checkOther());
  }

  bool _isNotFound(Object error) =>
      error is ApiException &&
      (error.code == 'notFound' || error.status == 404);

  bool _threadReady = false;

  Future<void> _reloadConversation() async {
    try {
      final c = await _api.conversation(_id);
      if (!mounted) return;
      setState(() {
        _c = c;
        _convError = null;
      });
      _markRead();
    } catch (e) {
      if (!mounted) return;
      setState(() => _convError = e);
    }
  }

  /// A 1:1 with a person (not a bot): whether they can answer yet, and
  /// whether the viewer has blocked them (for the menu).
  Future<void> _checkOther() async {
    final other = _soleOther;
    if (other == null) return;
    try {
      final m = await _api.userMessaging(other.id);
      if (mounted) setState(() => _otherMessaging = m);
    } catch (_) {}
    try {
      final b = await _api.isBlocked(other.id);
      if (mounted) setState(() => _blocked = b);
    } catch (_) {}
  }

  UserSummary? get _soleOther {
    final c = _c;
    if (c == null || c.isGroup) return null;
    final others = otherParticipants(c.participants);
    return others.length == 1 && !others.first.isBot ? others.first : null;
  }

  void _onThread() {
    if (!mounted) return;
    _threadReady = true;
    final recovered =
        _waitingForSentThread && _sentThreadLoadFailed && _sentThreadReadable;
    setState(() {
      if (recovered) {
        _waitingForSentThread = false;
        _sentThreadLoadFailed = false;
      }
    });
    if (recovered) {
      _finishOpeningSentThread();
    } else {
      _markRead();
    }
    if (widget.findMessageId != null && !_foundShown && !_thread.loading) {
      _foundShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToFound());
    }
  }

  Future<void> _scrollToFound() async {
    for (var i = 0; i < 30 && mounted; i++) {
      final ctx = _foundKey.currentContext;
      if (ctx != null && ctx.mounted) {
        await Scrollable.ensureVisible(ctx, alignment: 0.5);
        return;
      }
      if (!_scroll.hasClients) return;
      final p = _scroll.position;
      if (p.pixels >= p.maxScrollExtent) return;
      _scroll.jumpTo((p.pixels + 400).clamp(0, p.maxScrollExtent));
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  void _markRead() {
    if (_waitingForSentThread) return;
    final c = _c;
    final newest = _thread.newestId;
    if (c == null || newest == null || c.isRequest || _thread.away) return;
    // A reaction to one of mine is "activity" too (hasUnseenActivity): seen
    // here, it is read, as upstream marks it.
    var reactions = 0;
    for (final m in _thread.messages) {
      if (!m.isMine) continue;
      for (final r in m.reactions.counts) {
        reactions += r.count;
      }
    }
    final reacted = reactions > _lastReactionTotal;
    _lastReactionTotal = reactions;
    if (newest <= _lastMarked && !reacted) return;
    _lastMarked = newest;
    final auth = AppScope.read(context);
    _api.markRead(_id, newest).then((_) => auth.refreshMe()).catchError((_) {});
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    // Reversed: the top of the thread is the far end.
    if (p.pixels >= p.maxScrollExtent - 300) _thread.loadOlder();
    if (_thread.away && p.pixels <= 200) _thread.loadNewer();
  }

  // ---- sending ----

  Future<void> _send(ComposedMessage composed) async {
    if (_thread.away) await _thread.toNewest();
    final reply = _replyingTo;
    final sent = await _api.postMessage(
      _id,
      bodyMarkdown: composed.text,
      replyToMessageId: reply?.id,
      attachments: composed.attachments,
      idempotencyKey: const Uuid().v4(),
    );
    if (!mounted) return;
    _thread.addSent(sent.message);
    setState(() => _replyingTo = null);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    if (sent.accepted) unawaited(_reloadConversation());
  }

  // ---- one message ----

  Future<void> _onAction(Message m, MessageAction a) async {
    final tb = DmsBubbleMessages.of(context);
    switch (a) {
      case MessageAction.react:
        final emoji = await _pickEmoji();
        if (emoji != null) {
          final mine = m.reactions.counts.any(
            (r) => r.emoji == emoji && r.mine,
          );
          await _toggleReaction(m, emoji, mine);
        }
      case MessageAction.reply:
        setState(() => _replyingTo = m);
        _composer.currentState?.focus();
      case MessageAction.copy:
        await Clipboard.setData(ClipboardData(text: m.plainText));
        if (mounted) showToast(context, CommonMessages.of(context).copied);
      case MessageAction.edit:
        setState(() => _editingId = m.id);
      case MessageAction.delete:
        final ok = await showConfirmDialog(
          context,
          title: tb.deleteConfirmTitle,
          body: tb.deleteConfirmBody,
          confirmLabel: CommonMessages.of(context).delete,
          destructive: true,
        );
        if (!ok || !mounted) return;
        try {
          await _api.deleteMessage(m.id);
          _thread.removeMessage(m.id);
        } catch (_) {
          if (mounted) showToast(context, tb.deleteFailed);
        }
      case MessageAction.report:
        await _report(m.author?.id);
      case MessageAction.reactors:
        await _showReactors(m);
    }
  }

  Future<String?> _pickEmoji() => showModalBottomSheet<String>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            for (final e in kQuickEmojis)
              IconButton(
                tooltip: e,
                onPressed: () => Navigator.pop(ctx, e),
                icon: Text(e, style: const TextStyle(fontSize: 30)),
              ),
          ],
        ),
      ),
    ),
  );

  Future<void> _toggleReaction(Message m, String emoji, bool mine) async {
    try {
      final reactions = mine
          ? await _api.removeReaction(m.id, emoji)
          : await _api.addReaction(m.id, emoji);
      _thread.patchReactions(m.id, reactions);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _saveEdit(Message m, String text) async {
    final updated = await _api.editMessage(m.id, text);
    _thread.replaceMessage(updated);
    if (mounted) setState(() => _editingId = null);
  }

  Future<void> _showReactors(Message m) async {
    final td = DmsMessages.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: AsyncView<List<Reactor>>(
          load: () async => (await _api.reactors(m.id)).items,
          builder: (ctx, list) => ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  MessagesAppMessages.of(ctx).whoReacted,
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
              ),
              for (final r in list)
                ListTile(
                  leading: UserAvatar(
                    avatar: r.user.avatar,
                    name: personName(r.user, td),
                    size: 32,
                  ),
                  title: Text(personName(r.user, td)),
                  trailing: Text(r.emoji, style: const TextStyle(fontSize: 20)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _report(int? userId) async {
    final result = await showReportPersonDialog(
      context,
      conversationId: _id,
      userId: userId,
      defaultBlock: false,
    );
    if (result != null && result.blocked && mounted) _gone();
  }

  void _gone() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/beskeder');
    }
  }

  // ---- the conversation's ⋮ ----

  Future<void> _onMenu(_MenuItem item) async {
    final c = _c;
    if (c == null) return;
    final td = DmsMessages.of(context);
    final tm = DmsMenuMessages.of(context);
    switch (item) {
      case _MenuItem.mute:
        if (await pickMuteAndApply(context, c)) await _reloadConversation();
      case _MenuItem.unmute:
        if (await unmuteAndReport(context, c)) await _reloadConversation();
      case _MenuItem.postCardPush:
        try {
          await _api.setPostCardPush(c.id, !(c.postCardPush ?? false));
          await _reloadConversation();
        } catch (_) {
          if (mounted) showToast(context, tm.muteFailed);
        }
      case _MenuItem.rename:
        final renamed = await renameDialog(
          context,
          c,
          placeholder: conversationTitle(c, td, ignoreName: true),
        );
        if (renamed != null && mounted) setState(() => _c = renamed);
      case _MenuItem.add:
        final updated = await showAddParticipants(context, c);
        if (updated != null && mounted) setState(() => _c = updated);
      case _MenuItem.markUnread:
        try {
          await _api.markUnread(c.id);
          if (mounted) _gone();
        } catch (e) {
          if (mounted) showError(context, e);
        }
      case _MenuItem.block:
        final other = _soleOther;
        if (other == null) return;
        if (await confirmAndBlock(context, other.id, personName(other, td))) {
          if (mounted) _gone();
        }
      case _MenuItem.unblock:
        final other = _soleOther;
        if (other == null) return;
        try {
          await _api.unblockUser(other.id);
          if (mounted) setState(() => _blocked = false);
        } catch (_) {
          if (mounted) showToast(context, tm.unblockFailed);
        }
      case _MenuItem.report:
        final others = otherParticipants(c.participants);
        if (c.isGroup) {
          final who = await showActionSheet<int>(
            context,
            title: tm.whomToReport,
            actions: [
              for (final u in others)
                SheetAction(value: u.id, label: personName(u, td)),
            ],
          );
          if (who != null && mounted) await _report(who);
        } else {
          final sender = c.addedBy;
          final target = sender != null && others.any((u) => u.id == sender.id)
              ? sender
              : (others.isEmpty ? null : others.first);
          await _report(target?.id);
        }
      case _MenuItem.leave:
        if (await confirmAndLeave(context, c)) {
          if (mounted) _gone();
        }
    }
  }

  List<PopupMenuEntry<_MenuItem>> _menuItems(Conversation c) {
    final tm = DmsMenuMessages.of(context);
    final tu = CUnreadMessages.of(context);
    final unmute = unmuteLabel(context, c);
    final canBlock = !c.isGroup && _soleOther != null;
    return [
      if (c.canDo('mute'))
        unmute != null
            ? PopupMenuItem(value: _MenuItem.unmute, child: Text(unmute))
            : PopupMenuItem(value: _MenuItem.mute, child: Text(tm.mute)),
      if (c.postCardPush != null)
        CheckedPopupMenuItem(
          value: _MenuItem.postCardPush,
          checked: c.postCardPush!,
          child: Text(tm.postCardPush),
        ),
      if (c.canDo('rename'))
        PopupMenuItem(
          value: _MenuItem.rename,
          child: Text(c.name != null ? tm.rename : tm.giveName),
        ),
      if (canAddAnyone(c))
        PopupMenuItem(value: _MenuItem.add, child: Text(tm.addParticipants)),
      if (!c.isRequest && c.canDo('markUnread'))
        PopupMenuItem(value: _MenuItem.markUnread, child: Text(tu.markUnread)),
      if (canBlock || c.canDo('report') || c.canDo('leave'))
        const PopupMenuDivider(),
      if (canBlock)
        _blocked == true
            ? PopupMenuItem(value: _MenuItem.unblock, child: Text(tm.unblock))
            : PopupMenuItem(value: _MenuItem.block, child: Text(tm.blockUser)),
      if (c.canDo('report'))
        PopupMenuItem(
          value: _MenuItem.report,
          child: Text(c.isGroup ? tm.reportParticipant : tm.reportSpam),
        ),
      if (c.canDo('leave'))
        PopupMenuItem(
          value: _MenuItem.leave,
          child: Text(tm.leaveConversation),
        ),
    ];
  }

  // ---- build ----

  PreferredSizeWidget _appBar(Conversation? c) {
    final td = DmsMessages.of(context);
    final leading = widget.embedded
        ? null
        : routeBackButton(context, '/beskeder');
    if (c == null) {
      return AppBar(
        leading: leading,
        automaticallyImplyLeading: !widget.embedded,
        title: Text(td.conversationTitle),
      );
    }
    final title = conversationTitle(c, td);
    final tp = titleParticipants(c);
    final allLeft = tp.allLeft && (c.name?.trim().isEmpty ?? true);
    final subtitle = c.isGroup
        ? td.participantCount(c.participantCount)
        : allLeft
        ? td.allLeft
        : c.isMuted
        ? td.muted
        : null;
    final items = _menuItems(c);
    return AppBar(
      leading: leading,
      automaticallyImplyLeading: !widget.embedded,
      primary: !widget.embedded,
      titleSpacing: widget.embedded ? 16 : 0,
      title: Row(
        children: [
          UserAvatar(avatar: c.avatar, name: title, size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, overflow: TextOverflow.ellipsis),
                if (subtitle != null)
                  Text(
                    msgText(subtitle),
                    style: Theme.of(context).textTheme.labelSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        DesktopRefreshButton(
          onPressed: () {
            _thread.poll();
            _reloadConversation();
          },
        ),
        IconButton(
          tooltip: td.aboutConversation,
          icon: const Icon(Icons.info_outline),
          onPressed: () async {
            await context.push('/beskeder/om/${c.id}');
            if (mounted) _reloadConversation();
          },
        ),
        if (items.isNotEmpty)
          PopupMenuButton<_MenuItem>(
            tooltip: DmsMenuMessages.of(context).menuLabel,
            onSelected: _onMenu,
            itemBuilder: (_) => items,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final td = DmsMessages.of(context);
    final c = _c;
    if (_waitingForSentThread) {
      final t = MessagesAppMessages.of(context);
      return _frame(
        c,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SelectableText(widget.afterSend!.body, maxLines: 5),
            ),
            Expanded(
              child: _sentThreadLoadFailed
                  ? ErrorView(
                      error: ApiException(
                        0,
                        'threadFailed',
                        t.sentThreadUnavailable,
                      ),
                      onRetry: _start,
                    )
                  : Center(
                      child: Semantics(
                        liveRegion: true,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 12),
                            Text(
                              t.loadingSentMessage,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      );
    }
    final err = _convError ?? (_threadReady ? _thread.error : null);
    if (err != null && (c == null || _thread.messages.isEmpty)) {
      return _frame(
        c,
        _isNotFound(err)
            ? EmptyView(text: td.notFound)
            : ErrorView(
                error: ApiException(0, 'threadFailed', td.threadFailed),
                onRetry: () {
                  setState(() => _convError = null);
                  _start();
                },
              ),
      );
    }
    if (c == null || !_threadReady || _thread.loading) {
      return _frame(c, const LoadingView());
    }
    if (c.isRequest) {
      return _frame(
        c,
        RequestView(
          conversation: c,
          messages: _thread.messages,
          onAccepted: (updated) {
            setState(() => _c = updated);
            _markRead();
          },
          onDeclined: _gone,
          onReported: (blocked) {
            if (blocked) _gone();
          },
        ),
      );
    }
    return _frame(
      c,
      Column(
        children: [
          Expanded(child: _list(c)),
          if (c.canDo('reply')) _composerArea(c),
        ],
      ),
    );
  }

  /// The page around [body]: a Scaffold with the app bar, or (embedded in
  /// the right pane) the same bar as a header row over a line.
  Widget _frame(Conversation? c, Widget body) {
    if (!widget.embedded) return Scaffold(appBar: _appBar(c), body: body);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 68,
          child: Material(type: MaterialType.transparency, child: _appBar(c)),
        ),
        const Divider(height: 1),
        Expanded(child: body),
      ],
    );
  }

  Widget _list(Conversation c) {
    final td = DmsMessages.of(context);
    final theme = Theme.of(context);
    final messages = _thread.messages;
    final selfId = c.self?.id ?? AppScope.read(context).me?.id;

    // Timestamps: at a new run, or five minutes after the last one shown.
    final stamps = List<bool>.filled(messages.length, false);
    DateTime? lastShown;
    for (var i = 0; i < messages.length; i++) {
      final m = messages[i];
      if (_startsRun(i > 0 ? messages[i - 1] : null, m) ||
          lastShown == null ||
          m.createdAt.difference(lastShown) > _timestampStale) {
        stamps[i] = true;
        lastShown = m.createdAt;
      }
    }

    final top = <Widget>[
      if (_thread.hasOlder)
        Center(
          child: _thread.loadingOlder
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                )
              : TextButton(
                  onPressed: _thread.loadOlder,
                  child: Text(td.loadOlder),
                ),
        ),
      if (_thread.olderError != null)
        Text(
          td.olderFailed,
          textAlign: TextAlign.center,
          style: TextStyle(color: theme.colorScheme.error),
        ),
      if (widget.findMessageId != null &&
          _thread.readAround == widget.findMessageId &&
          !messages.any((m) => m.id == widget.findMessageId))
        Text(td.messageGone, textAlign: TextAlign.center),
      if (messages.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Text(td.noMessagesYet, textAlign: TextAlign.center),
        ),
    ];
    final bottom = <Widget>[
      if (_thread.away)
        Center(
          child: _thread.loadingNewer
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                )
              : TextButton(
                  onPressed: _thread.loadNewer,
                  child: Text(td.loadNewer),
                ),
        ),
    ];

    final count = messages.length;
    return LayoutBuilder(
      builder: (context, constraints) => ListView.builder(
        controller: _scroll,
        reverse: true,
        padding: readablePadding(
          constraints.maxWidth,
          vertical: 8,
        ).add(const EdgeInsets.symmetric(horizontal: 12)),
        itemCount: bottom.length + count + top.length,
        itemBuilder: (context, index) {
          if (index < bottom.length) return bottom[bottom.length - 1 - index];
          final mi = index - bottom.length;
          if (mi >= count) return top[top.length - 1 - (mi - count)];
          final i = count - 1 - mi;
          final m = messages[i];
          final prev = i > 0 ? messages[i - 1] : null;
          final found = m.id == widget.findMessageId;
          return KeyedSubtree(
            key: found ? _foundKey : ValueKey(m.id),
            child: MessageBubble(
              message: m,
              showAuthor: c.isGroup && _startsRun(prev, m),
              showTimestamp: stamps[i],
              canReport: c.canDo('report'),
              selfId: selfId,
              highlighted: found,
              editing: _editingId == m.id,
              onAction: _onAction,
              onToggleReaction: _toggleReaction,
              onSaveEdit: _saveEdit,
              onCancelEdit: () => setState(() => _editingId = null),
            ),
          );
        },
      ),
    );
  }

  Widget _composerArea(Conversation c) {
    final td = DmsMessages.of(context);
    final theme = Theme.of(context);
    final other = _soleOther;
    final reply = _replyingTo;
    final skin = context.skin;
    final area = SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kReadableWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (other != null &&
                    (_otherMessaging?.recipientReadOnly ?? false))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      VerificationGateMessages.of(context)
                          .recipientReadOnly(firstName(personName(other, td))),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                if (reply != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        const Icon(Icons.reply, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                reply.isMine
                                    ? td.replyingToSelf
                                    : td.replyingTo(
                                        reply.author != null
                                            ? personName(reply.author, td)
                                            : (reply.importedAuthorName ??
                                                  personName(null, td)),
                                      ),
                                style: theme.textTheme.labelMedium,
                              ),
                              Text(
                                reply.plainText.isNotEmpty
                                    ? reply.plainText
                                    : reply.attachments.isNotEmpty
                                    ? msgText(
                                        td.attachmentKind(
                                          reply.attachments.first.kind,
                                        ),
                                      )
                                    : td.quoteNoWords,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: td.cancelReply,
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _replyingTo = null),
                        ),
                      ],
                    ),
                  ),
                MessageComposerBar(
                  key: _composer,
                  autofocus: isDesktop,
                  uploadScope: ConversationUploadScope(c.id),
                  onSend: _send,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (skin.isClassic) {
      return Material(
        elevation: 3,
        color: theme.colorScheme.surface,
        child: area,
      );
    }
    // Studio skins: under a line inside the conversation's pane, or on a
    // panel of its own over the desk.
    if (widget.embedded) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [const Divider(height: 1), area],
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
      child: SkinPanel(fold: false, child: area),
    );
  }
}

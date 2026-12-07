import 'dart:async';

import 'package:flutter/material.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/core/util/format.dart';
import 'package:priota/ui/rich_content.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/post_parts.dart';
import 'package:priota/app/nav.dart';

/// One conversation. Messages are held ascending by id; the first load gets
/// the newest page, scrolling up loads `?before=`, and a poll every few
/// seconds asks for `?after=` the newest id held, which cannot skip a message.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    super.key,
    required this.conversationId,
    this.initial,
  });

  final int conversationId;

  /// The inbox row, if we came from there; otherwise it is fetched.
  final Conversation? initial;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  static const _pageSize = 30;
  static const _pollEvery = Duration(seconds: 5);

  final _messages = <Message>[];
  bool _loading = true;
  bool _loadingOlder = false;
  bool _hasOlder = false;
  ApiException? _error;
  Timer? _poll;
  bool _polling = false;
  int _lastMarkedRead = 0;
  late Conversation? _conversation = widget.initial;
  late bool _isRequest = widget.initial?.isRequest ?? false;

  final _composer = TextEditingController();
  bool _sending = false;

  ApiClient get _api => AppScope.api(context);
  int get _id => widget.conversationId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitial());
  }

  @override
  void dispose() {
    _poll?.cancel();
    _composer.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    try {
      if (_conversation == null) {
        final res = await _api.get(
          '/conversations/$_id',
          query: {'kinds': 'post_card'},
        );
        if (!mounted) return;
        final c = Conversation.fromJson(res.data as Json);
        setState(() {
          _conversation = c;
          _isRequest = c.isRequest;
        });
      }
      final page = await _api.messages(_id, limit: _pageSize);
      if (!mounted) return;
      setState(() {
        _messages
          ..clear()
          ..addAll(page.items);
        _hasOlder = page.prevCursor != null || page.items.length >= _pageSize;
        _loading = false;
      });
      _markRead();
      _poll = Timer.periodic(_pollEvery, (_) => _pollNewer());
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _loadOlder() async {
    if (_loadingOlder || !_hasOlder || _messages.isEmpty) return;
    setState(() => _loadingOlder = true);
    try {
      final page = await _api.messages(
        _id,
        before: _messages.first.id,
        limit: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        _merge(page.items);
        _hasOlder = page.items.length >= _pageSize;
        _loadingOlder = false;
      });
    } on ApiException {
      if (mounted) setState(() => _loadingOlder = false);
    }
  }

  Future<void> _pollNewer() async {
    if (_polling || !mounted) return;
    _polling = true;
    try {
      final after = _messages.isEmpty ? null : _messages.last.id;
      final page = await _api.messages(_id, after: after, limit: 50);
      if (!mounted || page.items.isEmpty) return;
      setState(() => _merge(page.items));
      _markRead();
    } on ApiException {
      // Try again on the next tick.
    } finally {
      _polling = false;
    }
  }

  void _merge(List<Message> incoming) {
    final byId = {for (final m in _messages) m.id: m};
    for (final m in incoming) {
      byId[m.id] = m;
    }
    _messages
      ..clear()
      ..addAll(byId.values.toList()..sort((a, b) => a.id.compareTo(b.id)));
  }

  void _markRead() {
    if (_messages.isEmpty || _isRequest) return;
    final last = _messages.last.id;
    if (last <= _lastMarkedRead) return;
    _lastMarkedRead = last;
    _api.markConversationRead(_id, last).catchError((_) {});
  }

  Future<void> _send() async {
    final text = _composer.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final m = await _api.sendMessage(_id, text);
      if (!mounted) return;
      _composer.clear();
      setState(() {
        _merge([m]);
        _isRequest = false; // Sending accepts a request.
      });
      _markRead();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _answerRequest(bool accept) async {
    try {
      if (accept) {
        await _api.acceptConversation(_id);
        if (mounted) setState(() => _isRequest = false);
        _markRead();
      } else {
        await _api.declineConversation(_id);
        if (mounted) Navigator.of(context).pop();
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _conversation;
    if (c == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: _error == null
              ? const CircularProgressIndicator()
              : Text(_error!.message),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            UserAvatar(avatar: c.avatar, name: c.title, size: 32),
            const SizedBox(width: 10),
            Expanded(child: Text(c.title, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_isRequest) _requestBanner(),
          Expanded(child: _list()),
          _composerBar(),
        ],
      ),
    );
  }

  Widget _requestBanner() {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Beskedanmodning. Afsenderen får ikke besked, hvis du afviser.',
              ),
            ),
            TextButton(
              onPressed: () => _answerRequest(false),
              child: const Text('Afvis'),
            ),
            FilledButton(
              onPressed: () => _answerRequest(true),
              child: const Text('Acceptér'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text(_error!.message));
    if (_messages.isEmpty) {
      return const Center(
        child: Text('Ingen beskeder endnu. Skriv den første.'),
      );
    }

    final count = _messages.length;
    return ListView.builder(
      reverse: true,
      padding: readablePadding(
        MediaQuery.sizeOf(context).width,
        vertical: 8,
      ).add(const EdgeInsets.symmetric(horizontal: 12)),
      itemCount: count + (_hasOlder ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == count) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _loadOlder());
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        // reverse: index 0 is the newest message, at the bottom.
        final i = count - 1 - index;
        final m = _messages[i];
        final prev = i > 0 ? _messages[i - 1] : null;
        final showAuthor =
            (_conversation?.isGroup ?? false) &&
            !m.isMine &&
            (prev == null ||
                prev.author?.id != m.author?.id ||
                prev.kind != 'regular');
        final showTime =
            prev == null ||
            m.createdAt.difference(prev.createdAt).inMinutes > 30;
        return Column(
          children: [
            if (showTime)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  relativeTime(m.createdAt),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            _MessageBubble(message: m, showAuthor: showAuthor),
          ],
        );
      },
    );
  }

  Widget _composerBar() {
    return Material(
      elevation: 3,
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kReadableWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: SubmitOnEnter(
                      onSubmit: _send,
                      child: TextField(
                        controller: _composer,
                        minLines: 1,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: isDesktop
                              ? 'Skriv en besked… (Enter sender)'
                              : 'Skriv en besked…',
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Send',
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.showAuthor});

  final Message message;
  final bool showAuthor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final m = message;

    if (m.kind == 'system') {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          m.actionText ?? '',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      );
    }

    final mine = m.isMine;
    final fg = mine ? scheme.onPrimary : scheme.onSurface;
    final textStyle = theme.textTheme.bodyMedium!.copyWith(color: fg);

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (m.replyTo != null)
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.only(left: 8),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: fg.withValues(alpha: 0.5), width: 2),
              ),
            ),
            child: Text(
              '${m.replyTo!.authorName ?? ''}: ${m.replyTo!.excerpt}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textStyle.copyWith(
                fontSize: 12,
                color: fg.withValues(alpha: 0.8),
              ),
            ),
          ),
        if (m.kind == 'post_card' && m.post != null)
          InkWell(
            onTap: () => openPost(context, m.post!.id, initial: m.post),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.post!.group.name, style: theme.textTheme.labelSmall),
                  Text(
                    m.post!.title ?? m.post!.excerpt,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        if (m.bodyBlocks != null || (m.bodyMarkdown?.isNotEmpty ?? false))
          BodyBlocksView(
            blocks: m.bodyBlocks,
            fallbackText: m.bodyMarkdown ?? '',
            style: textStyle,
          ),
        if (m.attachments.isNotEmpty) ...[
          const SizedBox(height: 4),
          AttachmentsView(attachments: m.attachments),
        ],
      ],
    );

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Column(
          crossAxisAlignment: mine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (showAuthor)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 6, bottom: 2),
                child: Text(m.authorName, style: theme.textTheme.labelSmall),
              ),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 2),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: mine ? scheme.primary : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: content,
            ),
            if (m.reactions.counts.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: ReactionBar(reactions: m.reactions),
              ),
          ],
        ),
      ),
    );
  }
}

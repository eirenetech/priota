import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/events/event_format.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/l10n/app/events.dart';
import 'package:priota/l10n/theta/c_composer.dart';
import 'package:priota/l10n/theta/c_events.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/events.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/post_card.dart';
import 'package:priota/ui/states.dart';

/// An event's discussion (`EventDiscussion`): its posts, newest first, and a
/// composer for whoever may write (`can.comment`). Who may read is
/// `can.readDiscussion`; the posts are not asked for otherwise.
class EventDiscussionView extends StatefulWidget {
  const EventDiscussionView({
    super.key,
    required this.event,
    this.asPage = false,
    this.onPosted,
  });

  final ThetaEvent event;
  final bool asPage;

  /// A post went up: the event's `postCount` changed.
  final VoidCallback? onPosted;

  @override
  State<EventDiscussionView> createState() => _EventDiscussionViewState();
}

class _EventDiscussionViewState extends State<EventDiscussionView> {
  final _posts = <PostCard>[];
  String? _cursor;
  bool _hasMore = false;
  bool _loading = false;
  bool _loadingMore = false;
  Object? _error;

  ApiClient get _api => AppScope.api(context);

  bool get _readable => widget.event.cap('readDiscussion');

  @override
  void initState() {
    super.initState();
    if (_readable) {
      _loading = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  Future<void> _load({bool more = false}) async {
    setState(() {
      if (more) {
        _loadingMore = true;
      } else {
        _loading = true;
        _error = null;
      }
    });
    try {
      final page = await _api.eventPosts(
        widget.event.id,
        cursor: more ? _cursor : null,
      );
      if (!mounted) return;
      setState(() {
        if (!more) _posts.clear();
        _posts.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadingMore = false;
        if (!more) _error = e;
      });
    }
  }

  Future<void> _react(PostCard post, String emoji, bool mine) async {
    try {
      final r = await _api.toggleReaction(post.id, emoji, mine: mine);
      if (!mounted) return;
      setState(() {
        final i = _posts.indexWhere((p) => p.id == post.id);
        if (i >= 0) _posts[i] = _posts[i].withReactions(r);
      });
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CEventsMessages.of(context);
    final tc = CommonMessages.of(context);
    final theme = Theme.of(context);
    final e = widget.event;
    final signedIn = AppScope.of(context).me != null;
    final writable = e.discussionGroupId != null || e.groupless;

    Widget note(String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.asPage)
          Semantics(
            header: true,
            child: Text.rich(
              TextSpan(
                text: t.discussion,
                children: [
                  if (e.postCount > 0)
                    TextSpan(
                      text: ' (${e.postCount})',
                      style: theme.textTheme.bodyMedium,
                    ),
                ],
              ),
              style: theme.textTheme.titleMedium,
            ),
          ),
        const SizedBox(height: 8),
        if (!_readable)
          note(
            signedIn && e.cap('rsvp')
                ? t.signUpToTalk
                : t.talkIsForParticipants,
          )
        else ...[
          if (signedIn && e.cap('comment') && writable)
            EventPostComposer(
              event: e,
              onPosted: (post) {
                setState(() => _posts.insert(0, post));
                widget.onPosted?.call();
              },
            ),
          if (signedIn && !e.cap('comment') && e.cap('rsvp'))
            note(t.signUpToTalk),
          if (_loading)
            const LoadingView()
          else if (_error != null)
            ErrorView(error: _error!, onRetry: _load)
          else if (_posts.isEmpty)
            note(t.noPostsYet)
          else ...[
            for (final p in _posts)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: PostCardView(
                    post: p,
                    showGroup: false,
                    onTap: () => context.push(
                      '${eventPath(e.id)}/opslag/${p.id}',
                      extra: p,
                    ),
                    onReact: p.canReact
                        ? (emoji, mine) => _react(p, emoji, mine)
                        : null,
                  ),
                ),
              ),
            if (_hasMore)
              Center(
                child: TextButton(
                  onPressed: _loadingMore ? null : () => _load(more: true),
                  child: Text(_loadingMore ? t.loadingDots : tc.showMore),
                ),
              ),
          ],
        ],
      ],
    );
  }
}

/// Writes a post in the event's discussion: text and, where the event
/// allows it (`can.commentWithAttachment`), pictures and files. Uploads
/// are scoped to the discussion's group, or to the event when it has none.
class EventPostComposer extends StatefulWidget {
  const EventPostComposer({
    super.key,
    required this.event,
    required this.onPosted,
  });

  final ThetaEvent event;
  final void Function(PostCard post) onPosted;

  @override
  State<EventPostComposer> createState() => _EventPostComposerState();
}

class _EventPostComposerState extends State<EventPostComposer> {
  final _text = TextEditingController();
  final _uploads = <Upload>[];
  bool _uploading = false;
  bool _sending = false;

  /// One key per post: a retry of the same press is the same post.
  String _key = const Uuid().v4();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  UploadScope get _scope {
    final g = widget.event.discussionGroupId;
    return widget.event.groupless || g == null
        ? RawUploadScope({'type': 'event', 'id': widget.event.id})
        : GroupUploadScope(g);
  }

  Future<void> _attach() async {
    final files = await FilePicker.pickFiles(type: FileType.any);
    if (files.isEmpty || !mounted) return;
    setState(() => _uploading = true);
    try {
      for (final f in files) {
        final bytes = await f.readAsBytes();
        if (!mounted) return;
        final up = await AppScope.api(
          context,
        ).uploadBytes(bytes, filename: f.name, scope: _scope);
        if (!mounted) return;
        setState(() => _uploads.add(up));
      }
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if ((text.isEmpty && _uploads.isEmpty) || _sending || _uploading) return;
    setState(() => _sending = true);
    try {
      final post = await AppScope.api(context).createEventPost(
        widget.event.id,
        text,
        attachments: [
          for (final u in _uploads)
            {
              'uploadId': u.id,
              'kind': u.isImage
                  ? 'image'
                  : (u.contentType?.startsWith('video/') ?? false)
                  ? 'video'
                  : (u.contentType?.startsWith('audio/') ?? false)
                  ? 'audio'
                  : 'file',
            },
        ],
        idempotencyKey: _key,
      );
      if (!mounted) return;
      setState(() {
        _sending = false;
        _text.clear();
        _uploads.clear();
        _key = const Uuid().v4();
      });
      widget.onPosted(post);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      showToast(
        context,
        e.message.isNotEmpty
            ? e.message
            : CComposerMessages.of(context).createFailed,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CComposerMessages.of(context);
    final ta = AppEventsMessages.of(context);
    final canAttach = widget.event.cap('commentWithAttachment');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubmitOnEnter(
              onSubmit: _send,
              child: TextField(
                controller: _text,
                minLines: 2,
                maxLines: 8,
                decoration: InputDecoration(
                  hintText: t.writeYourPost,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            if (_uploads.isNotEmpty)
              Wrap(
                spacing: 6,
                children: [
                  for (final u in _uploads)
                    InputChip(
                      label: Text(u.filename),
                      deleteButtonTooltipMessage: ta.removeAttachment,
                      onDeleted: () => setState(() => _uploads.remove(u)),
                    ),
                ],
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (canAttach)
                  IconButton(
                    tooltip: t.addPhotoOrVideo,
                    onPressed: _uploading || _sending ? null : _attach,
                    icon: _uploading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.attach_file),
                  ),
                if (_uploading) Text(t.uploading),
                const Spacer(),
                FilledButton(
                  onPressed: _sending || _uploading ? null : _send,
                  child: Text(_sending ? t.creating : t.publish),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// `/begivenheder/[id]/diskussion`: the discussion as a page of its own.
class EventDiscussionScreen extends StatelessWidget {
  const EventDiscussionScreen({super.key, required this.eventId, this.initial});

  final int eventId;
  final ThetaEvent? initial;

  @override
  Widget build(BuildContext context) {
    final t = EventsMessages.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.discussion)),
      body: AsyncView<ThetaEvent>(
        load: () => AppScope.api(context).event(eventId),
        builder: (context, event) => LayoutBuilder(
          builder: (context, c) => ListView(
            padding:
                readablePadding(c.maxWidth, vertical: 12) +
                const EdgeInsets.symmetric(horizontal: 12),
            children: [
              Semantics(
                header: true,
                child: Text(
                  t.discussionTitle(event.title),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(alignment: Alignment.centerLeft),
                onPressed: () => context.push(eventPath(event.id)),
                icon: const Icon(Icons.arrow_back, size: 16),
                label: Text(event.title),
              ),
              const SizedBox(height: 8),
              EventDiscussionView(event: event, asPage: true),
            ],
          ),
        ),
      ),
    );
  }
}

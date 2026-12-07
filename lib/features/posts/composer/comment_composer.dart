import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/posts/composer/attachment_tray.dart';
import 'package:priota/features/posts/composer/attachments_controller.dart';
import 'package:priota/features/posts/composer/composer_controller.dart';
import 'package:priota/features/posts/composer/composer_field.dart';
import 'package:priota/features/posts/composer/drafts.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/posts_api.dart';
import 'package:priota/features/posts/text_utils.dart';
import 'package:priota/features/posts/widgets/link_preview_card.dart';
import 'package:priota/features/posts/widgets/reactions.dart';
import 'package:priota/l10n/theta/c_anonymous_author.dart';
import 'package:priota/l10n/theta/c_comments.dart';
import 'package:priota/l10n/theta/c_emoji.dart';
import 'package:priota/l10n/theta/c_post.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/ui/dialogs.dart';

/// Posts whose author already confirmed writing a named comment under
/// their own anonymous post, this session.
final _namedConfirmed = <int>{};

/// Posts where the server refused an anonymous comment, this session.
final _anonymousRefused = <int>{};

/// A comment box: a top-level comment on post [postId], or a reply to
/// comment [parentId] (Theta's `PostCommentForm` and `CommentComposer`).
/// Text with mentions and emoji, attachments, anonymous where allowed, a
/// draft per post (and parent). Enter sends on desktop, Ctrl/Cmd+Enter
/// everywhere.
class CommentComposer extends StatefulWidget {
  const CommentComposer({
    super.key,
    required this.postId,
    required this.groupId,
    required this.onSent,
    this.parentId,
    this.allowAnonymous,
    this.ownAnonymousPost = false,
    this.replyTo,
    this.onCancel,
    this.autofocus = false,
    this.focusNode,
  });

  final int postId;
  final int groupId;
  final int? parentId;
  final ValueChanged<Comment> onSent;

  /// The group's `allowAnonymousPosts`; null when not known.
  final bool? allowAnonymous;

  /// The viewer wrote this post anonymously: comments start anonymous.
  final bool ownAnonymousPost;

  /// A reply opens with "@Name " for the author replied to.
  final UserSummary? replyTo;
  final VoidCallback? onCancel;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  State<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends State<CommentComposer> {
  final _text = ComposerController();
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  late final AttachmentsController _files = AttachmentsController(
    api: AppScope.read(context).api,
    scope: GroupUploadScope(widget.groupId),
  );
  late bool _anonymous = widget.ownAnonymousPost;
  bool _pending = false;
  String? _error;
  String? _dismissedLink;
  Timer? _saveTimer;
  String? _key;
  String? _keyFor;

  bool get _isReply => widget.parentId != null;
  String get _scope => Drafts.commentKey(widget.postId, widget.parentId);

  bool get _anonymousAllowed {
    if (_anonymousRefused.contains(widget.postId)) return false;
    if (_isReply) return widget.ownAnonymousPost;
    return widget.allowAnonymous ?? widget.ownAnonymousPost;
  }

  bool get _hasContent =>
      _text.text.trim().isNotEmpty &&
          !(_text.mentions.length == 1 &&
              _text.text.trim() == '@${_text.mentions.first.label}') ||
      _files.hasContent;

  bool get _canSend => _hasContent && !_files.isUploading && !_pending;

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
    _files.addListener(_changed);
    _loadDraft();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _text.dispose();
    _files.dispose();
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  Future<void> _loadDraft() async {
    await Drafts.claim(AppScope.read(context).me?.id);
    final d = await Drafts.load(_scope);
    if (!mounted) return;
    if (d != null && _text.text.isEmpty) {
      _text.restore(d.text, d.mentions);
    } else if (_text.text.isEmpty && widget.replyTo?.name != null) {
      final u = widget.replyTo!;
      _text.insertMention(u.name!, '@[${u.id}]', 0, 0);
    }
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    _saveTimer?.cancel();
    _saveTimer = Timer(
      const Duration(milliseconds: 300),
      () => Drafts.save(_scope, _text),
    );
  }

  Future<void> _toggleAnonymous(bool on) async {
    if (!on &&
        widget.ownAnonymousPost &&
        !_namedConfirmed.contains(widget.postId)) {
      final m = CAnonymousAuthorMessages.of(context);
      final ok = await showConfirmDialog(
        context,
        title: m.nameTitle,
        body: m.nameBody,
        confirmLabel: m.nameConfirm,
      );
      if (!ok) return;
      _namedConfirmed.add(widget.postId);
    }
    setState(() => _anonymous = on);
  }

  Future<void> _send() async {
    if (!_canSend) return;
    final anonymous = _anonymousAllowed && _anonymous;
    if (!anonymous &&
        widget.ownAnonymousPost &&
        !_namedConfirmed.contains(widget.postId)) {
      final m = CAnonymousAuthorMessages.of(context);
      final ok = await showConfirmDialog(
        context,
        title: m.nameTitle,
        body: m.nameBody,
        confirmLabel: m.nameConfirm,
      );
      if (!ok || !mounted) return;
      _namedConfirmed.add(widget.postId);
    }
    final raw = _text.rawMarkdown.trim();
    final firstUrl = findFirstUrl(_text.text);
    final dismissed = _dismissedLink != null && firstUrl == _dismissedLink
        ? _dismissedLink
        : null;
    final signature = '$raw|${_files.signature}|$anonymous|$dismissed';
    if (_keyFor != signature) {
      _key = const Uuid().v4();
      _keyFor = signature;
    }
    setState(() {
      _pending = true;
      _error = null;
    });
    try {
      final c = await AppScope.api(context).createComment(
        widget.parentId ?? widget.postId,
        bodyMarkdown: raw,
        attachments: _files.inputs,
        isAnonymous: anonymous,
        dismissedLinkPreviewUrl: dismissed,
        idempotencyKey: _key,
      );
      _saveTimer?.cancel();
      await Drafts.clear(_scope);
      if (!mounted) return;
      _text.clear();
      _files.clear();
      setState(() {
        _pending = false;
        _dismissedLink = null;
        _anonymous = widget.ownAnonymousPost && _anonymousAllowed;
      });
      widget.onSent(c);
    } on ApiException catch (e) {
      if (!mounted) return;
      final cp = CPostMessages.of(context);
      final cc = CCommentsMessages.of(context);
      setState(() {
        _pending = false;
        if (e.code == 'anonymousNotAllowed') {
          _anonymousRefused.add(widget.postId);
          _anonymous = false;
          _error = CAnonymousAuthorMessages.of(context).anonymousRefused;
        } else {
          _error = e.message.isNotEmpty
              ? e.message
              : (_isReply ? cc.replyNotSent : cp.commentSendFailed);
        }
      });
    }
  }

  Future<void> _emoji() async {
    final picked = await showEmojiPicker(
      context,
      groupRef: '${widget.groupId}',
    );
    if (picked == null) return;
    _text.insertAtCaret(picked.isCustom ? ':${picked.emoji}:' : picked.emoji);
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final cp = CPostMessages.of(context);
    final cc = CCommentsMessages.of(context);
    final aa = CAnonymousAuthorMessages.of(context);
    final common = CommonMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    final anonymous = _anonymousAllowed && _anonymous;
    final hint = _isReply
        ? cc.writeReplyPlaceholder
        : (anonymous
              ? cp.commentAnonymouslyPlaceholder
              : cp.writeCommentPlaceholder);
    final firstUrl = findFirstUrl(_text.text);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (anonymous && widget.ownAnonymousPost)
          Text(
            aa.writingAnonymously,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Semantics(
                label: _isReply ? cc.writeReply : cp.writeComment,
                child: ComposerField(
                  controller: _text,
                  focusNode: _focus,
                  groupRef: '${widget.groupId}',
                  hintText: hint,
                  autofocus: widget.autofocus,
                  enabled: !_pending,
                  submitOnEnter: true,
                  onSubmit: _send,
                  onEscape: widget.onCancel,
                  maxLines: 6,
                ),
              ),
            ),
            IconButton(
              tooltip: _isReply ? cc.addImageToReply : cp.addImageToComment,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              onPressed: _pending ? null : () => _files.pick(media: true),
            ),
            IconButton(
              tooltip: CEmojiMessages.of(context).chooseEmoji,
              icon: const Icon(Icons.emoji_emotions_outlined),
              onPressed: _pending ? null : _emoji,
            ),
            if (_anonymousAllowed)
              IconButton(
                tooltip: anonymous
                    ? cp.turnOffAnonymous
                    : cp.commentAnonymously,
                isSelected: anonymous,
                icon: const Icon(Icons.person_off_outlined),
                selectedIcon: const Icon(Icons.person_off),
                onPressed: () => _toggleAnonymous(!anonymous),
              ),
            if (widget.onCancel != null)
              IconButton(
                tooltip: common.cancel,
                icon: const Icon(Icons.close),
                onPressed: widget.onCancel,
              ),
            IconButton(
              tooltip: _isReply ? cc.sendReply : cp.sendComment,
              onPressed: _canSend ? _send : null,
              icon: _pending
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
            ),
          ],
        ),
        if (firstUrl != null && firstUrl != _dismissedLink)
          LinkPreviewCard(
            url: firstUrl,
            onDismiss: () => setState(() => _dismissedLink = firstUrl),
          ),
        AttachmentTray(controller: _files),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(_error!, style: TextStyle(color: scheme.error)),
          ),
      ],
    );
  }
}

/// Edits a comment in place (Theta's `CommentEditor`): its markdown and
/// attachments, `PATCH /posts/{id}`. [onSaved] gets the server's comment.
class CommentEditor extends StatefulWidget {
  const CommentEditor({
    super.key,
    required this.comment,
    required this.groupId,
    required this.onSaved,
    required this.onCancel,
  });

  /// As `GET /posts/{id}` returns it (with `bodyMarkdown`).
  final Json comment;
  final int groupId;
  final ValueChanged<Json> onSaved;
  final VoidCallback onCancel;

  @override
  State<CommentEditor> createState() => _CommentEditorState();
}

class _CommentEditorState extends State<CommentEditor> {
  final _text = ComposerController();
  late final AttachmentsController _files = AttachmentsController(
    api: AppScope.read(context).api,
    scope: GroupUploadScope(widget.groupId),
    existing: attachmentsOf(widget.comment),
  );
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _text.setRaw(
      widget.comment['bodyMarkdown'] as String? ?? '',
      names: mentionNamesFromHtml(widget.comment['bodyHtml'] as String?),
    );
    _text.addListener(() => setState(() {}));
    _files.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _files.dispose();
    super.dispose();
  }

  bool get _canSave =>
      (_text.text.trim().isNotEmpty || _files.hasContent) &&
      !_files.isUploading &&
      !_saving;

  Future<void> _save() async {
    if (!_canSave) return;
    final cc = CCommentsMessages.of(context);
    final wasHidden = widget.comment['isHidden'] == true;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = await AppScope.api(context).updatePost(
        (widget.comment['id'] as num).toInt(),
        bodyMarkdown: _text.rawMarkdown,
        attachments: _files.inputs,
      );
      if (!mounted) return;
      if (updated['isHidden'] == true && !wasHidden) {
        showToast(context, cc.heldAfterEdit);
      }
      widget.onSaved(updated);
    } on ApiException {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = cc.commentNotSaved;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cc = CCommentsMessages.of(context);
    final common = CommonMessages.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: cc.editComment,
          child: ComposerField(
            controller: _text,
            groupRef: '${widget.groupId}',
            autofocus: true,
            onSubmit: _save,
            onEscape: widget.onCancel,
            maxLines: 10,
          ),
        ),
        AttachmentTray(controller: _files),
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        Row(
          children: [
            IconButton(
              tooltip: cc.addPhotoOrVideo,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              onPressed: () => _files.pick(media: true),
            ),
            const Spacer(),
            TextButton(onPressed: widget.onCancel, child: Text(common.cancel)),
            Tooltip(
              message: cc.saveChanges,
              child: FilledButton(
                onPressed: _canSave ? _save : null,
                child: Text(
                  _saving
                      ? cc.savingDots
                      : _files.isUploading
                      ? cc.uploadingDots
                      : common.save,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

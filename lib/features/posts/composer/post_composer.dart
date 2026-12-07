import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/config.dart';
import 'package:priota/features/posts/composer/attachment_tray.dart';
import 'package:priota/features/posts/composer/attachments_controller.dart';
import 'package:priota/features/posts/composer/composer_controller.dart';
import 'package:priota/features/posts/composer/composer_field.dart';
import 'package:priota/features/posts/composer/drafts.dart';
import 'package:priota/features/posts/composer/formatting_bar.dart';
import 'package:priota/features/posts/composer/poll_builder.dart';
import 'package:priota/features/posts/posts_api.dart';
import 'package:priota/features/posts/widgets/link_preview_card.dart';
import 'package:priota/features/posts/widgets/reactions.dart';
import 'package:priota/l10n/theta/c_composer.dart';
import 'package:priota/l10n/theta/c_emoji.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';

/// Writes a post in a group (Theta's `PostComposer`): text with mentions
/// and emoji, an optional title, photos, videos and files, one poll, the
/// anonymous switch when the group allows it, and a link preview that can
/// be dismissed. The text is kept as a draft per group until it is posted.
///
/// Reusable: the write page wraps it; another area can put it in a dialog.
class PostComposer extends StatefulWidget {
  const PostComposer({
    super.key,
    required this.groupId,
    required this.groupSlug,
    required this.onPosted,
    this.allowAnonymous = false,
    this.canMentionEveryone = false,
    this.prefillPath,
    this.onDirtyChanged,
    this.keepDraft = true,
  });

  final int groupId;
  final String groupSlug;
  final ValueChanged<PostCard> onPosted;

  /// `group.allowAnonymousPosts`.
  final bool allowAnonymous;

  /// `group.can.moderate`: may write `@alle`.
  final bool canMentionEveryone;

  /// "Del i en gruppe": a `/opslag/{id}` path whose link is added to the
  /// text once the draft has loaded.
  final String? prefillPath;
  final ValueChanged<bool>? onDirtyChanged;
  final bool keepDraft;

  @override
  State<PostComposer> createState() => PostComposerState();
}

class PostComposerState extends State<PostComposer> {
  final _text = ComposerController();
  final _title = TextEditingController();
  final _focus = FocusNode();
  late final AttachmentsController _files = AttachmentsController(
    api: AppScope.read(context).api,
    scope: GroupUploadScope(widget.groupId),
  );
  bool _showTitle = false;
  bool _showFormatting = false;
  bool _anonymous = false;
  bool _pollOpen = false;
  PollInput? _poll;
  String? _dismissedLink;
  bool _pending = false;
  bool _done = false;
  String? _error;
  Timer? _saveTimer;
  bool _wasDirty = false;

  // The same key for retries of the same content (`Idempotency-Key`).
  String? _key;
  String? _keyFor;

  String get _draftScope => Drafts.postKey(widget.groupSlug);

  /// Something would be lost by leaving.
  bool get isDirty =>
      _text.text.trim().isNotEmpty ||
      _title.text.trim().isNotEmpty ||
      !_files.isEmpty ||
      _poll != null ||
      _pollOpen;

  bool get hasPoll => _poll != null || _pollOpen;

  bool get _canSubmit =>
      (_text.text.trim().isNotEmpty || _poll != null || _files.hasContent) &&
      !_files.isUploading &&
      !_pending &&
      !_done;

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
    _title.addListener(_changed);
    _files.addListener(_changed);
    _loadDraft();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _text.dispose();
    _title.dispose();
    _focus.dispose();
    _files.dispose();
    super.dispose();
  }

  Future<void> _loadDraft() async {
    if (widget.keepDraft) {
      await Drafts.claim(AppScope.read(context).me?.id);
      final d = await Drafts.load(_draftScope);
      if (!mounted) return;
      if (d != null && _text.text.isEmpty) _text.restore(d.text, d.mentions);
    }
    final path = widget.prefillPath;
    final isPost = path != null && RegExp(r'^/opslag/\d+$').hasMatch(path);
    final isUrl = path != null && RegExp(r'^https?://').hasMatch(path);
    if (isPost || isUrl) {
      final link = isPost ? '$kThetaUrl$path' : path;
      if (!_text.text.contains(link)) {
        _text.value = TextEditingValue(
          text: _text.text.isEmpty ? link : '${_text.text}\n$link',
        );
        _text.selection = TextSelection.collapsed(offset: _text.text.length);
      }
    }
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    final dirty = isDirty;
    if (dirty != _wasDirty) {
      _wasDirty = dirty;
      widget.onDirtyChanged?.call(dirty);
    }
    if (widget.keepDraft && !_done) {
      _saveTimer?.cancel();
      _saveTimer = Timer(
        const Duration(milliseconds: 300),
        () => Drafts.save(_draftScope, _text),
      );
    }
  }

  /// Forgets the draft (after a confirmed discard).
  Future<void> discardDraft() async {
    _saveTimer?.cancel();
    await Drafts.clear(_draftScope);
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    final m = CComposerMessages.of(context);
    if (_pollOpen && _poll == null) {
      final go = await showConfirmDialog(
        context,
        title: m.unsavedPollTitle,
        body: m.unsavedPollBody,
        confirmLabel: m.submitWithoutPoll,
      );
      if (!go || !mounted) return;
    }
    final raw = _text.rawMarkdown;
    final body = raw.trim().isEmpty && _poll != null ? _poll!.name : raw;
    final firstUrl = findFirstUrl(_text.text);
    final dismissed = _dismissedLink != null && firstUrl == _dismissedLink
        ? _dismissedLink
        : null;
    final signature = [
      body,
      _title.text,
      _files.signature,
      _poll?.toJson().toString(),
      _anonymous,
      dismissed,
    ].join('|');
    if (_keyFor != signature) {
      _key = const Uuid().v4();
      _keyFor = signature;
    }
    setState(() {
      _pending = true;
      _error = null;
    });
    try {
      final post = await AppScope.api(context).createPost(
        widget.groupSlug,
        bodyMarkdown: body,
        title: _showTitle ? _title.text : null,
        attachments: _files.inputs,
        polls: [?_poll],
        isAnonymous: widget.allowAnonymous && _anonymous,
        dismissedLinkPreviewUrl: dismissed,
        idempotencyKey: _key!,
      );
      _done = true;
      _saveTimer?.cancel();
      await Drafts.clear(_draftScope);
      if (!mounted) return;
      setState(() => _pending = false);
      widget.onPosted(post);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _pending = false;
        _error =
            e.message.isNotEmpty && !RegExp(r'^HTTP \d+$').hasMatch(e.message)
            ? e.message
            : m.createFailed;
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

  Future<void> _closePoll() async {
    final m = CComposerMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: m.discardPollTitle,
      body: m.discardPollBody,
      confirmLabel: m.discardPoll,
      destructive: true,
    );
    if (ok && mounted) setState(() => _pollOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final m = CComposerMessages.of(context);
    final me = AppScope.of(context).me;
    final theme = Theme.of(context);
    final firstUrl = findFirstUrl(_text.text);
    final showPreview = firstUrl != null && firstUrl != _dismissedLink;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (_anonymous)
              const CircleAvatar(radius: 18, child: Icon(Icons.person_outline))
            else
              UserAvatar(avatar: me?.avatar, name: me?.name),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _anonymous ? m.anonymous : (me?.name ?? ''),
                style: theme.textTheme.titleSmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_showTitle)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TextField(
              controller: _title,
              decoration: InputDecoration(
                labelText: m.titleLabel,
                hintText: m.titlePlaceholder,
              ),
            ),
          ),
        Semantics(
          label: m.writePost,
          child: ComposerField(
            controller: _text,
            focusNode: _focus,
            groupRef: '${widget.groupId}',
            canMentionEveryone: widget.canMentionEveryone && !_anonymous,
            hintText: m.whatToShare,
            minLines: 5,
            maxLines: 16,
            autofocus: true,
            onSubmit: _submit,
          ),
        ),
        if (_showFormatting) FormattingBar(controller: _text),
        if (showPreview)
          LinkPreviewCard(
            url: firstUrl,
            onDismiss: () => setState(() => _dismissedLink = firstUrl),
          ),
        const SizedBox(height: 8),
        AttachmentTray(controller: _files),
        if (_poll != null)
          PollSummary(
            poll: _poll!,
            onRemove: () => setState(() => _poll = null),
          )
        else if (_pollOpen)
          PollBuilder(
            onSave: (p) => setState(() {
              _poll = p;
              _pollOpen = false;
            }),
            onClose: _closePoll,
          ),
        const SizedBox(height: 4),
        Text(m.addToPost, style: theme.textTheme.labelMedium),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton(
              tooltip: m.photoVideo,
              icon: const Icon(Icons.photo_library_outlined),
              onPressed: () => _files.pick(media: true),
            ),
            IconButton(
              tooltip: m.attachFile,
              icon: const Icon(Icons.attach_file),
              onPressed: () => _files.pick(media: false),
            ),
            IconButton(
              tooltip: CEmojiMessages.of(context).chooseEmoji,
              icon: const Icon(Icons.emoji_emotions_outlined),
              onPressed: _emoji,
            ),
            IconButton(
              tooltip: m.formatting,
              isSelected: _showFormatting,
              icon: const Icon(Icons.text_format),
              onPressed: () =>
                  setState(() => _showFormatting = !_showFormatting),
            ),
            IconButton(
              tooltip: m.addTitle,
              isSelected: _showTitle,
              icon: const Icon(Icons.title),
              onPressed: () => setState(() => _showTitle = !_showTitle),
            ),
            if (!hasPoll)
              IconButton(
                tooltip: m.poll,
                icon: const Icon(Icons.poll_outlined),
                onPressed: () => setState(() => _pollOpen = true),
              ),
            if (widget.allowAnonymous)
              Tooltip(
                message: m.postAnonymously,
                child: FilterChip(
                  label: Text(m.anonymous),
                  selected: _anonymous,
                  onSelected: (v) => setState(() => _anonymous = v),
                ),
              ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              _error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Expanded(child: SubmitHint()),
            FilledButton(
              onPressed: _canSubmit ? _submit : null,
              child: Text(
                _pending
                    ? m.creating
                    : _files.isUploading
                    ? m.uploading
                    : m.publish,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

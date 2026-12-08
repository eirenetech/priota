import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/posts/composer/attachment_tray.dart';
import 'package:priota/features/posts/composer/attachments_controller.dart';
import 'package:priota/features/posts/composer/composer_controller.dart';
import 'package:priota/features/posts/composer/composer_field.dart';
import 'package:priota/features/posts/composer/formatting_bar.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/posts_api.dart';
import 'package:priota/features/posts/text_utils.dart';
import 'package:priota/features/posts/widgets/reactions.dart';
import 'package:priota/l10n/theta/c_composer.dart';
import 'package:priota/l10n/theta/c_emoji.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/states.dart';
import 'package:priota/theme/skin_widgets.dart';

/// `/grupper/:slug/opslag/:id/rediger`: edit a post's text and attachments
/// (Theta's `PostEditor`). Pops with the saved post when it was pushed,
/// else goes to the post.
class EditPostScreen extends StatefulWidget {
  const EditPostScreen({super.key, required this.slug, required this.postId});

  final String slug;
  final int? postId;

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends State<EditPostScreen> {
  PostCard? _post;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final id = widget.postId;
    if (id == null) {
      setState(() => _error = ApiException(404, 'notFound', ''));
      return;
    }
    setState(() => _error = null);
    try {
      final p = await AppScope.api(context).fetchPost(id);
      if (mounted) setState(() => _post = p);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _close([PostCard? saved]) {
    if (context.canPop()) {
      context.pop(saved);
    } else {
      context.go(
        '/grupper/${saved?.group.slug ?? widget.slug}/opslag/${widget.postId}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = GroupsMessages.of(context);
    final post = _post;
    final err = _error;
    Widget body;
    Widget back() => TextButton(
      onPressed: () => openGroup(context, widget.slug),
      child: Text(g.backToGroup),
    );
    if (err != null) {
      final notFound = err.code == 'notFound';
      final refusal =
          err.status >= 400 && err.status < 500 && err.status != 429;
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(notFound ? g.postNotFound : g.postLoadFailed),
            if (!notFound && !refusal)
              TextButton(onPressed: _load, child: Text(g.tryAgain)),
            back(),
          ],
        ),
      );
    } else if (post == null) {
      body = const LoadingView();
    } else if (post.can['edit'] != true) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [Text(g.cannotEditPost), back()],
        ),
      );
    } else {
      body = SingleChildScrollView(
        padding: readablePadding(
          MediaQuery.sizeOf(context).width,
          vertical: 16,
        ).add(const EdgeInsets.symmetric(horizontal: 16)),
        child: SkinPanel(
          padding: context.skin.isClassic
              ? EdgeInsets.zero
              : const EdgeInsets.all(18),
          child: PostEditor(post: post, onSaved: _close, onCancel: _close),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(g.editPostTitle),
        leading: IconButton(
          tooltip: CommonMessages.of(context).close,
          icon: const Icon(Icons.close),
          onPressed: _close,
        ),
      ),
      body: body,
    );
  }
}

/// The post editor: its markdown (mentions shown by name) and its
/// attachments; `PATCH /posts/{id}` with both. Title, polls and the
/// anonymous choice are not editable, as on the web.
class PostEditor extends StatefulWidget {
  const PostEditor({
    super.key,
    required this.post,
    required this.onSaved,
    required this.onCancel,
  });

  /// As `GET /posts/{id}` returns it to someone who may edit it (with
  /// `bodyMarkdown`).
  final PostCard post;
  final ValueChanged<PostCard> onSaved;
  final VoidCallback onCancel;

  @override
  State<PostEditor> createState() => _PostEditorState();
}

class _PostEditorState extends State<PostEditor> {
  final _text = ComposerController();
  late final AttachmentsController _files = AttachmentsController(
    api: AppScope.read(context).api,
    scope: GroupUploadScope(widget.post.group.id),
    existing: widget.post.allAttachments,
  );
  bool _saving = false;
  bool _formatting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _text.setRaw(
      widget.post.bodyMarkdown ?? '',
      names: mentionNamesFromHtml(widget.post.bodyHtml),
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
    final m = CComposerMessages.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = await AppScope.api(context).updatePost(
        widget.post.id,
        bodyMarkdown: _text.rawMarkdown,
        attachments: _files.inputs,
      );
      if (!mounted) return;
      final post = updated.isEmpty
          ? widget.post
          : PostCard.fromJson({...widget.post.raw, ...updated});
      if (post.isHidden && !widget.post.isHidden) {
        showToast(context, m.heldAfterEdit);
      }
      widget.onSaved(post);
    } on ApiException {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = m.saveFailed;
        });
      }
    }
  }

  Future<void> _emoji() async {
    final picked = await showEmojiPicker(
      context,
      groupRef: '${widget.post.group.id}',
    );
    if (picked == null) return;
    _text.insertAtCaret(picked.isCustom ? ':${picked.emoji}:' : picked.emoji);
  }

  @override
  Widget build(BuildContext context) {
    final m = CComposerMessages.of(context);
    final common = CommonMessages.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: m.editThePost,
          child: ComposerField(
            controller: _text,
            groupRef: '${widget.post.group.id}',
            hintText: m.writeYourPost,
            minLines: 5,
            maxLines: 20,
            autofocus: true,
            onSubmit: _save,
          ),
        ),
        if (_formatting) FormattingBar(controller: _text),
        const SizedBox(height: 8),
        AttachmentTray(controller: _files),
        Wrap(
          children: [
            IconButton(
              tooltip: m.addPhotoOrVideo,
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
              isSelected: _formatting,
              icon: const Icon(Icons.text_format),
              onPressed: () => setState(() => _formatting = !_formatting),
            ),
          ],
        ),
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Expanded(child: SubmitHint()),
            TextButton(onPressed: widget.onCancel, child: Text(common.cancel)),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _canSave ? _save : null,
              child: Text(
                _saving
                    ? m.savingDots
                    : _files.isUploading
                    ? m.uploadingDots
                    : common.save,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

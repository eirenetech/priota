import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mime/mime.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/l10n/app/messages.dart';
import 'package:priota/l10n/theta/c_attachments.dart';
import 'package:priota/l10n/theta/c_post.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/theme/skin.dart';

/// What the composer hands over: the words, and the uploads to attach.
class ComposedMessage {
  ComposedMessage(this.text, this.attachments);

  final String text;

  /// `{uploadId, kind}` per file, as `POST …/messages` takes them.
  final List<Json> attachments;
}

/// The field under a thread (`MessageComposer` upstream): Enter sends on a
/// desktop, a paperclip uploads files with a [ConversationUploadScope].
/// A failed send puts the words back and says why.
class MessageComposerBar extends StatefulWidget {
  const MessageComposerBar({
    super.key,
    required this.onSend,
    this.uploadScope,
    this.allowEmpty = false,
    this.autofocus = false,
    this.placeholder,
  });

  /// Throws to keep the text; an [ApiException]'s message is shown.
  final Future<void> Function(ComposedMessage message) onSend;

  /// Null: no attachments (a conversation that does not exist yet).
  final UploadScope? uploadScope;
  final bool allowEmpty;
  final bool autofocus;
  final String? placeholder;

  @override
  State<MessageComposerBar> createState() => MessageComposerBarState();
}

class MessageComposerBarState extends State<MessageComposerBar> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  final _files = <PendingAttachment>[];
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void focus() => _focus.requestFocus();

  bool get _uploading => _files.any((f) => !f.ready && f.error == null);

  bool get _canSend =>
      (_text.text.trim().isNotEmpty ||
          _files.any((f) => f.ready) ||
          widget.allowEmpty) &&
      !_uploading &&
      !_sending;

  Future<void> _send() async {
    if (!_canSend) return;
    final text = _text.text.trim();
    final ready = _files.where((f) => f.ready).toList();
    final attachments = [
      for (final f in ready) {'uploadId': f.uploadId, 'kind': ?f.kind},
    ];
    final shown = _text.text;
    setState(() {
      _sending = true;
      _error = null;
    });
    _text.clear();
    try {
      await widget.onSend(ComposedMessage(text, attachments));
      if (mounted) setState(() => _files.removeWhere(ready.contains));
    } catch (e) {
      if (!mounted) return;
      final now = _text.text;
      _text.text = now.trim().isEmpty ? shown : '$shown\n$now';
      setState(
        () => _error = e is ApiException
            ? e.message
            : DmsMessages.of(context).sendFailed,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _pick() async {
    final scope = widget.uploadScope;
    if (scope == null) return;
    final List<PlatformFile> picked;
    try {
      picked = await FilePicker.pickFiles();
    } catch (_) {
      return;
    }
    if (!mounted) return;
    final api = AppScope.api(context);
    for (final file in picked) {
      final p = PendingAttachment(key: const Uuid().v4(), filename: file.name);
      setState(() => _files.add(p));
      try {
        final bytes = await file.readAsBytes();
        final up = await api.uploadBytes(
          bytes,
          filename: file.name,
          scope: scope,
          idempotencyKey: p.key,
        );
        final type =
            up.contentType ??
            lookupMimeType(file.name) ??
            'application/octet-stream';
        p.uploadId = up.id;
        p.kind = type.startsWith('image/')
            ? 'image'
            : type.startsWith('video/')
            ? 'video'
            : type.startsWith('audio/')
            ? 'audio'
            : 'file';
      } on ApiException catch (e) {
        p.error = e.message;
      } catch (_) {
        if (mounted) p.error = CAttachmentsMessages.of(context).failed;
      }
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = DmsMessages.of(context);
    final c = CommonMessages.of(context);
    final ta = CAttachmentsMessages.of(context);
    final sending = CPostMessages.of(context).sending;
    final scheme = Theme.of(context).colorScheme;
    final classic = context.skin.isClassic;
    final sendIcon = _sending
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.send);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_files.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final f in _files)
                  InputChip(
                    avatar: f.error != null
                        ? Icon(Icons.error_outline, color: scheme.error)
                        : f.ready
                        ? const Icon(Icons.attach_file)
                        : const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                    label: Text(
                      f.error != null
                          ? '${f.filename} · ${f.error}'
                          : f.ready
                          ? f.filename
                          : '${f.filename} · ${ta.uploading}',
                      overflow: TextOverflow.ellipsis,
                    ),
                    deleteButtonTooltipMessage: ta.removeFile(f.filename),
                    onDeleted: () => setState(() => _files.remove(f)),
                  ),
              ],
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (widget.uploadScope != null)
              IconButton(
                tooltip: t.attachFile,
                onPressed: _sending ? null : _pick,
                icon: const Icon(Icons.attach_file),
              ),
            Expanded(
              child: SubmitOnEnter(
                onSubmit: _send,
                child: TextField(
                  controller: _text,
                  focusNode: _focus,
                  autofocus: widget.autofocus,
                  minLines: 1,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: widget.placeholder ?? t.composerPlaceholder,
                    labelText: null,
                    helperText: isDesktop
                        ? MessagesAppMessages.of(context).enterSends
                        : null,
                    border: classic ? const OutlineInputBorder() : null,
                    isDense: true,
                  ),
                ),
              ),
            ),
            if (classic)
              IconButton(
                tooltip: _sending ? sending : c.send,
                onPressed: _canSend ? _send : null,
                icon: sendIcon,
              )
            else
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: IconButton.filled(
                  tooltip: _sending ? sending : c.send,
                  onPressed: _canSend ? _send : null,
                  icon: sendIcon,
                ),
              ),
          ],
        ),
        if (_sending)
          Semantics(
            liveRegion: true,
            child: Text(sending, style: Theme.of(context).textTheme.bodySmall),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(_error!, style: TextStyle(color: scheme.error)),
          ),
      ],
    );
  }
}

import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/config.dart';
import 'package:priota/features/reports/reports_api.dart';
import 'package:priota/features/reports/widgets.dart';
import 'package:priota/l10n/theta/c_feedback.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/feedback.dart';

/// Picks image files; replaced in tests.
typedef ImagePicker = Future<List<({String name, Uint8List bytes})>> Function();

Future<List<({String name, Uint8List bytes})>> _pickImages() async {
  final files = await FilePicker.pickFiles(type: FileType.image);
  return [for (final f in files) (name: f.name, bytes: await f.readAsBytes())];
}

/// What this client says it is when the sender ticks "send technical info"
/// (`clientInfo`, which the server checks against `CLIENT_INFO`).
String describeThisClient() {
  if (kIsWeb) return kUserAgent;
  final os = Platform.isIOS
      ? 'iOS'
      : Platform.isAndroid
      ? 'Android'
      : Platform.isMacOS
      ? 'macOS'
      : Platform.isWindows
      ? 'Windows'
      : 'Linux';
  return '$kUserAgent · $os';
}

/// `/feedback`: the feedback dialog as a page (FeedbackButton.tsx's form,
/// app/feedback/page.tsx upstream). Text with pictures; Priota has no voice
/// recorder, so the voice mode is left out.
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key, this.pickImages});

  final ImagePicker? pickImages;

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _Image {
  _Image(this.id, this.bytes);
  final int id;
  final Uint8List bytes;
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _text = TextEditingController();
  final _images = <_Image>[];
  int _uploading = 0;
  bool _submitting = false;
  bool _done = false;
  bool _sendClientInfo = false;
  String? _error;

  /// One key per submission, so a retry of the same one is not two.
  String _key = const Uuid().v4();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _dirty =>
      !_done &&
      (_text.text.trim().isNotEmpty || _images.isNotEmpty || _uploading > 0);

  bool get _canSubmit =>
      !_submitting &&
      _uploading == 0 &&
      (_text.text.trim().length >= 3 || _images.isNotEmpty);

  Future<void> _addImages() async {
    final t = CFeedbackMessages.of(context);
    final api = AppScope.api(context);
    final picked = await (widget.pickImages ?? _pickImages)();
    for (final file in picked) {
      if (!mounted) return;
      setState(() => _uploading++);
      try {
        final upload = await api.uploadBytes(
          file.bytes,
          filename: file.name,
          scope: const RawUploadScope({'type': 'feedback'}),
        );
        if (mounted) setState(() => _images.add(_Image(upload.id, file.bytes)));
      } on ApiException catch (e) {
        if (mounted) {
          setState(
            () => _error = e.isNetwork ? t.imageUploadFailed : e.message,
          );
        }
      } finally {
        if (mounted) setState(() => _uploading--);
      }
    }
  }

  Future<void> _submit() async {
    final t = CFeedbackMessages.of(context);
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final text = _text.text.trim();
      await AppScope.api(context).sendFeedback(
        message: text.isEmpty ? null : text,
        imageUploadIds: [for (final i in _images) i.id],
        clientInfo: _sendClientInfo ? describeThisClient() : null,
        idempotencyKey: _key,
      );
      if (mounted) setState(() => _done = true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = switch (e.code) {
          'bodyEmpty' => t.bodyEmpty,
          'attachmentNotOwned' => t.attachmentNotOwned,
          'rateLimited' => t.rateLimited,
          _ => e.isNetwork ? t.sendFailed : e.message,
        };
        // A refused submission is a new one when sent again.
        if (!e.isNetwork) _key = const Uuid().v4();
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// A dismissal that would lose work asks first (OSO-679).
  Future<bool> _confirmDiscard() async {
    final t = CFeedbackMessages.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.discardTitle),
        content: Text(t.discardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.keepWriting),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.discard),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final t = CFeedbackMessages.of(context);
    final tc = CommonMessages.of(context);
    return PopScope(
      canPop: !_dirty && !_submitting,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || _submitting) return;
        if (await _confirmDiscard() && context.mounted) {
          setState(() => _done = true);
          leaveTaskPage(context, '/feed');
        }
      },
      child: TaskPage(
        title: FeedbackMessages.of(context).title,
        child: _done
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.thanks,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  NoteText(t.thanksBody),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      onPressed: () => leaveTaskPage(context, '/feed'),
                      child: Text(tc.close),
                    ),
                  ),
                ],
              )
            : _form(context),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final t = CFeedbackMessages.of(context);
    final clientInfo = describeThisClient();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.giveFeedback, style: Theme.of(context).textTheme.titleMedium),
        NoteText(t.underDevelopment),
        const SizedBox(height: 12),
        TextField(
          controller: _text,
          minLines: 4,
          maxLines: 10,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: t.placeholder,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, image) in _images.indexed)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      image.bytes,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const SizedBox.square(dimension: 72),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton.filledTonal(
                      visualDensity: VisualDensity.compact,
                      iconSize: 16,
                      tooltip: t.removePhoto(i + 1),
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _images.removeAt(i)),
                    ),
                  ),
                ],
              ),
          ],
        ),
        TextButton.icon(
          onPressed: _submitting ? null : _addImages,
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: Text(t.addImage),
        ),
        CheckboxListTile(
          value: _sendClientInfo,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(t.sendClientInfo(clientInfo)),
          onChanged: (v) => setState(() => _sendClientInfo = v ?? false),
        ),
        if (_error != null) NoteText(_error!, error: true),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: _canSubmit ? _submit : null,
            child: Text(
              _submitting
                  ? t.sending
                  : _uploading > 0
                  ? t.uploading
                  : t.sendFeedback,
            ),
          ),
        ),
      ],
    );
  }
}

import 'dart:io' show File;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/features/posts/composer/tus.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/posts_api.dart';

/// One row in the composer's tray (Theta's tray `Attachment`).
class TrayItem {
  TrayItem({
    required this.key,
    required this.filename,
    required this.kind,
    this.uploadId,
    this.status = 'ready',
    this.uploading = false,
    this.previewBytes,
    this.previewUrl,
    this.altText,
  });

  final String key;
  final String filename;

  /// image, video or file.
  final String kind;
  int? uploadId;
  String status;
  bool uploading;
  double? progress;
  final Uint8List? previewBytes;
  final String? previewUrl;
  String? altText;
  bool altTouched = false;
  TusUpload? tus;

  bool get isMedia => kind == 'image' || kind == 'video';
}

/// The size limit a file broke: what it is, its size and the limit, for
/// `format.tooLarge(noun, size, limitMb)`.
class TooLarge implements Exception {
  TooLarge(this.kind, this.size, this.limitMb);
  final String kind;
  final int size;
  final num limitMb;
}

/// Limits from `GET /meta`, read once per session.
Future<UploadLimits?>? _limits;

/// Forgets the limits read from `GET /meta` (tests; another instance).
@visibleForTesting
void resetUploadLimits() => _limits = null;

/// The composer's attachments (Theta's `useAttachments`): picks files,
/// uploads them one at a time (`POST /uploads`, or a TUS video ticket when
/// `meta.uploads` says so), and gives the ordered `uploadId`s to send.
class AttachmentsController extends ChangeNotifier {
  AttachmentsController({
    required this.api,
    required this.scope,
    List<PostAttachment> existing = const [],
    this.tusClient,
  }) {
    for (final a in existing) {
      items.add(
        TrayItem(
          key: 'a${a.id}',
          filename: a.filename,
          kind: a.isImage
              ? 'image'
              : a.isVideo
              ? 'video'
              : 'file',
          uploadId: a.uploadId,
          status: a.status,
          previewUrl: a.isVideo ? a.posterUrl : (a.thumb ?? a.display),
          altText: a.altText,
        ),
      );
    }
  }

  final ApiClient api;
  final UploadScope scope;

  /// For TUS requests (a test passes a mock).
  final http.Client? tusClient;

  final List<TrayItem> items = [];
  final List<Future<void> Function()> _queue = [];
  bool _running = false;

  /// The last upload error (an [ApiException] or [TooLarge]).
  Object? error;

  bool get isUploading => items.any((i) => i.uploading);
  bool get hasContent => items.any((i) => !i.uploading && i.uploadId != null);
  bool get isEmpty => items.isEmpty;

  List<AttachmentInput> get inputs => [
    for (final i in _ordered)
      if (i.uploadId != null)
        AttachmentInput(
          i.uploadId!,
          altText: (i.altText?.trim().isEmpty ?? true)
              ? null
              : i.altText!.trim(),
          altTextSet: i.altTouched && i.isMedia,
        ),
  ];

  /// Media first, then files, as the tray draws them.
  List<TrayItem> get _ordered => [
    ...items.where((i) => i.isMedia),
    ...items.where((i) => !i.isMedia),
  ];

  /// What has changed since [initial] (for the editor's dirty check).
  String get signature =>
      _ordered.map((i) => i.uploading ? '…' : '${i.uploadId}').join(',');

  Future<UploadLimits?> _loadLimits() =>
      _limits ??= api.uploadLimits().catchError((Object _) {
        _limits = null;
        return null;
      });

  /// Opens the file picker: photos and videos, or any file.
  Future<void> pick({required bool media}) async {
    final files = await FilePicker.pickFiles(
      type: media ? FileType.media : FileType.any,
    );
    for (final f in files) {
      final path = kIsWeb ? null : f.path;
      if (path != null) {
        final file = File(path);
        await addFile(f.name, await file.length(), (off, n) async {
          final raf = await file.open();
          try {
            await raf.setPosition(off);
            return await raf.read(n);
          } finally {
            await raf.close();
          }
        });
      } else {
        await addBytes(f.name, await f.readAsBytes());
      }
    }
  }

  Future<void> addBytes(String filename, Uint8List bytes) => addFile(
    filename,
    bytes.length,
    (off, n) async => Uint8List.sublistView(bytes, off, off + n),
    head: bytes.length > 64 ? bytes.sublist(0, 64) : bytes,
  );

  /// Adds a file to the tray and queues its upload.
  Future<void> addFile(
    String filename,
    int size,
    ByteReader read, {
    Uint8List? head,
  }) async {
    final limits = await _loadLimits();
    final header = head ?? await read(0, size < 64 ? size : 64);
    final mime = lookupMimeType(filename, headerBytes: header) ?? '';
    final ext = filename.contains('.')
        ? filename.split('.').last.toLowerCase()
        : '';
    final isVideo =
        mime.startsWith('video/') ||
        (limits?.videoExtensions.contains(ext) ?? false);
    final kind = isVideo
        ? 'video'
        : mime.startsWith('image/') && mime != 'image/tiff'
        ? 'image'
        : 'file';

    if (limits != null) {
      final limitKb = switch (kind) {
        'video' => limits.maxVideoSizeKb,
        'image' => limits.maxImageSizeKb,
        _ => limits.maxAttachmentSizeKb,
      };
      if (limitKb > 0 && size > limitKb * 1024) {
        error = TooLarge(kind, size, limitKb / 1024);
        notifyListeners();
        return;
      }
    }

    final item = TrayItem(
      key: const Uuid().v4(),
      filename: filename,
      kind: kind,
      uploading: true,
      previewBytes: kind == 'image' ? await read(0, size) : null,
    );
    items.add(item);
    error = null;
    notifyListeners();

    final useTus = isVideo && (limits?.videoTus ?? false);
    _queue.add(
      () => useTus
          ? _uploadTus(item, size, read, mime.isEmpty ? 'video/mp4' : mime)
          : _uploadMultipart(item, size, read, mime),
    );
    _drain();
  }

  Future<void> _drain() async {
    if (_running) return;
    _running = true;
    while (_queue.isNotEmpty) {
      await _queue.removeAt(0)();
    }
    _running = false;
  }

  Future<void> _uploadMultipart(
    TrayItem item,
    int size,
    ByteReader read,
    String mime,
  ) async {
    if (!items.contains(item)) return;
    try {
      final up = await api.uploadBytes(
        await read(0, size),
        filename: item.filename,
        scope: scope,
        contentType: mime.isEmpty ? null : mime,
      );
      _finish(item, up);
    } catch (e) {
      _fail(item, e);
    }
  }

  Future<void> _uploadTus(
    TrayItem item,
    int size,
    ByteReader read,
    String mime,
  ) async {
    if (!items.contains(item)) return;
    try {
      final hash = await sha1OfFile(read, size);
      item.progress = 0.15;
      notifyListeners();
      final ticket = await api.videoUploadTicket(
        filename: item.filename,
        sha1: hash,
        filesize: size,
        scope: scope,
      );
      final tus = TusUpload(
        ticket: ticket,
        read: read,
        size: size,
        filename: item.filename,
        contentType: mime,
        client: tusClient,
      );
      item.tus = tus;
      await tus.start(
        onProgress: (p) {
          item.progress = 0.15 + 0.85 * p;
          notifyListeners();
        },
      );
      _finish(item, ticket.upload);
    } catch (e) {
      if (e is ApiException && e.code == 'aborted') return;
      _fail(item, e);
    }
  }

  void _finish(TrayItem item, Upload up) {
    if (!items.contains(item)) return;
    if (up.status == 'failed') {
      items.remove(item);
      error = ApiException(422, 'videoProcessingFailed', '');
    } else {
      item
        ..uploadId = up.id
        ..status = up.status
        ..uploading = false;
    }
    notifyListeners();
  }

  void _fail(TrayItem item, Object e) {
    items.remove(item);
    error = e;
    notifyListeners();
  }

  void remove(TrayItem item) {
    item.tus?.abort();
    items.remove(item);
    error = null;
    notifyListeners();
  }

  /// Moves a photo or video left (-1) or right (+1) among the media.
  void move(TrayItem item, int delta) {
    final media = items.where((i) => i.isMedia).toList();
    final at = media.indexOf(item);
    final to = at + delta;
    if (at < 0 || to < 0 || to >= media.length) return;
    final other = media[to];
    final a = items.indexOf(item), b = items.indexOf(other);
    items[a] = other;
    items[b] = item;
    notifyListeners();
  }

  void setAltText(TrayItem item, String text) {
    item
      ..altText = text
      ..altTouched = true;
    notifyListeners();
  }

  void dismissError() {
    error = null;
    notifyListeners();
  }

  void clear() {
    for (final i in items) {
      i.tus?.abort();
    }
    items.clear();
    error = null;
    notifyListeners();
  }
}

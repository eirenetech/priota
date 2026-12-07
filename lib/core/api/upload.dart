import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/config.dart';
import 'package:priota/l10n/app/core.dart';

/// An uploaded file (`Upload` in the API). Attach it by [id] (`uploadId`).
class Upload {
  Upload({
    required this.id,
    required this.filename,
    this.contentType,
    required this.filesize,
    this.width,
    this.height,
    required this.url,
    required this.status,
    this.thumb,
    required this.raw,
  });

  factory Upload.fromJson(Json j) {
    final r = j['renditions'];
    return Upload(
      id: (j['id'] as num).toInt(),
      filename: j['filename'] as String? ?? 'fil',
      contentType: j['contentType'] as String?,
      filesize: (j['filesize'] as num?)?.toInt() ?? 0,
      width: (j['width'] as num?)?.toInt(),
      height: (j['height'] as num?)?.toInt(),
      url: j['url'] as String? ?? '',
      status: j['status'] as String? ?? 'ready',
      thumb: r is Json ? (r['thumb'] ?? r['grid']) as String? : null,
      raw: j,
    );
  }

  final int id;
  final String filename;
  final String? contentType;
  final int filesize;
  final int? width;
  final int? height;
  final String url;
  final String status;
  final String? thumb;
  final Json raw;

  bool get isImage => contentType?.startsWith('image/') ?? false;
}

/// What a file is for; the server authorizes it before anything references
/// the upload. See `POST /uploads` in backend/openapi.json.
sealed class UploadScope {
  const UploadScope();
  Map<String, Object> toJson();
}

class GroupUploadScope extends UploadScope {
  const GroupUploadScope(this.groupId);
  final int groupId;
  @override
  Map<String, Object> toJson() => {'type': 'group', 'id': groupId};
}

class ConversationUploadScope extends UploadScope {
  const ConversationUploadScope(this.conversationId);
  final int conversationId;
  @override
  Map<String, Object> toJson() => {
    'type': 'conversation',
    'id': conversationId,
  };
}

class AvatarUploadScope extends UploadScope {
  const AvatarUploadScope();
  @override
  Map<String, Object> toJson() => {'type': 'avatar'};
}

class DocumentUploadScope extends UploadScope {
  const DocumentUploadScope(this.groupId);
  final int groupId;
  @override
  Map<String, Object> toJson() => {'type': 'document', 'groupId': groupId};
}

/// Any other scope the API defines (event covers, group covers, …).
class RawUploadScope extends UploadScope {
  const RawUploadScope(this.json);
  final Map<String, Object> json;
  @override
  Map<String, Object> toJson() => json;
}

extension Uploads on ApiClient {
  /// `POST /uploads`: one file, multipart, with an `Idempotency-Key`, so a
  /// retry of the same call never makes two uploads. Videos on a host that
  /// uses TUS (`meta.uploads.videoHost`) go through `POST /uploads/video`
  /// instead; this handles images, audio and documents.
  Future<Upload> uploadBytes(
    Uint8List bytes, {
    required String filename,
    required UploadScope scope,
    String? contentType,
    Map<String, String> fields = const {},
    String? idempotencyKey,
    void Function(double fraction)? onProgress,
  }) async {
    final type =
        contentType ??
        lookupMimeType(filename, headerBytes: bytes) ??
        'application/octet-stream';
    final req = http.MultipartRequest('POST', uri('/uploads'));
    req.headers.addAll({
      'Accept': 'application/json',
      'X-Theta-Client': kClientId,
      'User-Agent': kUserAgent,
      'Idempotency-Key': idempotencyKey ?? const Uuid().v4(),
      if (token != null) 'Authorization': 'Bearer $token',
    });
    req.fields['scope'] = jsonEncode(scope.toJson());
    req.fields.addAll(fields);
    req.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: filename,
        contentType: MediaType.parse(type),
      ),
    );

    onProgress?.call(0);
    final http.Response res;
    try {
      res = await http.Response.fromStream(
        await httpClient.send(req).timeout(const Duration(minutes: 5)),
      );
    } on TimeoutException {
      throw ApiException(0, 'network', CoreAppMessages.active.uploadTooSlow);
    } catch (_) {
      throw ApiException(0, 'network', CoreAppMessages.active.cannotReachTheta);
    }
    onProgress?.call(1);

    dynamic body;
    try {
      body = res.body.isEmpty ? null : jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      body = null;
    }
    if (res.statusCode == 401 && token != null) onUnauthorized?.call();
    if (res.statusCode >= 400) {
      final err = body is Map ? body['error'] : null;
      throw ApiException(
        res.statusCode,
        (err is Map ? err['code'] as String? : null) ?? 'http${res.statusCode}',
        (err is Map ? err['message'] as String? : null) ??
            CoreAppMessages.active.uploadFailedStatus(res.statusCode),
      );
    }
    return Upload.fromJson((body as Json)['data'] as Json);
  }
}

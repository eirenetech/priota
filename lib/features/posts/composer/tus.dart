import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/posts/models.dart';

/// Reads [length] bytes of the file from [offset].
typedef ByteReader = Future<Uint8List> Function(int offset, int length);

/// SHA-1 (hex) of a file read in 8 MB pieces, for `POST /uploads/video`.
Future<String> sha1OfFile(ByteReader read, int size) async {
  const piece = 8 * 1024 * 1024;
  final out = _DigestSink();
  final input = sha1.startChunkedConversion(out);
  for (var off = 0; off < size; off += piece) {
    final n = size - off < piece ? size - off : piece;
    input.add(await read(off, n));
  }
  input.close();
  return out.value.toString();
}

class _DigestSink implements Sink<Digest> {
  late Digest value;
  @override
  void add(Digest data) => value = data;
  @override
  void close() {}
}

/// A minimal TUS 1.0 client for a video ticket (Theta's
/// `lib/api/videoUpload.ts` and the native app's `dm/video.ts`): create
/// (`POST`, `Location`), send (`PATCH` with `Upload-Offset`), resume
/// (`HEAD`), abort (`DELETE`). The ticket's headers go along unread.
class TusUpload {
  TusUpload({
    required this.ticket,
    required this.read,
    required this.size,
    required this.filename,
    required this.contentType,
    http.Client? client,
    this.chunkSize = 32 * 1024 * 1024,
    this.retryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 3),
      Duration(seconds: 5),
      Duration(seconds: 10),
    ],
  }) : _client = client ?? http.Client();

  final VideoTicket ticket;
  final ByteReader read;
  final int size;
  final String filename;
  final String contentType;
  final int chunkSize;
  final List<Duration> retryDelays;
  final http.Client _client;

  Uri? _location;
  bool _aborted = false;

  static bool _retryable(int status) =>
      status == 0 ||
      status >= 500 ||
      status == 408 ||
      status == 409 ||
      status == 429;

  Map<String, String> get _base => {
    ...ticket.headers,
    'Tus-Resumable': '1.0.0',
  };

  bool get _expired =>
      DateTime.now().millisecondsSinceEpoch ~/ 1000 >= ticket.expires - 5;

  /// Sends the whole file; [onProgress] gets 0..1.
  Future<void> start({void Function(double)? onProgress}) async {
    var offset = 0;
    var failures = 0;
    while (true) {
      if (_aborted) throw ApiException(0, 'aborted', '');
      try {
        _location ??= await _create();
        if (offset >= size) break;
        offset = await _patch(offset);
        failures = 0;
        onProgress?.call(size == 0 ? 1 : offset / size);
        if (offset >= size) break;
      } on _TusError catch (e) {
        if (!_retryable(e.status) ||
            failures >= retryDelays.length ||
            _expired) {
          throw ApiException(e.status, 'uploadFailed', e.message);
        }
        await Future<void>.delayed(retryDelays[failures++]);
        if (_location != null) {
          final resumed = await _head();
          if (resumed == null) {
            _location = null;
            offset = 0;
          } else {
            offset = resumed;
          }
        }
      }
    }
    onProgress?.call(1);
  }

  /// Stops and asks the server to forget the partial upload.
  Future<void> abort() async {
    _aborted = true;
    final loc = _location;
    if (loc == null) return;
    try {
      await _client.delete(loc, headers: _base);
    } catch (_) {}
  }

  Future<Uri> _create() async {
    final endpoint = Uri.parse(ticket.endpoint);
    final res = await _send(
      http.Request('POST', endpoint)
        ..headers.addAll({
          ..._base,
          'Upload-Length': '$size',
          'Upload-Metadata':
              'filetype ${base64.encode(utf8.encode(contentType))},'
              'title ${base64.encode(utf8.encode(filename))}',
        }),
    );
    final loc = res.headers['location'];
    if (res.statusCode != 201 || loc == null) {
      throw _TusError(res.statusCode, 'create ${res.statusCode}');
    }
    return endpoint.resolve(loc);
  }

  Future<int> _patch(int from) async {
    final n = size - from < chunkSize ? size - from : chunkSize;
    final bytes = await read(from, n);
    final req = http.Request('PATCH', _location!)
      ..headers.addAll({
        ..._base,
        'Upload-Offset': '$from',
        'Content-Type': 'application/offset+octet-stream',
      })
      ..bodyBytes = bytes;
    final res = await _send(req);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw _TusError(res.statusCode, 'patch ${res.statusCode}');
    }
    return int.tryParse(res.headers['upload-offset'] ?? '') ?? from + n;
  }

  /// The server's offset, or null when the upload must be created again.
  Future<int?> _head() async {
    try {
      final res = await _send(
        http.Request('HEAD', _location!)..headers.addAll(_base),
      );
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
      return int.tryParse(res.headers['upload-offset'] ?? '');
    } on _TusError {
      return null;
    }
  }

  Future<http.Response> _send(http.Request req) async {
    try {
      return await http.Response.fromStream(
        await _client.send(req).timeout(const Duration(minutes: 10)),
      );
    } on TimeoutException {
      throw _TusError(0, 'timeout');
    } catch (e) {
      if (e is _TusError) rethrow;
      throw _TusError(0, '$e');
    }
  }
}

class _TusError implements Exception {
  _TusError(this.status, this.message);
  final int status;
  final String message;
}

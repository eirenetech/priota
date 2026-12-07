import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:priota/core/config.dart';
import 'package:priota/l10n/app/core.dart';

/// An error from the Theta API. [code] is the API's `error.code` (an open
/// enum: switch on the ones you know, show [message] for the rest), or
/// `network` when the server could not be reached.
class ApiException implements Exception {
  ApiException(
    this.status,
    this.code,
    this.message, {
    this.retryAfter,
    this.fields = const [],
    this.detail = const {},
  });

  final int status;
  final String code;
  final String message;
  final int? retryAfter;

  /// Per-field problems (`error.fields`: `{path, code, message}`), to show
  /// under the field they concern.
  final List<Map<String, dynamic>> fields;

  /// The whole `error` object (`provider`, `takeover`, `callId`, …).
  final Map<String, dynamic> detail;

  /// The message for one field (`fields[].path` joined with dots, or its
  /// last segment), or null.
  String? fieldMessage(String name) {
    for (final f in fields) {
      final path = f['path'];
      final p = path is List ? path.join('.') : '$path';
      if (p == name || p.endsWith('.$name')) return f['message'] as String?;
    }
    return null;
  }

  bool get isUnauthenticated => status == 401 || code == 'unauthenticated';
  bool get isNetwork => code == 'network';

  @override
  String toString() => 'ApiException($status, $code): $message';
}

/// The `{data, page?, meta}` envelope every `/api/v1` response uses.
class ApiResponse {
  ApiResponse(this.data, this.meta, this.page);

  final dynamic data;
  final Map<String, dynamic> meta;
  final Map<String, dynamic>? page;
}

/// One page of a cursor-paged list.
class Paged<T> {
  Paged(this.items, {this.nextCursor, this.prevCursor, this.hasMore = false});

  final List<T> items;
  final String? nextCursor;
  final String? prevCursor;
  final bool hasMore;

  static Paged<T> fromResponse<T>(
    ApiResponse res,
    T Function(Map<String, dynamic>) parse,
  ) {
    final raw = res.data;
    final items = raw is List
        ? raw.whereType<Map<String, dynamic>>().map(parse).toList()
        : <T>[];
    final page = res.page;
    return Paged(
      items,
      nextCursor: page?['nextCursor'] as String?,
      prevCursor: page?['prevCursor'] as String?,
      hasMore: page?['hasMore'] == true,
    );
  }
}

/// A thin client for Theta's `/api/v1`, authenticated with the session token
/// from `POST /sessions` as `Authorization: Bearer`.
///
/// The server only puts the token in the login response for requests without
/// an `Origin` header, which is what native (dart:io) HTTP sends. It will not
/// work from Flutter web.
class ApiClient {
  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  /// The HTTP client every request goes through (uploads too), so tests can
  /// mock it.
  http.Client get httpClient => _http;

  String? token;

  /// The UI language (`da`, `en`, `kl`), sent as the `theta_locale` cookie so
  /// server-written texts (errors, notification lines) match it even before
  /// login. Signed in, the account's own `locale` wins on the server.
  String? locale;

  /// Called when an authenticated request comes back 401: the session ended.
  void Function()? onUnauthorized;

  Map<String, String> get imageHeaders =>
      token == null ? const {} : {'Authorization': 'Bearer $token'};

  Uri uri(String path, [Map<String, Object?>? query]) {
    final rel = path.startsWith('/') ? path.substring(1) : path;
    final u = kApiBase.resolve(rel);
    final q = <String, String>{
      for (final e in (query ?? const {}).entries)
        if (e.value != null) e.key: e.value.toString(),
    };
    return q.isEmpty ? u : u.replace(queryParameters: q);
  }

  Future<ApiResponse> get(String path, {Map<String, Object?>? query}) =>
      send('GET', path, query: query);

  Future<ApiResponse> post(
    String path, {
    Object? body,
    Map<String, Object?>? query,
    Map<String, String>? headers,
  }) => send(
    'POST',
    path,
    body: body ?? const {},
    query: query,
    headers: headers,
  );

  Future<ApiResponse> put(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) => send('PUT', path, body: body ?? const {}, headers: headers);

  Future<ApiResponse> patch(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) => send('PATCH', path, body: body ?? const {}, headers: headers);

  Future<ApiResponse> delete(
    String path, {
    Map<String, Object?>? query,
    Object? body,
    Map<String, String>? headers,
  }) => send('DELETE', path, query: query, body: body, headers: headers);

  /// [headers] adds to the defaults, e.g. `{'Idempotency-Key': const Uuid().v4()}`
  /// for the endpoints that require one.
  Future<ApiResponse> send(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
    Map<String, String>? headers,
  }) async {
    final req = http.Request(method, uri(path, query));
    req.headers.addAll({
      'Accept': 'application/json',
      'X-Theta-Client': kClientId,
      'User-Agent': kUserAgent,
    });
    if (locale != null) req.headers['Cookie'] = 'theta_locale=$locale';
    if (headers != null) req.headers.addAll(headers);
    final sentToken = token;
    if (sentToken != null) req.headers['Authorization'] = 'Bearer $sentToken';
    if (body != null) {
      req.headers['Content-Type'] = 'application/json';
      req.body = jsonEncode(body);
    }

    final http.Response res;
    try {
      res = await http.Response.fromStream(
        await _http.send(req).timeout(const Duration(seconds: 30)),
      );
    } on TimeoutException {
      throw ApiException(
        0,
        'network',
        CoreAppMessages.active.thetaNotAnswering,
      );
    } catch (_) {
      throw ApiException(0, 'network', CoreAppMessages.active.cannotReachTheta);
    }

    dynamic json;
    final text = utf8.decode(res.bodyBytes, allowMalformed: true);
    if (text.isNotEmpty) {
      try {
        json = jsonDecode(text);
      } on FormatException {
        json = null;
      }
    }

    if (res.statusCode >= 400) {
      final err = json is Map<String, dynamic> ? json['error'] : null;
      final ex = ApiException(
        res.statusCode,
        (err is Map ? err['code'] as String? : null) ?? 'http${res.statusCode}',
        (err is Map ? err['message'] as String? : null) ??
            CoreAppMessages.active.somethingWentWrongStatus(res.statusCode),
        retryAfter: err is Map ? err['retryAfter'] as int? : null,
        fields: err is Map && err['fields'] is List
            ? (err['fields'] as List).whereType<Map<String, dynamic>>().toList()
            : const [],
        detail: err is Map<String, dynamic> ? err : const {},
      );
      // Only a request that carried the current token can end the session.
      if (ex.isUnauthenticated && sentToken != null && sentToken == token) {
        onUnauthorized?.call();
      }
      throw ex;
    }

    if (json is! Map<String, dynamic>) {
      return ApiResponse(null, const {}, null);
    }
    return ApiResponse(
      json['data'],
      (json['meta'] as Map<String, dynamic>?) ?? const {},
      json['page'] as Map<String, dynamic>?,
    );
  }
}

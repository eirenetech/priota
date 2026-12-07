import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/config.dart';
import 'package:priota/features/settings/privacy_models.dart';

List<T> _list<T>(Object? data, T Function(Json) parse) =>
    data is List ? data.whereType<Json>().map(parse).toList() : <T>[];

/// Calls for Indstillinger → Privatliv, Forbundne apps and Verificering.
extension PrivacyApi on ApiClient {
  // Privatliv

  Future<Paged<BlockedUser>> blocks({String? cursor}) async {
    final res = await get('/me/blocks', query: {'cursor': cursor, 'limit': 50});
    return Paged.fromResponse(res, BlockedUser.fromJson);
  }

  Future<void> unblockUser(int userId) => delete('/me/blocks/$userId');

  /// "Hvem kan skrive til dig": `PATCH /me {dmSharedGroupsOnly}`.
  Future<Json?> setDmSharedGroupsOnly(bool value) async {
    final res = await patch('/me', body: {'dmSharedGroupsOnly': value});
    return res.data is Json ? res.data as Json : null;
  }

  /// Newest first.
  Future<List<DataExport>> dataExports() async {
    final res = await get('/me/data-exports');
    return _list(res.data, DataExport.fromJson);
  }

  Future<DataExport> requestDataExport(DataExportInclude include) async {
    final res = await post(
      '/me/data-exports',
      body: {'include': include.toJson()},
    );
    return DataExport.fromJson(res.data as Json);
  }

  /// Streams `GET /me/data-exports/{id}/download` (a zip, possibly several
  /// GB) into [target] with the session token. Throws [ApiException].
  Future<File> downloadDataExport(
    int id,
    File target, {
    http.Client? client,
  }) async {
    final c = client ?? http.Client();
    try {
      final req = http.Request('GET', uri('/me/data-exports/$id/download'));
      req.headers.addAll({
        'X-Theta-Client': kClientId,
        'User-Agent': kUserAgent,
        ...imageHeaders,
      });
      final http.StreamedResponse res;
      try {
        res = await c.send(req);
      } catch (_) {
        throw ApiException(
          0,
          'network',
          'Kunne ikke få forbindelse til Theta.',
        );
      }
      if (res.statusCode >= 400) {
        await res.stream.drain<void>();
        throw ApiException(
          res.statusCode,
          'http${res.statusCode}',
          'Noget gik galt (${res.statusCode}).',
        );
      }
      final sink = target.openWrite();
      try {
        await res.stream.pipe(sink);
      } catch (_) {
        throw ApiException(
          0,
          'network',
          'Kunne ikke få forbindelse til Theta.',
        );
      }
      return target;
    } finally {
      if (client == null) c.close();
    }
  }

  // Forbundne apps

  Future<List<ConnectedAppConsent>> connectedApps() async {
    final res = await get('/me/connected-apps');
    return _list(res.data, ConnectedAppConsent.fromJson);
  }

  Future<void> revokeConnectedApp(String slug) =>
      delete('/me/connected-apps/${Uri.encodeComponent(slug)}');

  // Verificering

  Future<IdentityVerification> identityVerification() async {
    final res = await get('/me/verification');
    return IdentityVerification.fromJson(
      res.data is Json ? res.data as Json : const {},
    );
  }

  Future<void> removeIdentityVerification() =>
      delete('/me/identity-verification');

  /// Runs whatever is still kept after the person was verified.
  Future<void> completeHeld() => post('/me/verification/complete-held');

  Future<void> withdrawHeldJoin(String groupRef) =>
      delete('/groups/${Uri.encodeComponent(groupRef)}/membership');

  Future<void> withdrawHeldGroupCreation(int id) =>
      delete('/me/held-group-creations/$id');

  Future<void> withdrawHeldConversationJoin(int conversationId) =>
      delete('/me/verification/held-conversation-joins/$conversationId');

  /// A 404 (interop off) reads as "no providers", as upstream does.
  Future<List<VerificationProvider>> verificationProviders() async {
    try {
      final res = await get('/verification-providers');
      return _list(res.data, VerificationProvider.fromJson);
    } on ApiException catch (e) {
      if (e.status == 404) return const [];
      rethrow;
    }
  }

  Future<List<MembershipVerification>> myVerifications() async {
    final res = await get('/me/verifications');
    return _list(res.data, MembershipVerification.fromJson);
  }

  Future<void> removeMembershipVerification(String slug) =>
      delete('/me/verifications/${Uri.encodeComponent(slug)}');
}

/// Where "Bekræft …" goes: the backend redirects on to the provider and back
/// to [returnTo] with `?verificeret=`. A navigation, so it opens in the
/// browser.
String verificationStartHref(String slug, String returnTo) =>
    '/api/v1/me/verifications/${Uri.encodeComponent(slug)}/start?'
    '${Uri(queryParameters: {'returnTo': returnTo}).query}';

/// Theta's own MitID flow, on the web (upstream `MitidButton`).
String mitidHref(String returnTo) =>
    '/verificer?${Uri(queryParameters: {'return': returnTo}).query}';

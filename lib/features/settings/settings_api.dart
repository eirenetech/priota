import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/settings/models.dart';

/// The account, appearance and experiment calls of the settings pages.
extension SettingsApi on ApiClient {
  /// `PATCH /me` with only the fields given; returns the account as saved.
  Future<Me> updateMe(Map<String, Object?> fields) async {
    final res = await patch('/me', body: fields);
    return Me.fromJson(res.data as Json);
  }

  /// `GET /sessions`: every device signed in to this account.
  Future<Paged<SessionInfo>> sessions({String? cursor}) async {
    final res = await get('/sessions', query: {'cursor': cursor, 'limit': 50});
    return Paged.fromResponse(res, SessionInfo.fromJson);
  }

  /// `DELETE /sessions/{id}`: signs that device out.
  Future<void> revokeSession(int id) => delete('/sessions/$id');

  /// `POST /me/password`. [currentPassword] when the account has one,
  /// otherwise [emailCode] from [requestAccountCode]. Every other session is
  /// signed out; this one stays.
  Future<void> changePassword({
    String? currentPassword,
    String? emailCode,
    required String newPassword,
  }) => post(
    '/me/password',
    body: {
      'currentPassword': ?currentPassword,
      'emailCode': ?emailCode,
      'newPassword': newPassword,
    },
  );

  /// `POST /me/account-code`: mails a code to the account's own address, the
  /// proof for an account with no password.
  Future<void> requestAccountCode() => post('/me/account-code');

  /// `POST /me/email-change`: mails a code to the new [email].
  Future<void> requestEmailChange(
    String email, {
    String? currentPassword,
    String? emailCode,
  }) => post(
    '/me/email-change',
    body: {
      'email': email,
      'currentPassword': ?currentPassword,
      'emailCode': ?emailCode,
    },
  );

  /// `POST /me/email-change/confirm`: the code from the new address.
  Future<Me> confirmEmailChange(String code) async {
    final res = await post('/me/email-change/confirm', body: {'code': code});
    return Me.fromJson(res.data as Json);
  }

  /// `GET /me/deletion-preview`.
  Future<DeletionPreview> deletionPreview() async {
    final res = await get('/me/deletion-preview');
    return DeletionPreview.fromJson(res.data as Json);
  }

  /// `DELETE /me`: immediate and final.
  Future<void> deleteAccount({String? currentPassword, String? emailCode}) =>
      delete(
        '/me',
        body: {'currentPassword': ?currentPassword, 'emailCode': ?emailCode},
      );

  /// `PUT /me/experiments/{feature}`: the person's own opt-in.
  Future<void> setExperiment(String feature, bool enabled) => put(
    '/me/experiments/${Uri.encodeComponent(feature)}',
    body: {'enabled': enabled},
  );
}

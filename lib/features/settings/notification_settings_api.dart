import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/features/settings/notification_settings_models.dart';

/// Calls for /indstillinger/notifikationer and /email-indstillinger/{token}.
extension NotificationSettingsApi on ApiClient {
  Future<NotificationPreferences> notificationPreferences() async {
    final res = await get('/me/notification-preferences');
    return NotificationPreferences.fromJson(res.data as Json);
  }

  /// Writes only [changes] (e.g. `{'pushActivity': false}`); the answer is
  /// the whole document.
  Future<NotificationPreferences> updateNotificationPreferences(
    Map<String, Object?> changes,
  ) async {
    final res = await patch('/me/notification-preferences', body: changes);
    return NotificationPreferences.fromJson(res.data as Json);
  }

  /// Every e-mail switch, the digest and every group's e-mail, off.
  Future<NotificationPreferences> turnOffAllEmails() async {
    final res = await post('/me/notification-preferences/unsubscribe');
    return NotificationPreferences.fromJson(res.data as Json);
  }

  /// A whole-row upsert: every field of [draft] is sent.
  Future<GroupNotificationOverride> setGroupOverride(
    int groupId,
    GroupOverrideDraft draft,
  ) async {
    final res = await put(
      '/me/notification-preferences/groups/$groupId',
      body: draft.toJson(),
    );
    return GroupNotificationOverride.fromJson(res.data as Json);
  }

  Future<void> deleteGroupOverride(int groupId) =>
      delete('/me/notification-preferences/groups/$groupId');

  /// Every group the viewer is a member of, for the override dialog.
  Future<List<Group>> allMyGroups({int maxPages = 20}) async {
    final out = <Group>[];
    String? cursor;
    for (var i = 0; i < maxPages; i++) {
      final page = await groups(cursor: cursor);
      out.addAll(page.items);
      if (!page.hasMore || page.nextCursor == null) break;
      cursor = page.nextCursor;
    }
    return out;
  }

  Future<List<PushDevice>> pushDevices() async {
    final out = <PushDevice>[];
    String? cursor;
    for (var i = 0; i < 10; i++) {
      final res = await get(
        '/me/push-subscriptions',
        query: {'cursor': cursor, 'limit': 100},
      );
      final page = Paged.fromResponse(res, PushDevice.fromJson);
      out.addAll(page.items);
      if (!page.hasMore || page.nextCursor == null) break;
      cursor = page.nextCursor;
    }
    return out;
  }

  Future<void> deletePushDevice(String id) =>
      delete('/me/push-subscriptions/${Uri.encodeComponent(id)}');

  // The signed link in a mail: the token is the credential, no session.

  Future<EmailPreferences> emailPreferences(String token) async {
    final res = await get('/email-preferences/${Uri.encodeComponent(token)}');
    return EmailPreferences.fromJson(res.data as Json);
  }

  Future<EmailPreferences> updateEmailPreferences(
    String token,
    Map<String, bool> changes,
  ) async {
    final res = await patch(
      '/email-preferences/${Uri.encodeComponent(token)}',
      body: changes,
    );
    return EmailPreferences.fromJson(res.data as Json);
  }

  Future<EmailPreferences> unsubscribeAllEmails(String token) async {
    final res = await post(
      '/email-preferences/${Uri.encodeComponent(token)}/unsubscribe',
    );
    return EmailPreferences.fromJson(res.data as Json);
  }
}

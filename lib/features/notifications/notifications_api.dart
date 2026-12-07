import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/notifications/models.dart';

/// The bell's endpoints (upstream `lib/hooks/useNotifications.ts`,
/// `useNotificationMutes.ts`).
extension NotificationsApi on ApiClient {
  /// `GET /notifications`; [unreadOnly] asks the server for the unread rows
  /// alone, so the list still pages.
  Future<Paged<AppNotification>> notificationPage({
    String? cursor,
    bool unreadOnly = false,
  }) async {
    final res = await get(
      '/notifications',
      query: {
        'cursor': cursor,
        'limit': 30,
        if (unreadOnly) 'unreadOnly': 'true',
      },
    );
    return Paged.fromResponse(res, AppNotification.fromJson);
  }

  /// `POST /notifications/read {ids}`: a collapsed row's `groupedIds`.
  Future<void> readNotifications(List<int> ids) =>
      post('/notifications/read', body: {'ids': ids});

  /// `POST /notifications/read {all: true}`: the bell's whole list.
  Future<void> readAllNotifications() =>
      post('/notifications/read', body: {'all': true});

  Future<void> unreadNotifications(List<int> ids) =>
      post('/notifications/unread', body: {'ids': ids});

  Future<void> deleteNotifications(List<int> ids) =>
      post('/notifications/delete', body: {'ids': ids});

  Future<NotificationMuteOptions> notificationMuteOptions(int id) async {
    final res = await get('/notifications/$id/mute-options');
    return NotificationMuteOptions.fromJson(res.data as Json);
  }

  /// Sends only what changed ([muteOptionsPatch]); answers the options as
  /// they now stand.
  Future<NotificationMuteOptions> updateNotificationMuteOptions(
    int id,
    Map<String, Object> patch,
  ) async {
    final res = await this.patch(
      '/notifications/$id/mute-options',
      body: patch,
    );
    return NotificationMuteOptions.fromJson(res.data as Json);
  }
}

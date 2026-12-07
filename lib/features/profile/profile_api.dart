import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/profile/models.dart';

/// The profile page's endpoints.
extension ProfileApi on ApiClient {
  Future<UserProfile> userProfile(int id) async {
    final res = await get('/users/$id');
    return UserProfile.fromJson(res.data as Json);
  }

  Future<UserMessaging> userMessaging(int id) async {
    final res = await get('/users/$id/messaging');
    return UserMessaging.fromJson(res.data as Json);
  }

  /// `PATCH /me`: an absent key is untouched, `null` clears.
  Future<Me> updateProfile(Map<String, Object?> patch) async {
    final res = await this.patch('/me', body: patch);
    return Me.fromJson(res.data as Json);
  }

  Future<void> blockUser(int userId) => put('/me/blocks/$userId');

  Future<void> unblockUser(int userId) => delete('/me/blocks/$userId');
}

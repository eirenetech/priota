import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/groups/models.dart';

/// A group's custom emojis, addressed by the group's numeric id.
extension EmojisApi on ApiClient {
  /// The first page (up to 100), as the web reads it.
  Future<List<CustomEmoji>> fetchGroupEmojis(int groupId) async {
    final res = await get('/groups/$groupId/emojis', query: {'limit': 100});
    return Paged.fromResponse(res, CustomEmoji.fromJson).items;
  }

  Future<ShortcodeAvailability> checkEmojiShortcode(
    int groupId,
    String shortcode,
  ) async {
    final res = await get(
      '/groups/$groupId/emojis/${Uri.encodeComponent(shortcode)}',
    );
    return ShortcodeAvailability.fromJson(
      res.data is Json ? res.data as Json : const {},
    );
  }

  /// From an upload ([uploadId]) or one of the viewer's emojis elsewhere
  /// ([fromEmojiId]).
  Future<void> createGroupEmoji(
    int groupId,
    String shortcode, {
    int? uploadId,
    int? fromEmojiId,
  }) => post(
    '/groups/$groupId/emojis',
    body: {
      'shortcode': shortcode,
      'uploadId': ?uploadId,
      'fromEmojiId': ?fromEmojiId,
    },
  );

  Future<void> deleteGroupEmoji(int groupId, String shortcode) =>
      delete('/groups/$groupId/emojis/${Uri.encodeComponent(shortcode)}');

  /// The viewer's emojis in their other groups, to reuse here.
  Future<List<CustomEmoji>> fetchMyEmojis({int? exceptGroup}) async {
    final res = await get(
      '/me/emojis',
      query: {'exceptGroup': exceptGroup, 'limit': 100},
    );
    return Paged.fromResponse(res, CustomEmoji.fromJson).items;
  }
}

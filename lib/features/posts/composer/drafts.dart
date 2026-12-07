import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:priota/features/posts/composer/composer_controller.dart';

/// Unsent text that survives navigation and restarts (Theta's `useDraft`).
/// Keys follow Theta's: `theta:draft:post:{groupSlug}`,
/// `theta:draft:comment:{postId}`, `theta:draft:comment:{postId}:{parentId}`.
/// Kept per signed-in user: another user's drafts are wiped
/// (`theta:draft-owner`).
class Draft {
  const Draft(this.text, this.mentions);

  final String text;
  final List<MentionToken> mentions;
}

class Drafts {
  static const _prefix = 'theta:draft:';
  static const _ownerKey = 'theta:draft-owner';

  static String postKey(String groupSlug) => 'post:$groupSlug';
  static String commentKey(int postId, [int? parentId]) =>
      parentId == null ? 'comment:$postId' : 'comment:$postId:$parentId';

  /// Drops every draft when [userId] is not the one who wrote them.
  static Future<void> claim(int? userId) async {
    final prefs = await SharedPreferences.getInstance();
    final owner = prefs.getString(_ownerKey);
    final me = userId?.toString();
    if (owner == me) return;
    for (final k in prefs.getKeys().where((k) => k.startsWith(_prefix))) {
      await prefs.remove(k);
    }
    if (me == null) {
      await prefs.remove(_ownerKey);
    } else {
      await prefs.setString(_ownerKey, me);
    }
  }

  static Future<Draft?> load(String scope) async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString('$_prefix$scope');
    if (v == null || v.isEmpty) return null;
    try {
      final j = jsonDecode(v);
      if (j is Map && j['text'] is String) {
        return Draft(j['text'] as String, [
          if (j['mentions'] is List)
            for (final m in j['mentions'] as List) ?MentionToken.fromJson(m),
        ]);
      }
    } on FormatException {
      // An older draft stored as plain text.
    }
    return Draft(v, const []);
  }

  /// Saves the shown text (and its mentions); empty text removes the draft.
  static Future<void> save(String scope, ComposerController c) async {
    final prefs = await SharedPreferences.getInstance();
    if (c.text.trim().isEmpty) {
      await prefs.remove('$_prefix$scope');
      return;
    }
    await prefs.setString(
      '$_prefix$scope',
      jsonEncode({
        'text': c.text,
        'mentions': [for (final m in c.mentions) m.toJson()],
      }),
    );
  }

  static Future<void> clear(String scope) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefix$scope');
  }
}

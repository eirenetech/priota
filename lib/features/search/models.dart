import 'package:priota/core/api/models.dart';

String? _str(Object? v) => v is String ? v : null;
int _int(Object? v) => v is num ? v.toInt() : 0;
DateTime? _date(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

/// `SearchSnippet`: the passage that matched, as text plus the ranges to
/// show in bold. Never markup.
class SearchSnippet {
  SearchSnippet({required this.text, required this.highlights});

  static SearchSnippet? maybe(Object? v) {
    if (v is! Json) return null;
    final h = v['highlights'];
    return SearchSnippet(
      text: _str(v['text']) ?? '',
      highlights: [
        if (h is List)
          for (final r in h.whereType<Json>())
            (start: _int(r['start']), end: _int(r['end'])),
      ],
    );
  }

  final String text;
  final List<({int start, int end})> highlights;

  /// The text in runs, each a hit or not (upstream `snippetRuns`).
  List<({String text, bool hit})> runs() {
    final out = <({String text, bool hit})>[];
    var at = 0;
    final sorted = [...highlights]..sort((a, b) => a.start - b.start);
    for (final h in sorted) {
      final start = h.start < at ? at : h.start;
      final end = h.end > text.length ? text.length : h.end;
      if (end <= start) continue;
      if (start > at) out.add((text: text.substring(at, start), hit: false));
      out.add((text: text.substring(start, end), hit: true));
      at = end;
    }
    if (at < text.length) out.add((text: text.substring(at), hit: false));
    return out;
  }
}

/// `SearchResult`: one ranked hit, discriminated by `resultType`.
sealed class SearchHit {
  SearchHit({
    required this.id,
    required this.title,
    required this.permalink,
    this.createdAt,
  });

  static SearchHit? fromJson(Json j) {
    final id = _int(j['id']);
    final title = _str(j['title']) ?? '';
    final permalink = _str(j['permalink']) ?? '';
    final createdAt = _date(j['createdAt']);
    switch (j['resultType']) {
      case 'post':
        return SearchPostHit(
          id: id,
          title: title,
          permalink: permalink,
          createdAt: createdAt,
          postTitle: _str(j['postTitle']),
          group: GroupSummary.fromJson(j['group'] is Json ? j['group'] : {}),
          groupCoverImageUrl: _str(j['groupCoverImageUrl']),
          hasAuthorField: j.containsKey('author'),
          author: UserSummary.maybe(j['author']),
          snippet: SearchSnippet.maybe(j['snippet']),
        );
      case 'comment':
        final post = j['post'] is Json ? j['post'] as Json : const {};
        return SearchCommentHit(
          id: id,
          title: title,
          permalink: permalink,
          createdAt: createdAt,
          postId: _int(post['id']),
          postExcerpt: _str(post['excerpt']),
          group: GroupSummary.fromJson(j['group'] is Json ? j['group'] : {}),
          groupCoverImageUrl: _str(j['groupCoverImageUrl']),
          author: UserSummary.maybe(j['author']),
          snippet: SearchSnippet.maybe(j['snippet']),
        );
      case 'group':
        return SearchGroupHit(
          id: id,
          title: title,
          permalink: permalink,
          createdAt: createdAt,
          slug: _str(j['slug']) ?? '$id',
          privacyLevel: _str(j['privacyLevel']) ?? 'public_group',
          coverImageUrl: _str(j['coverImageUrl']),
          memberCount: j['memberCount'] is num ? _int(j['memberCount']) : null,
        );
      case 'event':
        return SearchEventHit(
          id: id,
          title: title,
          permalink: permalink,
          createdAt: createdAt,
          startsAt: _date(j['startsAt']),
          isPrivate: j['isPrivate'] == true,
          group: GroupSummary.maybe(j['group']),
        );
      case 'user':
        final sg = j['sharedGroups'];
        return SearchUserHit(
          id: id,
          title: title,
          permalink: permalink,
          user: UserSummary.fromJson(j['user'] is Json ? j['user'] : {}),
          sharedGroups: sg is Json
              ? (
                  groups: [
                    if (sg['groups'] is List)
                      for (final g in (sg['groups'] as List).whereType<Json>())
                        GroupSummary.fromJson(g),
                  ],
                  total: _int(sg['total']),
                )
              : null,
        );
    }
    // A kind this client does not know yet is left out.
    return null;
  }

  final int id;
  final String title;
  final String permalink;
  final DateTime? createdAt;

  String get kind;
}

class SearchPostHit extends SearchHit {
  SearchPostHit({
    required super.id,
    required super.title,
    required super.permalink,
    super.createdAt,
    this.postTitle,
    required this.group,
    this.groupCoverImageUrl,
    required this.hasAuthorField,
    this.author,
    this.snippet,
  });

  final String? postTitle;
  final GroupSummary group;
  final String? groupCoverImageUrl;

  /// False from a server older than the rich hits: then the row is drawn
  /// as the label, the group and the time. A null [author] with the field
  /// present is an anonymous post.
  final bool hasAuthorField;
  final UserSummary? author;
  final SearchSnippet? snippet;

  @override
  String get kind => 'post';
}

class SearchCommentHit extends SearchHit {
  SearchCommentHit({
    required super.id,
    required super.title,
    required super.permalink,
    super.createdAt,
    required this.postId,
    this.postExcerpt,
    required this.group,
    this.groupCoverImageUrl,
    this.author,
    this.snippet,
  });

  final int postId;
  final String? postExcerpt;
  final GroupSummary group;
  final String? groupCoverImageUrl;
  final UserSummary? author;
  final SearchSnippet? snippet;

  @override
  String get kind => 'comment';
}

class SearchGroupHit extends SearchHit {
  SearchGroupHit({
    required super.id,
    required super.title,
    required super.permalink,
    super.createdAt,
    required this.slug,
    required this.privacyLevel,
    this.coverImageUrl,
    this.memberCount,
  });

  final String slug;
  final String privacyLevel;
  final String? coverImageUrl;
  final int? memberCount;

  @override
  String get kind => 'group';
}

class SearchEventHit extends SearchHit {
  SearchEventHit({
    required super.id,
    required super.title,
    required super.permalink,
    super.createdAt,
    this.startsAt,
    this.isPrivate = false,
    this.group,
  });

  final DateTime? startsAt;
  final bool isPrivate;
  final GroupSummary? group;

  @override
  String get kind => 'event';
}

class SearchUserHit extends SearchHit {
  SearchUserHit({
    required super.id,
    required super.title,
    required super.permalink,
    required this.user,
    this.sharedGroups,
  });

  final UserSummary user;
  final ({List<GroupSummary> groups, int total})? sharedGroups;

  @override
  String get kind => 'user';
}

/// The chips: Alle, Grupper, Opslag, Begivenheder, Personer.
enum SearchType { all, groups, posts, events, users }

SearchType searchTypeOf(String? s) => switch (s) {
  'posts' => SearchType.posts,
  'groups' => SearchType.groups,
  'events' => SearchType.events,
  'users' => SearchType.users,
  _ => SearchType.all,
};

/// The `types` the server is asked for (upstream `searchTypesParam`): posts
/// bring the comments that matched; "Alle" ranks people in when [people].
String searchTypesParam(SearchType type, {required bool people}) =>
    switch (type) {
      SearchType.posts => 'posts,comments',
      SearchType.groups => 'groups',
      SearchType.events => 'events',
      SearchType.users => 'users',
      SearchType.all => 'posts,groups,events,comments${people ? ',users' : ''}',
    };

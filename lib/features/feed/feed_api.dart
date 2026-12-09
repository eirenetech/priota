// The feed's calls: `GET /feed` (with `ifChanged` polling), the news
// experiment (`/news`, `/news/prefs`, `/news/sources`) and the profile the
// completion nudge reads (`GET /users/{id}`).

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/events/nearby.dart';
import 'package:priota/features/groups/events_list_api.dart';

export 'package:priota/features/groups/events_list_api.dart'
    show GroupEventItem;

DateTime? _date(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

String? _str(Object? v) => v is String ? v : null;

List<String> _strings(Object? v) => [
  if (v is List)
    for (final s in v)
      if (s is String) s,
];

/// `FeedEntry`: a post and the time the feed sorted it on.
class FeedEntry {
  FeedEntry({required this.sortedAt, required this.post});

  factory FeedEntry.fromJson(Json j) => FeedEntry(
    sortedAt: _date(j['sortedAt']) ?? DateTime.now(),
    post: PostCard.fromJson(j['post'] is Json ? j['post'] as Json : const {}),
  );

  final DateTime sortedAt;
  final PostCard post;
}

/// One page of `GET /feed`. [unchanged] is true when `ifChanged` matched:
/// there are no entries then, and the last page stands.
class FeedPage {
  FeedPage({
    required this.entries,
    this.nextCursor,
    this.hasMore = false,
    this.state,
    this.unchanged = false,
    this.pollAfterMs,
  });

  final List<FeedEntry> entries;
  final String? nextCursor;
  final bool hasMore;
  final String? state;
  final bool unchanged;
  final int? pollAfterMs;
}

/// `NewsItem`.
class NewsItem {
  NewsItem({
    required this.id,
    required this.sourceId,
    required this.url,
    required this.title,
    this.summary,
    this.imageUrl,
    this.publishedAt,
    this.updatedAt,
  });

  factory NewsItem.fromJson(Json j) => NewsItem(
    id: j['id'] is num ? (j['id'] as num).toInt() : 0,
    sourceId: _str(j['sourceId']) ?? '',
    url: _str(j['url']) ?? '',
    title: _str(j['title']) ?? '',
    summary: _str(j['summary']),
    imageUrl: _str(j['imageUrl']),
    publishedAt: _date(j['publishedAt']),
    updatedAt: _date(j['updatedAt']),
  );

  final int id;
  final String sourceId;
  final String url;
  final String title;
  final String? summary;
  final String? imageUrl;
  final DateTime? publishedAt;
  final DateTime? updatedAt;
}

/// `NewsSource`.
class NewsSource {
  NewsSource({
    required this.id,
    required this.name,
    required this.kind,
    required this.coverage,
    this.iconUrl,
  });

  factory NewsSource.fromJson(Json j) => NewsSource(
    id: _str(j['id']) ?? '',
    name: _str(j['name']) ?? '',
    kind: _str(j['kind']) ?? 'press',
    coverage: _str(j['coverage']) ?? 'national',
    iconUrl: _str(j['iconUrl']),
  );

  final String id;
  final String name;

  /// `press` or `police`.
  final String kind;

  /// `national` or `local`.
  final String coverage;
  final String? iconUrl;
}

/// `NewsChip`: a choice above the list.
class NewsChip {
  NewsChip({
    required this.kind,
    required this.kommuner,
    required this.sourceIds,
  });

  factory NewsChip.fromJson(Json j) => NewsChip(
    kind: _str(j['kind']) ?? 'all',
    kommuner: _strings(j['kommuner']),
    sourceIds: _strings(j['sourceIds']),
  );

  /// `local`, `national` or `all`.
  final String kind;
  final List<String> kommuner;
  final List<String> sourceIds;

  /// What is remembered as the chosen chip: `kind:kommune,kommune`.
  String get key => '$kind:${kommuner.join(',')}';
}

/// `NewsPrefs`.
class NewsPrefs {
  NewsPrefs({
    required this.kommuner,
    required this.mutedSourceIds,
    required this.chips,
  });

  factory NewsPrefs.fromJson(Json j) => NewsPrefs(
    kommuner: _strings(j['kommuner']),
    mutedSourceIds: _strings(j['mutedSourceIds']),
    chips: [
      if (j['chips'] is List)
        for (final c in (j['chips'] as List).whereType<Json>())
          NewsChip.fromJson(c),
    ],
  );

  final List<String> kommuner;
  final List<String> mutedSourceIds;
  final List<NewsChip> chips;
}

extension FeedApi on ApiClient {
  /// `sort`: `newest` or `recent_comments`. [ifChanged] is the `meta.state`
  /// of the last answer for the same sort and cursor.
  Future<FeedPage> fetchFeed({
    String sort = 'newest',
    String? cursor,
    String? ifChanged,
    int limit = 20,
  }) async {
    final res = await get(
      '/feed',
      query: {
        'sort': sort,
        'cursor': cursor,
        'limit': limit,
        'ifChanged': ifChanged,
      },
    );
    final paged = Paged.fromResponse(res, FeedEntry.fromJson);
    final poll = res.meta['pollAfterMs'];
    return FeedPage(
      entries: paged.items,
      nextCursor: paged.nextCursor,
      hasMore: paged.hasMore,
      state: res.meta['state'] is String ? res.meta['state'] as String : null,
      unchanged: res.meta['unchanged'] == true,
      pollAfterMs: poll is num ? poll.toInt() : null,
    );
  }

  /// `GET /users/{id}`: the profile (the nudge reads names, avatar, bio and
  /// verification).
  Future<Json> fetchUserProfile(int id) async {
    final res = await get('/users/$id');
    return res.data is Json ? res.data as Json : const {};
  }

  Future<NewsPrefs> fetchNewsPrefs() async {
    final res = await get('/news/prefs');
    return NewsPrefs.fromJson(res.data is Json ? res.data as Json : const {});
  }

  Future<NewsPrefs> saveNewsPrefs({
    required List<String> kommuner,
    required List<String> mutedSourceIds,
  }) async {
    final res = await put(
      '/news/prefs',
      body: {'kommuner': kommuner, 'mutedSourceIds': mutedSourceIds},
    );
    return NewsPrefs.fromJson(res.data is Json ? res.data as Json : const {});
  }

  Future<List<NewsSource>> fetchNewsSources() async {
    final res = await get('/news/sources', query: {'limit': 100});
    return Paged.fromResponse(res, NewsSource.fromJson).items;
  }

  /// Never call with no sources (the web never does).
  Future<Paged<NewsItem>> fetchNews(
    List<String> sourceIds, {
    String? cursor,
  }) async {
    final res = await get(
      '/news',
      query: {'sources': sourceIds.join(','), 'limit': 20, 'cursor': cursor},
    );
    return Paged.fromResponse(res, NewsItem.fromJson);
  }
}

/// What the studio skins show around the feed (Design/lib/feed.dart): the
/// featured event, "På kalenderen" and "Fællesskaber at udforske".
extension FeedSkinApi on ApiClient {
  /// `GET /events` (upcoming is the default, as in the events area's list):
  /// the next [limit] events in the reader's groups and open ones.
  Future<List<GroupEventItem>> fetchUpcomingEvents({int limit = 4}) async {
    final res = await get('/events', query: {'limit': limit});
    return Paged.fromResponse(res, GroupEventItem.fromJson).items;
  }

  /// The feed's events for the reader at [place] ([pickFeedEvents]), from
  /// the next [scan] events in the whole country.
  Future<List<GroupEventItem>> fetchFeedEvents(
    EventsPlace place, {
    int count = 4,
    int scan = 50,
  }) async => pickFeedEvents(
    await fetchUpcomingEvents(limit: scan),
    place,
    count: count,
  );

  /// `GET /groups?sort=recommended`: a few groups the reader is not in.
  Future<List<Group>> fetchSuggestedGroups({int count = 3}) async {
    final res = await get(
      '/groups',
      query: {'sort': 'recommended', 'limit': 10},
    );
    return Paged.fromResponse(
      res,
      Group.fromJson,
    ).items.where((g) => g.membershipStatus == null).take(count).toList();
  }
}

/// The feed's featured event and "På kalenderen", from [events] in date
/// order: first what the reader goes to or might, then their groups', then
/// what is pinned within [kNearKm] of their area, each in date order. Other
/// events far away are left out; without an area there is nothing to measure,
/// and they follow as Theta lists them.
List<GroupEventItem> pickFeedEvents(
  List<GroupEventItem> events,
  EventsPlace place, {
  int count = 4,
}) {
  int? rank(GroupEventItem e) {
    if (e.myRsvp == 'going' || e.myRsvp == 'interested') return 0;
    if (place.isMine(e.groupIds)) return 1;
    final km = place.kmTo(e.lat, e.lng);
    if (km != null && km <= kNearKm) return 2;
    return place.hasOrigin ? null : 3;
  }

  final ranked = [
    for (final (i, e) in events.indexed)
      if (rank(e) case final r?) (rank: r, index: i, event: e),
  ]..sort((a, b) => a.rank != b.rank ? a.rank - b.rank : a.index - b.index);
  return [for (final r in ranked.take(count)) r.event];
}

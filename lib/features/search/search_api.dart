import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/search/models.dart';

/// `GET /search`: one ranked list in the server's order, cursor-paged.
extension SearchApi on ApiClient {
  Future<Paged<SearchHit>> search(
    String q, {
    required String types,
    int? inGroup,
    String? cursor,
    int limit = 20,
  }) async {
    final res = await get(
      '/search',
      query: {
        'q': q,
        'types': types,
        'limit': limit,
        'inGroup': ?inGroup,
        'cursor': ?cursor,
      },
    );
    final raw = res.data;
    final items = <SearchHit>[
      if (raw is List)
        for (final j in raw.whereType<Map<String, dynamic>>())
          ?SearchHit.fromJson(j),
    ];
    final page = res.page;
    return Paged(
      items,
      nextCursor: page?['nextCursor'] as String?,
      hasMore: page?['hasMore'] == true,
    );
  }
}

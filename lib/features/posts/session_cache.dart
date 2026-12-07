import 'package:priota/core/api/api_client.dart';

final _caches = Expando<Map<String, Future<Object?>>>('postsCache');

/// Reads [load] once per API client (one signed-in session) and [key]; a
/// failed read is forgotten so the next call tries again. Used for what
/// rarely changes while the app is open: upload limits, a group's people
/// and emoji, link previews.
Future<T> sessionCached<T>(
  ApiClient api,
  String key,
  Future<T> Function() load,
) {
  final cache = _caches[api] ??= {};
  final hit = cache[key];
  if (hit != null) return hit.then((v) => v as T);
  final f = load();
  cache[key] = f;
  f.then<void>((_) {}, onError: (Object _) => cache.remove(key));
  return f;
}

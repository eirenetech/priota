import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/info/models.dart';

/// The calls behind the info pages (all public).
extension InfoApi on ApiClient {
  /// `GET /meta`: the server's release, the newest apps and its policy.
  Future<PlatformInfo> platformInfo() async =>
      PlatformInfo.fromJson((await get('/meta')).data);
}

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/groups/models.dart';

String _ref(String ref) => Uri.encodeComponent(ref);

/// The group's open invitation link (upstream GroupShareView).
extension GroupInviteApi on ApiClient {
  /// The link, or null when the group has none.
  Future<GroupInviteLink?> fetchInviteLink(String ref) async {
    final res = await get('/groups/${_ref(ref)}/invite-link');
    return res.data is Json ? GroupInviteLink.fromJson(res.data as Json) : null;
  }

  Future<GroupInviteLink> createInviteLink(String ref) async {
    final res = await post('/groups/${_ref(ref)}/invite-link');
    return GroupInviteLink.fromJson(res.data as Json);
  }

  /// The shareable address of link [id].
  Future<String> inviteLinkUrl(int id) async {
    final res = await post('/invite-links/$id/link');
    final d = res.data;
    final url = d is Json ? d['url'] : null;
    if (url is! String || url.isEmpty) {
      throw ApiException(0, 'noUrl', '');
    }
    return url;
  }
}

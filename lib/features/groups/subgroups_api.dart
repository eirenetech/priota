import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';

/// Who may join a sub-group (upstream `lib/subGroupWho.ts`): each choice is
/// an `audience` and a `privacyLevel`.
enum SubGroupWho {
  members('members_only', 'public_group'),
  membersApproval('members_only', 'private_group'),
  everyone('open', 'public_group'),
  everyoneApproval('open', 'private_group'),
  invited('members_only', 'secret_group');

  const SubGroupWho(this.audience, this.privacyLevel);

  final String audience;
  final String privacyLevel;
}

extension SubGroupsApi on ApiClient {
  /// `POST /groups` under [parentGroupId].
  Future<Group> createSubGroup({
    required int parentGroupId,
    required String name,
    String? description,
    required SubGroupWho who,
  }) async {
    final d = description?.trim();
    final res = await post(
      '/groups',
      body: {
        'name': name.trim(),
        'description': (d == null || d.isEmpty) ? null : d,
        'parentGroupId': parentGroupId,
        'audience': who.audience,
        'privacyLevel': who.privacyLevel,
      },
    );
    return Group.fromJson(res.data as Json);
  }
}

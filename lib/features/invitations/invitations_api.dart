import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/invitations/models.dart';

Json _data(ApiResponse res) =>
    res.data is Json ? res.data as Json : const <String, dynamic>{};

/// The invitation calls (upstream `lib/hooks/useInvites.ts`,
/// `useConversationInvite.ts`, `experiments/messenger-import/api.ts`).
extension InvitationsApi on ApiClient {
  // A personal group invitation (/invitationer/:token).

  /// `GET /invites/token/{token}`: spent is `410 gone`, unknown `404`.
  Future<PublicInvite> publicInvite(String token) async =>
      PublicInvite.fromJson(
        _data(await get('/invites/token/${Uri.encodeComponent(token)}')),
      );

  /// `POST /invites/token/{token}/accept`. `joinHeld`: kept until verified.
  Future<InviteAccepted> acceptInvite(String token) async =>
      InviteAccepted.fromJson(
        _data(
          await post('/invites/token/${Uri.encodeComponent(token)}/accept'),
        ),
      );

  /// `POST /invites/token/{token}/decline`.
  Future<void> declineInvite(String token) =>
      post('/invites/token/${Uri.encodeComponent(token)}/decline');

  // An open group link (/invitationer/link/:token).

  /// `GET /invite-links/token/{token}`: revoked and unknown are one `404`.
  Future<PublicGroupInviteLink> publicInviteLink(String token) async =>
      PublicGroupInviteLink.fromJson(
        _data(await get('/invite-links/token/${Uri.encodeComponent(token)}')),
      );

  /// `POST /invite-links/token/{token}/join`.
  Future<InviteAccepted> joinViaInviteLink(String token) async =>
      InviteAccepted.fromJson(
        _data(
          await post('/invite-links/token/${Uri.encodeComponent(token)}/join'),
        ),
      );

  // A member's personal link to Theta (/invitationer/personlig/:token).

  /// `GET /personal-invite-links/token/{token}`.
  Future<PublicPersonalInviteLink> publicPersonalInviteLink(
    String token,
  ) async => PublicPersonalInviteLink.fromJson(
    _data(
      await get('/personal-invite-links/token/${Uri.encodeComponent(token)}'),
    ),
  );

  /// `POST /personal-invite-links/token/{token}/registrations`: 202, and a
  /// mail whatever the address.
  Future<void> registerViaPersonalInviteLink(
    String token, {
    required String firstName,
    required String lastName,
    required String email,
  }) => post(
    '/personal-invite-links/token/${Uri.encodeComponent(token)}/registrations',
    body: {'firstName': firstName, 'lastName': lastName, 'email': email},
  );

  // A group conversation's link (/invitationer/samtale/:token).

  /// `GET /conversation-invite-links/token/{token}`.
  Future<PublicConversationInviteLink> publicConversationInviteLink(
    String token,
  ) async => PublicConversationInviteLink.fromJson(
    _data(
      await get(
        '/conversation-invite-links/token/${Uri.encodeComponent(token)}',
      ),
    ),
  );

  /// `POST /conversation-invite-links/token/{token}/join`: the conversation
  /// id. `joinHeld` keeps the seat; `notFound` a dead link;
  /// `validationFailed` a full chat.
  Future<int> joinViaConversationInviteLink(String token) async {
    final res = await post(
      '/conversation-invite-links/token/${Uri.encodeComponent(token)}/join',
    );
    final id = _data(res)['conversationId'];
    return id is int ? id : 0;
  }

  // A Messenger name's invitation (/invitationer/messenger/:token).

  /// `GET /messenger-claims/{token}`: `404` for a used, unknown or undone one.
  Future<MessengerClaim> messengerClaim(String token) async =>
      MessengerClaim.fromJson(
        _data(await get('/messenger-claims/${Uri.encodeComponent(token)}')),
      );

  /// `POST /messenger-claims/{token}`: join and take over the name. Answers
  /// `{groupId, conversationId}`.
  Future<Json> claimMessengerName(String token) async =>
      _data(await post('/messenger-claims/${Uri.encodeComponent(token)}'));

  /// `POST /messenger-claims/{token}/registrations`.
  Future<void> registerThroughClaim(
    String token, {
    required String firstName,
    required String lastName,
    required String email,
  }) => post(
    '/messenger-claims/${Uri.encodeComponent(token)}/registrations',
    body: {'firstName': firstName, 'lastName': lastName, 'email': email},
  );

  // My personal invitation links (/inviter).

  /// `GET /me/invite-links`: the live ones, newest first.
  Future<List<PersonalInviteLink>> myInviteLinks() async {
    final res = await get('/me/invite-links');
    final raw = res.data;
    return raw is List
        ? raw.whereType<Json>().map(PersonalInviteLink.fromJson).toList()
        : <PersonalInviteLink>[];
  }

  /// `POST /me/invite-links`: `groupIds` are fixed for the link's life.
  Future<PersonalInviteLink> createMyInviteLink({
    List<int> groupIds = const [],
    String? label,
    bool notifySignups = true,
  }) async => PersonalInviteLink.fromJson(
    _data(
      await post(
        '/me/invite-links',
        body: {
          'groupIds': groupIds,
          'label': ?label,
          if (!notifySignups) 'notifySignups': false,
        },
      ),
    ),
  );

  /// `POST /me/invite-links/{id}/link`: the one place the URL is told.
  Future<String> myInviteLinkUrl(int id) async {
    final url = _data(await post('/me/invite-links/$id/link'))['url'];
    return url is String ? url : '';
  }

  /// `PATCH /me/invite-links/{id}`.
  Future<PersonalInviteLink> setInviteLinkNotify(
    int id,
    bool notifySignups,
  ) async => PersonalInviteLink.fromJson(
    _data(
      await patch(
        '/me/invite-links/$id',
        body: {'notifySignups': notifySignups},
      ),
    ),
  );

  /// `DELETE /me/invite-links/{id}`.
  Future<void> deactivateMyInviteLink(int id) => delete('/me/invite-links/$id');
}

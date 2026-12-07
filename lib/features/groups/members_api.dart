import 'package:priota/core/api/api_client.dart';

String _ref(String ref) => Uri.encodeComponent(ref);

/// Answering membership requests from the member list (upstream
/// `PendingRequestsSection`). The full queue is the group admin's page.
extension GroupMembersApi on ApiClient {
  Future<void> approveMember(String ref, int userId) =>
      post('/groups/${_ref(ref)}/members/$userId/approve');

  Future<void> rejectMember(String ref, int userId) => post(
    '/groups/${_ref(ref)}/members/$userId/reject',
    body: {'reason': null},
  );
}

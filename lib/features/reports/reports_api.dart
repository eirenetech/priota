import 'package:uuid/uuid.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/reports/models.dart';

/// The calls behind `/anmeld`, `/afgoerelser/{id}` and `/feedback`.
extension ReportsApi on ApiClient {
  /// `POST /posts/{id}/reports`: a post or comment to Theta as illegal
  /// content. A second report is `409 conflict`.
  Future<void> reportIllegalContent(
    int postId, {
    required String category,
    String? text,
    String? idempotencyKey,
  }) => post(
    '/posts/$postId/reports',
    body: {'category': category, 'text': text},
    headers: {'Idempotency-Key': idempotencyKey ?? const Uuid().v4()},
  );

  /// `POST /posts/{id}/flags`: a post or comment to the group's admins.
  Future<void> flagPost(
    int postId, {
    String? reason,
    int? ruleId,
    String? idempotencyKey,
  }) => post(
    '/posts/$postId/flags',
    body: {'reason': reason, 'ruleId': ruleId},
    headers: {'Idempotency-Key': idempotencyKey ?? const Uuid().v4()},
  );

  /// `POST /groups/{ref}/reports`: the group itself, to Theta's team.
  Future<void> reportGroup(
    String ref, {
    required String reason,
    String? text,
  }) => post(
    '/groups/${Uri.encodeComponent(ref)}/reports',
    body: {'reason': reason, 'text': text},
  );

  /// `GET /groups/{ref}/rules`, the first page (a group has at most 15).
  Future<List<GroupRule>> groupRules(String ref) async {
    final res = await get(
      '/groups/${Uri.encodeComponent(ref)}/rules',
      query: {'limit': 50},
    );
    return Paged.fromResponse(res, GroupRule.fromJson).items;
  }

  /// `GET /conversations/{id}/report-targets`.
  Future<ReportTargets> reportTargets(int conversationId, {int? userId}) async {
    final res = await get(
      '/conversations/$conversationId/report-targets',
      query: {'userId': userId},
    );
    return ReportTargets.fromJson(res.data as Json);
  }

  /// `POST /conversations/{id}/reports`: somebody in a conversation. Without
  /// [groupId] it goes to Theta's staff; with [category] as illegal content.
  Future<DmReportResult> reportPerson(
    int conversationId, {
    required int userId,
    int? groupId,
    String? reason,
    String? category,
    bool block = false,
    String? idempotencyKey,
  }) async {
    final res = await post(
      '/conversations/$conversationId/reports',
      body: {
        'userId': userId,
        'groupId': groupId,
        'reason': ?reason,
        'category': ?category,
        'block': block,
      },
      headers: {'Idempotency-Key': idempotencyKey ?? const Uuid().v4()},
    );
    return DmReportResult.fromJson(res.data);
  }

  /// `GET /notifications/{id}`: one of the viewer's own notifications.
  Future<AppNotification> notificationById(int id) async {
    final res = await get('/notifications/$id');
    return AppNotification.fromJson(res.data as Json);
  }

  /// `POST /feedback`. Attachments are upload ids scoped `feedback`.
  Future<void> sendFeedback({
    String? message,
    List<int> imageUploadIds = const [],
    int? voiceUploadId,
    String? clientInfo,
    String? idempotencyKey,
  }) => post(
    '/feedback',
    body: {
      'message': message,
      'imageUploadIds': imageUploadIds,
      'voiceUploadId': ?voiceUploadId,
      'clientInfo': ?clientInfo,
    },
    headers: {'Idempotency-Key': idempotencyKey ?? const Uuid().v4()},
  );
}

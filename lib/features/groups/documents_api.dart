import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/groups/models.dart';

/// A group's documents and folders, and its media gallery. Documents address
/// the group by its numeric id; the gallery by its slug.
extension DocumentsApi on ApiClient {
  Future<List<DocumentFolder>> fetchDocumentFolders(int groupId) async {
    final res = await get('/groups/$groupId/documents/folders');
    final data = res.data;
    return data is List
        ? data.whereType<Json>().map(DocumentFolder.fromJson).toList()
        : <DocumentFolder>[];
  }

  /// [folderId]: null leaves the parameter out (a search covers every
  /// folder), `''` means files in no folder, else the folder's id.
  Future<Paged<GroupDocument>> fetchDocuments(
    int groupId, {
    String? q,
    String? folderId,
    String? cursor,
  }) async {
    final res = await get(
      '/groups/$groupId/documents',
      query: {
        'limit': 100,
        if (q != null && q.isNotEmpty) 'q': q,
        'folderId': folderId,
        'cursor': cursor,
      },
    );
    return Paged.fromResponse(res, GroupDocument.fromJson);
  }

  Future<GroupDocument> fetchDocument(int id) async {
    final res = await get('/documents/$id');
    return GroupDocument.fromJson(res.data as Json);
  }

  Future<GroupDocument?> createDocument(
    int groupId, {
    required int uploadId,
    String? title,
    int? folderId,
  }) async {
    final res = await post(
      '/groups/$groupId/documents',
      body: {'uploadId': uploadId, 'title': ?title, 'folderId': folderId},
    );
    return res.data is Json ? GroupDocument.fromJson(res.data as Json) : null;
  }

  /// Only the keys being changed: `{folderId}` (move; null unfiles),
  /// `{title}` (rename) or `{uploadId}` (replace the file).
  Future<void> patchDocument(int id, Json changes) =>
      patch('/documents/$id', body: changes);

  Future<void> deleteDocument(int id) => delete('/documents/$id');

  Future<DocumentFolder?> createDocumentFolder(int groupId, String name) async {
    final res = await post(
      '/groups/$groupId/documents/folders',
      body: {'name': name},
    );
    return res.data is Json ? DocumentFolder.fromJson(res.data as Json) : null;
  }

  Future<void> renameDocumentFolder(int groupId, int folderId, String name) =>
      patch(
        '/groups/$groupId/documents/folders/$folderId',
        body: {'name': name},
      );

  /// Deletes the folder AND the files in it.
  Future<void> deleteDocumentFolder(int groupId, int folderId) =>
      delete('/groups/$groupId/documents/folders/$folderId');

  /// The gallery: images and videos, newest first. No `kind`: both.
  Future<Paged<GroupMedia>> fetchGroupMedia(
    String slug, {
    String? cursor,
  }) async {
    final res = await get(
      '/groups/${Uri.encodeComponent(slug)}/attachments',
      query: {'cursor': cursor},
    );
    return Paged.fromResponse(res, GroupMedia.fromJson);
  }
}

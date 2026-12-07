// `/grupper/[slug]/dokumenter` (the shelf: one level of folders and the
// files in them) and `/grupper/[slug]/dokumenter/[id]` (one document).
// Upstream: app/grupper/[slug]/dokumenter/page.tsx and [id]/page.tsx.

import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/config.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/groups/documents_api.dart';
import 'package:priota/features/groups/group_frame.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/features/groups/widgets.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_files.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/group_documents.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/rich_content.dart' show openLink;
import 'package:priota/ui/states.dart';

/// The file types the shelf accepts (upstream's `accept`).
const documentExtensions = [
  'pdf',
  'doc',
  'docx',
  'odt',
  'ods',
  'odp',
  'xls',
  'xlsx',
  'ppt',
  'pptx',
  'csv',
  'txt',
  'zip',
];

/// Upstream `formatFileSize`: "" for 0, "N B", "N KB", "N,N MB".
String formatFileSize(BuildContext context, int bytes) {
  if (bytes <= 0) return '';
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  final mb = NumberFormat(
    '0.0',
    appLocaleOf(context).intlTag,
  ).format(bytes / (1024 * 1024));
  return '$mb MB';
}

/// The absolute, permanent link to a document.
String documentUrl(String slug, int id) =>
    '$kThetaUrl/grupper/$slug/dokumenter/$id';

/// The file's extension in capitals on a colour by kind (upstream
/// `ExtensionBadge`).
class ExtensionBadge extends StatelessWidget {
  const ExtensionBadge({super.key, this.extension, this.size = 40});

  final String? extension;
  final double size;

  static Color _color(String ext) {
    switch (ext) {
      case 'pdf':
        return const Color(0xFFC0392B);
      case 'doc':
      case 'docx':
      case 'odt':
      case 'txt':
      case 'rtf':
        return const Color(0xFF2B5FB4);
      case 'xls':
      case 'xlsx':
      case 'ods':
      case 'csv':
        return const Color(0xFF1E7B45);
      case 'ppt':
      case 'pptx':
      case 'odp':
        return const Color(0xFFC2611F);
      default:
        return const Color(0xFF6B7280);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = (extension ?? '').toLowerCase().replaceFirst('.', '');
    final label = ext.isEmpty
        ? CFilesMessages.of(context).fileFallback
        : ext.toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _color(ext),
        borderRadius: BorderRadius.circular(6),
      ),
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _copy(BuildContext context, String text) async {
  final m = GroupDocumentsMessages.of(context);
  try {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showToast(context, m.copiedBang);
  } catch (_) {
    if (context.mounted) showToast(context, m.tryAgain);
  }
}

class GroupDocumentsScreen extends StatelessWidget {
  const GroupDocumentsScreen({super.key, required this.slug, this.initial});

  final String slug;
  final Group? initial;

  @override
  Widget build(BuildContext context) => GroupFrame(
    slug: slug,
    initial: initial,
    tab: GroupTab.documents,
    builder: (context, group, header) =>
        _DocumentsBody(group: group, header: header),
  );
}

class _DocumentsBody extends StatefulWidget {
  const _DocumentsBody({required this.group, required this.header});

  final Group group;
  final Widget header;

  @override
  State<_DocumentsBody> createState() => _DocumentsBodyState();
}

class _DocumentsBodyState extends State<_DocumentsBody> {
  List<DocumentFolder> _folders = const [];
  final _docs = <GroupDocument>[];
  String? _cursor;
  bool _hasMore = false;
  bool _loading = true;
  ApiException? _error;
  int _generation = 0;

  int? _openFolderId;
  String _query = '';
  Timer? _debounce;
  final _search = TextEditingController();

  bool _uploading = false;
  bool _uploadFailed = false;

  /// Document ids with an action in flight (replace).
  final _replacing = <int>{};

  ApiClient get _api => AppScope.api(context);
  Group get g => widget.group;
  bool get _searching => _query.isNotEmpty;
  bool get _canUpload => g.can['uploadDocument'] == true;
  bool get _canModerate => g.canModerate;

  DocumentFolder? get _openFolder {
    for (final f in _folders) {
      if (f.id == _openFolderId) return f;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFolders();
      _reloadDocs();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadFolders() async {
    try {
      final folders = await _api.fetchDocumentFolders(g.id);
      if (!mounted) return;
      setState(() {
        _folders = folders;
        // The open folder was deleted: back to the root.
        if (_openFolderId != null && _openFolder == null) {
          _openFolderId = null;
          _reloadDocs();
        }
      });
    } on ApiException {
      // The documents list says what went wrong.
    }
  }

  Future<void> _reloadDocs() async {
    _generation++;
    setState(() {
      _docs.clear();
      _cursor = null;
      _hasMore = false;
      _error = null;
    });
    await _loadDocs();
  }

  Future<void> _loadDocs() async {
    final gen = _generation;
    setState(() => _loading = true);
    try {
      final page = await _api.fetchDocuments(
        g.id,
        q: _searching ? _query : null,
        folderId: _searching ? null : (_openFolderId?.toString() ?? ''),
        cursor: _cursor,
      );
      if (!mounted || gen != _generation) return;
      setState(() {
        _docs.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || gen != _generation) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  /// After a create or delete: documents, folders and the group's count.
  Future<void> _refreshAll() async {
    await Future.wait([_loadFolders(), _reloadDocs()]);
    if (mounted) {
      await context.findAncestorStateOfType<GroupFrameState>()?.reload();
    }
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      final q = v.trim();
      final cut = q.length > 200 ? q.substring(0, 200) : q;
      if (cut == _query) return;
      setState(() => _query = cut);
      _reloadDocs();
    });
  }

  void _openFolderTap(int? id) {
    setState(() => _openFolderId = id);
    _reloadDocs();
  }

  Future<PlatformFile?> _pick() => FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: documentExtensions,
  );

  Future<void> _upload() async {
    final file = await _pick();
    if (file == null || !mounted) return;
    setState(() {
      _uploading = true;
      _uploadFailed = false;
    });
    try {
      final upload = await _api.uploadBytes(
        await file.readAsBytes(),
        filename: file.name,
        scope: DocumentUploadScope(g.id),
      );
      await _api.createDocument(
        g.id,
        uploadId: upload.id,
        title: file.name,
        folderId: _openFolderId,
      );
      await _refreshAll();
    } on ApiException {
      if (mounted) setState(() => _uploadFailed = true);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _newFolder() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _FolderNameDialog(folders: _folders),
    );
    if (name == null || !mounted) return;
    try {
      await _api.createDocumentFolder(g.id, name);
      await _loadFolders();
    } on ApiException {
      if (mounted) {
        showToast(
          context,
          GroupDocumentsMessages.of(context).createFolderFailed,
        );
      }
    }
  }

  Future<void> _renameFolder(DocumentFolder f) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _FolderNameDialog(folders: _folders, renaming: f),
    );
    if (name == null || !mounted) return;
    try {
      await _api.renameDocumentFolder(g.id, f.id, name);
      await _loadFolders();
    } on ApiException catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _deleteFolder(DocumentFolder f) async {
    final m = GroupDocumentsMessages.of(context);
    final n = f.documentCount;
    final ok = await showConfirmDialog(
      context,
      title: m.deleteFolderTitle(f.name, n),
      body: n == 0 ? m.folderIsEmpty : m.deleteFolderWarning,
      confirmLabel: n == 0 ? m.deleteFolder : m.deleteFolderAndFiles,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await _api.deleteDocumentFolder(g.id, f.id);
      await _refreshAll();
    } on ApiException catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _replace(GroupDocument d) async {
    final file = await _pick();
    if (file == null || !mounted) return;
    setState(() => _replacing.add(d.id));
    try {
      final upload = await _api.uploadBytes(
        await file.readAsBytes(),
        filename: file.name,
        scope: DocumentUploadScope(g.id),
      );
      await _api.patchDocument(d.id, {'uploadId': upload.id});
      await _reloadDocs();
    } on ApiException catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _replacing.remove(d.id));
    }
  }

  Future<void> _rename(GroupDocument d) async {
    final m = GroupDocumentsMessages.of(context);
    final title = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDocumentDialog(initial: d.title),
    );
    if (title == null || !mounted) return;
    try {
      await _api.patchDocument(d.id, {'title': title});
      await _reloadDocs();
    } on ApiException catch (e) {
      if (mounted) {
        showToast(context, e.message.isEmpty ? m.tryAgain : e.message);
      }
    }
  }

  Future<void> _move(GroupDocument d) async {
    final choice = await showDialog<_MoveChoice>(
      context: context,
      builder: (_) => _MoveDialog(
        folders: _folders,
        current: d.folderId,
        canCreate: _canModerate,
      ),
    );
    if (choice == null || !mounted) return;
    try {
      var target = choice.folderId;
      if (choice.newFolderName != null) {
        final folder = await _api.createDocumentFolder(
          g.id,
          choice.newFolderName!,
        );
        target = folder?.id;
      }
      await _api.patchDocument(d.id, {'folderId': target});
      await Future.wait([_loadFolders(), _reloadDocs()]);
    } on ApiException catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _delete(GroupDocument d) async {
    final m = GroupDocumentsMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: m.deleteDocumentTitle,
      body: m.deleteDocumentDescription(d.title),
      confirmLabel: m.delete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await _api.deleteDocument(d.id);
      await _refreshAll();
    } on ApiException catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupDocumentsMessages.of(context);
    final theme = Theme.of(context);
    final folder = _openFolder;
    final showFolders = folder == null && !_searching && _folders.isNotEmpty;

    final children = <Widget>[
      if (folder != null && !_searching)
        Row(
          children: [
            TextButton(
              onPressed: () => _openFolderTap(null),
              child: Text(m.allDocuments),
            ),
            const Text(' / '),
            const Icon(Icons.folder_outlined, size: 18),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                folder.name,
                style: theme.textTheme.titleSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      TextField(
        controller: _search,
        decoration: InputDecoration(
          labelText: m.searchLabel,
          hintText: m.searchPlaceholder,
          prefixIcon: const Icon(Icons.search),
        ),
        onChanged: _onSearch,
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (_canModerate && folder == null)
            OutlinedButton.icon(
              icon: const Icon(Icons.create_new_folder_outlined),
              label: Text(m.newFolder),
              onPressed: _newFolder,
            ),
          if (_canUpload)
            FilledButton.icon(
              icon: const Icon(Icons.upload_file),
              label: Text(
                _uploading
                    ? m.uploading
                    : folder != null
                    ? m.uploadTo(folder.name)
                    : m.uploadDocument,
              ),
              onPressed: _uploading ? null : _upload,
            ),
        ],
      ),
      if (_uploadFailed)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            m.uploadFailed,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ),
      if (showFolders) ...[
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in _folders)
              _FolderCard(
                folder: f,
                canModerate: _canModerate,
                onOpen: () => _openFolderTap(f.id),
                onRename: () => _renameFolder(f),
                onDelete: () => _deleteFolder(f),
              ),
          ],
        ),
      ],
      const SizedBox(height: 8),
      ..._list(context, folder, showFolders),
    ];

    return GroupTabListView(header: widget.header, children: children);
  }

  List<Widget> _list(
    BuildContext context,
    DocumentFolder? folder,
    bool showFolders,
  ) {
    final m = GroupDocumentsMessages.of(context);
    if (_error != null && _docs.isEmpty) {
      return [ErrorView(error: _error!, onRetry: _reloadDocs)];
    }
    if (_loading && _docs.isEmpty) return const [LoadingView()];
    if (_docs.isEmpty) {
      final String text;
      if (_searching) {
        text = m.noSearchMatch;
      } else if (folder != null) {
        text = m.emptyFolder;
      } else if (showFolders) {
        text = m.noLooseFiles;
      } else {
        text = _canUpload
            ? '${m.noDocumentsYet} ${m.uploadFirst}'
            : m.noDocumentsYet;
      }
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(text, textAlign: TextAlign.center),
        ),
      ];
    }
    final count = _searching
        ? 0
        : folder != null
        ? folder.documentCount
        : g.documentCount;
    return [
      for (final d in _docs)
        _DocumentRow(
          document: d,
          slug: g.slug,
          searching: _searching,
          replacing: _replacing.contains(d.id),
          onReplace: () => _replace(d),
          onRename: () => _rename(d),
          onMove: () => _move(d),
          onDelete: () => _delete(d),
        ),
      if (_hasMore)
        ShowMoreButton(
          loading: _loading,
          onPressed: _loadDocs,
          label: m.showMoreDocuments,
        ),
      if (count > 0)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            m.documentCount(count),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
    ];
  }
}

class _FolderCard extends StatelessWidget {
  const _FolderCard({
    required this.folder,
    required this.canModerate,
    required this.onOpen,
    required this.onRename,
    required this.onDelete,
  });

  final DocumentFolder folder;
  final bool canModerate;
  final VoidCallback onOpen;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final m = GroupDocumentsMessages.of(context);
    return SizedBox(
      width: 220,
      child: Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          leading: const Icon(Icons.folder_outlined),
          title: Text(
            folder.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(m.fileCount(folder.documentCount)),
          onTap: onOpen,
          trailing: canModerate
              ? PopupMenuButton<String>(
                  tooltip: m.folderActions(folder.name),
                  onSelected: (v) => v == 'rename' ? onRename() : onDelete(),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'rename', child: Text(m.rename)),
                    PopupMenuItem(value: 'delete', child: Text(m.deleteFolder)),
                  ],
                )
              : null,
        ),
      ),
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.document,
    required this.slug,
    required this.searching,
    required this.replacing,
    required this.onReplace,
    required this.onRename,
    required this.onMove,
    required this.onDelete,
  });

  final GroupDocument document;
  final String slug;
  final bool searching;
  final bool replacing;
  final VoidCallback onReplace;
  final VoidCallback onRename;
  final VoidCallback onMove;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final d = document;
    final m = GroupDocumentsMessages.of(context);
    final meta = [
      formatFileSize(context, d.filesize),
      if (d.createdAt != null) shortDate(context, d.createdAt!),
      d.uploadedBy?.name ?? m.unknown,
      if (searching && d.folderName != null) d.folderName!,
    ].where((s) => s.isNotEmpty).join(' · ');
    final canEdit = d.can['delete'] == true;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ExtensionBadge(extension: d.extension),
      title: Text(d.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(replacing ? m.replacing : meta),
      onTap: () => context.push('/grupper/$slug/dokumenter/${d.id}'),
      trailing: PopupMenuButton<String>(
        tooltip: m.documentActions(d.title),
        onSelected: (v) {
          switch (v) {
            case 'copy':
              _copy(context, documentUrl(slug, d.id));
            case 'replace':
              onReplace();
            case 'rename':
              onRename();
            case 'move':
              onMove();
            case 'delete':
              onDelete();
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'copy', child: Text(m.copyLink)),
          if (canEdit) ...[
            PopupMenuItem(
              value: 'replace',
              enabled: !replacing,
              child: Text(m.replaceFile),
            ),
            PopupMenuItem(value: 'rename', child: Text(m.rename)),
            PopupMenuItem(value: 'move', child: Text(m.moveToFolder)),
            PopupMenuItem(value: 'delete', child: Text(m.delete)),
          ],
        ],
      ),
    );
  }
}

/// Create a folder ([renaming] null) or rename one; returns the name.
class _FolderNameDialog extends StatefulWidget {
  const _FolderNameDialog({required this.folders, this.renaming});

  final List<DocumentFolder> folders;
  final DocumentFolder? renaming;

  @override
  State<_FolderNameDialog> createState() => _FolderNameDialogState();
}

class _FolderNameDialogState extends State<_FolderNameDialog> {
  late final _name = TextEditingController(text: widget.renaming?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String get _value => _name.text.trim();

  bool get _taken {
    final v = _value.toLowerCase();
    return widget.folders.any(
      (f) => f.id != widget.renaming?.id && f.name.trim().toLowerCase() == v,
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupDocumentsMessages.of(context);
    final renaming = widget.renaming != null;
    final unchanged = renaming && _value == widget.renaming!.name;
    final canSubmit = _value.isNotEmpty && !_taken && !unchanged;
    return AlertDialog(
      title: Text(renaming ? m.renameFolder : m.newFolder),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(renaming ? m.renameFolderIntro : m.newFolderIntro),
            const SizedBox(height: 8),
            TextField(
              controller: _name,
              autofocus: true,
              maxLength: 60,
              decoration: InputDecoration(
                labelText: m.folderName,
                hintText: renaming ? null : m.folderNamePlaceholder,
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (canSubmit) Navigator.pop(context, _value);
              },
            ),
            if (_taken && _value.isNotEmpty)
              Text(
                renaming ? m.folderTakenRename(_value) : m.folderTaken(_value),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(CommonMessages.of(context).cancel),
        ),
        FilledButton(
          onPressed: canSubmit ? () => Navigator.pop(context, _value) : null,
          child: Text(renaming ? m.save : m.createFolder),
        ),
      ],
    );
  }
}

class _RenameDocumentDialog extends StatefulWidget {
  const _RenameDocumentDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDocumentDialog> createState() => _RenameDocumentDialogState();
}

class _RenameDocumentDialogState extends State<_RenameDocumentDialog> {
  late final _title = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupDocumentsMessages.of(context);
    final v = _title.text.trim();
    final canSave = v.isNotEmpty && v != widget.initial;
    return AlertDialog(
      title: Text(m.renameDocument),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(m.renameIntro),
            const SizedBox(height: 8),
            TextField(
              controller: _title,
              autofocus: true,
              maxLength: 200,
              decoration: InputDecoration(labelText: m.documentName),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(CommonMessages.of(context).cancel),
        ),
        FilledButton(
          onPressed: canSave ? () => Navigator.pop(context, v) : null,
          child: Text(m.save),
        ),
      ],
    );
  }
}

class _MoveChoice {
  const _MoveChoice({this.folderId, this.newFolderName});

  final int? folderId;
  final String? newFolderName;
}

class _MoveDialog extends StatefulWidget {
  const _MoveDialog({
    required this.folders,
    required this.current,
    required this.canCreate,
  });

  final List<DocumentFolder> folders;
  final int? current;
  final bool canCreate;

  @override
  State<_MoveDialog> createState() => _MoveDialogState();
}

class _MoveDialogState extends State<_MoveDialog> {
  final _newName = TextEditingController();

  @override
  void dispose() {
    _newName.dispose();
    super.dispose();
  }

  Widget _option(BuildContext context, int? id, String label) {
    final m = GroupDocumentsMessages.of(context);
    final current = id == widget.current;
    return ListTile(
      leading: Icon(
        id == null ? Icons.folder_off_outlined : Icons.folder_outlined,
      ),
      title: Text(label),
      subtitle: current ? Text(m.currentLocation) : null,
      enabled: !current,
      onTap: current
          ? null
          : () => Navigator.pop(context, _MoveChoice(folderId: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupDocumentsMessages.of(context);
    final name = _newName.text.trim();
    final taken = widget.folders.any(
      (f) => f.name.trim().toLowerCase() == name.toLowerCase(),
    );
    return AlertDialog(
      title: Text(m.moveToFolder),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(m.moveIntro),
              _option(context, null, m.noFolder),
              for (final f in widget.folders) _option(context, f.id, f.name),
              if (widget.canCreate) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _newName,
                        maxLength: 60,
                        decoration: InputDecoration(
                          labelText: m.newFolderLabel,
                          hintText: m.newFolderPlaceholder,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: name.isEmpty || taken
                          ? null
                          : () => Navigator.pop(
                              context,
                              _MoveChoice(newFolderName: name),
                            ),
                      child: Text(m.create),
                    ),
                  ],
                ),
                if (taken && name.isNotEmpty)
                  Text(
                    m.folderTaken(name),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(CommonMessages.of(context).cancel),
        ),
      ],
    );
  }
}

/// `/grupper/[slug]/dokumenter/[id]`: one document, without the group frame.
class GroupDocumentScreen extends StatefulWidget {
  const GroupDocumentScreen({
    super.key,
    required this.slug,
    required this.documentId,
  });

  final String slug;
  final int documentId;

  @override
  State<GroupDocumentScreen> createState() => _GroupDocumentScreenState();
}

class _GroupDocumentScreenState extends State<GroupDocumentScreen> {
  GroupDocument? _doc;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final d = await AppScope.api(context).fetchDocument(widget.documentId);
      if (!mounted) return;
      final slug = d.group?.slug;
      if (slug != null && slug != widget.slug) {
        // The address is the document's own group's.
        context.replace('/grupper/$slug/dokumenter/${widget.documentId}');
        return;
      }
      setState(() => _doc = d);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupDocumentsMessages.of(context);
    final d = _doc;
    Widget body;
    if (_error != null) {
      body = _error!.code == 'notFound'
          ? EmptyView(
              icon: Icons.description_outlined,
              text: '${m.documentNotFound}\n${m.documentNotFoundHelp}',
            )
          : ErrorView(error: _error!, onRetry: _load);
    } else if (d == null) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 8),
            Text(m.loadingDocument),
          ],
        ),
      );
    } else {
      body = _detail(context, d);
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          d?.title ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: body,
    );
  }

  Widget _detail(BuildContext context, GroupDocument d) {
    final m = GroupDocumentsMessages.of(context);
    final theme = Theme.of(context);
    final groupSlug = d.group?.slug ?? widget.slug;
    final meta = [
      formatFileSize(context, d.filesize),
      if (d.createdAt != null) shortDate(context, d.createdAt!),
      d.uploadedBy?.name ?? m.unknown,
      ?d.folderName,
    ].where((s) => s.isNotEmpty).join(' · ');
    return LayoutBuilder(
      builder: (context, c) => ListView(
        padding: readablePadding(
          c.maxWidth,
          vertical: 24,
        ).add(const EdgeInsets.symmetric(horizontal: 16)),
        children: [
          Row(
            children: [
              ExtensionBadge(extension: d.extension, size: 64),
              const SizedBox(width: 16),
              Expanded(
                child: Text(d.title, style: theme.textTheme.headlineSmall),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(meta, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(d.filename, style: theme.textTheme.bodySmall),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                icon: const Icon(Icons.open_in_new),
                label: Text(m.openFile),
                onPressed: d.url.isEmpty ? null : () => openLink(d.url),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.link),
                label: Text(m.copyLink),
                onPressed: () => _copy(context, documentUrl(groupSlug, d.id)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => context.push('/grupper/$groupSlug/dokumenter'),
              child: Text(m.allDocumentsIn(d.group?.name ?? '')),
            ),
          ),
        ],
      ),
    );
  }
}

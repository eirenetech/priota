// `/grupper/[slug]/emojis`: the group's custom emojis (upstream
// app/grupper/[slug]/emojis/page.tsx, GroupEmojiSettings, OwnEmojiRow).

import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/groups/emojis_api.dart';
import 'package:priota/features/groups/group_frame.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/l10n/theta/group_create.dart';
import 'package:priota/l10n/theta/group_emojis.dart';
import 'package:priota/l10n/theta/lib.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';

/// The largest emoji picture the server takes.
const kMaxEmojiBytes = 2 * 1024 * 1024;

const _emojiExtensions = ['png', 'jpg', 'jpeg', 'gif', 'webp'];

/// Upstream `slugifyEmojiName`: the file's name without its extension,
/// lower case, only `a-z 0-9 _ -`, at most 50 characters.
String slugifyEmojiName(String filename) {
  final dot = filename.lastIndexOf('.');
  final base = dot > 0 ? filename.substring(0, dot) : filename;
  final s = base
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), '_')
      .replaceAll(RegExp(r'[^a-z0-9_-]'), '');
  final cut = s.length > 50 ? s.substring(0, 50) : s;
  return cut.isEmpty ? 'emoji' : cut;
}

/// What may be typed as a shortcode.
String sanitizeShortcode(String v) =>
    v.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_-]'), '');

class GroupEmojisScreen extends StatelessWidget {
  const GroupEmojisScreen({super.key, required this.slug, this.initial});

  final String slug;
  final Group? initial;

  @override
  Widget build(BuildContext context) => GroupFrame(
    slug: slug,
    initial: initial,
    tab: GroupTab.emojis,
    builder: (context, group, header) =>
        _EmojisBody(group: group, header: header),
  );
}

class _EmojisBody extends StatefulWidget {
  const _EmojisBody({required this.group, required this.header});

  final Group group;
  final Widget header;

  @override
  State<_EmojisBody> createState() => _EmojisBodyState();
}

class _EmojisBodyState extends State<_EmojisBody> {
  List<CustomEmoji>? _emojis;
  ApiException? _error;
  String _query = '';
  String? _confirming;
  String? _deleting;

  Group get g => widget.group;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final list = await AppScope.api(context).fetchGroupEmojis(g.id);
      if (mounted) setState(() => _emojis = list);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _delete(CustomEmoji e) async {
    setState(() => _deleting = e.shortcode);
    try {
      await AppScope.api(context).deleteGroupEmoji(g.id, e.shortcode);
      if (!mounted) return;
      setState(() {
        _emojis?.removeWhere((x) => x.shortcode == e.shortcode);
        _confirming = null;
      });
    } on ApiException catch (err) {
      if (mounted) showError(context, err);
    } finally {
      if (mounted) setState(() => _deleting = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupEmojisMessages.of(context);
    final theme = Theme.of(context);
    final canAdd = canAddEmojis(g);
    final isAdmin = g.canAdminister;
    final emojis = _emojis;
    final q = _query.trim().toLowerCase();
    final shown = emojis == null
        ? const <CustomEmoji>[]
        : q.isEmpty
        ? emojis
        : emojis.where((e) => e.shortcode.contains(q)).toList();

    final children = <Widget>[
      Text(m.customEmojis, style: theme.textTheme.titleMedium),
      const SizedBox(height: 4),
      Text(m.intro),
      const SizedBox(height: 12),
      if (!g.customEmojisEnabled)
        Text(m.disabled)
      else if (canAdd)
        EmojiUploadForm(group: g, onCreated: _load),
      const SizedBox(height: 12),
      if (_error != null && emojis == null)
        ErrorView(error: _error!, onRetry: _load)
      else if (emojis == null)
        const LoadingView()
      else ...[
        if (emojis.length > 5)
          TextField(
            decoration: InputDecoration(
              labelText: m.searchLabel,
              hintText: m.searchPlaceholder,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        if (emojis.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              canAdd ? m.noneYetUploadFirst : m.noneYet,
              textAlign: TextAlign.center,
            ),
          )
        else if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(m.noMatch, textAlign: TextAlign.center),
          ),
        for (final e in shown)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: SizedBox.square(
              dimension: 32,
              child: NetImage(e.url, fit: BoxFit.contain),
            ),
            title: Text(':${e.shortcode}:'),
            subtitle: Text(m.addedBy(e.createdBy?.name ?? m.unknown)),
            trailing: !isAdmin
                ? null
                : _confirming == e.shortcode
                ? Wrap(
                    spacing: 4,
                    children: [
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: theme.colorScheme.error,
                          foregroundColor: theme.colorScheme.onError,
                        ),
                        onPressed: _deleting != null ? null : () => _delete(e),
                        child: Text(
                          _deleting == e.shortcode ? m.deleting : m.delete,
                        ),
                      ),
                      TextButton(
                        onPressed: _deleting != null
                            ? null
                            : () => setState(() => _confirming = null),
                        child: Text(m.cancel),
                      ),
                    ],
                  )
                : IconButton(
                    tooltip: m.deleteEmoji,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => setState(() => _confirming = e.shortcode),
                  ),
          ),
      ],
    ];
    return GroupTabListView(header: widget.header, children: children);
  }
}

/// Pick a picture (or one of your own emojis from another group), name it,
/// add it. The picture is uploaded at once; "Tilføj" creates the emoji.
class EmojiUploadForm extends StatefulWidget {
  const EmojiUploadForm({
    super.key,
    required this.group,
    required this.onCreated,
  });

  final Group group;
  final VoidCallback onCreated;

  @override
  State<EmojiUploadForm> createState() => _EmojiUploadFormState();
}

class _EmojiUploadFormState extends State<EmojiUploadForm> {
  final _name = TextEditingController();
  Timer? _debounce;
  ShortcodeAvailability? _availability;
  String? _checked;

  Uint8List? _previewBytes;
  String? _previewUrl;
  int? _uploadId;
  int? _fromEmojiId;
  bool _uploading = false;
  bool _creating = false;
  String? _fileError;
  bool _createFailed = false;
  int _pickSeq = 0;

  List<CustomEmoji> _mine = const [];

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMine());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _name.dispose();
    super.dispose();
  }

  Future<void> _loadMine() async {
    try {
      final mine = await _api.fetchMyEmojis(exceptGroup: widget.group.id);
      if (mounted) setState(() => _mine = mine);
    } on ApiException {
      // The reuse row is optional.
    }
  }

  void _onName(String v) {
    final clean = sanitizeShortcode(v);
    if (clean != v) {
      _name.value = TextEditingValue(
        text: clean,
        selection: TextSelection.collapsed(offset: clean.length),
      );
    }
    setState(() => _createFailed = false);
    _scheduleCheck();
  }

  void _scheduleCheck() {
    _debounce?.cancel();
    final code = _name.text.trim();
    if (code.length < 2) {
      setState(() => _availability = null);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () => _check(code));
  }

  Future<void> _check(String code) async {
    try {
      final a = await _api.checkEmojiShortcode(widget.group.id, code);
      if (mounted && _name.text.trim() == code) {
        setState(() {
          _availability = a;
          _checked = code;
        });
      }
    } on ApiException {
      // The server says it again on create.
    }
  }

  Future<void> _pick() async {
    final lib = LibMessages.of(context);
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: _emojiExtensions,
    );
    if (file == null || !mounted) return;
    final ext = (file.extension ?? '').toLowerCase().replaceFirst('.', '');
    if (!_emojiExtensions.contains(ext)) {
      setState(() => _fileError = lib.emojiNotImage);
      return;
    }
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    if (bytes.length > kMaxEmojiBytes) {
      setState(() => _fileError = lib.emojiTooLarge);
      return;
    }
    final seq = ++_pickSeq;
    setState(() {
      _fileError = null;
      _fromEmojiId = null;
      _uploadId = null;
      _previewUrl = null;
      _previewBytes = bytes;
      _uploading = true;
      if (_name.text.isEmpty) _name.text = slugifyEmojiName(file.name);
    });
    _scheduleCheck();
    try {
      final upload = await _api.uploadBytes(
        bytes,
        filename: file.name,
        scope: RawUploadScope({'type': 'emoji', 'id': widget.group.id}),
      );
      if (mounted && seq == _pickSeq) setState(() => _uploadId = upload.id);
    } on ApiException {
      if (mounted && seq == _pickSeq) setState(() => _previewBytes = null);
    } finally {
      if (mounted && seq == _pickSeq) setState(() => _uploading = false);
    }
  }

  void _reuse(CustomEmoji e) {
    _pickSeq++;
    setState(() {
      _fileError = null;
      _uploadId = null;
      _uploading = false;
      _fromEmojiId = e.id;
      _previewBytes = null;
      _previewUrl = e.url;
      _name.text = e.shortcode;
    });
    _scheduleCheck();
  }

  bool get _unavailable {
    final a = _availability;
    return a != null && _checked == _name.text.trim() && !a.available;
  }

  Future<void> _submit() async {
    final code = _name.text.trim();
    setState(() {
      _creating = true;
      _createFailed = false;
    });
    try {
      await _api.createGroupEmoji(
        widget.group.id,
        code,
        uploadId: _fromEmojiId == null ? _uploadId : null,
        fromEmojiId: _fromEmojiId,
      );
      if (!mounted) return;
      setState(() {
        _name.clear();
        _uploadId = null;
        _fromEmojiId = null;
        _previewBytes = null;
        _previewUrl = null;
        _availability = null;
      });
      widget.onCreated();
    } on ApiException {
      if (mounted) setState(() => _createFailed = true);
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupEmojisMessages.of(context);
    final theme = Theme.of(context);
    final error = TextStyle(color: theme.colorScheme.error);
    final hasSource = _fromEmojiId != null || _uploadId != null;
    final canSubmit =
        hasSource &&
        _name.text.trim().isNotEmpty &&
        !_uploading &&
        !_creating &&
        !_unavailable;
    final conflict = !_unavailable
        ? null
        : switch (_availability!.conflict) {
            'standard' => m.conflictStandard,
            'group' => m.conflictGroup,
            'invalid' => m.conflictInvalid,
            _ => m.unavailable,
          };

    Widget preview;
    if (_previewBytes != null) {
      preview = Image.memory(_previewBytes!, fit: BoxFit.contain);
    } else if (_previewUrl != null) {
      preview = NetImage(_previewUrl, fit: BoxFit.contain);
    } else if (_uploading) {
      preview = const Padding(
        padding: EdgeInsets.all(16),
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    } else {
      preview = const Icon(Icons.add);
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Tooltip(
                  message: GroupCreateMessages.of(context).chooseImage,
                  child: InkWell(
                    onTap: _pick,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.colorScheme.outline),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      clipBehavior: Clip.antiAlias,
                      alignment: Alignment.center,
                      child: preview,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _name,
                    maxLength: 50,
                    decoration: InputDecoration(
                      labelText: m.shortcode,
                      hintText: m.shortcodePlaceholder,
                      helperText: m.shortcodeHelp,
                      errorText: conflict,
                    ),
                    onChanged: _onName,
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: canSubmit ? _submit : null,
                  child: Text(_creating ? m.creating : m.add),
                ),
              ],
            ),
            if (_fileError != null) Text(_fileError!, style: error),
            if (_createFailed) Text(m.createFailed, style: error),
            if (_mine.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(m.yourEmojis, style: theme.textTheme.labelLarge),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final e in _mine)
                    IconButton(
                      tooltip: m.reuseEmoji(e.shortcode),
                      onPressed: () => _reuse(e),
                      icon: SizedBox.square(
                        dimension: 28,
                        child: NetImage(e.url, fit: BoxFit.contain),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/features/group_admin/settings_parts.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/app/group_admin.dart';
import 'package:priota/l10n/theta/c_group_header.dart';
import 'package:priota/l10n/theta/c_pin.dart';
import 'package:priota/l10n/theta/group_create.dart';
import 'package:priota/l10n/theta/group_sidebar_cards.dart';
import 'package:priota/l10n/theta/groups_admin.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/features/settings/panels.dart';

/// `/grupper/:slug/admin/indstillinger` (upstream `SettingsBody`): the
/// group's name, description, info cards, place and cover; who may see it
/// and join; posts and files; rules; application questions; where it sits
/// in the tree; and deleting it. Administrators only.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) => AdminGroupPage(
    slug: slug,
    title: (c) => GroupsAdminMessages.of(c).settings,
    allowed: AdminGroupPage.administers,
    builder: (context, scope) => SettingsBody(scope: scope),
  );
}

/// One info card being edited: a title and its text.
class _CardDraft {
  _CardDraft(String title, String body)
    : title = TextEditingController(text: title),
      body = TextEditingController(text: body);
  final TextEditingController title;
  final TextEditingController body;
  void dispose() {
    title.dispose();
    body.dispose();
  }
}

bool _isTextCard(Json c) => (c['kind'] ?? 'text') == 'text';

/// `cardToWrite`: a saved card as the PATCH wants it back.
Json _cardToWrite(Json c) => switch (c['kind']) {
  'subgroups' => {'kind': 'subgroups', 'title': c['title']},
  'groups' => {
    'kind': 'groups',
    'title': c['title'],
    'groupIds':
        c['groupIds'] ??
        [
          for (final g in (c['groups'] as List?) ?? const [])
            if (g is Json) g['id'],
        ],
  },
  _ => {'title': c['title'], 'body': c['body'] ?? ''},
};

/// `withListCards`: the text cards replaced in place, the list cards kept.
List<Json> withListCards(List<Json> saved, List<Json> texts) {
  final rest = [...texts];
  final out = <Json>[];
  for (final card in saved) {
    if (_isTextCard(card)) {
      if (rest.isNotEmpty) out.add(rest.removeAt(0));
    } else {
      out.add(_cardToWrite(card));
    }
  }
  return [...out, ...rest];
}

class SettingsBody extends StatefulWidget {
  const SettingsBody({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends State<SettingsBody> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _questions = <TextEditingController>[];
  final _cards = <_CardDraft>[];
  bool _requiresApproval = false;
  String? _baseLocation;
  GeoPoint? _point;
  bool _saving = false;
  String? _saveError;
  bool _privacyBusy = false;
  bool _privacyFailed = false;
  bool _coverBusy = false;
  int _seededId = -1;

  Group get _group => widget.scope.group;

  @override
  void initState() {
    super.initState();
    _seed(_group);
  }

  @override
  void didUpdateWidget(SettingsBody old) {
    super.didUpdateWidget(old);
    if (_group.id != _seededId) _seed(_group);
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    for (final q in _questions) {
      q.dispose();
    }
    for (final c in _cards) {
      c.dispose();
    }
    super.dispose();
  }

  void _seed(Group g) {
    _seededId = g.id;
    _name.text = g.name;
    _description.text = g.description ?? '';
    _requiresApproval = g.requiresApproval;
    _baseLocation = g.baseLocation;
    _point = g.point;
    for (final q in _questions) {
      q.dispose();
    }
    _questions
      ..clear()
      ..addAll(
        g.applicationQuestions.map((q) => TextEditingController(text: q)),
      );
    for (final c in _cards) {
      c.dispose();
    }
    _cards
      ..clear()
      ..addAll([
        for (final c in g.sidebarCards)
          if (_isTextCard(c))
            _CardDraft('${c['title'] ?? ''}', '${c['body'] ?? ''}'),
      ]);
  }

  /// What the form changes against the saved group (upstream `changes`).
  Json _changes() {
    final g = _group;
    final data = <String, dynamic>{};
    if (_name.text.trim() != g.name.trim()) data['name'] = _name.text.trim();
    if (_description.text.trim() != (g.description ?? '').trim()) {
      data['description'] = _description.text;
    }
    // `placePatch`: a pin wins; else the area token, clearing any pin.
    if (_point != null) {
      if (_point != g.point) data['point'] = _point!.toJson();
    } else if (!(_baseLocation == g.baseLocation && g.point == null)) {
      data['baseLocation'] = _baseLocation;
      data['point'] = null;
    }
    if (_requiresApproval != g.requiresApproval) {
      data['requiresApproval'] = _requiresApproval;
    }
    List<String> trimmed(Iterable<String> l) =>
        l.map((q) => q.trim()).where((q) => q.isNotEmpty).toList();
    final questions = trimmed(_questions.map((c) => c.text));
    if (jsonEncode(questions) != jsonEncode(trimmed(g.applicationQuestions))) {
      data['applicationQuestions'] = questions;
    }
    final savedCards = g.sidebarCards.where(_isTextCard).toList();
    final cardList = [
      for (final c in _cards)
        if (c.title.text.trim().isNotEmpty)
          {'title': c.title.text.trim(), 'body': c.body.text.trim()},
    ];
    final changed =
        cardList.length != savedCards.length ||
        [
          for (var i = 0; i < cardList.length; i++)
            cardList[i]['title'] != '${savedCards[i]['title']}'.trim() ||
                cardList[i]['body'] != '${savedCards[i]['body'] ?? ''}'.trim(),
        ].any((x) => x);
    if (changed) data['sidebarCards'] = withListCards(g.sidebarCards, cardList);
    return data;
  }

  Future<void> _save() async {
    final t = GroupsAdminMessages.of(context);
    final api = AppScope.api(context);
    final changes = _changes();
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final g = changes.isEmpty
          ? _group
          : await api.updateGroup(widget.scope.slug, changes);
      widget.scope.replace(g);
      _seed(g);
      if (mounted) showToast(context, t.settingsSaved);
    } on ApiException catch (e) {
      if (mounted) setState(() => _saveError = e.message);
    } catch (_) {
      if (mounted) setState(() => _saveError = t.settingsSaveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// A switch saved at once (upstream `toggle`).
  Future<void> _toggle(Json patch) async {
    final t = GroupsAdminMessages.of(context);
    final api = AppScope.api(context);
    try {
      widget.scope.replace(await api.updateGroup(widget.scope.slug, patch));
    } on ApiException catch (e) {
      if (mounted) showToast(context, e.message);
    } catch (_) {
      if (mounted) showToast(context, t.settingsSaveFailed);
    }
  }

  Future<void> _changePrivacy(String level) async {
    final t = GroupsAdminMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: t.changePrivacy,
      body: privacyWarning(t, level),
      confirmLabel: t.changePrivacy,
    );
    if (!ok || !mounted) return;
    final api = AppScope.api(context);
    setState(() {
      _privacyBusy = true;
      _privacyFailed = false;
    });
    try {
      final g = await api.updateGroup(widget.scope.slug, {
        'privacyLevel': level,
      });
      widget.scope.replace(g);
      if (mounted) setState(() => _requiresApproval = g.requiresApproval);
    } catch (_) {
      if (mounted) setState(() => _privacyFailed = true);
    } finally {
      if (mounted) setState(() => _privacyBusy = false);
    }
  }

  /// Picks an image, uploads it with the cover scope, and sets it.
  Future<void> _changeCover() async {
    final t = GroupAdminAppMessages.of(context);
    final api = AppScope.api(context);
    final picked = await FilePicker.pickFiles(type: FileType.image);
    final file = picked.firstOrNull;
    if (file == null || !mounted) return;
    setState(() => _coverBusy = true);
    try {
      final upload = await api.uploadBytes(
        await file.readAsBytes(),
        filename: file.name,
        scope: RawUploadScope({'type': 'cover', 'id': _group.id}),
      );
      final g = await api.updateGroup(widget.scope.slug, {
        'coverImageUploadId': upload.id,
      });
      widget.scope.replace(g);
      if (mounted) showToast(context, t.coverSaved);
    } on ApiException catch (e) {
      if (mounted) showToast(context, e.message);
    } catch (_) {
      if (mounted) showToast(context, t.coverFailed);
    } finally {
      if (mounted) setState(() => _coverBusy = false);
    }
  }

  Future<void> _removeCover() async {
    setState(() => _coverBusy = true);
    await _toggle({'coverImageUploadId': null});
    if (mounted) setState(() => _coverBusy = false);
  }

  Future<void> _pickPin() async {
    final p = await showDialog<GeoPoint>(
      context: context,
      builder: (_) => _PinDialog(initial: _point),
    );
    if (p != null) setState(() => _point = p);
  }

  Future<void> _delete() async {
    final deleted = await showDialog<bool>(
      context: context,
      builder: (_) =>
          _DeleteGroupDialog(slug: widget.scope.slug, name: _group.name),
    );
    if (deleted == true && mounted) {
      showToast(context, GroupsAdminMessages.of(context).groupDeleted);
      context.go('/grupper');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdminMessages.of(context);
    final tc = GroupCreateMessages.of(context);
    final tp = CPinMessages.of(context);
    final ta = GroupAdminAppMessages.of(context);
    final tcards = GroupSidebarCardsMessages.of(context);
    final theme = Theme.of(context);
    final g = _group;
    final privacy = g.privacyLevel;
    final privateOrSecret =
        privacy == 'private_group' || privacy == 'secret_group';
    final effectiveRequiresApproval = privateOrSecret || _requiresApproval;
    final listCards = g.sidebarCards.where((c) => !_isTextCard(c)).length;
    final maxCards = 10 - listCards;
    final heading = theme.textTheme.titleMedium;

    return LayoutBuilder(
      builder: (context, c) => ListView(
        padding: isStudio(context)
            ? pagePadding(context, c.maxWidth)
            : EdgeInsets.fromLTRB(
                16 + (c.maxWidth > 792 ? (c.maxWidth - 792) / 2 : 0),
                16,
                16 + (c.maxWidth > 792 ? (c.maxWidth - 792) / 2 : 0),
                32,
              ),
        children: [
          const AdminHeading(),
          AdminCard(
            children: [
              Text(t.sectionGroupInfo, style: heading),
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                decoration: InputDecoration(labelText: t.groupName),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _description,
                minLines: 3,
                maxLines: 10,
                decoration: InputDecoration(
                  labelText: t.aboutGroup,
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              // The cover photo, saved at once.
              Text(tc.coverImage, style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              if (g.coverImageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: AspectRatio(
                    aspectRatio: 3,
                    child: NetImage(
                      g.coverImageUrl,
                      semanticLabel: tc.coverImage,
                    ),
                  ),
                ),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(CGroupHeaderMessages.of(context).changeCover),
                    onPressed: _coverBusy ? null : _changeCover,
                  ),
                  if (g.coverImageUrl != null)
                    TextButton(
                      onPressed: _coverBusy ? null : _removeCover,
                      child: Text(ta.removeCover),
                    ),
                ],
              ),
              Text(tc.coverHelp, style: theme.textTheme.bodySmall),
              const SizedBox(height: 16),
              // Info cards (text kind) under "Om".
              Text(tcards.heading, style: theme.textTheme.labelLarge),
              Text(tcards.intro, style: theme.textTheme.bodySmall),
              for (final (i, card) in _cards.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            TextField(
                              controller: card.title,
                              maxLength: 80,
                              decoration: InputDecoration(
                                labelText: tcards.questionOf(i + 1),
                                hintText: tcards.questionPlaceholder,
                              ),
                            ),
                            TextField(
                              controller: card.body,
                              minLines: 2,
                              maxLines: 6,
                              decoration: InputDecoration(
                                labelText: tcards.answerOf(i + 1),
                                hintText: tcards.answerPlaceholder,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          IconButton(
                            tooltip: tcards.moveUp(i + 1),
                            icon: const Icon(Icons.arrow_upward),
                            onPressed: i == 0
                                ? null
                                : () => setState(() {
                                    _cards.insert(i - 1, _cards.removeAt(i));
                                  }),
                          ),
                          IconButton(
                            tooltip: tcards.moveDown(i + 1),
                            icon: const Icon(Icons.arrow_downward),
                            onPressed: i == _cards.length - 1
                                ? null
                                : () => setState(() {
                                    _cards.insert(i + 1, _cards.removeAt(i));
                                  }),
                          ),
                          IconButton(
                            tooltip: tcards.remove(i + 1),
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(() {
                              _cards.removeAt(i).dispose();
                            }),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              if (_cards.length < maxCards)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () =>
                        setState(() => _cards.add(_CardDraft('', ''))),
                    child: Text(tcards.add),
                  ),
                ),
              const SizedBox(height: 16),
              // The place: an area token or a pin.
              Text(tp.placeLabel, style: theme.textTheme.labelLarge),
              Text(tp.placeHelp, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (_point != null)
                    Chip(
                      avatar: const Icon(Icons.place_outlined, size: 18),
                      label: Text(
                        '${tp.pinSet} (${_point!.lat.toStringAsFixed(4)}, ${_point!.lng.toStringAsFixed(4)})',
                      ),
                    )
                  else if (_baseLocation != null)
                    Chip(label: Text(ta.area(_baseLocation!))),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.add_location_alt_outlined),
                    label: Text(ta.setPin),
                    onPressed: _pickPin,
                  ),
                  if (_point != null || _baseLocation != null)
                    TextButton(
                      onPressed: () => setState(() {
                        _point = null;
                        _baseLocation = null;
                      }),
                      child: Text(tp.removePlace),
                    ),
                ],
              ),
            ],
          ),
          AdminCard(
            children: [
              Text(t.sectionVisibility, style: heading),
              const SizedBox(height: 12),
              if (g.isSubGroup)
                AudienceSetting(scope: widget.scope)
              else ...[
                ChoiceRow<String>(
                  options: [
                    for (final l in [
                      'public_group',
                      'private_group',
                      'secret_group',
                    ])
                      (l, privacyLabel(t, l)),
                  ],
                  value: privacy,
                  onChanged: _privacyBusy
                      ? null
                      : (l) {
                          if (l != privacy) {
                            _changePrivacy(l);
                          }
                        },
                ),
                if (_privacyFailed) AlertText(t.privacyChangeFailed),
              ],
              if (!privateOrSecret)
                SwitchRow(
                  label: t.requiresApproval,
                  help: tc.requiresApprovalHelp,
                  value: _requiresApproval,
                  onChanged: (v) => setState(() => _requiresApproval = v),
                ),
              if (privateOrSecret && !g.isSubGroup)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    privacy == 'private_group'
                        ? t.approvalRequiredPrivate
                        : t.approvalRequiredSecret,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          ),
          AdminCard(
            children: [
              Text(t.sectionPostsAndFiles, style: heading),
              SwitchRow(
                label: t.allowAnonymous,
                help: t.allowAnonymousHelp,
                value: g.allowAnonymousPosts,
                onChanged: (v) => _toggle({'allowAnonymousPosts': v}),
              ),
              if (g.privacyLevel != 'public_group')
                SwitchRow(
                  label: t.allowPublicPosts,
                  help: t.allowPublicPostsHelp,
                  value: g.allowPublicPosts,
                  onChanged: (v) => _toggle({'allowPublicPosts': v}),
                ),
              SwitchRow(
                label: t.membersMayUpload,
                help: t.membersMayUploadHelp,
                value: g.documentsWhoCanUpload == 'members',
                onChanged: (v) => _toggle({
                  'documentsWhoCanUpload': v ? 'members' : 'moderators_only',
                }),
              ),
            ],
          ),
          AdminCard(children: [GroupRulesEditor(groupRef: widget.scope.slug)]),
          if (effectiveRequiresApproval)
            AdminCard(
              title: t.applicationQuestions,
              subtitle: t.applicationQuestionsHelp,
              children: [
                for (final (i, q) in _questions.indexed)
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: q,
                          decoration: InputDecoration(
                            hintText: t.questionPlaceholder(i + 1),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: t.removeQuestion(i + 1),
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() {
                          _questions.removeAt(i).dispose();
                        }),
                      ),
                    ],
                  ),
                if (_questions.length < 5)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => setState(
                        () => _questions.add(TextEditingController()),
                      ),
                      child: Text(t.addQuestion),
                    ),
                  ),
              ],
            ),
          Row(
            children: [
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? t.saving : t.saveSettings),
              ),
              const SizedBox(width: 12),
              if (_saveError != null) Expanded(child: AlertText(_saveError!)),
            ],
          ),
          const SizedBox(height: 16),
          if (g.can['move'] ?? false) MoveSection(scope: widget.scope),
          AdminCard(
            title: t.dangerZone,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.deleteGroup),
                subtitle: Text(t.deleteGroupHelp),
                trailing: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  onPressed: _delete,
                  child: Text(t.deleteGroup),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A map to place the group's pin on; pops the point.
class _PinDialog extends StatefulWidget {
  const _PinDialog({this.initial});
  final GeoPoint? initial;

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  late LatLng? _pin = widget.initial == null
      ? null
      : LatLng(widget.initial!.lat, widget.initial!.lng);

  @override
  Widget build(BuildContext context) {
    final t = GroupAdminAppMessages.of(context);
    final tp = CPinMessages.of(context);
    return AlertDialog(
      title: Text(t.pinDialogTitle),
      content: SizedBox(
        width: 560,
        height: 400,
        child: Semantics(
          label: tp.mapLabel,
          child: FlutterMap(
            options: MapOptions(
              // Denmark, unless the group already has a pin.
              initialCenter: _pin ?? const LatLng(56.0, 10.5),
              initialZoom: _pin == null ? 6 : 13,
              onTap: (_, p) => setState(() => _pin = p),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'dk.priota.app',
              ),
              if (_pin != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _pin!,
                      width: 40,
                      height: 40,
                      alignment: Alignment.topCenter,
                      child: const Icon(
                        Icons.place,
                        size: 40,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: _pin == null
              ? null
              : () => Navigator.pop(
                  context,
                  GeoPoint(_pin!.latitude, _pin!.longitude),
                ),
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    );
  }
}

class _DeleteGroupDialog extends StatefulWidget {
  const _DeleteGroupDialog({required this.slug, required this.name});
  final String slug;
  final String name;

  @override
  State<_DeleteGroupDialog> createState() => _DeleteGroupDialogState();
}

class _DeleteGroupDialogState extends State<_DeleteGroupDialog> {
  final _typed = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final t = GroupsAdminMessages.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AppScope.api(context).deleteGroup(widget.slug);
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = t.deleteGroupFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdminMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(t.deleteGroup),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RichMessageText(t.deleteGroupWarning(widget.name)),
          const SizedBox(height: 12),
          TextField(
            controller: _typed,
            decoration: InputDecoration(
              labelText: t.typeNameToConfirm,
              hintText: widget.name,
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (_error != null) AlertText(_error!),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: _busy || _typed.text.trim() != widget.name
              ? null
              : _delete,
          child: Text(_busy ? t.deleting : t.deleteGroup),
        ),
      ],
    );
  }
}

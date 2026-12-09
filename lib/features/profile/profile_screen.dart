import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/events/nearby.dart';
import 'package:priota/features/groups/location_picker.dart';
import 'package:priota/features/groups/locations.dart';
import 'package:priota/features/profile/models.dart';
import 'package:priota/features/profile/profile_api.dart';
import 'package:priota/features/profile/profile_links.dart';
import 'package:priota/l10n/app/settings.dart';
import 'package:priota/l10n/theta/c_profile.dart';
import 'package:priota/l10n/theta/c_sign_in.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/dms_menu.dart';
import 'package:priota/l10n/theta/inviter.dart';
import 'package:priota/l10n/theta/lib.dart';
import 'package:priota/l10n/theta/profile.dart';
import 'package:priota/l10n/theta/profile_links.dart';
import 'package:priota/l10n/theta/stranger_dms.dart';
import 'package:priota/l10n/theta/verification.dart';
import 'package:priota/l10n/theta/verification_gate.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/rich_content.dart' show openLink;
import 'package:priota/ui/states.dart';
import 'package:priota/features/settings/panels.dart';

/// `/profil/{id}` (upstream `ProfileClient`): a person's card, the groups
/// you share, "Send besked", block / unblock; on your own, the editor
/// (name, bio, links), picture and cover, Indstillinger and Log ud.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.userId, this.query = const {}});

  /// Null when the path is not an id: answered as "not found".
  final int? userId;

  /// `?rediger=1`, `?welcome=1`, `?mitid=verified|error&reason=…`.
  final Map<String, String> query;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfile? _profile;
  Object? _error;
  UserMessaging? _messaging;

  bool _editing = false;
  bool _editParamHonoured = false;
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _bio = TextEditingController();
  List<ProfileLinkDraft> _links = [];

  /// The area being edited (`kommune:0630`), as the web's LocationPicker.
  String? _baseLocation;
  bool _showLinkErrors = false;
  bool _saving = false;
  bool _uploading = false;

  bool _dmBusy = false;
  String? _dmError;
  bool _blockBusy = false;

  @override
  void initState() {
    super.initState();
    _load();
    WidgetsBinding.instance.addPostFrameCallback((_) => _mitidNotice());
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final id = widget.userId;
    if (id == null) {
      setState(() => _error = ApiException(404, 'notFound', ''));
      return;
    }
    setState(() => _error = null);
    try {
      final p = await AppScope.api(context).userProfile(id);
      if (!mounted) return;
      setState(() {
        _profile = p;
        if (!_editing) _seed(p);
        if (!_editParamHonoured && p.isOwn && widget.query['rediger'] == '1') {
          _editParamHonoured = true;
          _editing = true;
        }
      });
      if (!p.isOwn) _loadMessaging(p);
    } catch (e) {
      // A failed background read keeps the profile on screen.
      if (mounted && _profile == null) setState(() => _error = e);
    }
  }

  Future<void> _loadMessaging(UserProfile p) async {
    try {
      final info = await AppScope.api(context).userMessaging(p.id);
      if (mounted) setState(() => _messaging = info);
    } catch (_) {
      // Asked again when the button is pressed.
    }
  }

  void _seed(UserProfile p) {
    _firstName.text = p.firstName ?? '';
    _lastName.text = p.lastName ?? '';
    _bio.text = p.bioText ?? '';
    _links = linkDrafts(p.links);
    _baseLocation = p.baseLocation;
    _showLinkErrors = false;
  }

  void _mitidNotice() {
    if (!mounted) return;
    final t = ProfileMessages.of(context);
    switch (widget.query['mitid']) {
      case 'verified':
        showToast(context, t.mitidVerified);
      case 'error':
        final reason = widget.query['reason'];
        showToast(
          context,
          reason == 'already_verified'
              ? t.cprTaken
              : reason == 'no_cpr'
              ? t.noCpr
              : t.mitidFailed,
        );
    }
  }

  // ---- actions ----

  Future<void> _save() async {
    final t = ProfileMessages.of(context);
    if (_links.any((d) => linkProblem(d) != null)) {
      setState(() => _showLinkErrors = true);
      return;
    }
    final auth = AppScope.read(context);
    final p = _profile!;
    final list = linksBody(_links);
    final first = _firstName.text.trim();
    final last = _lastName.text.trim();
    setState(() => _saving = true);
    try {
      await auth.api.updateProfile({
        // Null clears: an emptied field really removes that half.
        'firstName': first.isEmpty ? null : first,
        'lastName': last.isEmpty ? null : last,
        'bioText': _bio.text,
        // Only when edited.
        if (linksDiffer(p.links, list))
          'links': [for (final l in list) l.toJson()],
        if (_baseLocation != p.baseLocation) 'baseLocation': _baseLocation,
      });
      // "Nær dig" among the events measures from this area.
      forgetEventsPlace(auth.api);
      if (!mounted) return;
      setState(() {
        _editing = false;
        _saving = false;
      });
      showToast(context, t.saved);
      await _load();
      await auth.refreshMe();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showToast(context, t.saveFailed);
    }
  }

  void _cancelEdit() => setState(() {
    _editing = false;
    _seed(_profile!);
  });

  /// Picks an image and sets it as the picture ([cover] false) or the cover.
  Future<void> _pickImage({required bool cover}) async {
    final t = ProfileMessages.of(context);
    final auth = AppScope.read(context);
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty || !mounted) return;
    final file = files.first;
    setState(() => _uploading = true);
    try {
      final bytes = await file.readAsBytes();
      final upload = await auth.api.uploadBytes(
        bytes,
        filename: file.name,
        scope: cover
            ? const RawUploadScope({'type': 'profile_cover'})
            : const AvatarUploadScope(),
      );
      await auth.api.updateProfile({
        cover ? 'coverUploadId' : 'avatarUploadId': upload.id,
      });
      if (!mounted) return;
      showToast(context, cover ? t.coverUpdated : t.avatarUpdated);
      await _load();
      await auth.refreshMe();
    } catch (_) {
      if (mounted) showToast(context, cover ? t.coverFailed : t.avatarFailed);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  /// "Send besked" (upstream `useSendMessageById`): into the existing thread,
  /// or the composer prefilled by id.
  Future<void> _sendMessage() async {
    final p = _profile!;
    final tl = LibMessages.of(context);
    final ts = StrangerDmsMessages.of(context);
    setState(() {
      _dmBusy = true;
      _dmError = null;
    });
    try {
      final info =
          _messaging ?? await AppScope.api(context).userMessaging(p.id);
      if (!mounted) return;
      if (info.conversationId != null) {
        await context.push('/beskeder/${info.conversationId}');
        return;
      }
      if (!info.canMessage && info.leftConversationId == null) {
        setState(
          () => _dmError = info.reason == 'recipient_setting'
              ? ts.onlySharedGroups(p.name ?? '')
              : tl.dmSharedGroupOnly,
        );
        return;
      }
      await context.push('/beskeder/ny?til-id=${p.id}');
    } catch (_) {
      if (mounted) setState(() => _dmError = tl.openConversationFailed);
    } finally {
      if (mounted) setState(() => _dmBusy = false);
    }
  }

  Future<void> _block() async {
    final p = _profile!;
    final t = DmsMenuMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: t.blockTitle(p.name),
      body: t.blockBody(p.name),
      confirmLabel: t.block,
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _blockBusy = true);
    try {
      await AppScope.api(context).blockUser(p.id);
      await _load();
    } catch (_) {
      if (mounted) showToast(context, t.blockFailed);
    } finally {
      if (mounted) setState(() => _blockBusy = false);
    }
  }

  Future<void> _unblock() async {
    final t = DmsMenuMessages.of(context);
    setState(() => _blockBusy = true);
    try {
      await AppScope.api(context).unblockUser(_profile!.id);
      await _load();
    } catch (_) {
      if (mounted) showToast(context, t.unblockFailed);
    } finally {
      if (mounted) setState(() => _blockBusy = false);
    }
  }

  Future<void> _signOut() async {
    final t = ProfileMessages.of(context);
    final tc = CommonMessages.of(context);
    final auth = AppScope.read(context);
    final ok = await showConfirmDialog(
      context,
      title: t.signOutConfirm,
      confirmLabel: tc.signOut,
      destructive: true,
    );
    if (ok) await auth.logout();
  }

  // ---- build ----

  @override
  Widget build(BuildContext context) {
    final p = _profile;
    final tm = DmsMenuMessages.of(context);
    final ta = SettingsAppMessages.of(context);
    return Scaffold(
      appBar: AppBar(
        title: barTitle(context, Text(p?.name ?? '')),
        actions: [
          if (p != null && (p.canBlock || p.canUnblock))
            PopupMenuButton<bool>(
              tooltip: ta.profileMoreActions,
              enabled: !_blockBusy,
              onSelected: (block) => block ? _block() : _unblock(),
              itemBuilder: (_) => [
                if (p.canUnblock)
                  PopupMenuItem(value: false, child: Text(tm.unblock))
                else
                  PopupMenuItem(value: true, child: Text(tm.blockUser)),
              ],
            ),
        ],
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    final t = ProfileMessages.of(context);
    final p = _profile;
    final e = _error;
    if (p == null && e != null) {
      final code = e is ApiException ? e.code : '';
      if (code == 'notFound') {
        return _MessageCard(title: t.notFound, body: t.notFoundHint);
      }
      if (code == 'unauthenticated') {
        return _MessageCard(
          title: CSignInMessages.of(context).toSee(t.signInToSeeWhat),
          action: FilledButton(
            onPressed: () => context.go('/login'),
            child: Text(CommonMessages.of(context).signIn),
          ),
        );
      }
      if (code == 'rateLimited') {
        return _MessageCard(title: t.rateLimited, body: t.rateLimitedHint);
      }
      return _MessageCard(
        title: t.loadFailed,
        body: t.loadFailedHint,
        action: TextButton(onPressed: _load, child: Text(t.tryAgain)),
      );
    }
    if (p == null) return const LoadingView();

    return LayoutBuilder(
      builder: (context, c) => RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: isStudio(context)
              ? pagePadding(context, c.maxWidth)
              : readablePadding(c.maxWidth, vertical: 12),
          children: [
            if (p.isOwn && widget.query['welcome'] == '1') _welcome(context),
            _card(context, p),
            if (!p.isOwn && p.groups.isNotEmpty) _sharedGroups(context, p),
            if (p.isOwn && !_editing) _ownButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _welcome(BuildContext context) {
    final t = ProfileMessages.of(context);
    return PanelCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.welcome, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(t.welcomeIntro),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => setState(() => _editing = true),
              child: Text(t.editProfile),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, UserProfile p) {
    final t = ProfileMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    return PanelCard(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (p.coverUrl != null)
                  NetImage(p.coverUrl)
                else
                  ColoredBox(color: scheme.primaryContainer),
                if (p.isOwn)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: IconButton.filledTonal(
                      tooltip: t.changeCover,
                      onPressed: _uploading
                          ? null
                          : () => _pickImage(cover: true),
                      icon: const Icon(Icons.photo_camera_outlined),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Stack(
                      children: [
                        UserAvatar(avatar: p.avatar, name: p.name, size: 96),
                        if (p.isOwn)
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: IconButton.filledTonal(
                              tooltip: t.changeAvatar,
                              iconSize: 16,
                              onPressed: _uploading
                                  ? null
                                  : () => _pickImage(cover: false),
                              icon: const Icon(Icons.photo_camera_outlined),
                            ),
                          ),
                      ],
                    ),
                    const Spacer(),
                    if (p.isOwn && !_editing)
                      OutlinedButton.icon(
                        onPressed: () => setState(() => _editing = true),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: Text(t.editProfile),
                      ),
                  ],
                ),
                if (_uploading) const LinearProgressIndicator(),
                const SizedBox(height: 12),
                if (_editing) _editor(context, p) else _details(context, p),
                if (p.canMessage) _messageButton(context, p),
                if (!p.canMessage &&
                    !p.isOwn &&
                    _messaging?.reason == 'recipient_setting')
                  _refusedButton(context, p),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _details(BuildContext context, UserProfile p) {
    final t = ProfileMessages.of(context);
    final tg = VerificationGateMessages.of(context);
    final tv = VerificationMessages.of(context);
    final tl = ProfileLinksMessages.of(context);
    final theme = Theme.of(context);
    final links = [
      for (final l in p.links)
        if (locationHref(l.url) case final href?)
          (href: href, text: l.label ?? profileLinkText(href)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(p.name ?? '', style: theme.textTheme.headlineSmall),
        if (p.mitIdVerifiedAt != null)
          _badge(context, t.verifiedWithMitid)
        else if (p.thetaVerifiedAt != null)
          _badge(context, tg.verifiedByTheta),
        if (p.verificationBadges.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final b in p.verificationBadges)
                  Tooltip(
                    message: tv.badgeTitle(b.providerShortName),
                    child: Chip(
                      avatar: const Icon(Icons.check, size: 14),
                      label: Text(b.text),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),
        if (p.bioText != null && p.bioText!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(p.bioText!, style: theme.textTheme.bodyMedium),
          ),
        if (tokenLabel(context, p.baseLocation) case final place?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.place_outlined,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    place,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (links.isNotEmpty)
          Semantics(
            label: tl.heading,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final l in links)
                    Tooltip(
                      message: l.href,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () => openLink(l.href),
                        icon: const Icon(Icons.link, size: 16),
                        label: Text(l.text, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _badge(BuildContext context, String label) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Chip(
      avatar: const Icon(Icons.verified_outlined, size: 16),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    ),
  );

  Widget _editor(BuildContext context, UserProfile p) {
    final t = ProfileMessages.of(context);
    final tl = ProfileLinksMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    String problemText(LinkProblem pr) => switch (pr) {
      LinkProblem.missing => tl.missing,
      LinkProblem.invalid => tl.invalid,
      LinkProblem.tooLong => tl.tooLong,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _firstName,
                decoration: InputDecoration(labelText: t.firstNames),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _lastName,
                decoration: InputDecoration(labelText: t.lastNames),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            t.realNameHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _bio,
          minLines: 3,
          maxLines: 6,
          decoration: InputDecoration(
            labelText: t.bio,
            hintText: t.bioPlaceholder,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        Text(t.location, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        LocationPicker(
          value: _baseLocation,
          onChanged: (v) => setState(() => _baseLocation = v),
        ),
        const SizedBox(height: 16),
        Text(tl.heading, style: Theme.of(context).textTheme.titleSmall),
        Text(
          tl.intro(maxProfileLinks),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        for (final (i, d) in _links.indexed) ...[
          Row(
            key: ObjectKey(d),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 160,
                child: TextFormField(
                  initialValue: d.label,
                  maxLength: profileLinkLabelMax,
                  onChanged: (v) => d.label = v,
                  decoration: InputDecoration(
                    labelText: tl.labelColumn,
                    hintText: tl.labelPlaceholder,
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: d.url,
                  maxLength: profileLinkUrlMax,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  onChanged: (v) => setState(() => d.url = v),
                  decoration: InputDecoration(
                    labelText: tl.urlColumn,
                    hintText: tl.urlPlaceholder,
                    counterText: '',
                    errorText: _showLinkErrors && linkProblem(d) != null
                        ? problemText(linkProblem(d)!)
                        : null,
                  ),
                ),
              ),
              IconButton(
                tooltip: tl.remove(i + 1),
                onPressed: () => setState(() => _links.removeAt(i)),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        OutlinedButton(
          onPressed: _links.length >= maxProfileLinks
              ? null
              : () => setState(() => _links.add(ProfileLinkDraft())),
          child: Text(tl.add),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? t.saving : t.save),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: _saving ? null : _cancelEdit,
              style: TextButton.styleFrom(foregroundColor: scheme.onSurface),
              child: Text(t.cancel),
            ),
          ],
        ),
      ],
    );
  }

  Widget _messageButton(BuildContext context, UserProfile p) {
    final t = ProfileMessages.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FilledButton.tonalIcon(
            onPressed: _dmBusy ? null : _sendMessage,
            icon: const Icon(Icons.chat_bubble_outline, size: 18),
            label: Text(
              _messaging?.isRequest == true ? t.replyToRequest : t.sendMessage,
            ),
          ),
          if (_dmError != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _dmError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }

  Widget _refusedButton(BuildContext context, UserProfile p) {
    final t = ProfileMessages.of(context);
    final ts = StrangerDmsMessages.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FilledButton.tonalIcon(
            onPressed: null,
            icon: const Icon(Icons.chat_bubble_outline, size: 18),
            label: Text(t.sendMessage),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              ts.onlySharedGroups(p.name ?? ''),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sharedGroups(BuildContext context, UserProfile p) {
    final t = ProfileMessages.of(context);
    final tr = CProfileMessages.of(context);
    final theme = Theme.of(context);
    return PanelCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '${t.sharedGroups} (${p.groupCount})',
                style: theme.textTheme.titleSmall,
              ),
            ),
            for (final g in p.groups)
              ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox.square(
                    dimension: 40,
                    child: g.coverImageUrl != null
                        ? NetImage(g.coverImageUrl)
                        : ColoredBox(
                            color: theme.colorScheme.primaryContainer,
                            child: Center(
                              child: Text(
                                g.name.isEmpty ? '?' : g.name[0].toUpperCase(),
                              ),
                            ),
                          ),
                  ),
                ),
                title: Text(g.name, maxLines: 2),
                subtitle: switch (g.role) {
                  'admin' => Text(tr.roleAdmin),
                  'moderator' => Text(tr.roleModerator),
                  _ => null,
                },
                onTap: () => openGroup(context, g.slug, title: g.name),
              ),
            if (p.groupCount > p.groups.length)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  t.moreGroups(p.groupCount - p.groups.length),
                  style: theme.textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _ownButtons(BuildContext context) {
    final t = ProfileMessages.of(context);
    final tc = CommonMessages.of(context);
    final ti = InviterMessages.of(context);
    final me = AppScope.of(context).me;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (me?.can['invite'] ?? false)
            OutlinedButton.icon(
              onPressed: () => context.push('/inviter'),
              icon: const Icon(Icons.person_add_alt),
              label: Text(ti.title),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.push('/indstillinger/konto'),
            icon: const Icon(Icons.settings_outlined),
            label: Text(t.settings),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
            label: Text(tc.signOut),
          ),
        ],
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.title, this.body, this.action});

  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: kReadableWidth),
      child: PanelCard(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (body != null) ...[
                const SizedBox(height: 4),
                Text(body!, textAlign: TextAlign.center),
              ],
              if (action != null) ...[const SizedBox(height: 12), action!],
            ],
          ),
        ),
      ),
    ),
  );
}

// The answers and fields /grupper/opret shares between the quick form and
// the wizard (upstream app/grupper/opret/parts.tsx and lib/groupKinds.ts).

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/groups/locations.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/l10n/app/groups.dart';
import 'package:priota/l10n/theta/c_pin.dart';
import 'package:priota/l10n/theta/c_sub_group_tree.dart';
import 'package:priota/l10n/theta/group_create.dart';

/// The five tabs a new group may hide, in the order they are listed and sent.
const kCreateTabs = [
  'begivenheder',
  'medlemmer',
  'medier',
  'dokumenter',
  'undergrupper',
];

const kMaxRules = 15;
const kMaxQuestions = 5;
const kMaxSubGroups = 10;

/// A sub-group's "who can find and join": (audience, privacyLevel).
const kWhoPairs = {
  'members': ('members_only', 'public_group'),
  'membersApproval': ('members_only', 'private_group'),
  'everyone': ('open', 'public_group'),
  'everyoneApproval': ('open', 'private_group'),
  'invited': ('members_only', 'secret_group'),
};

/// The wizard's kinds; `andet` proposes nothing.
const kKinds = [
  'venner',
  'forening',
  'interesse',
  'begivenhed',
  'lokal',
  'andet',
];

const _rank = {'public_group': 0, 'private_group': 1, 'secret_group': 2};

/// A sub-group is never more visible than its parent.
String stricter(String a, String b) =>
    (_rank[a] ?? 0) >= (_rank[b] ?? 0) ? a : b;

class RuleRow {
  RuleRow({String title = '', String body = ''})
    : title = TextEditingController(text: title),
      body = TextEditingController(text: body);

  final TextEditingController title;
  final TextEditingController body;

  void dispose() {
    title.dispose();
    body.dispose();
  }
}

/// Everything the person has answered; the form and the wizard edit the same
/// one, so switching between them keeps it.
class CreateAnswers extends ChangeNotifier {
  CreateAnswers({bool subGroup = false})
    : privacyLevel = subGroup ? 'public_group' : 'private_group';

  final name = TextEditingController();
  final about = TextEditingController();

  int? coverId;
  Uint8List? coverBytes;

  String privacyLevel;
  bool requiresApproval = false;
  bool chat = false;
  Set<String> hiddenTabs = {'dokumenter', 'undergrupper'};
  String documentsWhoCanUpload = 'members';
  bool emojis = true;
  String emojisWhoCanAdd = 'admins_only';
  bool anonymousPosts = false;
  bool publicPosts = true;

  final subGroups = <TextEditingController>[];
  final rules = <RuleRow>[];
  final questions = <TextEditingController>[];

  String? baseLocation;
  GeoPoint? point;
  String? address;

  /// A sub-group's choice in [kWhoPairs].
  String who = 'members';

  /// The wizard's kind, or null.
  String? kind;

  void changed() => notifyListeners();

  bool get approvalNeeded => privacyLevel != 'public_group' || requiresApproval;

  List<String> get namedSubGroups => [
    for (final c in subGroups)
      if (c.text.trim().isNotEmpty) c.text.trim(),
  ];

  /// Whether anything in "Flere indstillinger" differs from the defaults.
  bool get hasMoreSettings =>
      baseLocation != null ||
      point != null ||
      chat ||
      namedSubGroups.isNotEmpty ||
      rules.any((r) => r.title.text.trim().isNotEmpty) ||
      questions.any((q) => q.text.trim().isNotEmpty) ||
      !emojis ||
      emojisWhoCanAdd != 'admins_only' ||
      documentsWhoCanUpload != 'members' ||
      !(hiddenTabs.length == 2 &&
          hiddenTabs.containsAll(['dokumenter', 'undergrupper']));

  void setWho(String w) {
    who = w;
    privacyLevel = kWhoPairs[w]!.$2;
    notifyListeners();
  }

  int _namedCount = 0;

  /// The Undergrupper tab follows the first sub-group made and the last one
  /// removed.
  void subGroupsChanged() {
    final after = namedSubGroups.length;
    if (_namedCount == 0 && after > 0) hiddenTabs.remove('undergrupper');
    if (_namedCount > 0 && after == 0) hiddenTabs.add('undergrupper');
    _namedCount = after;
    notifyListeners();
  }

  /// Picking a kind replaces the whole set of settings with its own.
  void applyKind(
    String k, {
    required String board,
    required String organisers,
  }) {
    kind = k;
    privacyLevel = 'private_group';
    requiresApproval = false;
    chat = false;
    hiddenTabs = {'dokumenter', 'undergrupper'};
    documentsWhoCanUpload = 'members';
    emojis = true;
    emojisWhoCanAdd = 'admins_only';
    anonymousPosts = false;
    publicPosts = true;
    for (final c in subGroups) {
      c.dispose();
    }
    subGroups.clear();
    switch (k) {
      case 'venner':
        privacyLevel = 'secret_group';
        chat = true;
        emojisWhoCanAdd = 'members';
        publicPosts = false;
      case 'forening':
        subGroups.add(TextEditingController(text: board));
        documentsWhoCanUpload = 'moderators_only';
        emojisWhoCanAdd = 'members';
        hiddenTabs = {'medier'};
      case 'interesse':
        privacyLevel = 'public_group';
        chat = true;
        emojisWhoCanAdd = 'members';
        anonymousPosts = true;
      case 'begivenhed':
        privacyLevel = 'public_group';
        subGroups.add(TextEditingController(text: organisers));
        hiddenTabs = {'dokumenter'};
      case 'lokal':
        privacyLevel = 'public_group';
        requiresApproval = true;
        hiddenTabs = {'medier', 'undergrupper'};
    }
    // The presets already say what the Undergrupper tab does.
    _namedCount = namedSubGroups.length;
    notifyListeners();
  }

  void reset() {
    name.clear();
    about.clear();
    coverId = null;
    coverBytes = null;
    applyKind('andet', board: '', organisers: '');
    kind = null;
    for (final r in rules) {
      r.dispose();
    }
    rules.clear();
    for (final q in questions) {
      q.dispose();
    }
    questions.clear();
    baseLocation = null;
    point = null;
    address = null;
    who = 'members';
    notifyListeners();
  }

  @override
  void dispose() {
    name.dispose();
    about.dispose();
    for (final c in [...subGroups, ...questions]) {
      c.dispose();
    }
    for (final r in rules) {
      r.dispose();
    }
    super.dispose();
  }
}

/// `POST /groups`'s body, as upstream's `createGroupBody`.
Json createGroupBody(CreateAnswers a, {int? parentGroupId}) {
  final approves = a.approvalNeeded;
  final rules = [
    for (final r in a.rules)
      if (r.title.text.trim().isNotEmpty)
        {
          'title': r.title.text.trim(),
          'body': r.body.text.trim().isEmpty ? null : r.body.text.trim(),
        },
  ];
  final questions = [
    for (final q in a.questions)
      if (q.text.trim().isNotEmpty) q.text.trim(),
  ];
  final subGroups = a.namedSubGroups;
  final about = a.about.text.trim();
  return {
    'name': a.name.text.trim(),
    'description': about.isEmpty ? null : about,
    'privacyLevel': a.privacyLevel,
    'requiresApproval': approves,
    'coverImageUploadId': a.coverId,
    'parentGroupId': parentGroupId,
    if (parentGroupId != null) 'audience': kWhoPairs[a.who]!.$1,
    if (a.point != null)
      'point': a.point!.toJson()
    else
      'baseLocation': a.baseLocation,
    if (a.hiddenTabs.isNotEmpty)
      'hiddenTabs': [
        for (final t in kCreateTabs)
          if (a.hiddenTabs.contains(t)) t,
      ],
    if (a.documentsWhoCanUpload != 'members')
      'documentsWhoCanUpload': a.documentsWhoCanUpload,
    if (!a.emojis)
      'customEmojisEnabled': false
    else if (a.emojisWhoCanAdd != 'admins_only')
      'customEmojisWhoCanAdd': a.emojisWhoCanAdd,
    if (a.anonymousPosts) 'allowAnonymousPosts': true,
    if (a.privacyLevel != 'public_group' && !a.publicPosts)
      'allowPublicPosts': false,
    if (a.chat) 'chat': true,
    if (rules.isNotEmpty) 'rules': rules,
    if (approves && questions.isNotEmpty) 'applicationQuestions': questions,
    if (parentGroupId == null && subGroups.isNotEmpty)
      'subGroups': [
        for (final n in subGroups)
          {
            'name': n,
            'privacyLevel': stricter('private_group', a.privacyLevel),
            'audience': 'members_only',
          },
      ],
  };
}

/// A heading with optional help under it.
class FieldHeading extends StatelessWidget {
  const FieldHeading(this.title, {super.key, this.help});

  final String title;
  final String? help;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          if (help != null)
            Text(
              help!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class NameField extends StatelessWidget {
  const NameField({
    super.key,
    required this.answers,
    required this.placeholder,
    this.error = false,
    this.autofocus = false,
    this.focusNode,
    this.help,
  });

  final CreateAnswers answers;
  final String placeholder;
  final bool error;
  final bool autofocus;
  final FocusNode? focusNode;
  final String? help;

  @override
  Widget build(BuildContext context) {
    final t = GroupCreateMessages.of(context);
    return TextField(
      key: const Key('create-name'),
      controller: answers.name,
      autofocus: autofocus,
      focusNode: focusNode,
      onChanged: (_) => answers.changed(),
      decoration: InputDecoration(
        labelText: t.groupName,
        hintText: placeholder,
        helperText: help,
        helperMaxLines: 3,
        errorText: error && answers.name.text.trim().isEmpty
            ? t.groupNameMissing
            : null,
      ),
    );
  }
}

class AboutField extends StatelessWidget {
  const AboutField({
    super.key,
    required this.answers,
    required this.placeholder,
    this.help,
  });

  final CreateAnswers answers;
  final String placeholder;
  final String? help;

  @override
  Widget build(BuildContext context) {
    final t = GroupCreateMessages.of(context);
    return TextField(
      key: const Key('create-about'),
      controller: answers.about,
      minLines: 3,
      maxLines: 8,
      onChanged: (_) => answers.changed(),
      decoration: InputDecoration(
        labelText: '${t.aboutGroup} (${t.optional})',
        hintText: placeholder,
        helperText: help,
        helperMaxLines: 3,
        alignLabelWithHint: true,
      ),
    );
  }
}

/// The cover: pick an image, upload it at once, keep its id. A failed
/// upload clears the choice (as upstream does).
class CoverField extends StatefulWidget {
  const CoverField({super.key, required this.answers, this.help});

  final CreateAnswers answers;
  final String? help;

  @override
  State<CoverField> createState() => _CoverFieldState();
}

class _CoverFieldState extends State<CoverField> {
  bool _uploading = false;

  Future<void> _pick() async {
    final file = await FilePicker.pickFile(type: FileType.image);
    if (file == null || !mounted) return;
    final api = AppScope.api(context);
    final a = widget.answers;
    setState(() => _uploading = true);
    try {
      final bytes = await file.readAsBytes();
      a.coverBytes = bytes;
      a.changed();
      // Upstream: there is no scope for a group that does not exist yet.
      final upload = await api.uploadBytes(
        bytes,
        filename: file.name,
        scope: const AvatarUploadScope(),
      );
      a.coverId = upload.id;
    } on ApiException {
      a.coverId = null;
      a.coverBytes = null;
    } catch (_) {
      a.coverId = null;
      a.coverBytes = null;
    } finally {
      a.changed();
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupCreateMessages.of(context);
    final bytes = widget.answers.coverBytes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldHeading('${t.coverImage} (${t.optional})', help: widget.help),
        if (bytes != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AspectRatio(
                aspectRatio: 3,
                child: Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  semanticLabel: t.coverPreviewAlt,
                ),
              ),
            ),
          ),
        OutlinedButton.icon(
          icon: const Icon(Icons.image_outlined),
          onPressed: _uploading ? null : _pick,
          label: Text(
            _uploading
                ? t.uploading
                : bytes == null
                ? t.chooseImage
                : t.changeImage,
          ),
        ),
      ],
    );
  }
}

/// Offentlig / Privat / Skjult, and under Offentlig whether it approves.
class PrivacyChoice extends StatelessWidget {
  const PrivacyChoice({super.key, required this.answers, this.help});

  final CreateAnswers answers;
  final String? help;

  @override
  Widget build(BuildContext context) {
    final t = GroupCreateMessages.of(context);
    final a = answers;
    final options = [
      ('public_group', t.privacyPublic, t.privacyPublicDescription),
      ('private_group', t.privacyPrivate, t.privacyPrivateDescription),
      ('secret_group', t.privacySecret, t.privacySecretDescription),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldHeading(t.privacy, help: help),
        RadioGroup<String>(
          groupValue: a.privacyLevel,
          onChanged: (v) {
            if (v == null) return;
            a.privacyLevel = v;
            a.changed();
          },
          child: Column(
            children: [
              for (final (value, label, description) in options)
                RadioListTile<String>(
                  value: value,
                  title: Text(label),
                  subtitle: Text(description),
                  contentPadding: EdgeInsets.zero,
                ),
            ],
          ),
        ),
        if (a.privacyLevel == 'public_group')
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.requiresApproval),
            subtitle: Text(t.approvalHelp),
            value: a.requiresApproval,
            onChanged: (v) {
              a.requiresApproval = v;
              a.changed();
            },
          )
        else
          Text(t.approvalAlways, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

/// A sub-group's "who can find and join" (upstream WhoChoice).
class WhoChoice extends StatelessWidget {
  const WhoChoice({super.key, required this.answers, required this.parentName});

  final CreateAnswers answers;
  final String? parentName;

  @override
  Widget build(BuildContext context) {
    final t = CSubGroupTreeMessages.of(context);
    final options = [
      ('members', t.whoMembers(parentName), t.whoMembersHelp),
      (
        'membersApproval',
        t.whoMembersApproval(parentName),
        t.whoMembersApprovalHelp,
      ),
      ('everyone', t.whoEveryone, t.whoEveryoneHelp),
      ('everyoneApproval', t.whoEveryoneApproval, t.whoEveryoneApprovalHelp),
      ('invited', t.whoInvited, t.whoInvitedHelp),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldHeading(t.whoLegend),
        RadioGroup<String>(
          groupValue: answers.who,
          onChanged: (v) {
            if (v != null) answers.setWho(v);
          },
          child: Column(
            children: [
              for (final (value, label, help) in options)
                RadioListTile<String>(
                  key: Key('who-$value'),
                  value: value,
                  title: Text(label),
                  subtitle: Text(help),
                  contentPadding: EdgeInsets.zero,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The group's place: an area (region, kommune, postnummer) from the local
/// list, or a pin set on the map page (`/kort/naal`).
class PlaceField extends StatefulWidget {
  const PlaceField({super.key, required this.answers, this.error, this.help});

  final CreateAnswers answers;
  final String? error;
  final String? help;

  @override
  State<PlaceField> createState() => _PlaceFieldState();
}

class _PlaceFieldState extends State<PlaceField> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _pickPin() async {
    final a = widget.answers;
    final q = <String, String>{
      'mode': 'group',
      if (a.point != null) 'lat': '${a.point!.lat}',
      if (a.point != null) 'lng': '${a.point!.lng}',
      if (a.baseLocation != null) 'token': a.baseLocation!,
    };
    final result = await context.push<Object?>(
      Uri(path: '/kort/naal', queryParameters: q).toString(),
    );
    if (result is! Map) return;
    a.point = GeoPoint.maybe(result['point']);
    a.address = result['address'] is String
        ? result['address'] as String
        : null;
    if (result.containsKey('token')) {
      a.baseLocation = result['token'] is String
          ? result['token'] as String
          : null;
    }
    a.changed();
  }

  @override
  Widget build(BuildContext context) {
    final p = CPinMessages.of(context);
    final app = GroupsCreateAppMessages.of(context);
    final a = widget.answers;
    final area = lookupLocation(a.baseLocation);
    final hits = searchLocations(_query.text, limit: 6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldHeading(p.placeLabel, help: widget.help ?? p.placeHelp),
        if (area != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: InputChip(
              avatar: const Icon(Icons.place_outlined, size: 18),
              label: Text(locationLabel(context, area)),
              deleteButtonTooltipMessage: p.removePlace,
              onDeleted: () {
                a.baseLocation = null;
                a.changed();
              },
            ),
          )
        else ...[
          TextField(
            key: const Key('create-place'),
            controller: _query,
            decoration: InputDecoration(
              hintText: p.placePlaceholder,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (_query.text.trim().isNotEmpty && hits.isEmpty)
            Padding(padding: const EdgeInsets.all(8), child: Text(p.noPlaces)),
          for (final h in hits)
            ListTile(
              dense: true,
              leading: const Icon(Icons.place_outlined),
              title: Text(locationLabel(context, h)),
              onTap: () {
                a.baseLocation = h.token;
                _query.clear();
                a.changed();
              },
            ),
        ],
        const SizedBox(height: 8),
        if (a.point != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: InputChip(
              avatar: const Icon(Icons.push_pin_outlined, size: 18),
              label: Text(a.address ?? p.pinSet),
              onPressed: _pickPin,
              tooltip: app.moveOrRemovePin,
              deleteButtonTooltipMessage: p.remove,
              onDeleted: () {
                a.point = null;
                a.address = null;
                a.changed();
              },
            ),
          )
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.push_pin_outlined),
              label: Text(app.setPin),
              onPressed: _pickPin,
            ),
          ),
        if (widget.error != null)
          Text(
            widget.error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}

class ChatChoice extends StatelessWidget {
  const ChatChoice({super.key, required this.answers});

  final CreateAnswers answers;

  @override
  Widget build(BuildContext context) {
    final t = GroupCreateMessages.of(context);
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(t.groupChat),
      subtitle: Text(t.groupChatHelp),
      value: answers.chat,
      onChanged: (v) {
        answers.chat = v ?? false;
        answers.changed();
      },
    );
  }
}

/// Which tabs show, and (in the wizard) who uploads documents and adds emojis.
class TabsChoice extends StatelessWidget {
  const TabsChoice({super.key, required this.answers, this.policies = false});

  final CreateAnswers answers;

  /// The wizard also asks who uploads documents and who adds emojis.
  final bool policies;

  @override
  Widget build(BuildContext context) {
    final t = GroupCreateMessages.of(context);
    final a = answers;
    final labels = tabLabels(t);
    Widget policy(
      String question,
      String value,
      List<(String, String)> options,
      void Function(String) set,
    ) => Padding(
      padding: const EdgeInsets.only(left: 32),
      child: RadioGroup<String>(
        groupValue: value,
        onChanged: (v) {
          if (v != null) set(v);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(question, style: Theme.of(context).textTheme.bodySmall),
            for (final (v, l) in options)
              RadioListTile<String>(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: v,
                title: Text(l),
              ),
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldHeading(t.tabs, help: t.tabsQuestion),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text('${t.tabPosts} · ${t.tabAlwaysShown}'),
          value: true,
          onChanged: null,
        ),
        for (final tab in kCreateTabs) ...[
          CheckboxListTile(
            key: Key('tab-$tab'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(labels[tab]!),
            value: !a.hiddenTabs.contains(tab),
            onChanged: (v) {
              if (v == true) {
                a.hiddenTabs.remove(tab);
              } else {
                a.hiddenTabs.add(tab);
              }
              a.changed();
            },
          ),
          if (policies && tab == 'dokumenter' && !a.hiddenTabs.contains(tab))
            policy(
              t.documentsQuestion,
              a.documentsWhoCanUpload,
              [
                ('members', t.documentsAll),
                ('moderators_only', t.documentsModerators),
              ],
              (v) {
                a.documentsWhoCanUpload = v;
                a.changed();
              },
            ),
        ],
        CheckboxListTile(
          key: const Key('tab-emojis'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(t.tabEmojis),
          value: a.emojis,
          onChanged: (v) {
            a.emojis = v ?? true;
            a.changed();
          },
        ),
        if (policies && a.emojis)
          policy(
            t.emojisQuestion,
            a.emojisWhoCanAdd,
            [('members', t.documentsAll), ('admins_only', t.emojisAdmin)],
            (v) {
              a.emojisWhoCanAdd = v;
              a.changed();
            },
          ),
      ],
    );
  }
}

Map<String, String> tabLabels(GroupCreateMessages t) => {
  'begivenheder': t.tabEvents,
  'medlemmer': t.tabMembers,
  'medier': t.tabMedia,
  'dokumenter': t.tabDocuments,
  'undergrupper': t.tabSubGroups,
};

/// Anonymous posts, and (not public) whether single posts may be public.
class PostsChoice extends StatelessWidget {
  const PostsChoice({super.key, required this.answers});

  final CreateAnswers answers;

  @override
  Widget build(BuildContext context) {
    final t = GroupCreateMessages.of(context);
    final a = answers;
    return Column(
      children: [
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(t.allowAnonymous),
          subtitle: Text(t.allowAnonymousHelp),
          value: a.anonymousPosts,
          onChanged: (v) {
            a.anonymousPosts = v ?? false;
            a.changed();
          },
        ),
        if (a.privacyLevel != 'public_group')
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(t.allowPublicPosts),
            subtitle: Text(t.allowPublicPostsHelp),
            value: a.publicPosts,
            onChanged: (v) {
              a.publicPosts = v ?? true;
              a.changed();
            },
          ),
      ],
    );
  }
}

class SubGroupsEditor extends StatelessWidget {
  const SubGroupsEditor({
    super.key,
    required this.answers,
    required this.title,
    required this.help,
  });

  final CreateAnswers answers;
  final String title;
  final String help;

  @override
  Widget build(BuildContext context) {
    final t = GroupCreateMessages.of(context);
    final a = answers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldHeading(title, help: help),
        for (var i = 0; i < a.subGroups.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: a.subGroups[i],
                    maxLength: 255,
                    decoration: InputDecoration(
                      hintText: t.subGroupPlaceholder(i + 1),
                      counterText: '',
                    ),
                    onChanged: (_) => a.subGroupsChanged(),
                  ),
                ),
                IconButton(
                  tooltip: t.removeSubGroup(i + 1),
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    a.subGroups.removeAt(i).dispose();
                    a.subGroupsChanged();
                  },
                ),
              ],
            ),
          ),
        if (a.subGroups.length < kMaxSubGroups)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.add),
              label: Text(t.addSubGroup),
              onPressed: () {
                a.subGroups.add(TextEditingController());
                a.changed();
              },
            ),
          ),
      ],
    );
  }
}

class RulesEditor extends StatelessWidget {
  const RulesEditor({super.key, required this.answers, required this.help});

  final CreateAnswers answers;
  final String help;

  @override
  Widget build(BuildContext context) {
    final t = GroupCreateMessages.of(context);
    final a = answers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldHeading(t.rules, help: help),
        for (var i = 0; i < a.rules.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      TextField(
                        controller: a.rules[i].title,
                        maxLength: 120,
                        decoration: InputDecoration(
                          labelText: t.ruleTitle(i + 1),
                        ),
                        onChanged: (_) => a.changed(),
                      ),
                      if (a.rules[i].title.text.trim().isNotEmpty)
                        TextField(
                          controller: a.rules[i].body,
                          maxLength: 8000,
                          minLines: 1,
                          maxLines: 5,
                          decoration: InputDecoration(
                            labelText: '${t.ruleBody(i + 1)} (${t.optional})',
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: t.removeRule(i + 1),
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    a.rules.removeAt(i).dispose();
                    a.changed();
                  },
                ),
              ],
            ),
          ),
        if (a.rules.length < kMaxRules)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.add),
              label: Text(t.addRule),
              onPressed: () {
                a.rules.add(RuleRow());
                a.changed();
              },
            ),
          ),
      ],
    );
  }
}

/// Application questions: only asked while the group approves members.
class QuestionsEditor extends StatelessWidget {
  const QuestionsEditor({
    super.key,
    required this.answers,
    required this.locked,
  });

  final CreateAnswers answers;

  /// What a locked editor says (`questionsLocked` / `questionsLockedOpen`).
  final String locked;

  @override
  Widget build(BuildContext context) {
    final t = GroupCreateMessages.of(context);
    final a = answers;
    if (!a.approvalNeeded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [FieldHeading(t.questions, help: locked)],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldHeading(t.questions, help: t.questionsHelp),
        for (var i = 0; i < a.questions.length; i++)
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: a.questions[i],
                  decoration: InputDecoration(labelText: t.question(i + 1)),
                  onChanged: (_) => a.changed(),
                ),
              ),
              IconButton(
                tooltip: t.removeQuestion(i + 1),
                icon: const Icon(Icons.close),
                onPressed: () {
                  a.questions.removeAt(i).dispose();
                  a.changed();
                },
              ),
            ],
          ),
        if (a.questions.length < kMaxQuestions)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.add),
              label: Text(t.addQuestion),
              onPressed: () {
                a.questions.add(TextEditingController());
                a.changed();
              },
            ),
          ),
      ],
    );
  }
}

/// A warning box (`Notice tone="warn"`).
class WarnNotice extends StatelessWidget {
  const WarnNotice({super.key, required this.title, this.text, this.action});

  final String title;
  final String? text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: scheme.onErrorContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (text != null)
            Text(text!, style: TextStyle(color: scheme.onErrorContainer)),
          ?action,
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/l10n/theta/c_sub_group_tree.dart';
import 'package:priota/l10n/theta/c_sub_groups.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/groups_admin.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';

/// `/grupper/:slug/admin/undergrupper` (upstream `SubGroupsBody` +
/// `SubGroups`): the group's sub-groups, newest first, and a form to add
/// one. Moving a group under another is on Indstillinger (`MoveSection`), as
/// upstream has it. A bottom-level group without sub-groups has no such
/// page: its old link goes to the overview.
class SubGroupsScreen extends StatelessWidget {
  const SubGroupsScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) => AdminGroupPage(
    slug: slug,
    title: (c) => GroupsAdminMessages.of(c).subGroups,
    allowed: AdminGroupPage.administers,
    builder: (context, scope) {
      final g = scope.group;
      final noTree =
          !(g.can['createSubGroup'] ?? false) && g.subGroupCount == 0;
      if (noTree) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            context.replace('/grupper/${Uri.encodeComponent(slug)}/admin');
          }
        });
        return const LoadingView();
      }
      return SubGroupsBody(scope: scope);
    },
  );
}

class SubGroupsBody extends StatefulWidget {
  const SubGroupsBody({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<SubGroupsBody> createState() => _SubGroupsBodyState();
}

class _SubGroupsBodyState extends State<SubGroupsBody> {
  late final PagedItems<Group> _list = PagedItems(
    (cursor) =>
        AppScope.api(context)
            .groupsUnder(widget.scope.slug, sort: 'newest', cursor: cursor),
  );
  bool _showCreate = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {});
    await _list.refresh();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = CSubGroupsMessages.of(context);
    final tc = CommonMessages.of(context);
    final tt = CSubGroupTreeMessages.of(context);
    final g = widget.scope.group;
    final canCreate = g.can['createSubGroup'] ?? false;
    final subs = _list.items;
    return AdminListView(
      onRefresh: _refresh,
      children: [
        if (!_list.loaded && _list.error == null)
          const LoadingView()
        else if (!_list.loaded)
          ErrorView(error: _list.error!, onRetry: _refresh)
        else if (subs.isNotEmpty)
          PanelCard(
            child: Column(
              children: [
                for (final sg in subs)
                  ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: NetImage(
                        sg.coverSquareUrl ?? sg.coverImageUrl,
                        width: 40,
                        height: 40,
                      ),
                    ),
                    title: Text(sg.name),
                    subtitle: Text(
                      [
                        memberCountLabel(context, sg.memberCount),
                        if (sg.audience == 'members_only')
                          tt.membersOnlyMarker(g.name),
                      ].join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => openGroup(context, sg.slug),
                  ),
                if (_list.hasMore)
                  ShowMoreButton(
                    label: tc.showMore,
                    loadingLabel: t.loadingDots,
                    loading: _list.loading,
                    onPressed: () async {
                      setState(() {});
                      await _list.more();
                      if (mounted) setState(() {});
                    },
                  ),
              ],
            ),
          )
        else if (canCreate && !_showCreate)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(t.noneYet, textAlign: TextAlign.center),
          ),
        const SizedBox(height: 12),
        if (canCreate && !_showCreate)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.add),
              label: Text(t.addSubGroup),
              onPressed: () => setState(() => _showCreate = true),
            ),
          ),
        if (_showCreate)
          AdminCard(
            title: t.createSubGroup,
            children: [
              CreateSubGroupForm(
                parent: g,
                onClose: () => setState(() => _showCreate = false),
                onCreated: (_) {
                  setState(() => _showCreate = false);
                  _refresh();
                  widget.scope.reload();
                },
              ),
            ],
          ),
      ],
    );
  }
}

/// The five who-choices for a sub-group: who may see it and join (upstream
/// `WHO_CHOICES` / `WHO_PAIRS`).
const whoChoices = [
  'members',
  'membersApproval',
  'everyone',
  'everyoneApproval',
  'invited',
];

const whoPairs = <String, ({String audience, String privacyLevel})>{
  'members': (audience: 'members_only', privacyLevel: 'public_group'),
  'membersApproval': (audience: 'members_only', privacyLevel: 'private_group'),
  'everyone': (audience: 'open', privacyLevel: 'public_group'),
  'everyoneApproval': (audience: 'open', privacyLevel: 'private_group'),
  'invited': (audience: 'members_only', privacyLevel: 'secret_group'),
};

/// `whoOf`: the choice a saved (audience, privacy level) pair is.
String whoOf(String? audience, String privacyLevel) {
  if (privacyLevel == 'secret_group') return 'invited';
  final open = (audience ?? 'open') == 'open';
  if (privacyLevel == 'private_group') {
    return open ? 'everyoneApproval' : 'membersApproval';
  }
  return open ? 'everyone' : 'members';
}

/// `whoText`: a choice's label and help line.
(String, String) whoText(
  CSubGroupTreeMessages t,
  String who,
  String? parentName,
) => switch (who) {
  'members' => (t.whoMembers(parentName), t.whoMembersHelp),
  'membersApproval' => (
    t.whoMembersApproval(parentName),
    t.whoMembersApprovalHelp,
  ),
  'everyone' => (t.whoEveryone, t.whoEveryoneHelp),
  'everyoneApproval' => (t.whoEveryoneApproval, t.whoEveryoneApprovalHelp),
  _ => (t.whoInvited, t.whoInvitedHelp),
};

/// The who-choice as radio rows (upstream `WhoChoice`).
class WhoChoice extends StatelessWidget {
  const WhoChoice({
    super.key,
    required this.value,
    required this.onChanged,
    this.parentName,
  });

  final String value;
  final ValueChanged<String>? onChanged;
  final String? parentName;

  @override
  Widget build(BuildContext context) {
    final t = CSubGroupTreeMessages.of(context);
    return RadioGroup<String>(
      groupValue: value,
      onChanged: (v) {
        if (v != null) onChanged?.call(v);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.whoLegend, style: Theme.of(context).textTheme.labelLarge),
          for (final who in whoChoices)
            Builder(
              builder: (context) {
                final (label, help) = whoText(t, who, parentName);
                return RadioListTile<String>(
                  key: ValueKey('who-$who'),
                  contentPadding: EdgeInsets.zero,
                  value: who,
                  enabled: onChanged != null,
                  title: Text(label),
                  subtitle: Text(help),
                );
              },
            ),
        ],
      ),
    );
  }
}

class CreateSubGroupForm extends StatefulWidget {
  const CreateSubGroupForm({
    super.key,
    required this.parent,
    required this.onClose,
    required this.onCreated,
  });

  final Group parent;
  final VoidCallback onClose;
  final ValueChanged<Group> onCreated;

  @override
  State<CreateSubGroupForm> createState() => _CreateSubGroupFormState();
}

class _CreateSubGroupFormState extends State<CreateSubGroupForm> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  String _who = whoChoices.first;
  bool _busy = false;
  bool _failed = false;

  /// One key per form: a retry of the same submission is not a second group.
  final _key = const Uuid().v4();

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final pair = whoPairs[_who]!;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final g = await AppScope.api(context).createSubGroup(
        parentId: widget.parent.id,
        name: _name.text.trim(),
        description: _description.text.trim(),
        audience: pair.audience,
        privacyLevel: pair.privacyLevel,
        idempotencyKey: _key,
      );
      widget.onCreated(g);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CSubGroupsMessages.of(context);
    final tc = CommonMessages.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _name,
          autofocus: true,
          decoration: InputDecoration(
            labelText: t.name,
            hintText: t.namePlaceholder,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _description,
          decoration: InputDecoration(labelText: t.descriptionOptional),
        ),
        const SizedBox(height: 12),
        WhoChoice(
          value: _who,
          parentName: widget.parent.name,
          onChanged: (v) => setState(() => _who = v),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(onPressed: widget.onClose, child: Text(tc.cancel)),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _busy || _name.text.trim().isEmpty ? null : _create,
              child: Text(_busy ? t.creating : tc.create),
            ),
          ],
        ),
        if (_failed) AlertText(t.createFailed),
      ],
    );
  }
}

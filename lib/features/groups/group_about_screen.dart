// `/grupper/[slug]/om`: the info column, then the admins and moderators.

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/groups/group_frame.dart';
import 'package:priota/features/groups/group_sidebar.dart';
import 'package:priota/features/groups/groups_api.dart';
import 'package:priota/features/groups/models.dart';
import 'package:priota/features/groups/widgets.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/ui/net_image.dart';

class GroupAboutScreen extends StatelessWidget {
  const GroupAboutScreen({super.key, required this.slug, this.initial});

  final String slug;
  final Group? initial;

  @override
  Widget build(BuildContext context) => GroupFrame(
    slug: slug,
    initial: initial,
    tab: GroupTab.about,
    builder: (context, group, header) {
      final m = GroupsMessages.of(context);
      return GroupTabListView(
        header: header,
        children: [
          GroupInfoSidebar(group: group),
          if (group.canReadContent) ...[
            StaffCard(
              slug: group.slug,
              title: m.admins,
              role: 'admin',
              includeInherited: true,
            ),
            StaffCard(slug: group.slug, title: m.moderators, role: 'moderator'),
          ],
        ],
      );
    },
  );
}

/// The group's admins or moderators. Hidden when empty or refused.
class StaffCard extends StatefulWidget {
  const StaffCard({
    super.key,
    required this.slug,
    required this.title,
    required this.role,
    this.includeInherited = false,
  });

  final String slug;
  final String title;
  final String role;
  final bool includeInherited;

  @override
  State<StaffCard> createState() => _StaffCardState();
}

class _StaffCardState extends State<StaffCard> {
  final _rows = <MemberRow>[];
  String? _cursor;
  bool _hasMore = false;
  bool _loading = true;
  bool _hidden = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await AppScope.api(context).fetchMembers(
        widget.slug,
        role: widget.role,
        includeInherited: widget.includeInherited,
        cursor: _cursor,
      );
      if (!mounted) return;
      setState(() {
        _rows.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (e.code == 'unauthenticated' || e.code == 'notFound') {
          _hidden = true;
        } else {
          _failed = true;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = GroupsMessages.of(context);
    if (_hidden || (!_loading && !_failed && _rows.isEmpty)) {
      return const SizedBox.shrink();
    }
    return SectionCard(
      title: widget.title,
      children: [
        for (final r in _rows)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: UserAvatar(avatar: r.user.avatar, name: r.user.name ?? ''),
            title: Text(r.user.displayName),
            subtitle: r.isInherited && r.inheritedFrom != null
                ? Text(r.inheritedFrom!.name)
                : null,
            onTap: () => context.push('/profil/${r.user.id}'),
          ),
        if (_failed)
          Text(_rows.isEmpty ? m.listLoadFailed : m.restOfListFailed),
        if (_loading && _rows.isEmpty)
          const Padding(
            padding: EdgeInsets.all(8),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_hasMore || _failed)
          ShowMoreButton(loading: _loading, onPressed: _load),
      ],
    );
  }
}

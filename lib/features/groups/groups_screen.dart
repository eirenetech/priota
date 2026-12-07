import 'dart:async';

import 'package:flutter/material.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/core/util/format.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/paged_list.dart';
import 'package:priota/app/nav.dart';

/// "Mine grupper", or "Udforsk" with a search field.
class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  bool _mine = true;
  String _query = '';
  Timer? _debounce;
  final _list = GlobalKey<PagedListViewState<Group>>();

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _reload() => _list.currentState?.refresh();

  @override
  Widget build(BuildContext context) {
    final api = AppScope.api(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grupper'),
        actions: [
          DesktopRefreshButton(onPressed: _reload),
          const ProfileButton(),
        ],
      ),
      body: Column(
        children: [
          // The controls line up with the centred list in wide windows.
          ..._controls(context),
          Expanded(child: _listView(api)),
        ],
      ),
    );
  }

  List<Widget> _controls(BuildContext context) {
    final side = readablePadding(MediaQuery.sizeOf(context).width).left;
    return [
      Padding(
        padding: EdgeInsets.fromLTRB(16 + side, 8, 16 + side, 8),
        child: SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('Mine grupper')),
            ButtonSegment(value: false, label: Text('Udforsk')),
          ],
          selected: {_mine},
          onSelectionChanged: (s) {
            setState(() => _mine = s.first);
            _reload();
          },
        ),
      ),
      if (!_mine)
        Padding(
          padding: EdgeInsets.fromLTRB(16 + side, 0, 16 + side, 8),
          child: SearchBar(
            hintText: 'Søg efter grupper',
            leading: const Icon(Icons.search),
            onChanged: (q) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 400), () {
                _query = q.trim();
                _reload();
              });
            },
          ),
        ),
    ];
  }

  Widget _listView(ApiClient api) {
    return PagedListView<Group>(
      key: _list,
      load: (cursor) =>
          api.groups(cursor: cursor, mine: _mine, query: _mine ? null : _query),
      emptyText: _mine
          ? 'Du er ikke medlem af nogen grupper endnu.'
          : 'Ingen grupper fundet.',
      itemBuilder: (context, g, _) => ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: g.coverSquareUrl == null
              ? Container(
                  width: 48,
                  height: 48,
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  child: const Icon(Icons.groups_outlined),
                )
              : NetImage(g.coverSquareUrl, width: 48, height: 48),
        ),
        title: Text(g.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${g.privacyLabel} · ${plural(g.memberCount, 'medlem', 'medlemmer')}',
        ),
        trailing: g.unreadCount > 0
            ? Badge(label: Text('${g.unreadCount}'))
            : null,
        onTap: () async {
          await openGroup(context, g.slug, title: g.name);
          if (_mine) _reload();
        },
      ),
    );
  }
}

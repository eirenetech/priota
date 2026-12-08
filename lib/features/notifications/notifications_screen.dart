import 'package:material_ui/material_ui.dart';

import 'package:priota/app/links.dart';
import 'package:priota/app/nav.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/notifications/models.dart';
import 'package:priota/features/notifications/mute_dialog.dart';
import 'package:priota/features/notifications/notifications_api.dart';
import 'package:priota/features/notifications/time_ago.dart';
import 'package:priota/l10n/theta/c_unread.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/notification_menu.dart';
import 'package:priota/l10n/theta/notifications.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/paged_list.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/theme/skin_widgets.dart';

/// `/notifikationer`, the tab (upstream `NotificationsView`): the server's
/// own sentence per row, Alle / Ulæste, a ⋯ per row (mark read or unread,
/// "Vis mig mindre som dette", delete) and "Marker alle som læst".
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.reloadRequest = 0});

  /// Changes when the user selects Notifications in the main navigation.
  final int reloadRequest;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

enum _RowAction { markRead, markUnread, showLess, delete }

class _NotificationsScreenState extends State<NotificationsScreen> {
  // One list per filter: the server filters, so each pages on its own.
  final _all = GlobalKey<PagedListViewState<AppNotification>>();
  final _unread = GlobalKey<PagedListViewState<AppNotification>>();
  bool _unreadOnly = false;

  GlobalKey<PagedListViewState<AppNotification>> get _list =>
      _unreadOnly ? _unread : _all;

  /// Read state flipped here since the page loaded, by id.
  final _read = <int, bool>{};

  /// Rows deleted here since the page loaded.
  final _gone = <int>{};
  final _updating = <int>{};
  int _changeGeneration = 0;
  bool _markingAll = false;

  bool _isRead(AppNotification n) => _markingAll || (_read[n.id] ?? n.isRead);

  bool _isVisible(AppNotification n) =>
      !_gone.contains(n.id) && (!_unreadOnly || !_isRead(n));

  @override
  void didUpdateWidget(NotificationsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reloadRequest != oldWidget.reloadRequest) _refresh();
  }

  Future<void> _refresh() async {
    final list = _list.currentState;
    final generation = _changeGeneration;
    if (list != null &&
        await list.refresh() &&
        mounted &&
        list == _list.currentState &&
        generation == _changeGeneration &&
        _updating.isEmpty &&
        !_markingAll) {
      setState(() {
        _read.clear();
        _gone.clear();
      });
    }
  }

  Future<void> _markAll() async {
    if (_markingAll || _updating.isNotEmpty) return;
    final auth = AppScope.read(context);
    setState(() {
      _markingAll = true;
      _changeGeneration++;
    });
    try {
      await auth.api.readAllNotifications();
    } catch (e) {
      if (mounted) {
        setState(() => _markingAll = false);
        showError(context, e);
      }
      return;
    }
    if (!mounted) return;
    setState(() {
      _markingAll = false;
      _read.clear();
      for (final n in _list.currentState?.items ?? const <AppNotification>[]) {
        _read[n.id] = true;
      }
    });
    await _refresh();
    await auth.refreshMe();
  }

  Future<void> _setRead(AppNotification n, bool read) async {
    if (_markingAll || !_updating.add(n.id)) return;
    final auth = AppScope.read(context);
    final previous = _read[n.id];
    setState(() {
      _read[n.id] = read;
      _changeGeneration++;
    });
    try {
      if (read) {
        await auth.api.readNotifications(n.groupedIds);
      } else {
        await auth.api.unreadNotifications(n.groupedIds);
      }
      await auth.refreshMe();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (previous == null) {
          _read.remove(n.id);
        } else {
          _read[n.id] = previous;
        }
      });
      showError(context, e);
    } finally {
      _finishUpdate(n.id);
    }
  }

  Future<void> _delete(AppNotification n) async {
    if (_markingAll || !_updating.add(n.id)) return;
    final auth = AppScope.read(context);
    final t = NotificationMenuMessages.of(context);
    setState(() {
      _gone.add(n.id);
      _changeGeneration++;
    });
    try {
      await auth.api.deleteNotifications(n.groupedIds);
      if (mounted) showToast(context, t.deleted);
      await auth.refreshMe();
    } catch (_) {
      if (!mounted) return;
      setState(() => _gone.remove(n.id));
      showToast(context, t.deleteFailed);
    } finally {
      _finishUpdate(n.id);
    }
  }

  void _finishUpdate(int id) {
    if (!mounted) return;
    setState(() {
      _updating.remove(id);
      _changeGeneration++;
    });
  }

  Future<void> _open(AppNotification n) async {
    // `can.markRead` is the server's own predicate: a row it says no to is
    // not written to.
    if (!_isRead(n) && n.canMarkRead) _setRead(n, true);
    if (n.href.isNotEmpty) {
      await openHref(context, n.href);
    } else if (n.postId != null) {
      await openPost(context, n.postId!);
    }
  }

  Future<void> _onAction(AppNotification n, _RowAction a) async {
    switch (a) {
      case _RowAction.markRead:
        await _setRead(n, true);
      case _RowAction.markUnread:
        await _setRead(n, false);
      case _RowAction.showLess:
        await showNotificationMuteDialog(context, n.id);
      case _RowAction.delete:
        await _delete(n);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = NotificationsMessages.of(context);
    final auth = AppScope.of(context);
    final unreadCount = auth.me?.badges.unreadNotificationCount ?? 0;
    final markAll = _markingAll || _updating.isNotEmpty ? null : _markAll;
    final actions = [
      DesktopRefreshButton(onPressed: _refresh),
      if (unreadCount > 0)
        // In words where there is room, as an icon on a phone.
        MediaQuery.sizeOf(context).width >= 600
            ? TextButton(onPressed: markAll, child: Text(t.markAllRead))
            : IconButton(
                tooltip: t.markAllRead,
                onPressed: markAll,
                icon: const Icon(Icons.done_all),
              ),
      const ProfileButton(),
    ];
    // Studio skins: no app bar; the page heading carries the actions.
    final studio = isStudio(context);
    final list = LayoutBuilder(
      builder: (context, constraints) => PagedListView<AppNotification>(
        key: _list,
        load: (cursor) =>
            AppScope.api(context)
                .notificationPage(cursor: cursor, unreadOnly: _unreadOnly),
        emptyText: _unreadOnly ? t.noUnread : t.empty,
        itemFilter: _isVisible,
        pausePagination: _unreadOnly && _markingAll,
        separated: false,
        padding: studio ? pagePadding(context, constraints.maxWidth) : null,
        header: Padding(
          padding: studio
              ? const EdgeInsets.only(bottom: 12)
              : const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: studio
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SkinPageHeading(
                      t.title,
                      action: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: actions,
                      ),
                    ),
                    _filter(context),
                  ],
                )
              : _filter(context),
        ),
        itemBuilder: (context, n, _) => _NotificationRow(
          n: n,
          isRead: _isRead(n),
          onTap: () => _open(n),
          onAction: (a) => _onAction(n, a),
        ),
      ),
    );
    if (studio) {
      return Scaffold(body: SafeArea(bottom: false, child: list));
    }
    return Scaffold(
      appBar: AppBar(title: Text(t.title), actions: actions),
      body: list,
    );
  }

  /// Alle / Ulæste.
  Widget _filter(BuildContext context) {
    final t = NotificationsMessages.of(context);
    final tu = CUnreadMessages.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        label: t.showLabel,
        child: SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: false, label: Text(tu.showAll)),
            ButtonSegment(value: true, label: Text(tu.showUnread)),
          ],
          selected: {_unreadOnly},
          onSelectionChanged: (s) => setState(() {
            _unreadOnly = s.first;
            _read.removeWhere((id, _) => !_updating.contains(id));
            _gone.removeWhere((id) => !_updating.contains(id));
          }),
        ),
      ),
    );
  }
}

/// One row: the face, the server's sentence, the time beside the quote, the
/// unread dot and the ⋯.
class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.n,
    required this.isRead,
    required this.onTap,
    required this.onAction,
  });

  final AppNotification n;
  final bool isRead;
  final VoidCallback onTap;
  final void Function(_RowAction) onAction;

  @override
  Widget build(BuildContext context) {
    final t = NotificationsMessages.of(context);
    final tm = NotificationMenuMessages.of(context);
    final tu = CUnreadMessages.of(context);
    final tc = CommonMessages.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final meta = theme.textTheme.labelSmall?.copyWith(
      fontWeight: isRead ? null : FontWeight.w600,
      color: scheme.onSurfaceVariant,
    );
    final row = Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
              child: Row(
                children: [
                  NotificationFace(n: n),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(n.text, style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            TimeAgo(n.createdAt, style: meta),
                            if (n.excerpt != null && n.excerpt!.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  t.quoted(n.excerpt ?? ''),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: meta,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(
          width: 14,
          child: isRead
              ? null
              : Semantics(
                  label: tu.unread,
                  child: Icon(Icons.circle, size: 10, color: scheme.primary),
                ),
        ),
        PopupMenuButton<_RowAction>(
          tooltip: tm.actions(n.text),
          icon: const Icon(Icons.more_horiz),
          onSelected: onAction,
          itemBuilder: (_) => [
            if (isRead)
              PopupMenuItem(
                value: _RowAction.markUnread,
                child: Text(tu.markUnread),
              )
            else if (n.canMarkRead)
              PopupMenuItem(
                value: _RowAction.markRead,
                child: Text(tu.markRead),
              ),
            if (n.canMuteOptions)
              PopupMenuItem(
                value: _RowAction.showLess,
                child: Text(tm.showLess),
              ),
            if (n.canDelete)
              PopupMenuItem(
                value: _RowAction.delete,
                child: Text(tc.delete, style: TextStyle(color: scheme.error)),
              ),
          ],
        ),
      ],
    );
    // Studio skins: each row its own panel, unread ones on the tint.
    if (isStudio(context)) return PanelItem(selected: !isRead, child: row);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: isRead
            ? Colors.transparent
            : scheme.primaryContainer.withValues(alpha: 0.35),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: row,
      ),
    );
  }
}

/// A row's picture (upstream `NotificationFace`): a connected app's logo, the
/// group's square when no person is named, or the actor's face with what was
/// reacted with at its corner.
class NotificationFace extends StatelessWidget {
  const NotificationFace({super.key, required this.n});

  final AppNotification n;

  static const double size = 40;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final app = n.app;
    if (app != null) {
      return _square(
        context,
        app.logoUrl != null
            ? NetImage(app.logoUrl, width: size, height: size)
            : _initial(context, app.name),
      );
    }
    final nobody = n.actor == null && n.otherActors.isEmpty;
    if (nobody && n.group != null) {
      return _square(
        context,
        n.groupCoverImageUrl != null
            ? NetImage(n.groupCoverImageUrl, width: size, height: size)
            : _initial(context, n.group!.name),
      );
    }
    final face = UserAvatar(
      avatar: n.actor?.avatar ?? n.otherActors.firstOrNull?.avatar,
      name: n.actor?.name ?? n.otherActors.firstOrNull?.name,
      size: size,
    );
    final emojis = n.reactionEmojis.take(3).toList();
    if (emojis.isEmpty) return face;
    return SizedBox.square(
      dimension: size + 6,
      child: Stack(
        children: [
          face,
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final e in emojis)
                    e.url != null
                        ? NetImage(e.url, width: 14, height: 14)
                        : Text(e.emoji, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _square(BuildContext context, Widget child) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: SizedBox.square(dimension: size, child: child),
  );

  Widget _initial(BuildContext context, String name) => ColoredBox(
    color: Theme.of(context).colorScheme.primaryContainer,
    child: Center(
      child: Text(
        name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
  );
}

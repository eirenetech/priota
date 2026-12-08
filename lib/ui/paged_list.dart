import 'package:material_ui/material_ui.dart';

import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/app/core.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/ui/skin_parts.dart';

typedef PageLoader<T> = Future<Paged<T>> Function(String? cursor);

/// A cursor-paged list with pull-to-refresh, infinite scroll, and empty and
/// error states. Call [PagedListViewState.refresh] through a GlobalKey to
/// reload from the first page.
class PagedListView<T> extends StatefulWidget {
  const PagedListView({
    super.key,
    required this.load,
    required this.itemBuilder,
    this.itemFilter,
    this.pausePagination = false,
    this.header,
    this.emptyText,
    this.separated = true,
    this.padding,
    this.skinPanels = false,
  });

  final PageLoader<T> load;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Filters loaded rows without changing the server's pagination cursor.
  final bool Function(T item)? itemFilter;

  /// Stops automatic page requests while a bulk change is in progress.
  final bool pausePagination;
  final Widget? header;

  /// What would be here; defaults to "Nothing here yet".
  final String? emptyText;
  final bool separated;
  final EdgeInsets? padding;

  /// In glass and paper skins, each item on its own panel with a gap and no
  /// dividers (docs/dev/SKINS.md, "Lists become panels"). Klassisk is not
  /// affected. Off by default.
  final bool skinPanels;

  @override
  State<PagedListView<T>> createState() => PagedListViewState<T>();
}

class PagedListViewState<T> extends State<PagedListView<T>> {
  final items = <T>[];
  String? _cursor;
  bool _hasMore = true;
  bool _loading = false;
  ApiException? _error;
  int _generation = 0;
  bool _replacing = false;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  /// Returns true if this refresh replaced the list with a new first page.
  Future<bool> refresh() {
    _generation++;
    setState(() {
      _cursor = null;
      _hasMore = true;
      _loading = false;
      _error = null;
      _replacing = true;
    });
    return _loadMore();
  }

  /// Replaces one item in place, e.g. after a reaction.
  void replaceWhere(bool Function(T) test, T item) {
    final i = items.indexWhere(test);
    if (i >= 0) setState(() => items[i] = item);
  }

  Future<bool> _loadMore() async {
    if (_loading || !_hasMore) return false;
    final gen = _generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.load(_cursor);
      if (!mounted || gen != _generation) return false;
      setState(() {
        if (_replacing) {
          items.clear();
          _replacing = false;
        }
        items.addAll(page.items);
        _hasMore =
            page.hasMore &&
            page.nextCursor != null &&
            page.nextCursor != _cursor;
        _cursor = page.nextCursor;
        _loading = false;
      });
      return true;
    } on ApiException catch (e) {
      if (!mounted || gen != _generation) return false;
      setState(() {
        _error = e;
        _loading = false;
      });
      return false;
    }
  }

  void _scheduleNextPage() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !widget.pausePagination && _error == null) _loadMore();
    });
  }

  @override
  Widget build(BuildContext context) {
    final header = widget.header;
    final headerCount = header == null ? 0 : 1;
    final filter = widget.itemFilter;
    final visible = filter == null ? items : items.where(filter).toList();
    final hasMore = _hasMore && !widget.pausePagination;
    final canPage = hasMore && !_loading && _error == null;
    final showEmpty =
        visible.isEmpty && !_loading && !hasMore && _error == null;
    final showFooter = _loading || _error != null || showEmpty || hasMore;

    return LayoutBuilder(
      builder: (context, constraints) => RefreshIndicator(
        onRefresh: refresh,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding:
              widget.padding ??
              readablePadding(
                constraints.maxWidth,
                vertical: widget.skinPanels && !context.skin.isClassic ? 8 : 0,
              ),
          itemCount: headerCount + visible.length + (showFooter ? 1 : 0),
          itemBuilder: (context, index) {
            if (header != null && index == 0) return header;
            final i = index - headerCount;
            if (i < visible.length) {
              if (i >= visible.length - 3 && canPage) {
                _scheduleNextPage();
              }
              final child = widget.itemBuilder(context, visible[i], i);
              if (widget.skinPanels && !context.skin.isClassic) {
                return SkinListItem(divider: false, child: child);
              }
              if (!widget.separated || i == visible.length - 1) return child;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [child, const Divider(height: 1)],
              );
            }
            if (_error != null) {
              return _Message(
                text: _error!.message,
                action: TextButton(
                  onPressed: _loadMore,
                  child: Text(CommonMessages.of(context).tryAgain),
                ),
              );
            }
            if (showEmpty) {
              return _Message(
                text:
                    widget.emptyText ??
                    CoreAppMessages.of(context).nothingHereYet,
              );
            }
            if (canPage) _scheduleNextPage();
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            );
          },
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Column(
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          ?action,
        ],
      ),
    );
  }
}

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
    this.header,
    this.emptyText,
    this.separated = true,
    this.padding,
    this.skinPanels = false,
  });

  final PageLoader<T> load;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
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

  Future<void> refresh() async {
    _generation++;
    setState(() {
      _cursor = null;
      _hasMore = true;
      _loading = false;
      _error = null;
      _replacing = true;
    });
    await _loadMore();
  }

  /// Replaces one item in place, e.g. after a reaction.
  void replaceWhere(bool Function(T) test, T item) {
    final i = items.indexWhere(test);
    if (i >= 0) setState(() => items[i] = item);
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    final gen = _generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.load(_cursor);
      if (!mounted || gen != _generation) return;
      setState(() {
        if (_replacing) {
          items.clear();
          _replacing = false;
        }
        items.addAll(page.items);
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

  @override
  Widget build(BuildContext context) {
    final header = widget.header;
    final headerCount = header == null ? 0 : 1;
    final showEmpty = items.isEmpty && !_loading && !_hasMore && _error == null;
    final showFooter =
        _loading ||
        _error != null ||
        showEmpty ||
        (_hasMore && items.isNotEmpty);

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
          itemCount: headerCount + items.length + (showFooter ? 1 : 0),
          itemBuilder: (context, index) {
            if (header != null && index == 0) return header;
            final i = index - headerCount;
            if (i < items.length) {
              if (i >= items.length - 3 &&
                  _hasMore &&
                  !_loading &&
                  _error == null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _loadMore();
                });
              }
              final child = widget.itemBuilder(context, items[i], i);
              if (widget.skinPanels && !context.skin.isClassic) {
                return SkinListItem(divider: false, child: child);
              }
              if (!widget.separated || i == items.length - 1) return child;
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

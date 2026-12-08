import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:priota/app/links.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/notifications/time_ago.dart';
import 'package:priota/features/search/models.dart';
import 'package:priota/features/search/search_api.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_events.dart';
import 'package:priota/l10n/theta/c_search.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/format.dart';
import 'package:priota/l10n/theta/search.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/theme/skin_widgets.dart';

/// `/soeg` (upstream `app/soeg/page.tsx`): one ranked list from
/// `GET /search`, filtered by the chips, optionally inside one group
/// (`?gruppe=`). `?q=` and `?type=` seed the field and the chips.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.query = const {}});

  final Map<String, String> query;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _debounce = Duration(milliseconds: 300);

  late final _field = TextEditingController(text: widget.query['q'] ?? '');
  Timer? _timer;

  int? _scopeId;
  String? _scopeName;
  late SearchType _chosenType;

  /// The term the results on screen answer.
  String _term = '';
  final _results = <SearchHit>[];
  String? _cursor;
  bool _hasMore = false;
  bool _searching = false;
  bool _loadingMore = false;
  Object? _failure;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    final g = int.tryParse(widget.query['gruppe'] ?? '');
    _scopeId = g != null && g > 0 ? g : null;
    final seeded = searchTypeOf(widget.query['type']);
    // Grupper and Personer are not searched inside a group.
    _chosenType =
        _scopeId != null &&
            (seeded == SearchType.groups || seeded == SearchType.users)
        ? SearchType.all
        : seeded;
    if (_scopeId != null) _loadScope();
    if (_field.text.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _run());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _field.dispose();
    super.dispose();
  }

  bool get _signedOut => AppScope.read(context).me == null;
  bool get _scoped => _scopeId != null;

  /// "Personer" is not offered signed out: the server finds people only for
  /// someone signed in.
  SearchType get _type => _chosenType == SearchType.users && _signedOut
      ? SearchType.all
      : _chosenType;

  Future<void> _loadScope() async {
    try {
      final g = await AppScope.api(context).group('$_scopeId');
      if (mounted) setState(() => _scopeName = g.name);
    } catch (_) {
      // A group that does not answer is no scope at all.
      if (mounted) setState(() => _scopeId = null);
      _run();
    }
  }

  void _removeScope() {
    setState(() {
      _scopeId = null;
      _scopeName = null;
    });
    _run();
  }

  void _onChanged(String _) {
    _timer?.cancel();
    setState(() {});
    _timer = Timer(_debounce, _run);
  }

  Future<void> _run({bool more = false}) async {
    final term = _field.text.trim();
    final gen = more ? _generation : ++_generation;
    if (term.isEmpty) {
      setState(() {
        _term = '';
        _results.clear();
        _hasMore = false;
        _failure = null;
        _searching = false;
      });
      return;
    }
    setState(() {
      if (more) {
        _loadingMore = true;
      } else {
        _searching = true;
        _failure = null;
      }
    });
    try {
      final page = await AppScope.api(context).search(
        term,
        types: searchTypesParam(_type, people: _type == SearchType.all),
        inGroup: _scopeId,
        cursor: more ? _cursor : null,
      );
      if (!mounted || gen != _generation) return;
      setState(() {
        if (!more) _results.clear();
        _results.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _term = term;
        _searching = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted || gen != _generation) return;
      setState(() {
        _searching = false;
        _loadingMore = false;
        _term = term;
        if (!more) {
          _results.clear();
          _failure = e;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = SearchMessages.of(context);
    final tRow = CSearchMessages.of(context);
    final tc = CommonMessages.of(context);
    AppScope.of(context); // rebuild when signing in or out
    final query = _field.text.trim();
    final typedPast = query != _term;
    final settled = query.isNotEmpty && !_searching && !typedPast;
    final timedOut =
        _failure is ApiException &&
        (_failure as ApiException).code == 'searchTimedOut';
    final failureText = timedOut
        ? (_failure as ApiException).message
        : t.failed;
    final noResults = settled && _results.isEmpty && _failure == null;
    final tooShortForPeople = _type == SearchType.users && query.length < 2;

    final chips = <(SearchType, String)>[
      (SearchType.all, t.filterAll),
      if (!_scoped) (SearchType.groups, t.filterGroups),
      (SearchType.posts, t.filterPosts),
      (SearchType.events, t.filterEvents),
      if (!_scoped && !_signedOut) (SearchType.users, tRow.people),
    ];

    return Scaffold(
      appBar: AppBar(title: barTitle(context, Text(t.title))),
      body: LayoutBuilder(
        builder: (context, c) => Padding(
          padding: isStudio(context)
              ? pagePadding(context, c.maxWidth).copyWith(bottom: 0)
              : readablePadding(c.maxWidth, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SkinPageHeading(t.title),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TextField(
                  controller: _field,
                  autofocus: true,
                  onChanged: _onChanged,
                  onSubmitted: (_) {
                    _timer?.cancel();
                    _run();
                  },
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    border: isStudio(context)
                        ? null
                        : const OutlineInputBorder(),
                    labelText: _scopeName != null
                        ? t.scopedTo(_scopeName!)
                        : t.fieldLabel,
                    hintText: _scoped ? t.scopedPlaceholder : t.fieldLabel,
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    prefix: _scopeName == null
                        ? null
                        : Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: InputChip(
                              label: Text(_scopeName!),
                              visualDensity: VisualDensity.compact,
                              onDeleted: _removeScope,
                              deleteButtonTooltipMessage: t.removeScope(
                                _scopeName!,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                child: Semantics(
                  label: t.filterLabel,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final (type, label) in chips)
                        ChoiceChip(
                          label: Text(label),
                          selected: _type == type,
                          onSelected: (_) {
                            setState(() => _chosenType = type);
                            _run();
                          },
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: _body(
                  context,
                  failureText: failureText,
                  timedOut: timedOut,
                  noResults: noResults,
                  tooShortForPeople: tooShortForPeople,
                  tc: tc,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context, {
    required String failureText,
    required bool timedOut,
    required bool noResults,
    required bool tooShortForPeople,
    required CommonMessages tc,
  }) {
    final t = SearchMessages.of(context);
    final tRow = CSearchMessages.of(context);
    final muted = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    if (_failure != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(failureText, textAlign: TextAlign.center),
            // The ceiling is a known cause: the same search would take as
            // long again, so no "Prøv igen".
            if (!timedOut) ...[
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _run, child: Text(tc.tryAgain)),
            ],
          ],
        ),
      );
    }
    if (_results.isEmpty && _searching) {
      return Semantics(
        label: t.searching,
        child: const Padding(
          padding: EdgeInsets.all(24),
          child: Align(
            alignment: Alignment.topCenter,
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }
    if (noResults) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          tooShortForPeople ? tRow.peopleMinLength : t.noResults(_field.text),
          textAlign: TextAlign.center,
          style: muted,
        ),
      );
    }
    if (_results.isEmpty) return const SizedBox.shrink();
    Widget row(int i) => i == _results.length
        ? TextButton(
            onPressed: _loadingMore ? null : () => _run(more: true),
            child: Text(_loadingMore ? t.loadingMore : t.showMoreResults),
          )
        : SearchResultRow(result: _results[i]);
    if (isStudio(context)) {
      // Studio skins: each hit its own panel.
      return Semantics(
        liveRegion: true,
        label: t.resultCount(_results.length),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
          itemCount: _results.length + (_hasMore ? 1 : 0),
          itemBuilder: (context, i) =>
              i == _results.length ? row(i) : PanelItem(child: row(i)),
        ),
      );
    }
    return Semantics(
      liveRegion: true,
      label: t.resultCount(_results.length),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        clipBehavior: Clip.antiAlias,
        child: ListView.separated(
          itemCount: _results.length + (_hasMore ? 1 : 0),
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            if (i == _results.length) {
              return TextButton(
                onPressed: _loadingMore ? null : () => _run(more: true),
                child: Text(_loadingMore ? t.loadingMore : t.showMoreResults),
              );
            }
            return SearchResultRow(result: _results[i]);
          },
        ),
      ),
    );
  }
}

/// One hit (upstream `SearchResultRow`): what leads (a face, a group's
/// square, an event's date), the name, a meta line that says what kind it
/// is, and for posts and comments the matched passage with the hits in bold.
class SearchResultRow extends StatelessWidget {
  const SearchResultRow({super.key, required this.result});

  final SearchHit result;

  @override
  Widget build(BuildContext context) {
    final t = CSearchMessages.of(context);
    final theme = Theme.of(context);
    final r = result;
    final rich =
        r is SearchCommentHit || (r is SearchPostHit && r.hasAuthorField);
    final author = switch (r) {
      SearchPostHit(:final author) => author,
      SearchCommentHit(:final author) => author,
      _ => null,
    };
    final heading = switch (r) {
      SearchCommentHit(:final postExcerpt) =>
        postExcerpt == null ? null : t.commentOn(postExcerpt),
      SearchPostHit(:final postTitle) => postTitle,
      _ => null,
    };
    final snippet = switch (r) {
      SearchPostHit(:final snippet) => snippet,
      SearchCommentHit(:final snippet) => snippet,
      _ => null,
    };
    final meta = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return InkWell(
      onTap: () => openHref(context, r.permalink),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Leading(result: r),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rich ? (author?.name ?? t.anonymous) : r.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  DefaultTextStyle.merge(
                    style: meta,
                    child: _MetaLine(result: r),
                  ),
                  if (rich && heading != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        heading,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  if (rich && (snippet != null || heading == null))
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text.rich(
                        TextSpan(
                          children: snippet == null
                              ? [TextSpan(text: r.title)]
                              : [
                                  for (final run in snippet.runs())
                                    TextSpan(
                                      text: run.text,
                                      style: run.hit
                                          ? TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color:
                                                  theme.colorScheme.onSurface,
                                            )
                                          : null,
                                    ),
                                ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.result});

  final SearchHit result;

  @override
  Widget build(BuildContext context) {
    final t = CSearchMessages.of(context);
    final tf = FormatMessages.of(context);
    final tag = appLocaleOf(context).intlTag;
    // One line that ends in "…" when it does not fit: the kind first, so it
    // is always read.
    const dot = TextSpan(text: ' · ');
    final lock = WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Tooltip(
        message: t.private,
        child: Semantics(
          label: t.private,
          child: const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Icon(Icons.lock_outline, size: 12),
          ),
        ),
      ),
    );
    InlineSpan cover(String? url) => url == null
        ? const TextSpan()
        : WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: NetImage(url, width: 14, height: 14),
              ),
            ),
          );
    final List<InlineSpan> spans = switch (result) {
      SearchPostHit r => [
        cover(r.groupCoverImageUrl),
        TextSpan(text: t.postInGroup(r.group.name)),
        if (r.createdAt != null) ...[
          dot,
          TextSpan(text: timeAgo(context, r.createdAt!)),
        ],
      ],
      SearchCommentHit r => [
        cover(r.groupCoverImageUrl),
        TextSpan(text: t.commentInGroup(r.group.name)),
        if (r.createdAt != null) ...[
          dot,
          TextSpan(text: timeAgo(context, r.createdAt!)),
        ],
      ],
      SearchGroupHit r => [
        TextSpan(text: t.group),
        if (r.memberCount != null) ...[
          dot,
          TextSpan(
            text: tf.count(
              NumberFormat.decimalPattern(tag).format(r.memberCount ?? 0),
              tf.member(r.memberCount ?? 0),
            ),
          ),
        ],
        if (r.privacyLevel != 'public_group') lock,
      ],
      SearchEventHit r => [
        TextSpan(text: t.event),
        if (r.isPrivate) lock,
        if (r.startsAt != null) ...[
          dot,
          TextSpan(text: DateFormat.MMMMd(tag).add_Hm().format(r.startsAt!)),
        ],
        if (r.group != null) ...[dot, TextSpan(text: t.inGroup(r.group!.name))],
      ],
      SearchUserHit r =>
        r.sharedGroups == null
            ? [TextSpan(text: t.person)]
            : [
                TextSpan(text: t.sharedGroups(r.sharedGroups!.total)),
                dot,
                TextSpan(
                  text: r.sharedGroups!.groups.map((g) => g.name).join(', '),
                ),
              ],
    };
    return Text.rich(
      TextSpan(children: spans),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _Leading extends StatelessWidget {
  const _Leading({required this.result});

  final SearchHit result;

  static const double size = 40;

  @override
  Widget build(BuildContext context) {
    final t = CSearchMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    Widget square(Widget child) => ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox.square(dimension: size, child: child),
    );
    Widget initial(String name) => ColoredBox(
      color: scheme.primaryContainer,
      child: Center(
        child: Text(
          name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
    switch (result) {
      case SearchCommentHit(:final author):
        return UserAvatar(
          avatar: author?.avatar,
          name: author?.name ?? t.anonymous,
          size: size,
        );
      case SearchPostHit(:final hasAuthorField, :final author):
        if (hasAuthorField) {
          return UserAvatar(
            avatar: author?.avatar,
            name: author?.name ?? t.anonymous,
            size: size,
          );
        }
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: const Icon(Icons.chat_bubble_outline, size: 16),
        );
      case SearchGroupHit(:final coverImageUrl, :final title):
        return square(
          coverImageUrl != null
              ? NetImage(coverImageUrl, width: size, height: size)
              : initial(title),
        );
      case SearchEventHit(:final startsAt):
        final te = CEventsMessages.of(context);
        return ExcludeSemantics(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  startsAt == null ? '' : te.monthShort(startsAt.month - 1),
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: scheme.error,
                  ),
                ),
                Text(
                  startsAt == null ? '' : '${startsAt.day}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      case SearchUserHit(:final user, :final title):
        return UserAvatar(
          avatar: user.avatar,
          name: user.name ?? title,
          size: size,
        );
    }
  }
}

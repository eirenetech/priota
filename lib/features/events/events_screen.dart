import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/features/events/nearby.dart';
import 'package:priota/features/events/widgets/calendar_view.dart';
import 'package:priota/features/events/widgets/event_card.dart';
import 'package:priota/features/groups/locations.dart';
import 'package:priota/l10n/app/events.dart';
import 'package:priota/l10n/theta/c_group.dart';
import 'package:priota/l10n/theta/events.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/ui/states.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/theme/skin_widgets.dart';

enum _Mode { list, calendar }

/// The list's filters. [near] and [mine] are Priota's own, applied to the
/// pages of `GET /events` here ([EventsPlace]); [attending] is the server's
/// `?attending=me`; [all] is Theta's list as it comes.
enum EventsScope { near, mine, attending, all }

/// A filtered list reads pages until it has this many events to show…
const _filteredPageTarget = 12;

/// …or until it has read this many pages for one "Vis flere".
const _filteredPageBudget = 5;

/// The ids of the groups an event hangs off, its host among them.
Set<int> eventGroupIds(ThetaEvent e) => {
  for (final g in e.groups) g.id,
  if (e.hostGroup != null) e.hostGroup!.id,
};

/// `/begivenheder`: every event the viewer may see, as a list (upcoming or
/// past, cursor-paged, "Nær dig" first) or a month calendar (the whole month,
/// all pages).
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  _Mode _mode = _Mode.list;
  bool _past = false;
  EventsScope _scope = EventsScope.near;

  /// The reader's area and groups; [EventsPlace.none] until read.
  EventsPlace _place = EventsPlace.none;
  bool _placeRead = false;

  // The list.
  final _events = <ThetaEvent>[];
  String? _cursor;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  int _generation = 0;

  // The calendar.
  late int _calYear;
  late int _calMonth;
  List<ThetaEvent> _calEvents = const [];
  bool _calLoading = false;
  Object? _calError;
  int _calGeneration = 0;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _calYear = now.year;
    _calMonth = now.month;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadList());
  }

  bool get _signedIn => AppScope.read(context).me != null;

  /// The filter in effect: signed out there is only Theta's list, and "Nær
  /// dig" without an area shows the whole country (with a prompt).
  EventsScope get _effectiveScope {
    if (!_signedIn) return EventsScope.all;
    if (_scope == EventsScope.near && !_place.hasOrigin) return EventsScope.all;
    return _scope;
  }

  bool Function(ThetaEvent)? get _filter => switch (_effectiveScope) {
    EventsScope.near => (e) => _place.isNear(
      eventGroupIds(e),
      e.point?.lat,
      e.point?.lng,
    ),
    EventsScope.mine => (e) => _place.isMine(eventGroupIds(e)),
    _ => null,
  };

  Future<void> _loadList({bool more = false, bool fresh = false}) async {
    final gen = more ? _generation : ++_generation;
    setState(() {
      if (more) {
        _loadingMore = true;
      } else {
        _loading = true;
        _error = null;
      }
    });
    try {
      if (!more && (!_placeRead || fresh)) {
        final me = AppScope.read(context).me;
        final place = await loadEventsPlace(_api, me?.id, fresh: fresh);
        if (!mounted || gen != _generation) return;
        _place = place;
        _placeRead = true;
      }
      final filter = _filter;
      final attending = _effectiveScope == EventsScope.attending;
      final found = <ThetaEvent>[];
      String? cursor = more ? _cursor : null;
      var hasMore = false;
      var pages = 0;
      do {
        final page = await _api.events(
          past: _past,
          attending: attending,
          cursor: cursor,
          // Filtered here: read big pages.
          limit: filter == null ? null : 100,
        );
        if (!mounted || gen != _generation) return;
        pages++;
        found.addAll(filter == null ? page.items : page.items.where(filter));
        cursor = page.nextCursor;
        hasMore = page.hasMore && cursor != null;
      } while (filter != null &&
          hasMore &&
          found.length < _filteredPageTarget &&
          pages < _filteredPageBudget);
      if (!mounted || gen != _generation) return;
      setState(() {
        if (!more) _events.clear();
        _events.addAll(found);
        _cursor = cursor;
        _hasMore = hasMore;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted || gen != _generation) return;
      setState(() {
        _loading = false;
        _loadingMore = false;
        if (more) {
          _hasMore = true;
        } else {
          _error = e;
        }
      });
    }
  }

  Future<void> _loadMonth() async {
    final gen = ++_calGeneration;
    setState(() {
      _calLoading = true;
      _calError = null;
    });
    try {
      // The month in local time, sent as instants.
      final events = await _api.eventWindow(
        DateTime(_calYear, _calMonth, 1),
        DateTime(_calYear, _calMonth + 1, 1),
      );
      if (!mounted || gen != _calGeneration) return;
      setState(() {
        _calEvents = events;
        _calLoading = false;
      });
    } catch (e) {
      if (!mounted || gen != _calGeneration) return;
      setState(() {
        _calLoading = false;
        _calError = e;
      });
    }
  }

  void _setMode(_Mode m) {
    if (m == _mode) return;
    setState(() => _mode = m);
    if (m == _Mode.calendar) _loadMonth();
  }

  Future<void> _refresh() =>
      _mode == _Mode.list ? _loadList(fresh: true) : _loadMonth();

  void _setScope(EventsScope s) {
    if (s == _scope) return;
    setState(() => _scope = s);
    _loadList();
  }

  /// Opens the profile's editor for its area, and measures again after.
  Future<void> _pickArea() async {
    final me = AppScope.read(context).me;
    if (me == null) return;
    await context.push('/profil/${me.id}?rediger=1');
    if (mounted) _loadList(fresh: true);
  }

  /// "ca. 25 km" from the reader's area, when both have a place.
  String? _distance(ThetaEvent e) {
    final km = _place.kmTo(e.point?.lat, e.point?.lng);
    return km == null ? null : formatDistance(context, km * 1000, true);
  }

  @override
  Widget build(BuildContext context) {
    final t = EventsMessages.of(context);
    final signedIn = AppScope.of(context).me != null;
    final studio = isStudio(context);
    return Scaffold(
      appBar: AppBar(
        title: barTitle(context, Text(t.heading)),
        actions: [
          DesktopRefreshButton(onPressed: _refresh),
          if (signedIn)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FilledButton.icon(
                onPressed: () => context.push('/begivenheder/opret'),
                icon: const Icon(Icons.add),
                label: Text(
                  MediaQuery.sizeOf(context).width < 500
                      ? t.create
                      : t.createEvent,
                ),
              ),
            ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: studio
                ? pagePadding(context, constraints.maxWidth)
                : readablePadding(constraints.maxWidth, vertical: 12) +
                      const EdgeInsets.symmetric(horizontal: 12),
            children: [
              SkinPageHeading(t.heading),
              Text(t.intro, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 12),
              Semantics(
                label: t.viewAs,
                child: SegmentedButton<_Mode>(
                  segments: [
                    ButtonSegment(
                      value: _Mode.list,
                      icon: const Icon(Icons.view_list_outlined),
                      label: Text(t.listView),
                    ),
                    ButtonSegment(
                      value: _Mode.calendar,
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: Text(t.calendarView),
                    ),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => _setMode(s.first),
                ),
              ),
              const SizedBox(height: 16),
              if (_mode == _Mode.calendar)
                ..._calendar()
              else
                ..._list(context, constraints.maxWidth),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _calendar() => [
    PanelGroup(
      padding: const EdgeInsets.all(12),
      child: CalendarView(
        events: _calEvents,
        year: _calYear,
        month: _calMonth,
        isLoading: _calLoading,
        onMonthChange: (y, m) {
          setState(() {
            _calYear = y;
            _calMonth = m;
            _calEvents = const [];
          });
          _loadMonth();
        },
      ),
    ),
    if (_calError != null) ErrorView(error: _calError!, onRetry: _loadMonth),
  ];

  List<Widget> _list(BuildContext context, double width) {
    final t = EventsMessages.of(context);
    final tg = GroupsMessages.of(context);
    final a = AppEventsMessages.of(context);
    final scope = _effectiveScope;
    return [
      if (_signedIn) ...[
        _scopes(context),
        const SizedBox(height: 8),
        if (_placeRead && _scope == EventsScope.near)
          if (_place.hasOrigin)
            Text(
              a.nearCaption(
                kNearKm.round(),
                locationLabel(context, _place.area!),
              ),
              style: Theme.of(context).textTheme.bodySmall,
            )
          else
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(a.nearAreaPrompt),
                TextButton(
                  onPressed: _pickArea,
                  child: Text(CGroupMessages.of(context).nearAreaPick),
                ),
              ],
            ),
        const SizedBox(height: 12),
      ],
      Semantics(
        label: tg.showWhichEvents,
        child: SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: Text(t.upcoming)),
            ButtonSegment(value: true, label: Text(t.past)),
          ],
          selected: {_past},
          onSelectionChanged: (s) {
            setState(() => _past = s.first);
            _loadList();
          },
        ),
      ),
      const SizedBox(height: 16),
      if (_loading)
        const LoadingView()
      else if (_error != null)
        ErrorView(error: _error!, onRetry: _loadList)
      else if (_events.isEmpty && scope != EventsScope.all)
        EmptyView(
          icon: Icons.calendar_today_outlined,
          text: switch (scope) {
            EventsScope.near => a.noneNear(kNearKm.round()),
            EventsScope.mine => a.noneMine,
            _ => a.noneAttending,
          },
          action: TextButton(
            onPressed: () => _setScope(EventsScope.all),
            child: Text(a.seeAll),
          ),
        )
      else if (_events.isEmpty)
        EmptyView(
          icon: Icons.calendar_today_outlined,
          text:
              '${_past ? t.noPastHeading : t.noUpcomingHeading}\n'
              '${_past ? t.noPast : t.noUpcoming}',
        )
      else ...[
        _grid(width),
        if (_hasMore)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(
              child: TextButton(
                onPressed: _loadingMore ? null : () => _loadList(more: true),
                child: Text(_loadingMore ? t.loading : t.showMoreEvents),
              ),
            ),
          ),
      ],
    ];
  }

  /// Two columns once there is room for them, as the web's grid.
  Widget _grid(double width) {
    // Studio skins: one column of panels, as the prototype's event list.
    final columns = width >= 640 && context.skin.isClassic ? 2 : 1;
    final rows = <Widget>[];
    for (var i = 0; i < _events.length; i += columns) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) const SizedBox(width: 12),
                Expanded(
                  child: i + c < _events.length
                      ? EventCard(
                          event: _events[i + c],
                          distance: _distance(_events[i + c]),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  /// Nær dig · Mine grupper · Jeg deltager · Hele landet.
  Widget _scopes(BuildContext context) {
    final a = AppEventsMessages.of(context);
    final labels = {
      EventsScope.near: a.scopeNear,
      EventsScope.mine: a.scopeMine,
      EventsScope.attending: a.scopeAttending,
      EventsScope.all: a.scopeAll,
    };
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final MapEntry(key: s, value: label) in labels.entries)
          ChoiceChip(
            label: Text(label),
            selected: _scope == s,
            onSelected: (_) => _setScope(s),
          ),
      ],
    );
  }
}

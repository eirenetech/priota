import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/features/events/widgets/calendar_view.dart';
import 'package:priota/features/events/widgets/event_card.dart';
import 'package:priota/l10n/theta/events.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/ui/states.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/theme/skin_widgets.dart';

enum _Mode { list, calendar }

/// `/begivenheder`: every event the viewer may see, as a list (upcoming or
/// past, cursor-paged) or a month calendar (the whole month, all pages).
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  _Mode _mode = _Mode.list;
  bool _past = false;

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

  Future<void> _loadList({bool more = false}) async {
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
      final page = await _api.events(
        past: _past,
        cursor: more ? _cursor : null,
      );
      if (!mounted || gen != _generation) return;
      setState(() {
        if (!more) _events.clear();
        _events.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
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

  Future<void> _refresh() => _mode == _Mode.list ? _loadList() : _loadMonth();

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
    return [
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
                      ? EventCard(event: _events[i + c])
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
}

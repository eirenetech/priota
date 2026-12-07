import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:priota/features/events/event_format.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/features/events/widgets/event_bits.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_calendar.dart';

/// A month of events (`CalendarView`): a grid Monday first, the events'
/// titles in their days (dots on a phone), and the chosen day's list below.
class CalendarView extends StatefulWidget {
  const CalendarView({
    super.key,
    required this.events,
    required this.year,
    required this.month,
    required this.onMonthChange,
    this.isLoading = false,
  });

  final List<ThetaEvent> events;
  final int year;
  final int month;
  final void Function(int year, int month) onMonthChange;
  final bool isLoading;

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  int? _selected;

  /// The weekday headers: the module's list once it is ported, else intl's.
  List<String> _dayNames(BuildContext context, {required bool short}) {
    final t = CCalendarMessages.of(context);
    final Object names = short ? t.dayNamesShort() : t.dayNames();
    if (names is List && names.length == 7) {
      return [for (final n in names) '$n'];
    }
    final f = DateFormat.E(appLocaleOf(context).intlTag);
    // 2024-01-01 was a Monday.
    return [for (var i = 0; i < 7; i++) f.format(DateTime(2024, 1, 1 + i))];
  }

  void _shift(int delta) {
    var y = widget.year;
    var m = widget.month + delta;
    if (m < 1) {
      m = 12;
      y--;
    } else if (m > 12) {
      m = 1;
      y++;
    }
    setState(() => _selected = null);
    widget.onMonthChange(y, m);
  }

  @override
  Widget build(BuildContext context) {
    final t = CCalendarMessages.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = DateTime.now();
    final isCurrentMonth =
        today.year == widget.year && today.month == widget.month;

    final byDay = <int, List<ThetaEvent>>{};
    for (final e in widget.events) {
      final d = e.startsAt;
      if (d.year == widget.year && d.month == widget.month) {
        (byDay[d.day] ??= []).add(e);
      }
    }
    final daysInMonth = DateTime(widget.year, widget.month + 1, 0).day;
    final firstDay = DateTime(widget.year, widget.month, 1).weekday - 1;
    final selectedEvents = _selected == null
        ? const <ThetaEvent>[]
        : (byDay[_selected] ?? const <ThetaEvent>[]);
    final monthName = eventMonthName(context, widget.month);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 560;
        final names = _dayNames(context, short: !wide);
        final cellHeight = wide ? 92.0 : 56.0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: t.previousMonth,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _shift(-1),
                ),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      Text(
                        '${_capitalised(monthName)} ${widget.year}',
                        style: theme.textTheme.titleMedium,
                      ),
                      if (!isCurrentMonth)
                        TextButton(
                          onPressed: () {
                            widget.onMonthChange(today.year, today.month);
                            setState(() => _selected = today.day);
                          },
                          child: Text(t.today),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: t.nextMonth,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _shift(1),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: scheme.outlineVariant),
                borderRadius: BorderRadius.circular(8),
              ),
              clipBehavior: Clip.antiAlias,
              child: Table(
                border: TableBorder.symmetric(
                  inside: BorderSide(color: scheme.outlineVariant),
                ),
                children: [
                  TableRow(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                    ),
                    children: [
                      for (final n in names)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            n,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall,
                          ),
                        ),
                    ],
                  ),
                  for (var week = 0; week * 7 < firstDay + daysInMonth; week++)
                    TableRow(
                      children: [
                        for (var col = 0; col < 7; col++)
                          _cell(
                            context,
                            day: week * 7 + col - firstDay + 1,
                            daysInMonth: daysInMonth,
                            byDay: byDay,
                            isCurrentMonth: isCurrentMonth,
                            today: today,
                            height: cellHeight,
                            wide: wide,
                          ),
                      ],
                    ),
                ],
              ),
            ),
            if (widget.isLoading)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: Semantics(
                    label: t.loadingEvents,
                    child: const CircularProgressIndicator(),
                  ),
                ),
              ),
            if (_selected != null) ...[
              const SizedBox(height: 16),
              Text(
                t.dayAndMonth(_selected, monthName),
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              if (selectedEvents.isEmpty)
                Text(t.noEventsThisDay, style: theme.textTheme.bodyMedium)
              else
                for (final e in selectedEvents) _DayEventTile(event: e),
            ],
          ],
        );
      },
    );
  }

  Widget _cell(
    BuildContext context, {
    required int day,
    required int daysInMonth,
    required Map<int, List<ThetaEvent>> byDay,
    required bool isCurrentMonth,
    required DateTime today,
    required double height,
    required bool wide,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (day < 1 || day > daysInMonth) return SizedBox(height: height);
    final events = byDay[day] ?? const <ThetaEvent>[];
    final isToday = isCurrentMonth && today.day == day;
    final isSelected = _selected == day;
    final t = CCalendarMessages.of(context);
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: () => setState(() => _selected = isSelected ? null : day),
        child: Container(
          height: height,
          padding: const EdgeInsets.all(3),
          decoration: isSelected
              ? BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.5),
                  border: Border.all(color: scheme.primary, width: 2),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: isToday
                    ? BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      )
                    : null,
                child: Text(
                  '$day',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isToday ? scheme.onPrimary : null,
                  ),
                ),
              ),
              if (!wide && events.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Wrap(
                    spacing: 2,
                    children: [
                      for (final _ in events.take(4))
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              if (wide) ...[
                for (final e in events.take(3))
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      e.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                if (events.length > 3)
                  Text(
                    t.more(events.length - 3),
                    style: theme.textTheme.labelSmall,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _capitalised(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

class _DayEventTile extends StatelessWidget {
  const _DayEventTile({required this.event});

  final ThetaEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = CCalendarMessages.of(context);
    final e = event;
    final meta = [
      if (e.rsvpSummary.goingCount > 0)
        attendeeCountLabel(context, e.rsvpSummary.goingCount),
      if (e.groups.isNotEmpty) e.groups.map((g) => g.name).join(', '),
    ].join(' · ');
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => context.push(eventPath(e.id), extra: e),
        leading: SizedBox(
          width: 52,
          child: Center(
            child: Text(
              eventTime(context, e.startsAt),
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
        title: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (e.location != null && e.location!.isNotEmpty) Text(e.location!),
            if (meta.isNotEmpty) Text(meta),
          ],
        ),
        trailing: (e.isPubliclyVisible || e.inviteOnly)
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (e.isPubliclyVisible)
                    Semantics(label: t.public, child: const EventPublicBadge()),
                  if (e.inviteOnly) const EventInviteOnlyBadge(),
                ],
              )
            : null,
      ),
    );
  }
}

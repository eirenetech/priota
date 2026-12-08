import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/features/group_admin/models.dart';
import 'package:priota/l10n/theta/groups_admin.dart';
import 'package:priota/ui/states.dart';

/// `/grupper/:slug/admin/statistik` (upstream `StatsBody`): members and
/// activity, and per sub-group for a parent group. Administrators only.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) => AdminGroupPage(
    slug: slug,
    title: (c) => GroupsAdminMessages.of(c).stats,
    allowed: AdminGroupPage.administers,
    builder: (context, scope) => StatsBody(scope: scope),
  );
}

class StatsBody extends StatefulWidget {
  const StatsBody({super.key, required this.scope});
  final AdminGroupScope scope;

  @override
  State<StatsBody> createState() => _StatsBodyState();
}

class _StatsBodyState extends State<StatsBody> {
  GroupStats? _stats;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final s = await AppScope.api(context).groupStats(widget.scope.slug);
      if (mounted) setState(() => _stats = s);
    } on ApiException catch (e) {
      if (!mounted) return;
      // `notFound`: not this viewer's to see; back to the group, as upstream.
      if (e.code == 'notFound') {
        context.replace('/grupper/${Uri.encodeComponent(widget.scope.slug)}');
        return;
      }
      setState(() => _error = e);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GroupsAdminMessages.of(context);
    final s = _stats;
    if (s == null && _error == null) return const LoadingView();
    if (s == null) return ErrorView(error: _error!, onRetry: _load);
    final g = widget.scope.group;
    final scheme = Theme.of(context).colorScheme;
    return AdminListView(
      onRefresh: _load,
      children: [
        Text(
          s.isParent
              ? t.statsParentIntro(
                  g.name,
                  formatCount(context, s.groupCount),
                  subGroupWord(context, s.groupCount),
                )
              : t.statsIntro(g.name),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 560 ? 4 : 2;
            final w = (c.maxWidth - 12 * (cols - 1)) / cols;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (label, value) in [
                  (t.members, s.currentMembers),
                  (t.activeMembers, s.activeMembers),
                  (t.posts, s.postCount),
                  (t.comments, s.commentCount),
                ])
                  SizedBox(
                    width: w,
                    child: PanelCard(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formatCount(context, value),
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            Text(label),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        AdminCard(
          title: t.membersOverTime,
          children: [
            if (s.members.isEmpty)
              SizedBox(height: 120, child: Center(child: Text(t.noDataYet)))
            else
              LineChart(
                labels: [for (final p in s.members) p.date],
                series: [
                  (
                    t.members,
                    scheme.primary,
                    [for (final p in s.members) p.members],
                  ),
                ],
              ),
          ],
        ),
        AdminCard(
          title: t.activityLastYear,
          children: [
            LineChart(
              labels: [for (final p in s.activity) p.date],
              series: [
                (
                  t.posts,
                  Colors.green.shade600,
                  [for (final p in s.activity) p.posts],
                ),
                (
                  t.comments,
                  Colors.amber.shade700,
                  [for (final p in s.activity) p.comments],
                ),
              ],
            ),
          ],
        ),
        if (s.isParent && s.subGroups.isNotEmpty)
          AdminCard(
            title: t.subGroups,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(label: Text(t.group)),
                    DataColumn(label: Text(t.members), numeric: true),
                    DataColumn(label: Text(t.posts), numeric: true),
                  ],
                  rows: [
                    for (final r in s.subGroups)
                      DataRow(
                        cells: [
                          DataCell(
                            Text(r.group.name),
                            onTap: () => openGroup(context, r.group.slug),
                          ),
                          DataCell(Text(formatCount(context, r.members))),
                          DataCell(Text(formatCount(context, r.postCount))),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// A plain line chart: one or more series over the same months, with a
/// legend when there is more than one. Upstream draws these with recharts.
class LineChart extends StatelessWidget {
  const LineChart({super.key, required this.labels, required this.series});

  /// One per point: an ISO date; the month (`yyyy-mm`) is shown.
  final List<String> labels;
  final List<(String, Color, List<int>)> series;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxValue = series
        .expand((s) => s.$3)
        .fold<int>(0, (a, b) => math.max(a, b));
    final summary = [
      for (final s in series) '${s.$1}: ${s.$3.isEmpty ? 0 : s.$3.last}',
    ].join(', ');
    return Semantics(
      label: summary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 180,
            child: CustomPaint(
              painter: _ChartPainter(
                series: series,
                maxValue: maxValue,
                grid: theme.colorScheme.outlineVariant,
              ),
            ),
          ),
          if (labels.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_month(labels.first), style: theme.textTheme.bodySmall),
                  Text('0 – $maxValue', style: theme.textTheme.bodySmall),
                  Text(_month(labels.last), style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          if (series.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 16,
                children: [
                  for (final s in series)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 12, height: 3, color: s.$2),
                        const SizedBox(width: 6),
                        Text(s.$1, style: theme.textTheme.bodySmall),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static String _month(String date) =>
      date.length >= 7 ? date.substring(0, 7) : date;
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.series,
    required this.maxValue,
    required this.grid,
  });

  final List<(String, Color, List<int>)> series;
  final int maxValue;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final top = maxValue == 0 ? 1 : maxValue;
    for (final (_, color, values) in series) {
      if (values.isEmpty) continue;
      final paint = Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      final path = Path();
      for (var i = 0; i < values.length; i++) {
        final x = values.length == 1
            ? size.width / 2
            : size.width * i / (values.length - 1);
        final y = size.height - size.height * values[i] / top;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.series != series || old.maxValue != maxValue;
}

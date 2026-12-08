import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';
import 'package:priota/l10n/app/group_admin.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_time.dart';
import 'package:priota/l10n/theta/format.dart';
import 'package:priota/ui/states.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/theme/skin_widgets.dart';

/// Shows a message function's result, whatever it returns: a String now, a
/// [RichMsg] once the i18n agents port a message whose upstream returns JSX.
class MsgText extends StatelessWidget {
  const MsgText(this.message, {super.key, this.style, this.textAlign});

  final Object? message;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final m = message;
    if (m is RichMsg) {
      return RichMessageText(m, style: style, textAlign: textAlign);
    }
    return Text(m?.toString() ?? '', style: style, textAlign: textAlign);
  }
}

/// A message's text where only a string fits (a toast, a tooltip).
String msgPlain(Object? message) =>
    message is RichMsg ? message.plain : (message?.toString() ?? '');

/// Theta's `TimeAgo`: "nu", "5m", "3t", "2d", "1u", then the date.
String timeAgo(BuildContext context, DateTime? date) {
  if (date == null) return '';
  final t = CTimeMessages.of(context);
  final diff = DateTime.now().difference(date).inSeconds;
  if (diff < 60) return t.now;
  if (diff < 3600) return t.minutes(diff ~/ 60);
  if (diff < 86400) return t.hours(diff ~/ 3600);
  if (diff < 604800) return t.days(diff ~/ 86400);
  if (diff < 2 * 604800) return t.weeks(1);
  return shortDate(context, date);
}

/// `toLocaleDateString` in the UI language.
String shortDate(BuildContext context, DateTime date) =>
    DateFormat.yMd(appLocaleOf(context).intlTag).format(date);

/// `formatCount`: a number in the UI language's digits.
String formatCount(BuildContext context, num n) =>
    NumberFormat.decimalPattern(appLocaleOf(context).intlTag).format(n);

/// `memberCountLabel`: "12 medlemmer".
String memberCountLabel(BuildContext context, int n) {
  final f = FormatMessages.of(context);
  return f.count(formatCount(context, n), f.member(n));
}

/// `subGroupWord`: "undergruppe" / "undergrupper".
String subGroupWord(BuildContext context, int n) =>
    FormatMessages.of(context).subGroup(n);

/// A JSX `<TimeAgo/>` passed to a message function.
RichSpan timeAgoSpan(BuildContext context, DateTime? date) =>
    RichSpan.text(timeAgo(context, date));

/// What an admin page needs from the group document and how to change it.
class AdminGroupScope {
  AdminGroupScope({
    required this.group,
    required this.me,
    required this.replace,
    required this.reload,
  });

  final Group group;
  final Me? me;

  /// Shows [Group] (a PATCH's answer) without reloading.
  final void Function(Group) replace;
  final Future<void> Function() reload;

  String get slug => group.slug;
}

/// THE FRAME OF EVERY ADMINISTRATION PAGE. Loads the group by the slug in
/// the URL, so the page works from a link alone; checks the capability the
/// page demands (upstream's `can.moderate` / `can.administer`, the predicate
/// the route enforces); and says so plainly, with a way back to the group,
/// when the viewer may not be here.
class AdminGroupPage extends StatefulWidget {
  const AdminGroupPage({
    super.key,
    required this.slug,
    required this.title,
    required this.allowed,
    required this.builder,
    this.actions,
  });

  final String slug;

  /// The page's own title (upstream's `AdminPage` title).
  final String Function(BuildContext context) title;

  /// Whether this viewer may open the page.
  final bool Function(Group group, Me? me) allowed;
  final Widget Function(BuildContext context, AdminGroupScope scope) builder;
  final List<Widget> Function(BuildContext context, AdminGroupScope scope)?
  actions;

  static bool moderates(Group g, Me? me) => g.can['moderate'] ?? false;
  static bool administers(Group g, Me? me) => g.can['administer'] ?? false;

  @override
  State<AdminGroupPage> createState() => AdminGroupPageState();
}

class AdminGroupPageState extends State<AdminGroupPage> {
  Group? _group;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final g = await AppScope.api(context).adminGroup(widget.slug);
      if (!mounted) return;
      setState(() {
        _group = g;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _replace(Group g) {
    if (mounted) setState(() => _group = g);
  }

  @override
  Widget build(BuildContext context) {
    final group = _group;
    final me = AppScope.of(context).me;
    final title = widget.title(context);
    final scope = group == null
        ? null
        : AdminGroupScope(
            group: group,
            me: me,
            replace: _replace,
            reload: _load,
          );
    final allowed = group != null && widget.allowed(group, me);

    Widget body;
    if (group == null && _loading) {
      body = const LoadingView();
    } else if (group == null) {
      body = ErrorView(error: _error ?? 'error', onRetry: _load);
    } else if (!allowed) {
      final t = GroupAdminAppMessages.of(context);
      body = EmptyView(
        icon: Icons.lock_outline,
        text: t.noAccess,
        action: FilledButton(
          onPressed: () =>
              context.replace('/grupper/${Uri.encodeComponent(widget.slug)}'),
          child: Text(t.goToGroup),
        ),
      );
    } else {
      body = widget.builder(context, scope!);
    }

    // Studio skins: the title and the group as the page heading (see
    // [AdminHeading]) once the page itself shows; the app bar keeps them
    // while it loads or refuses.
    final headed = isStudio(context) && allowed;
    return Scaffold(
      appBar: AppBar(
        title: headed
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title),
                  if (group != null)
                    Text(
                      group.name,
                      style: Theme.of(context).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
        actions: [
          if (allowed && widget.actions != null)
            ...widget.actions!(context, scope!),
        ],
      ),
      body: _AdminTitle(title: title, group: group?.name, child: body),
    );
  }
}

class _AdminTitle extends InheritedWidget {
  const _AdminTitle({required this.title, this.group, required super.child});

  final String title;
  final String? group;

  @override
  bool updateShouldNotify(_AdminTitle old) =>
      title != old.title || group != old.group;
}

/// The admin page's title over the group's name, as the big heading of the
/// studio skins (nothing in Klassisk, whose app bar shows them).
class AdminHeading extends StatelessWidget {
  const AdminHeading({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.dependOnInheritedWidgetOfExactType<_AdminTitle>();
    if (t == null) return const SizedBox.shrink();
    return SkinPageHeading(t.title, subtitle: t.group);
  }
}

/// A scrolling column at reading width, the shape of most admin pages.
class AdminListView extends StatelessWidget {
  const AdminListView({super.key, required this.children, this.onRefresh});

  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final list = ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: listPadding(context, c.maxWidth),
          children: [const AdminHeading(), ...children],
        );
        return onRefresh == null
            ? list
            : RefreshIndicator(onRefresh: onRefresh!, child: list);
      },
    );
  }
}

/// A card with an optional heading: the admin pages' `Card`.
class AdminCard extends StatelessWidget {
  const AdminCard({
    super.key,
    this.title,
    this.subtitle,
    required this.children,
  });

  final String? title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PanelCard(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) Text(title!, style: theme.textTheme.titleMedium),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (title != null || subtitle != null) const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// A label, a line of help and a switch: the settings row.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.label,
    this.help,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String? help;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: help == null ? null : Text(help!),
      value: value,
      onChanged: onChanged,
    );
  }
}

/// A line in the error colour (upstream's `role="alert"` paragraphs).
class AlertText extends StatelessWidget {
  const AlertText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Text(
      text,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}

/// A small coloured label (upstream's `Badge`).
class AdminBadge extends StatelessWidget {
  const AdminBadge(this.label, {super.key, this.tone = BadgeTone.neutral});

  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final (bg, fg) = switch (tone) {
      BadgeTone.neutral => (s.surfaceContainerHighest, s.onSurfaceVariant),
      BadgeTone.primary => (s.primaryContainer, s.onPrimaryContainer),
      BadgeTone.success => (s.tertiaryContainer, s.onTertiaryContainer),
      BadgeTone.warning => (s.secondaryContainer, s.onSecondaryContainer),
      BadgeTone.destructive => (s.errorContainer, s.onErrorContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label, style: TextStyle(color: fg, fontSize: 12)),
    );
  }
}

enum BadgeTone { neutral, primary, success, warning, destructive }

/// A row of choices where one is picked (upstream's `Segmented`, and the
/// tab rows over the queues).
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> options;
  final T value;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (v, label) in options)
          ChoiceChip(
            label: Text(label),
            selected: v == value,
            onSelected: onChanged == null ? null : (_) => onChanged!(v),
          ),
      ],
    );
  }
}

/// A "Vis flere" button under a list that pages by hand.
class ShowMoreButton extends StatelessWidget {
  const ShowMoreButton({
    super.key,
    required this.label,
    required this.loadingLabel,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final String loadingLabel;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Center(
    child: TextButton(
      onPressed: loading ? null : onPressed,
      child: Text(loading ? loadingLabel : label),
    ),
  );
}

/// A cursor-paged list kept in a page's own state, for lists that sit inside
/// a page (upstream's `useInfiniteQuery` + "Vis flere").
class PagedItems<T> {
  PagedItems(this._load);

  final Future<Paged<T>> Function(String? cursor) _load;
  final items = <T>[];
  String? _cursor;
  bool hasMore = false;
  bool loading = false;
  bool loaded = false;
  Object? error;

  Future<void> refresh() async {
    _cursor = null;
    await _fetch(replace: true);
  }

  Future<void> more() => _fetch(replace: false);

  Future<void> _fetch({required bool replace}) async {
    loading = true;
    error = null;
    try {
      final page = await _load(replace ? null : _cursor);
      if (replace) items.clear();
      items.addAll(page.items);
      _cursor = page.nextCursor;
      hasMore = page.hasMore && _cursor != null;
      loaded = true;
    } catch (e) {
      error = e;
    } finally {
      loading = false;
    }
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/l10n/app/modules.dart';
import 'package:priota/l10n/app/updates.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/l10n/theta/c_settings_sidebar.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/theme/skin_widgets.dart';

/// One page in the settings menu (upstream `SettingsSidebar`'s `NAV_ITEMS`).
enum SettingsSection {
  account('/indstillinger/konto', Icons.person_outline),
  notifications('/indstillinger/notifikationer', Icons.notifications_none),
  appearance('/indstillinger/udseende', Icons.light_mode_outlined),
  privacy('/indstillinger/privatliv', Icons.lock_outline),
  verification('/indstillinger/verificering', Icons.verified_user_outlined),
  connectedApps('/indstillinger/forbundne-apps', Icons.link),
  experimental('/indstillinger/eksperimentelt', Icons.science_outlined),

  /// Priota's optional modules (read-aloud, later dictation).
  modules('/indstillinger/moduler', Icons.extension_outlined),

  /// Priota's own update check.
  updates('/indstillinger/opdateringer', Icons.system_update_outlined);

  const SettingsSection(this.path, this.icon);

  final String path;
  final IconData icon;

  String label(CSettingsSidebarMessages m) => switch (this) {
    account => m.account,
    notifications => m.notifications,
    appearance => m.appearance,
    privacy => m.privacy,
    verification => m.verification,
    connectedApps => m.connectedApps,
    experimental => m.experimental,
    modules => ModulesMessages.forLocale(activeLocale).title,
    updates => UpdatesMessages.forLocale(activeLocale).title,
  };
}

final _connectedAppsProbe = Expando<Future<bool>>();

/// Whether this instance has connected apps: with the feature off
/// `GET /me/connected-apps` is a 404 and the menu leaves the page out
/// (upstream `useNavItems`). Asked once per client.
Future<bool> hasConnectedApps(ApiClient api) => _connectedAppsProbe[api] ??= api
    .get('/me/connected-apps')
    .then((_) => true, onError: (_) => false);

/// The menu's pages for this person: "Eksperimentelt" only with a granted
/// experiment (`me.experiments`), "Forbundne apps" only where they exist.
List<SettingsSection> visibleSections(AuthController auth, bool connectedApps) {
  final experiments = auth.me?.raw['experiments'];
  final hasExperiments = experiments is List && experiments.isNotEmpty;
  return [
    for (final s in SettingsSection.values)
      if ((s != SettingsSection.experimental || hasExperiments) &&
          (s != SettingsSection.connectedApps || connectedApps))
        s,
  ];
}

/// From this width the settings menu stays beside the page.
const double kSettingsMenuBreakpoint = 840;

/// A settings page: its app bar title is the menu's name for it, and on a
/// wide window the settings menu stays on the left (upstream `SettingsFrame`).
class SettingsScaffold extends StatelessWidget {
  const SettingsScaffold({
    super.key,
    required this.section,
    required this.body,
    this.actions,
  });

  final SettingsSection section;
  final Widget body;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final m = CSettingsSidebarMessages.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= kSettingsMenuBreakpoint;
        if (isStudio(context)) {
          // Studio skins: the page's own heading over its panels (in
          // [SettingsList]), the menu as a panel beside it on a wide window.
          final page = _SettingsTitle(title: section.label(m), child: body);
          return Scaffold(
            appBar: AppBar(actions: actions),
            body: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 14, 0, 16),
                        child: SizedBox(
                          width: 240,
                          child: SettingsMenu(current: section, replace: true),
                        ),
                      ),
                      Expanded(child: page),
                    ],
                  )
                : page,
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(
              wide ? '${m.settings} · ${section.label(m)}' : section.label(m),
            ),
            actions: actions,
          ),
          body: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 240,
                      child: SettingsMenu(current: section, replace: true),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: body),
                  ],
                )
              : body,
        );
      },
    );
  }
}

/// The list of settings pages. [replace] swaps the page in place (the menu
/// beside a page); otherwise a page is pushed (the menu on its own).
class SettingsMenu extends StatefulWidget {
  const SettingsMenu({super.key, this.current, this.replace = false});

  final SettingsSection? current;
  final bool replace;

  @override
  State<SettingsMenu> createState() => _SettingsMenuState();
}

class _SettingsMenuState extends State<SettingsMenu> {
  bool _connectedApps = false;

  @override
  void initState() {
    super.initState();
    hasConnectedApps(AppScope.api(context)).then((v) {
      if (mounted && v != _connectedApps) setState(() => _connectedApps = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = CSettingsSidebarMessages.of(context);
    final auth = AppScope.of(context);
    final tiles = [
      for (final s in visibleSections(auth, _connectedApps))
        ListTile(
          leading: Icon(s.icon),
          title: Text(s.label(m)),
          selected: s == widget.current,
          trailing: widget.replace ? null : const Icon(Icons.chevron_right),
          onTap: () {
            if (s == widget.current) return;
            if (widget.replace) {
              context.pushReplacement(s.path);
            } else {
              context.push(s.path);
            }
          },
        ),
    ];
    if (!isStudio(context)) return ListView(children: tiles);
    if (widget.replace) {
      // Beside a page: a panel as tall as its rows.
      return SkinPanel(
        fold: false,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: tiles,
        ),
      );
    }
    // On its own (`/indstillinger` on a narrow window): the heading over
    // the menu's panel.
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        padding: pagePadding(context, constraints.maxWidth),
        children: [
          SkinPageHeading(m.settings),
          SkinPanel(
            fold: false,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(children: tiles),
          ),
        ],
      ),
    );
  }
}

/// The name of the settings page around a [SettingsList], for its heading
/// in the studio skins.
class _SettingsTitle extends InheritedWidget {
  const _SettingsTitle({required this.title, required super.child});

  final String title;

  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SettingsTitle>()?.title;

  @override
  bool updateShouldNotify(_SettingsTitle old) => title != old.title;
}

/// A settings page's scrolling column of cards.
class SettingsList extends StatelessWidget {
  const SettingsList({super.key, required this.children, this.onRefresh});

  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final studio = isStudio(context);
        final title = studio ? _SettingsTitle.of(context) : null;
        final pad = studio
            ? pagePadding(context, constraints.maxWidth)
            : readablePadding(
                constraints.maxWidth,
                vertical: 16,
              ).add(const EdgeInsets.symmetric(horizontal: 16));
        final list = ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: pad,
          children: [
            if (title != null) SkinPageHeading(title),
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 16),
              children[i],
            ],
          ],
        );
        return onRefresh == null
            ? list
            : RefreshIndicator(onRefresh: onRefresh!, child: list);
      },
    );
  }
}

/// A card with an optional heading and intro (upstream's `CARD` + `HEADING`).
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    this.heading,
    this.intro,
    this.destructive = false,
    required this.children,
  });

  final String? heading;
  final String? intro;
  final bool destructive;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // A Material card in Klassisk, glass or paper in the studio skins.
    return SkinPanel(
      classic: ClassicPanel.card,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (heading != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(
                header: true,
                child: Text(
                  heading!,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: destructive
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          if (intro != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                intro!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// A red line under a control whose save failed (`role="alert"` upstream).
class SettingsAlert extends StatelessWidget {
  const SettingsAlert(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    ),
  );
}

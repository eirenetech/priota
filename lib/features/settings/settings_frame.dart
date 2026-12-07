import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/l10n/theta/c_settings_sidebar.dart';

/// One page in the settings menu (upstream `SettingsSidebar`'s `NAV_ITEMS`).
enum SettingsSection {
  account('/indstillinger/konto', Icons.person_outline),
  notifications('/indstillinger/notifikationer', Icons.notifications_none),
  appearance('/indstillinger/udseende', Icons.light_mode_outlined),
  privacy('/indstillinger/privatliv', Icons.lock_outline),
  verification('/indstillinger/verificering', Icons.verified_user_outlined),
  connectedApps('/indstillinger/forbundne-apps', Icons.link),
  experimental('/indstillinger/eksperimentelt', Icons.science_outlined);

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
    return ListView(
      children: [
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
      ],
    );
  }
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
        final pad = readablePadding(constraints.maxWidth, vertical: 16);
        final list = ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: pad.add(const EdgeInsets.symmetric(horizontal: 16)),
          children: [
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
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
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

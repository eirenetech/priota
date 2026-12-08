import 'package:material_ui/material_ui.dart';

import 'package:priota/core/util/desktop.dart';
import 'package:priota/l10n/app/modules.dart';
import 'package:priota/modules/module.dart';
import 'package:priota/modules/registry.dart';
import 'package:priota/theme/skin_widgets.dart';

/// `/indstillinger/moduler`: each module with its description, whether it
/// works here, an experimental badge and its switch.
///
/// A page of its own (app bar and list). [ModulesList] is the list alone,
/// for a settings frame that brings its own app bar and menu.
class ModulesScreen extends StatelessWidget {
  const ModulesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(ModulesMessages.of(context).title)),
    body: const ModulesList(),
  );
}

/// The modules page's scrolling column: heading (studio skins), intro, and
/// a panel per module.
class ModulesList extends StatefulWidget {
  const ModulesList({super.key});

  @override
  State<ModulesList> createState() => _ModulesListState();
}

class _ModulesListState extends State<ModulesList> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Normally loaded at start; harmless when it was.
    ModuleScope.maybeOf(context)?.load();
  }

  @override
  Widget build(BuildContext context) {
    final m = ModulesMessages.of(context);
    final registry = ModuleScope.maybeOf(context);
    final modules = registry?.modules ?? const <PriotaModule>[];
    final skin = context.skin;
    final muted = skin.isClassic
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : context.skinPalette.muted;
    return LayoutBuilder(
      builder: (context, constraints) {
        final pad = readablePadding(constraints.maxWidth, vertical: 16);
        return ListView(
          padding: pad.add(const EdgeInsets.symmetric(horizontal: 16)),
          children: [
            SkinPageHeading(m.title, subtitle: m.intro),
            if (skin.isClassic)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(m.intro, style: TextStyle(color: muted)),
              ),
            if (modules.isEmpty) Text(m.none),
            for (final module in modules)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _ModulePanel(registry: registry!, module: module),
              ),
          ],
        );
      },
    );
  }
}

class _ModulePanel extends StatelessWidget {
  const _ModulePanel({required this.registry, required this.module});

  final ModuleRegistry registry;
  final PriotaModule module;

  @override
  Widget build(BuildContext context) {
    final m = ModulesMessages.of(context);
    final theme = Theme.of(context);
    final skin = context.skin;
    final muted = skin.isClassic
        ? theme.colorScheme.onSurfaceVariant
        : context.skinPalette.muted;
    final name = module.name(context);
    final loaded = registry.loaded;
    final available = registry.isAvailable(module);
    final enabled = registry.isEnabled(module);
    final platform = registry.platform;
    final desktop = switch (platform) {
      TargetPlatform.linux ||
      TargetPlatform.macOS ||
      TargetPlatform.windows => true,
      _ => false,
    };
    final note = loaded
        ? module.availabilityNote(
            context,
            platform: platform,
            available: available,
          )
        : null;
    final tile = enabled && available ? module.settingsTile(context) : null;

    final status = !loaded
        ? m.checking
        : available
        ? (desktop ? m.worksOnComputer : m.worksOnDevice)
        : m.notOnDevice;
    final statusColor = !loaded
        ? muted
        : available
        ? (skin.isClassic ? theme.colorScheme.primary : context.skinPalette.ink)
        : theme.colorScheme.error;

    return SkinPanel(
      classic: ClassicPanel.card,
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2, right: 14),
                child: Icon(module.icon),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(name, style: theme.textTheme.titleMedium),
                        ),
                        if (module.experimental)
                          _ExperimentalBadge(m.experimental),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      module.description(context),
                      style: TextStyle(color: muted),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          !loaded
                              ? Icons.hourglass_empty
                              : available
                              ? Icons.check_circle_outline
                              : Icons.block,
                          size: 16,
                          color: statusColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            status,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (note != null) ...[
                      const SizedBox(height: 4),
                      Text(note, style: TextStyle(color: muted)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                label: m.switchLabel(name),
                child: Switch(
                  value: enabled && available,
                  onChanged: available
                      ? (on) => registry.setEnabled(module, on)
                      : null,
                ),
              ),
            ],
          ),
          if (tile != null) ...[
            const SizedBox(height: 12),
            Padding(padding: const EdgeInsets.only(left: 38), child: tile),
          ],
        ],
      ),
    );
  }
}

class _ExperimentalBadge extends StatelessWidget {
  const _ExperimentalBadge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final scheme = Theme.of(context).colorScheme;
    final p = context.skinPalette;
    final bg = skin.isClassic ? scheme.tertiaryContainer : p.tint;
    final fg = skin.isClassic ? scheme.onTertiaryContainer : p.ink;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(skin.isPaper ? 3 : 8),
        border: skin.isClassic ? null : Border.all(color: p.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.science_outlined, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// The skin catalog (Design/lib/appearance.dart, `_SkinCatalog`): the
// catalog's skins as cards; a card opens a live preview where the skin is
// installed ("Hent"), and once installed ("Hentet") used or removed.

import 'package:material_ui/material_ui.dart';

import 'package:priota/features/settings/skin_picker.dart';
import 'package:priota/l10n/app/skins.dart';
import 'package:priota/l10n/app/studio.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/settings.dart';
import 'package:priota/theme/skin_catalog.dart';
import 'package:priota/theme/skin_controller.dart';
import 'package:priota/theme/skin_theme.dart';
import 'package:priota/theme/skin_widgets.dart';

/// Opens the catalog over the page.
Future<void> showSkinCatalog(BuildContext context) => showDialog<void>(
  context: context,
  builder: (_) => SkinCatalogDialog(controller: SkinScope.read(context)),
);

class SkinCatalogDialog extends StatefulWidget {
  const SkinCatalogDialog({super.key, required this.controller});

  final SkinController controller;

  @override
  State<SkinCatalogDialog> createState() => _SkinCatalogDialogState();
}

class _SkinCatalogDialogState extends State<SkinCatalogDialog> {
  late Future<List<CatalogSkin>> _catalog = widget.controller.fetchCatalog();
  CatalogSkin? _preview;
  bool _installing = false;
  bool _failed = false;

  SkinController get _skins => widget.controller;

  Future<void> _install(CatalogSkin entry) async {
    setState(() {
      _failed = false;
      _installing = true;
    });
    var failed = false;
    try {
      await _skins.install(entry);
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _failed = failed;
      _installing = false;
    });
  }

  Skin? _installed(CatalogSkin entry) =>
      _skins.available.where((s) => s.id == entry.id).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final m = SkinsAppMessages.of(context);
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: narrow ? 12 : 40,
        vertical: 24,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Padding(
          padding: EdgeInsets.fromLTRB(narrow ? 16 : 22, 14, 10, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        m.catalogTitle,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: CommonMessages.of(context).close,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(right: narrow ? 6 : 12, top: 6),
                  child: ListenableBuilder(
                    listenable: _skins,
                    builder: (context, _) => _preview == null
                        ? _list(context)
                        : _previewPage(context, _preview!),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list(BuildContext context) {
    final m = SkinsAppMessages.of(context);
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return FutureBuilder<List<CatalogSkin>>(
      future: _catalog,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(28),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(liveRegion: true, child: Text(m.catalogFailed)),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () =>
                    setState(() => _catalog = _skins.fetchCatalog()),
                icon: const Icon(Icons.refresh),
                label: Text(CommonMessages.of(context).tryAgain),
              ),
            ],
          );
        }
        final entries = snapshot.requireData;
        if (entries.isEmpty) {
          return Text(StudioAppMessages.of(context).catalogEmpty);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(m.catalogIntro, style: muted),
            const SizedBox(height: 12),
            SkinCardGrid(
              children: [
                for (final entry in entries)
                  SkinCard(
                    entry.skin,
                    action: _skins.isInstalled(entry) ? m.installed : m.preview,
                    onTap: () => setState(() {
                      _failed = false;
                      _preview = entry;
                    }),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _previewPage(BuildContext context, CatalogSkin entry) {
    final m = SkinsAppMessages.of(context);
    final s = StudioAppMessages.of(context);
    final theme = Theme.of(context);
    final installed = _skins.isInstalled(entry) ? _installed(entry) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: _installing
                ? null
                : () => setState(() => _preview = null),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text(s.backToCatalog),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          entry.name,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          entry.description,
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 14),
        SkinPreview(entry.skin),
        const SizedBox(height: 14),
        if (_failed) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              m.installFailed,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
          const SizedBox(height: 9),
        ],
        Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            if (installed != null) ...[
              Semantics(
                liveRegion: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 18,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(width: 6),
                    Text('${m.installed} · ${s.installedReady}'),
                  ],
                ),
              ),
              if (_skins.canRemove(installed))
                OutlinedButton(
                  onPressed: () => _skins.remove(installed),
                  child: Text(m.remove),
                ),
              FilledButton(
                onPressed: installed.id == context.skin.id
                    ? null
                    : () {
                        _skins.select(installed);
                        Navigator.pop(context);
                      },
                child: Text(
                  installed.id == context.skin.id ? m.selected : m.useSkin,
                ),
              ),
            ] else
              FilledButton.icon(
                onPressed: _installing ? null : () => _install(entry),
                icon: _installing
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.download_outlined, size: 20),
                label: Text(_installing ? s.installing : m.install),
              ),
          ],
        ),
      ],
    );
  }
}

/// A small live picture of Priota in [skin]: its desk, the brand, a panel
/// with sample text and the illustration, and a button (a picture: no taps,
/// hidden from screen readers).
class SkinPreview extends StatelessWidget {
  const SkinPreview(this.skin, {super.key});

  final Skin skin;

  @override
  Widget build(BuildContext context) {
    final t = SettingsMessages.of(context);
    final hero = skin.heroAsset;
    return Theme(
      data: skinTheme(
        skin,
        brightness: skin.fixedBrightness ?? Theme.of(context).brightness,
        highContrast: context.skinSolid,
      ),
      child: Builder(
        builder: (context) {
          final p = context.skinPalette;
          return ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: MediaQuery.withNoTextScaling(
                  child: DefaultTextStyle(
                    style: TextStyle(fontFamily: skin.font, color: p.ink),
                    child: SizedBox(
                      height: 224,
                      child: SkinDesk(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  const Expanded(
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: PriotaBrand(size: 34),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(Icons.notifications_none, color: p.ink),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Expanded(
                                child: SkinPanel(
                                  padding: const EdgeInsets.all(11),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              t.sampleName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: p.ink,
                                                fontSize: 17,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              t.sampleTime,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: p.muted,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (hero != null) ...[
                                        const SizedBox(width: 8),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            7,
                                          ),
                                          child: Image.asset(
                                            hero,
                                            width: 96,
                                            height: 68,
                                            fit: BoxFit.cover,
                                            alignment: Alignment.centerRight,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: FilledButton.icon(
                                  onPressed: () {},
                                  icon: const Icon(Icons.arrow_forward),
                                  label: Text(t.sampleLink),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

# Status: modules (area D)

Plan and design: `docs/plan/moduler.md`.

| What | Status |
|---|---|
| Module system: `PriotaModule`, slots, `ModuleRegistry`, `ModuleScope` | ✅ |
| `/indstillinger/moduler` (`ModulesScreen`, in panels in every skin) | ✅ (needs wiring below) |
| Read-aloud ("Læs op" / "Stop oplæsning") for posts and comments, Linux + macOS | ✅ experimental, off by default |
| Read-aloud on phones | ⏭️ not yet (the settings page says so) |
| Dictation | ⏭️ plan only (`docs/plan/moduler.md`); the `composerTools` slot is ready |

## Files

- `lib/modules/module.dart`: `PriotaModule`, `ModuleAction` (id, label, icon,
  `onSelected(BuildContext)`), `ComposerHost`, `TextEditingComposerHost`.
- `lib/modules/registry.dart`: `ModuleRegistry` (on/off in
  `shared_preferences` under `priota_module_<id>`; experimental default off;
  availability = platform in `platforms` + `checkAvailable()`), `ModuleScope`
  (+ `postActionsOf` / `commentActionsOf`, empty without a scope),
  `ModuleComposerTools` (icon buttons for a toolbar).
- `lib/modules/modules_screen.dart`: `ModulesScreen` (own `Scaffold` + app
  bar) and `ModulesList` (the list alone).
- `lib/modules/routes.dart`: `modulesRoutes`.
- `lib/modules/modules.dart`: barrel (module, registry, screen, routes).
- `lib/modules/read_aloud/`: `read_aloud_module.dart`, `speech.dart`
  (engine detection with `which`, commands, macOS voice choice, `Speaker`),
  `plain_text.dart` (`bodyBlocks` → text), `process_runner.dart`
  (injectable, fake in tests).
- `lib/l10n/app/modules.dart`: `ModulesMessages` (da/en; kl = da).
- Tests: `test/modules/` (registry, slots, composer host, read-aloud
  commands per platform/language with a fake runner, plain text, settings
  page in Klassisk/Futuristisk/Tegneserie at 400 and 1280 px).

## Wiring the coordinator must add

Nothing below is done: area D owns only new files.

### 1. App root (`lib/main.dart`)

```dart
import 'package:priota/modules/modules.dart';

// main():
final modules = ModuleRegistry.standard();
runApp(PriotaApp(auth: auth, locale: locale, skins: skins, modules: modules));
unawaited(modules.load()); // runs `which spd-say` etc.; never blocks start

// PriotaApp: a field `final ModuleRegistry? modules;`
// _PriotaAppState:
late final ModuleRegistry _modules = widget.modules ?? ModuleRegistry.standard();
// in initState (when widget.modules == null): _modules.load();
// dispose(): _modules.dispose();   // stops any read-aloud
// build(): wrap the SkinScope (anything above MaterialApp.router works):
child: ModuleScope(
  registry: _modules,
  child: SkinScope(...),
),
```

`ModuleRegistry.standard()` must not be built in widget tests that pump
`PriotaApp` without a fake, or call `load()` there: it runs `which`. If
`test/app_test.dart` pumps `PriotaApp`, pass
`modules: ModuleRegistry(const [])` (or skip `load()` in tests).

### 2. Router (`lib/app/router.dart`)

```dart
import 'package:priota/modules/routes.dart';
...
    ...settingsRoutes,
    ...modulesRoutes,   // /indstillinger/moduler
```

No route in `settingsRoutes` has a parameter segment under
`/indstillinger/`, so order does not matter; keep it next to settings. Add
the path to the route coverage test / `docs/plan/sideoversigt.md` if those
list every route.

### 3. Settings menu entry (`lib/features/settings/settings_frame.dart`)

Add a section (shown always; it is Priota's own page):

```dart
modules('/indstillinger/moduler', Icons.extension_outlined);
// label(): Theta has no text for it, so `label` needs the context or a
// special case: modules => ModulesMessages.forLocale(activeLocale).title
```

Then, to get the settings frame (menu beside the page on wide windows),
change `lib/modules/routes.dart` to build
`SettingsScaffold(section: SettingsSection.modules, body: const ModulesList())`
instead of `ModulesScreen()` (the area could not reference a section that
does not exist yet). If a settings index screen lists entries itself, add
"Moduler" there too.

### 4. Post "…" menu (`lib/features/posts/post_actions.dart`, `showPostActions`)

The sheet is typed `_Action`; module entries carry their own callback:

```dart
import 'package:priota/modules/modules.dart';

final moduleActions = ModuleScope.postActionsOf(context, post);
final choice = await showActionSheet<Object>(
  context,
  title: ...,
  actions: [
    ...actions,                       // List<SheetAction<_Action>> → SheetAction<Object>
    for (final a in moduleActions)
      SheetAction<Object>(value: a, label: a.label, icon: a.icon),
  ],
);
if (choice == null || !context.mounted) return null;
if (choice is ModuleAction) {
  await choice.onSelected(context);
  return null;
}
return _run(context, post, choice as _Action, ...);
```

(Declare `actions` as `<SheetAction<Object>>[...]` so the spread type-checks;
put the module entries before "Slet"/"Anmeld" if you prefer them higher.)

### 5. Comment "…" menu (`lib/features/posts/widgets/comment_item.dart`, `_menu`)

Same pattern with `ModuleScope.commentActionsOf(context, c)`; on a
`ModuleAction` choice call `await choice.onSelected(context)` and return.
Today the comment menu is only opened when the comment has some `can`
action; with modules the "…" button should also show when
`ModuleScope.commentActionsOf(context, c).isNotEmpty`.

### 6. Composer toolbar (`lib/features/posts/composer/formatting_bar.dart`)

Append to the `Wrap`'s children:

```dart
ModuleComposerTools(host: TextEditingComposerHost(controller)),
```

It renders nothing until a module (dictation) offers a tool.

## Notes

- Read-aloud reads the post title + body (`bodyBlocks`, else `bodyHtml`,
  else `excerpt`) or the comment body; Greenlandic UI reads Danish.
- Stop: the program is killed; for speech-dispatcher also `spd-say -C`
  (cancels all queued speech of speech-dispatcher, also a screen reader's).
- After "Læs op" a snack bar "Læser op …" with "Stop" shows for its usual
  time; "Stop oplæsning" stays in the "…" menus while speaking. Switching the
  module off, or disposing the registry, stops speaking.
- Availability is checked once at `load()`. Installing espeak-ng needs a
  restart of Priota to be noticed.
- `say -v Sara "Hej"` was tried on the development Mac and worked (exit 0).
  speech-dispatcher/espeak-ng are not on that Mac, so the Linux commands are
  verified by tests only; try `spd-say -w -l da "Hej"` on Linux.

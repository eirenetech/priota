# Skins: how screens use them

Priota has three skins of its own and catalog skins (docs/plan/temaer.md):

| Skin | `skin.material` | Looks like |
|---|---|---|
| Klassisk | `plain` | Priota as it always was: plain Material 3, light/dark from the account |
| Futuristisk (and Nordlys) | `glass` | dark violet desk with coloured lights, translucent glass panels with lit rims, Manrope |
| Tegneserie (and Blommeklip) | `paper` | warm squared desk, paper cut-outs with torn edges, folds, tape, Bricolage |

The design source is the user's prototype in `Design/` (read it, never edit
it): `Design/lib/*.dart`, screenshots in `Design/preview/*.png`. Look at the
screenshots of the area you work on before you start.

## Rules

1. **Klassisk keeps its look; features are in every skin.** Klassisk stays
   plain Material 3: every skin-specific look is behind `context.skin`
   (`isClassic`, `isGlass`, `isPaper`). What a reader can *do* is the same in
   all skins: if a studio skin gets a feature (a button, a shortcut, a
   column), give Klassisk the same feature in Material form. Today Klassisk
   has "Nyt opslag" in the feed's app bar, the calendar and groups to explore
   as cards from 1100 px, Begivenheder under the rail's tabs, ⌘K / Ctrl+K for
   search and Udseende in the account sheet. Its rail has no group
   shortcuts, and messages push over the inbox instead of two panes (planned).
   Run the existing tests before and after: they render Klassisk.
2. **Use the building blocks in `lib/theme/skin_widgets.dart`**, don't paint
   glass or paper yourself:
   - `SkinPanel(child:, padding:, classic: ClassicPanel.none|card)`: a raised
     card. In Klassisk it is just the child (`none`) or a Material `Card`
     (`card`), so wrapping something that had no card changes nothing there.
   - `SkinPageHeading('Dit feed', subtitle:, action:)`: the big title of the
     studio skins; renders nothing in Klassisk (which has its app bar title).
   - `SkinControlSurface`: a small surface for a control (search field).
   - `SkinHero(label:, title:, subtitle:, action:)`: a featured card with the
     skin's illustration.
   - `SkinDateChip(day:, month:)`, `PriotaBrand(subtitle:)`.
   - Colours: `context.skinPalette` (`canvas`, `rail`, `surface`, `ink`,
     `muted`, `line`, `soft`, `accent`, `action`, `onAccent`, `tint`,
     `lime`); in Klassisk prefer `Theme.of(context).colorScheme`.
3. **The theme does most of the work.** `lib/theme/skin_theme.dart` themes
   app bars (transparent), cards, inputs, buttons, chips, dialogs, sheets,
   menus, snack bars, navigation bar and rail for glass and paper. Pages paint
   the skin's desk themselves (through the page transition), so scaffolds are
   transparent: don't give a `Scaffold` a `backgroundColor` in a glass or
   paper skin.
4. **Lists become panels.** In glass and paper skins a list of posts,
   conversations, notifications or groups reads as separate panels with a gap
   (`SkinPanel` per item, no `Divider`), not one long list with dividers.
   Klassisk keeps its dividers.
5. **High contrast** (`context.skinSolid`) is handled inside the building
   blocks: they draw solid panels with strong borders. Don't add blur or
   texture of your own.
6. **Fonts:** the theme sets the skin's font family; pass `fontFamily:
   context.skin.font` only where you build a `TextStyle` from scratch.
7. **No new texts inline**: skin-only texts go in `lib/l10n/app/skins.dart`
   (owned by the coordinator; ask) or your area's own app module.

## Checks

`flutter analyze` (the whole project) and `flutter test`. Add widget tests
that pump your screens in `Skins.futuristic` and `Skins.cartoon` as well as
Klassisk (see `test/theme/skin_test.dart` for how to build the theme), and
check they render without exceptions or overflow at 400 and 1280 px.

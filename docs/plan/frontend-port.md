# Plan: Thetas frontend i vores eget design

**Mål:** Priota skal kunne alt, hvad Thetas web-frontend kan, på
iOS, Android, macOS og Linux, i vores eget design og på dansk, engelsk og
grønlandsk.

**Platforme:** Linux er udgivelsesmålet, og macOS bruges til test. Skærmene
designes derfor først til desktop: mus, tastatur og brede vinduer. Telefon
(iOS og Android) bygger stadig, men kommer i anden række. Golden-tests køres
i Linux-CI, så det, vi godkender, er det, Linux-brugerne ser.

**Rækkefølge:** Først kommer to fundamenter, som alle skærme bygger på:
**elementerne** (designsystemet) og **flersprog**. Derefter skærmene,
område for område. Tidsangivelserne er grove skøn for én udvikler.

## Hvad vi porter

Tal fra `osogdata/theta`, december 2026:

| | Omfang | Hvor |
|---|---|---|
| Sider | 102 | `next-app/app/**/page.tsx`, se [sideoversigt.md](sideoversigt.md) |
| Komponenter | 255, heraf 32 grundelementer | `next-app/components/`, `components/ui/` |
| Grundelementer i deres native app | ca. 45 | `mobile/src/ui/` |
| Designtokens | 154 CSS-variabler, heraf 75 farver | `next-app/app/globals.css` |
| UI-tekster | ca. 3.900 nøgler i 136 moduler | `next-app/lib/i18n/messages/` |
| … med parametre (flertal, navne, tal) | ca. 620 | funktioner i modulerne |
| … med links eller fed tekst i sætningen | 20 moduler | `.tsx`-modulerne |
| Grønlandsk, der ikke er gennemlæst endnu | ca. 1.100 nøgler | `klPending`; vises på dansk |

Det har vi allerede (v1): login, feed, opslag med kommentarer, grupper,
beskeder og notifikationer. Teksterne står direkte i koden (ca. 150–200),
og der er ingen fælles komponenter ud over `lib/widgets/`.

## Beslutninger før vi starter

1. **Licens (AGPL).** Thetas kode *og tekster* (inkl. de grønlandske
   oversættelser) er AGPL-3.0. Kopierer vi deres tekster eller porter deres
   UI-logik, bliver vores app et afledt værk. Så skal den også være AGPL, med
   kildekoden tilgængelig for brugerne og deres copyright-notits bevaret.
   Alternativet er at skrive alle tekster selv. Så mister vi dog de
   gennemlæste grønlandske oversættelser, og vi har ingen oversætter.
   **Anbefaling:** Gå AGPL, og genbrug teksterne.
2. **Hvor kommer "vores design" fra?** Figma-fil, brandfarver, skrifttype,
   ikonsæt? Fase 1 har brug for det fra dag ét. Findes det ikke, laver vi
   tokens og et forslag i komponentkataloget, som I godkender.
3. **Site-admin** (`/admin`, 6 sider) er kun for Thetas eget team.
   **Anbefaling:** Udelad den. Gruppeadministration (14 sider) er med.
4. **Navn og logo.** Navnet er besluttet: **Priota**. "Theta" og deres logo
   må ikke bruges som vores (se deres `TRADEMARKS.md`). Priota mangler
   stadig sit eget ikon, og det hører til designet i fase 1.

---

## Fase 1: Elementerne (designsystem) · ca. 3–4 uger

Alle skærme skal bygges af de samme elementer, så designet kan ændres ét sted.

### 1.1 Tokens

En `ThemeExtension` (`lib/ui/tokens.dart`) med *roller*, ikke rå farver.
Rollerne følger deres navne, så det er let at sammenligne med web:
`surface`, `border`, `primary`, `destructive`, `success`, `warning`,
`muted`, `highlight` og `control`, plus typografi, radier (`card`, `control`),
afstande og skygger.

Tokens skal dække alle visningstilstande, som Theta gemmer på kontoen og
synkroniserer via `GET/PATCH /me`:

| Indstilling på `/me` | Værdier | Vi skal |
|---|---|---|
| `theme` | light, dark, system | lyst og mørkt tema |
| `highContrast` | bool | et højkontrastsæt i begge temaer |
| `textSize` | small, normal, large, larger | fire skridt i typografien |
| `boldText` | bool | fed variant af brødtekst |

Så følger brugerens valg med mellem web, Thetas app og vores app.

### 1.2 Grundelementer

Deres web og native app har hver deres sæt. Vi laver ét sæt i `lib/ui/`:

| Element | Svarer til (web · native) |
|---|---|
| `AppButton`: primary, secondary, outline, ghost, destructive | `ui/Button` · `Button`, `TextButton`, `GradientButton` |
| `AppIconButton`, `RoundIconButton` | `CloseButton` · `IconButton`, `RoundIconButton` |
| `AppTextField`, `PasswordField`, `TextArea`, `SearchField` | `Input`, `PasswordInput`, `Textarea` · `TextField`, `SearchField` |
| `AppCheckbox`, `AppSwitch`, `AppSelect`, `Segmented`, `TabRow` | samme navne |
| `AppCard`, `Badge`, `UnreadDot`, `Chip` | `Card`, `Badge` · `Chip`, `UnreadDot` |
| `Avatar`, `Facepile`, `AvatarStack` | `ui/Avatar`, `Facepile`, `AvatarStack` |
| `AppDialog`, `ConfirmDialog`, `Sheet`, `ActionSheet`, `ActionMenu` | `Dialog`, `ConfirmDialog`, `Drawer`, `ActionMenu` · `Sheet`, `ActionSheet`, `ContextMenu` |
| `Toast`, `Notice`, `Tooltip` | `Notice`, `Tooltip` · `Toast` |
| `Loading`, `Skeleton`, `EmptyState`, `LoadFailed`, `OfflineState` | `Loading`, `Spinner` · `Empty`, `LoadFailed`, `OfflineState` |
| `PageHeader`, `ListRow`, `Fold` | `PageHeader`, `MenuRows`, `Fold` · `PageHeader`, `List`, `SheetRow` |

### 1.3 Indholdselementer

Indholdselementerne bliver genbrugt på tværs af skærmene. Flere findes allerede i v1 og skal over på
grundelementerne:

- `RichContent`: `bodyBlocks` med links, mentions, emoji og billeder
  (findes i v1)
- `PostCard`, `CommentItem`, `CommentThread`, `ReactionBar` og
  emoji-vælger (findes delvist)
- `AttachmentGrid`, `ImageLightbox`, `LinkPreview`, `AudioPlayer` og
  video-afspilning
- `PollView` med afstemning og `EventCard` med tilmelding
- `RichTextInput`, editoren til opslag, kommentarer og beskeder: mentions,
  emoji, ⌘/Ctrl+Enter og vedhæftninger. Den er den største enkeltdel.

### 1.4 Komponentkatalog og tests

- En katalog-skærm (kun i debug), der viser hvert element i alle tilstande:
  lyst/mørkt, højkontrast, fire tekststørrelser og tre sprog. Det er her,
  designet godkendes.
- Golden-tests per element i de samme tilstande, så designændringer kan
  ses i et diff.
- En CI-regel som deres `check-primitives`: `ElevatedButton`, rå
  `TextField` og lignende må ikke bruges uden for `lib/ui/`.
- Tilgængelighed fra start: `Semantics` på alt interaktivt, mindst 44 px
  trykflader, synlig fokus på desktop og kontrast efter WCAG AA (AAA i
  højkontrast). Deres audit i `docs/a11y/` er tjeklisten.

### 1.5 Flyt v1 over

Login, feed, opslag, grupper, beskeder og notifikationer bygges om, så de kun bruger
`lib/ui/`.

**Færdig når:** Kataloget er godkendt, golden-tests kører i CI, og v1-skærmene
bruger kun grundelementer.

---

## Fase 2: Flersprog · ca. 2–3 uger (kan køre samtidig med fase 1)

### 2.1 Mekanik

- Flutters `gen_l10n` med ARB-filer: `app_da.arb` (skabelon),
  `app_en.arb`, `app_kl.arb`. Nøglerne navngives `modul_nøgle`
  (`groups_join`), så de kan spores tilbage til deres modul.
- **Grønlandsk mangler i Flutter:** Material og Cupertino har ingen
  `kl`-oversættelser. Vi laver en delegate, der bruger dansk for `kl`.
  Datoer og tal formateres som `da-DK` for `kl`, ligesom de gør
  (`INTL_TAG`).
- Ikke-gennemlæst grønlandsk (`klPending`) bliver *ikke* skrevet i
  `app_kl.arb`, så Flutter falder tilbage til dansk. Det er samme regel,
  som Theta bruger.

### 2.2 Import af deres tekster

Et script (`tool/i18n/import_theta.ts`, køres med Node mod et checkout af
`osogdata/theta`) importerer hvert modul og skriver ARB-filerne:

- **Faste tekster** (ca. 3.250) skrives direkte.
- **Tekster med parametre** (ca. 620) kan ikke oversættes automatisk til
  ICU-formatet. Scriptet skriver dem i `needs_manual.json` med Thetas kode
  for hver nøgle, og vi skriver dem om i hånden som `{count, plural, …}`,
  `{name}` osv.
- **De 20 `.tsx`-moduler** med links eller fed tekst inde i sætninger bliver
  til ICU-tekst med markører, som `RichText` fortolker.
- Hver nøgle får en `@`-beskrivelse med kildefil og nøglenavn.

Vi importerer alle moduler på én gang, ikke kun dem, vi bruger nu. Det er
billigt, og skærmene kan så bruge dem, efterhånden som de portes.

### 2.3 Hold os i sync

Theta ændrer tekster hele tiden. Scriptet kan køres igen og giver en rapport
over nye, ændrede og fjernede nøgler. Er en dansk tekst ændret, sættes den
grønlandske til "pending" (dansk vises), ligesom de gør. Vi kører det fast,
for eksempel hver anden uge.

### 2.4 Sprogvalg og serveren

- **Rækkefølge** som i deres native app: `me.locale`, så valget gemt på
  enheden, så dansk.
- **Indstillingen** skriver `PATCH /me {locale}`. Så følger valget kontoen
  til web og deres app, og serverens egne tekster kommer på det rigtige
  sprog: fejlbeskeder, notifikationer, mails og push.
- **Før login** har serveren ingen konto at læse sproget fra. Vi sender
  `Cookie: theta_locale=<sprog>`, så fejl ved login også kommer på det
  valgte sprog. Det skal afprøves mod stage.
- **Spørg ved første start**, som deres app gør: Dansk, Kalaallisut eller
  English. Valget gemmes og skrives til kontoen ved login.

### 2.5 Vores egne tekster

Tekster, der kun findes hos os, får præfikset `app_`. Det gælder fx
"uofficiel klient" og "Enter sender" på desktop. De skrives på dansk og
engelsk. Grønlandsk står som pending, indtil vi har en oversætter.

### 2.6 Tests

- Hver nøgle i `da` findes i `en`, og `kl` er enten oversat eller pending.
- Ingen æ, ø eller å i `en` og `kl` (deres test, portet).
- Golden-tests af to-tre skærme på alle tre sprog, så lange tekster, der
  løber over, bliver fanget.
- Ingen faste tekster i `lib/` uden for ARB. Et scan-script kører i CI,
  ligesom deres `i18n-scan`.

**Færdig når:** Alle v1-tekster kommer fra ARB, man kan skifte sprog i
appen, og det følger kontoen. Importscriptet kører, og `needs_manual.json` er
tom.

---

## Fase 3 og frem: Skærmene, område for område

Hver skærm bygges kun af elementer fra fase 1 og tekster fra fase 2.
Rækkefølgen følger, hvad medlemmer bruger mest. Status står i
[sideoversigt.md](sideoversigt.md).

| # | Område | Sider | Det svære |
|---|---|---|---|
| 3 | Skriv og ret opslag, upload | `skriv`, `rediger` | `RichTextInput`, upload via TUS, afstemninger og anonym |
| 4 | Grupper, fuldt ud | 16 | om, medlemmer, medier, dokumenter, undergrupper, emojis, ansøgning med spørgsmål |
| 5 | Beskeder, fuldt ud | 7 | ny samtale, gruppesamtaler, citater, reaktioner, gruppekanaler |
| 6 | Begivenheder | 6 | kalender, tilmelding, kort, gentagelser |
| 7 | Indstillinger og profil | 9 + 5 | udseende (fase 1), notifikationer, konto, privatliv, søgning, kort |
| 8 | Login, tilmelding og invitationer | 15 + 7 | kode-login, opret konto, alle invitationsflows og dybe links |
| 9 | Gruppeadministration | 14 | moderering, medlemmer, bot, massepost, statistik |
| 10 | Anmeldelser og info | 3 + 9 | infosiderne kan evt. vises som web-links |

## Risici

- **Push:** Thetas push går gennem *deres* Expo-projekt og Web Push. Vores
  app kan ikke modtage Expo-push uden deres nøgler. Det kræver en aftale
  med Os & Data, eller at vi nøjes med at hente nyt, mens appen er åben.
- **MitID** kører via en OIDC-broker, der er sat op til deres app. Vi
  skal nok åbne det i en browser eller en WebView, og det kan kræve en
  aftale.
- **API'et ændrer sig.** Vi porter mod `backend/openapi.json`. Overvej at
  generere Dart-modeller fra den, frem for at skrive dem i hånden som i v1.
- **De går hurtigt.** Teksterne skal synkroniseres løbende (2.3), og
  sideoversigten tjekkes mod deres repo, når en fase er færdig.
- **Grønlandsk:** Vi arver kun den oversættelse, de har nået at
  gennemlæse. Resten vises på dansk, også hos dem.

## Næste skridt

1. Tag beslutning 1–4 ovenfor.
2. Lav fase 1.1 (tokens) og kataloget med 3–4 elementer, og godkend
   retningen, før de resterende bygges.
3. Lav fase 2.2 (importscriptet) samtidig. Det kan køres uden at røre
   skærmene.

# Plan: temaer i Priota (Klassisk, Futuristisk, Tegneserie)

**Mål:** Man kan skifte Priotas udseende under Indstillinger → Udseende:

- **Klassisk:** Priota som i dag (Material, lyst/mørkt efter kontoens valg).
  Uændret, så intet går i stykker for dem, der bruger den.
- **Futuristisk:** mørk violet, glasflader med sløring og lysende kanter,
  Manrope, 3D-illustrationer.
- **Tegneserie:** smørgult papir på et ternet bord, papirklip med flossede
  kanter, tape og skygger, Bricolage Grotesque, tegnede illustrationer.
- **Katalog-skins:** varianter af glas eller papir med egne farver.
  Prototypens Nordlys (petrolblåt glas) og Blommeklip (lavendel papir)
  følger med i appen. Flere kan hentes fra en katalogadresse
  (`--dart-define=PRIOTA_SKIN_CATALOG_URL=…`) i samme format som prototypen.

Kilden er brugerens designprototype i `Design/` (læses, ændres ikke).

## Arkitektur

| Del | Hvad |
|---|---|
| `lib/theme/skin.dart` | `Skin`: id, navn, materiale (`plain`, `glass`, `paper`), palet (12 roller som prototypen), skrifttype, illustrationer |
| `lib/theme/skins.dart` | De indbyggede skins og omsætning af katalogets seks farver til en fuld palet |
| `lib/theme/skin_theme.dart` | `ThemeData` pr. skin (prototypens `priotaTheme`); Klassisk bruger den nuværende |
| `lib/theme/surfaces.dart` | Glas, papir, tape og baggrunde, porteret fra prototypen |
| `lib/theme/skin_widgets.dart` | `SkinPanel` (kort/glas/papir), `SkinPageHeading`, `PriotaBrand`, `SkinBackdrop` |
| `lib/theme/skin_controller.dart` | Det valgte skin (gemmes på enheden), installerede katalog-skins, kataloget |

- **Valget gemmes på enheden**, ikke på Theta-kontoen: Theta kender kun
  lyst, mørkt og system. Kontoens tekststørrelse og fede tekst virker i alle
  skins.
- **Høj kontrast** (kontoens eller systemets) giver solide flader uden
  sløring og papirtekstur, så teksten altid kan læses.
- **Layout:** Klassisk beholder sin skal. Futuristisk og Tegneserie får
  prototypens studio-skal på desktop: logo, sidemenu med gruppegenveje og
  ulæste tal, topbar med søgning (⌘K/Ctrl+K), klokke og avatar, og i feedet
  en højre kolonne (fra 1180 px) med kalender og grupper at udforske. På
  telefon fire faner i bunden som nu, i skinnets farver.

## Moduler (forberedt nu, oplæsning og diktering senere)

`lib/modules/`: et lille register over valgfrie moduler. Hvert modul har id,
navn, beskrivelse, hvilke platforme det virker på, og kan slås til og fra
under Indstillinger → Moduler. Moduler bidrager gennem *slots*, fx en
handling i et opslags "…"-menu eller en knap i editoren.

- **Oplæsning (eksperimentel, desktop):** "Læs op" på opslag og kommentarer
  via systemets talesyntese: Linux `spd-say`/`espeak-ng`, macOS `say`.
  Slået fra som standard.
- **Diktering:** kun plan i `docs/plan/moduler.md` (motorvalg pr. platform),
  slot i editoren klar.

## Rækkefølge

1. Fundament (`lib/theme`, fonte, illustrationer, `main.dart`).
2. Parallelt i hver sin worktree:
   - **A** studio-skal og temavælger med katalog.
   - **B** feed, opslag og grupper i skins.
   - **C** beskeder, notifikationer, begivenheder, profil, søgning, indstillinger, login.
   - **D** modulsystem og oplæsning.
3. Flet, ret, og lav skærmbilleder af nøglesider i alle skins (desktop og
   mobil) som golden-tests i `build/preview/` (`tool/preview/publish.sh`).
4. Analyse, alle tests, byg macOS/iOS/Android, push og følg Linux-CI.

**Færdig når:** man kan skifte mellem alle skins i appen uden genstart,
Klassisk ser ud som før, alle tests består, og skærmbillederne viser
feed, grupper, beskeder og indstillinger i hvert skin.

## Status (8. december 2026, morgen)

**Bygget i nat:**

- Skin-systemet (`lib/theme/`): Klassisk, Futuristisk glas, Tegneserie med
  papirklip, plus Nordlys og Blommeklip fra kataloget. Skift sker med det
  samme uden genstart; valget gemmes på enheden.
- Studio-layoutet i glas og papir: logo, sidemenu med gruppegenveje og ulæste
  tal (også på sider, der åbnes oven på fanerne), topbar med søgning og
  Ctrl+K/⌘K, klokke og kontomenu; på telefon brand-bar og faner i bunden.
- Feed med sideoverskrift, fremhævet begivenhed med skinnets illustration og
  højre kolonne (kalender, fællesskaber at udforske); opslag, kommentarer og
  editor på paneler; grupper, beskeder i to kolonner fra 720 px med papir-
  og glasbobler, notifikationer, begivenheder, indstillinger, gruppe-admin og
  login i skins.
- Indstillinger → Udseende → Skin med forhåndsvisninger og skinkatalog.
- Modulsystemet (`lib/modules/`) og eksperimentel oplæsning (Indstillinger →
  Moduler): "Læs op" i opslags- og kommentarmenuen via `spd-say`/`espeak-ng`
  på Linux og `say` på macOS. Diktering er planlagt i `moduler.md`.
- Skærmbilleder i alle skins: `tool/preview/publish.sh` (til `build/preview/`); et udvalg på promosiden i [docs/site/](../site/index.html).
- 870 tests består; analysen er ren; macOS, iOS og Android bygger.

**Tilbage:**

- Gruppens undersider (medlemmer, dokumenter, medier, begivenheder,
  undergrupper, emojis) har skinnets farver, men ikke paneler.
- Nogle sider har farver men ikke overskrift og paneler endnu:
  `/beskeder/send`, gruppechat, begivenhedsformular og -tilmelding,
  anmeldelsesformularen og onboardingens egne kort.
- Prototypens fælles gruppeside ("Mine grupper / Udforsk" som chips,
  fastgør, "Senest åbnet") er ikke bygget; Thetas to sider er restylet.
- "Gemte opslag" fra prototypens sidemenu: Priota har ingen sådan side endnu.
- Oplæsning er kun afprøvet med `say` på macOS; på Linux kun af tests.
- Klassisk har samme funktioner som de andre skins i Material-form ("Nyt
  opslag", kalenderen og fællesskaber i højre kolonne, Begivenheder i
  railen, ⌘K/Ctrl+K, Udseende i kontomenuen). Mangler: beskeder i to ruder
  på brede skærme.

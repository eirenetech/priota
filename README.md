<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/brand/priota-logo-dark.png">
  <img src="docs/brand/priota-logo.png" alt="Priota" width="320">
</picture>

# Priota

En Flutter-klient til [Theta](https://app.theta.dk) til iOS, Android, macOS
og Linux. Den taler direkte med Thetas JSON-API (`/api/v1`) og bruger ingen
WebViews.
Den er ikke udgivet af og ikke tilknyttet Os & Data.

**Hjemmeside:** https://eirenetech.github.io/priota/ · **Hent:** [seneste udgivelse](https://github.com/eirenetech/priota/releases/latest)

## Kør

```sh
flutter pub get
flutter run                                                  # vælg enhed: iPhone, Android, macos, linux
flutter run -d macos
flutter run --dart-define=THETA_URL=https://stage.theta.dk   # mod en anden instans
flutter test
```

Flutter web virker ikke, fordi serveren kun sender login-tokenet til
klienter, der ikke sender en `Origin`-header.

## Test på macOS, udgiv til Linux og Android

Priota **testes som macOS-app** og **udgives til Linux og Android**
(Android-APK'en virker også på Sailfish OS med Android App Support).

**Test på Mac:**

```sh
flutter run -d macos          # med hot reload
flutter build macos --debug   # → build/macos/Build/Products/Debug/Priota.app
```

Et debug-build er nok til test. Projektet bruger Flutter 3.50.2 og
`material_ui`/`cupertino_ui` (Material og Cupertino som pakker, ikke
`package:flutter/material.dart`).

**Linux-udgivelse:** Den bygges på GitHub, fordi Linux ikke kan bygges på en
Mac. [.github/workflows/linux-release.yml](.github/workflows/linux-release.yml):

- ved hvert push og pull request: analyse, tests og en Linux-pakke under
  kørslens *Artifacts*
- ved et versionstag: det samme, plus en GitHub Release med pakken

```sh
# husk at hæve version i pubspec.yaml først
git tag v1.0.4 && git push origin v1.0.4
```

**Pakken** (`priota-v1.0.4-linux-x64.tar.gz`) indeholder appen, ikoner, licens (`LICENSE`, `NOTICE`),
en menu-genvej og `install.sh`. Brugeren installerer uden sudo:

```sh
tar xzf priota-v1.0.4-linux-x64.tar.gz
cd priota-v1.0.4-linux-x64 && ./install.sh      # ./install.sh --uninstall fjerner den
```

Den kræver GTK 3, libsecret (`libsecret-1-0`) og GStreamer til lyd og video.
På Ubuntu/Debian leverer `gstreamer1.0-plugins-good` og `gstreamer1.0-libav`
understøttelse af MP4-video. Pakken `gstreamer1.0-plugins-bad` tilføjer
understøttelse af HLS med MPEG-TS. Login gemmes i systemets nøglering (GNOME Keyring eller
KWallet). Uden nøglering virker appen stadig, men man skal logge ind ved hver
start, og appen siger det.

Byg selv på Linux (Ubuntu/Debian):

```sh
sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev libsecret-1-dev \
  libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev
flutter build linux --release   # → build/linux/x64/release/bundle/priota
```

**Android-udgivelse:** APK'en bygges på Mac og lægges på den samme GitHub
Release, når Linux-workflowet har lavet den:

```sh
flutter build apk --release     # → build/app/outputs/flutter-apk/app-release.apk
```

Release-bygget signeres med nøglen, som `android/key.properties` peger på.
Filen og nøglen er aldrig i git. Uden den signeres med debug-nøglen, og så
kan brugerne ikke opdatere oven på en rigtig udgivelse. Mist ikke nøglen.

APK'en kræver Android 7 (API 24) og ingen Google-tjenester. Den virker på
Sailfish OS med Android App Support (Android 13). Oplæsning findes ikke på
Android.

## Desktop-tilpasninger

- I vinduer over 720 px står fanerne i en sidemenu i stedet for i bunden, og
  over 1100 px med tekst. Fanerne beholder deres indhold, når vinduet
  ændrer størrelse.
- Opslag og beskeder holdes i en læsbar bredde (760 px), centreret.
- Opdatér-knap i topbjælken, da træk-for-at-opdatere kræver touch.
- Enter sender kommentarer og beskeder, Shift+Enter giver ny linje.
- På macOS bruges den klassiske nøglering, så appen kører uden
  keychain-entitlement og provisioning-profil.

## Skins

Under **Indstillinger → Udseende → Skin** vælger man, hvordan Priota ser ud.
Valget gemmes på enheden og skifter med det samme.

| Skin | Udtryk |
|---|---|
| **Klassisk** | Priota som altid: rolige Material-flader, lyst eller mørkt efter kontoens valg |
| **Futuristisk glas** | Mørk violet, gennemsigtige glasflader og lysende kanter, Manrope |
| **Tegneserie med papirklip** | Smørgult papir, flossede kanter, tape og varme farver, Bricolage Grotesque |
| Nordlys · Blommeklip | Katalog-skins (glas og papir i andre farver), følger med appen |

Futuristisk og Tegneserie har studio-layoutet fra designprototypen: logo,
sidemenu med gruppegenveje, søgning med Ctrl+K/⌘K og en højre kolonne med
kalender i feedet. Høj kontrast giver rolige, ensfarvede flader i alle skins.
Flere skins kan hentes fra et katalog
(`--dart-define=PRIOTA_SKIN_CATALOG_URL=https://…/catalog.json`), se
[docs/plan/temaer.md](docs/plan/temaer.md) og [docs/dev/SKINS.md](docs/dev/SKINS.md).

Skærmbilleder af skins: promosiden i [docs/site/](docs/site/index.html); alle sider i alle skins laves med `tool/preview/publish.sh` (til `build/preview/`)
(laves med `flutter test test_preview --update-goldens`).

## Moduler

Under **Indstillinger → Moduler** slår man valgfrie moduler til og fra.

- **Oplæsning (eksperimentel):** "Læs op" i opslags- og kommentarmenuen, med
  systemets talesyntese: på Linux `spd-say` (speech-dispatcher) eller
  `espeak-ng`, på macOS `say` (dansk stemme Sara). Slået fra som standard.
- **Diktering:** planlagt, se [docs/plan/moduler.md](docs/plan/moduler.md).

## Hvad den kan (v1)

- **Login** med e-mail og adgangskode (`POST /sessions`). Tokenet gemmes i
  Keychain/Keystore og sendes som `Authorization: Bearer`.
- **Feed** med sortering, pull-to-refresh, uendelig scroll og reaktioner.
- **Opslag** med hele kommentartråden, svar på kommentarer og reaktioner.
- **Grupper**: dine grupper, udforsk og søg, gruppeside, bliv medlem og forlad.
- **Beskeder**: indbakken og samtaler, der henter nyt hvert 5. sekund
  (`?after=`), send beskeder, markér som læst, og acceptér eller afvis
  beskedanmodninger.
- **Notifikationer**: listen, markér som læst og åbn det opslag eller den
  gruppe, notifikationen handler om.

Endnu ikke med: at skrive opslag, upload af billeder og filer, push,
MitID, afstemninger (kun visning), begivenheder (kun visning) og redigering.

## Opbygning

| Sti | Indhold |
|---|---|
| `lib/config.dart` | Instans-URL, `X-Theta-Client` og URL-opløsning |
| `lib/api/api_client.dart` | HTTP, svar-format (`data`/`page`/`meta`), fejl (`error.code`) |
| `lib/api/theta_api.dart` | Typede kald til de endpoints, skærmene bruger |
| `lib/api/models.dart` | Modeller, håndskrevet ud fra `backend/openapi.json` i osogdata/theta |
| `lib/auth/auth_controller.dart` | Session, token-lagring, `/me` og badges |
| `lib/widgets/body_blocks.dart` | Visning af Thetas strukturerede tekst (`bodyBlocks`) |
| `lib/ui/` | Skærmene |

API-kontrakten er `backend/openapi.json` i
[osogdata/theta](https://github.com/osogdata/theta). Modellerne læser
felterne defensivt, så nye felter i API'et ikke får skærmene til at gå i
stykker.

## Navn og logo

Appen hedder Priota. Navnet og logoet Theta tilhører Os & Data FMBA (se
`TRADEMARKS.md` i deres repo), så Priota bruger ikke deres logo og kalder sig
ikke Theta; det er sandt og i orden at sige, at den er en klient *til*
Theta. Appen mangler stadig sit eget ikon (den har Flutters standardikon).

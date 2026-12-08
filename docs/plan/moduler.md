# Moduler: oplæsning nu, diktering senere

Moduler er valgfrie funktioner, som den enkelte selv slår til under
**Indstillinger → Moduler** (`/indstillinger/moduler`). Valget gemmes på
enheden (`shared_preferences`), ikke på kontoen: et modul afhænger af, hvad
maskinen kan (talesyntese, mikrofon, en sprogmodel på disken).

Første modul er **Oplæsning** (eksperimentelt). **Diktering** er kun
planlagt her; pladsen i editoren (slot) er klar.

## Design

Koden ligger i `lib/modules/`.

- **`PriotaModule`** (`module.dart`): `id` (fast; valget gemmes under
  `priota_module_<id>`), navn og beskrivelse fra `ModulesMessages`
  (`lib/l10n/app/modules.dart`), ikon, `experimental`, `platforms` (de
  `TargetPlatform`s det overhovedet kan virke på) og `checkAvailable()` (virker
  det på *denne* maskine: er et program installeret, er der adgang til
  mikrofonen). `availabilityNote` giver en ekstra linje på indstillingssiden
  (hvad der skal installeres, eller "ikke på telefoner endnu").
- **Slots**: de få steder i appen, der spørger modulerne. Et modul bidrager
  kun gennem dem og rører ellers ikke appens skærme.

  | Slot | Hvor | Giver |
  |---|---|---|
  | `postActions(context, PostCard)` | opslagets "…"-menu | `ModuleAction`s (tekst, ikon, handling) |
  | `commentActions(context, Comment)` | kommentarens "…"-menu | `ModuleAction`s |
  | `composerTools(context, ComposerHost)` | editorens værktøjslinje | knapper (teksten er tooltip) |
  | `settingsTile(context)` | under modulets kontakt i Moduler | modulets egne indstillinger |

  `ComposerHost` er editoren set udefra: `text` og `insertText(...)` ved
  markøren. `TextEditingComposerHost` dækker enhver `TextEditingController`
  (også opslags- og kommentar-editorens `ComposerController`).
- **`ModuleRegistry`** (`registry.dart`, en `ChangeNotifier`): listen over
  moduler, til/fra pr. modul (eksperimentelle er fra som standard), om det
  er tilgængeligt her (platform + `checkAvailable()`, undersøgt én gang ved
  `load()`), og hjælpere der samler et slots bidrag fra de moduler, der er
  slået til *og* virker. `deactivate()` kaldes, når et modul slås fra (stop
  oplæsning, luk mikrofonen).
- **`ModuleScope`**: et `InheritedNotifier` over registret ved appens rod,
  som `SkinScope`. `ModuleScope.postActionsOf(context, post)` giver en tom
  liste uden scope, så skærme virker uændret i tests uden moduler.
- **`ModulesScreen`**: hvert modul i sit eget panel (`SkinPanel`, så det ser
  rigtigt ud i alle skins) med navn, beskrivelse, "Eksperimentel"-mærke,
  platformnote ("Virker på denne computer" / "Ikke på denne enhed") og
  kontakt. Kontakten er låst, hvor modulet ikke virker.

Et nyt modul: en klasse der arver `PriotaModule`, tekster i
`ModulesMessages`, og en linje i `ModuleRegistry.standard()`.

## Oplæsning (bygget, eksperimentel)

"Læs op" i opslagets og kommentarens "…"-menu læser titel og tekst
(`bodyBlocks` gjort til ren tekst, ellers `bodyHtml`, ellers uddraget) med
systemets egen talesyntese. Mens der læses, står "Stop oplæsning" i
menuerne, og en besked nederst har en Stop-knap.

| Platform | Program | Sprog/stemme |
|---|---|---|
| Linux | `spd-say -w -l da "<tekst>"` (speech-dispatcher), stop: dræb + `spd-say -C` | `-l da` / `-l en` |
| Linux uden speech-dispatcher | `espeak-ng -v da "<tekst>"` | `-v da` / `-v en` |
| macOS | `say -v Sara "<tekst>"` | dansk stemme (Sara, ellers første `da_*`) fra `say -v '?'`; engelsk: Daniel, Samantha …, ellers første `en_GB`, ellers systemets standard |
| Android, iOS | ikke endnu | |

Sproget følger brugerfladens sprog (`appLocaleOf`); grønlandsk læses på
dansk, da ingen af motorerne har en grønlandsk stemme. Programmet startes
uden skal (`Process.start` med argumentliste), teksten afkortes til 20.000
tegn og må ikke starte med "-". Teksten forlader ikke maskinen.

### Forbedringer senere

- **Piper** (rhasspy/piper) på Linux: neurale stemmer, offline, med danske
  stemmer (fx `da_DK-talesyntese-medium`). Kør `piper --model … --output-raw`
  og send lyden til `aplay`/`pw-play`, eller brug speech-dispatchers
  Piper-modul, så `spd-say` får den bedre stemme uden ændringer i Priota.
  Stemmefilen (~60 MB) hentes efter samtykke, ikke med appen.
- **Telefoner**: platformens talesyntese (Android `TextToSpeech`, iOS
  `AVSpeechSynthesizer`) gennem et plugin som `flutter_tts`; begge har danske
  stemmer. Kræver en ny afhængighed (pubspec ejes af koordinatoren).
- Fremhæv det afsnit, der læses; pause/fortsæt; hastighed som indstilling
  (`spd-say -r`, `espeak-ng -s`, `say -r`).
- Læs en hel tråd (opslag og kommentarer efter hinanden) og beskeder.
- Linux-tilgængelighed: respektér, at en skærmlæser (Orca) også bruger
  speech-dispatcher; `spd-say -C` stopper også dens kø. Overvej en egen
  forbindelse via `speechd`-protokollen, så Priota kun stopper sin egen tale.

## Diktering (plan)

Et modul `dictation`, eksperimentelt, der bidrager med en mikrofonknap i
`composerTools`. Tryk: optag; tryk igen (eller stilhed): tekst indsættes
ved markøren med `ComposerHost.insertText`. Under optagelse viser knappen,
at mikrofonen er tændt (rød prik, tooltip "Stop diktering"), og den lukker
mikrofonen, når editoren lukkes eller modulet slås fra (`deactivate`).

### Motorer pr. platform

| Platform | Motor | Noter |
|---|---|---|
| Linux | **whisper.cpp** (offline) med en flersproget model (`ggml-base`/`small`, dansk virker fra `small`; ~470 MB) | bedst kvalitet; kør `whisper-cli` på en optaget WAV (optag med `pw-record`/`arecord`), eller som bibliotek via FFI. CPU-tung; `small` er acceptabel på en moderne bærbar for korte diktater. |
| Linux, let | **Vosk** (offline) med `vosk-model-small-da` (~40 MB) | strømmende resultater mens man taler, kører på svage maskiner; dårligere kvalitet end Whisper. Python-/C-bibliotek; kan bruges via FFI eller en lille hjælpeproces. |
| macOS | **SFSpeechRecognizer** (Speech framework) med `da-DK` | sæt `requiresOnDeviceRecognition = true`, så lyden bliver på maskinen (dansk er understøttet on-device på nyere macOS). Kræver `NSSpeechRecognitionUsageDescription` og `NSMicrophoneUsageDescription` i Info.plist og en lille platformkanal eller et plugin. |
| Android | `SpeechRecognizer` (platformens API) via et plugin som `speech_to_text` | `EXTRA_PREFER_OFFLINE`; offline dansk kræver, at sprogpakken er hentet. Mikrofontilladelse. |
| iOS | `SFSpeechRecognizer` via samme plugin | on-device når muligt, som på macOS. |

`checkAvailable()` finder motoren: på Linux om `whisper-cli`/modelfilen
eller Vosk-modellen findes (stien sættes i modulets `settingsTile`, med en
knap der henter modellen efter samtykke), på macOS/telefoner om
talegenkendelse er tilladt og sproget understøttet.

### Privatliv

- **Offline først.** Standarden er motorer, der kører på enheden. Lyd og
  tekst sendes ikke til Priota, Theta eller andre.
- En skymotor (fx Apples servergenkendelse, Googles online-genkendelse)
  bruges kun, hvis personen udtrykkeligt slår det til, med en tydelig tekst
  om, hvem der modtager lyden. Uden tilvalg: hellere "ikke tilgængelig" end
  stille at sende lyd ud af huset.
- Mikrofonen er kun tændt, mens knappen viser det. Ingen optagelser gemmes;
  midlertidige WAV-filer slettes straks efter genkendelsen.
- Modeller hentes kun efter samtykke og fra en fast, kendt adresse med
  kontrolsum.

### Rækkefølge

1. Linux med whisper.cpp (`small`), optagelse via `pw-record`, indsæt ved
   markøren. Indstillinger: model (sti/hent), sprog følger brugerfladen.
2. macOS med SFSpeechRecognizer on-device.
3. Telefoner via plugin (kræver ny afhængighed).
4. Strømmende delresultater (Vosk eller whisper.cpp `stream`), tegnsætning
   med stemmen ("punktum", "ny linje").

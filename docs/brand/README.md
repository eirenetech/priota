# Priotas identitet

<img src="priota-logo.png" alt="Priota" width="320">

**Mærket hedder "Løkken"**: to løkker, der mødes, som mennesker, der finder
hinanden i et fællesskab. Det er hvidt på en glasflade, der går fra lys lavendel
til violet. Mærket kommer fra designprototypen og er det samme, som appen
viser i sidemenuen og på login.

| | |
|---|---|
| Lavendel (lys) | `#e4c8ff` |
| Lavendel (små størrelser) | `#b996f2` |
| Violet (dyb) | `#7c4ddb` |
| Skrift i navnet | Manrope 800 (`assets/fonts`, OFL) |

Under 64 px er stregen tykkere og mærket større, og fladen starter mørkere.
Så kan den hvide løkke stadig ses ved 16 px.

## Filer

- `priota-icon.svg`: det afrundede ikon. `priota-icon-square.svg` er uden
  hjørner, fordi iOS og Android selv runder dem. `priota-icon-macos.svg` har
  macOS' luft og skygge.
- `priota-mark.svg`: kun løkken, i violet.
- `priota-logo.png` / `priota-logo-dark.png`: ikonet med navnet ved siden af,
  til lys og mørk baggrund.
- `koncepter/`: de fire forslag, der blev valgt imellem (A blev valgt).

## Genskab alle ikoner

```sh
python3 tool/brand/make_icons.py
```

Scriptet kræver `rsvg-convert` (librsvg) og Pillow. Det skriver:
- ikonerne til macOS og iOS (iOS uden gennemsigtighed),
- Androids ikoner: de almindelige, det adaptive og det monokrome til temaikoner
  (`drawable-v26`, `mipmap-anydpi-v26`),
- Linux' hicolor-ikoner fra 16 til 512 px plus en skalerbar SVG
  (`linux/packaging/icons`), som `install.sh` installerer.

Ret farver og form i scriptet, ikke i de genererede filer.

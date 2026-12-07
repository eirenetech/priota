# Sideoversigt: Thetas web-frontend

Alle 102 sider i `next-app/app` (osogdata/theta, december 2026), grupperet efter område. Status opdateres, efterhånden som de portes.

✅ portet · 🟡 delvist · ⬜ ikke startet · ⏭️ udeladt med vilje

## Feed og opslag (4)

| Side | Status |
|---|---|
| `/` | ⬜ |
| `/feed` | ✅ v1 |
| `/feed/nyheder` | ⬜ |
| `/opslag/[id]` | ✅ v1 |

## Grupper (16)

| Side | Status |
|---|---|
| `/grupper` | 🟡 v1 (liste) |
| `/grupper/[slug]` | ✅ v1 |
| `/grupper/[slug]/begivenheder` | ⬜ |
| `/grupper/[slug]/dokumenter` | ⬜ |
| `/grupper/[slug]/dokumenter/[id]` | ⬜ |
| `/grupper/[slug]/emojis` | ⬜ |
| `/grupper/[slug]/inviter` | ⬜ |
| `/grupper/[slug]/medier` | ⬜ |
| `/grupper/[slug]/medlemmer` | ⬜ |
| `/grupper/[slug]/om` | ⬜ |
| `/grupper/[slug]/opslag/[id]` | ✅ v1 |
| `/grupper/[slug]/opslag/[id]/rediger` | ⬜ |
| `/grupper/[slug]/skriv` | ⬜ |
| `/grupper/[slug]/undergrupper` | ⬜ |
| `/grupper/mine` | ✅ v1 |
| `/grupper/opret` | ⬜ |

## Gruppeadministration (14)

| Side | Status |
|---|---|
| `/grupper/[slug]/admin` | ⬜ |
| `/grupper/[slug]/admin/anmodninger` | ⬜ |
| `/grupper/[slug]/admin/bot` | ⬜ |
| `/grupper/[slug]/admin/faner` | ⬜ |
| `/grupper/[slug]/admin/gruppechat` | ⬜ |
| `/grupper/[slug]/admin/indstillinger` | ⬜ |
| `/grupper/[slug]/admin/invitationer` | ⬜ |
| `/grupper/[slug]/admin/massepost` | ⬜ |
| `/grupper/[slug]/admin/medlemmer` | ⬜ |
| `/grupper/[slug]/admin/messenger` | ⬜ |
| `/grupper/[slug]/admin/moderering` | ⬜ |
| `/grupper/[slug]/admin/spam` | ⬜ |
| `/grupper/[slug]/admin/statistik` | ⬜ |
| `/grupper/[slug]/admin/undergrupper` | ⬜ |

## Beskeder og gruppekanaler (7)

| Side | Status |
|---|---|
| `/beskeder` | ✅ v1 |
| `/beskeder/[id]` | ✅ v1 |
| `/beskeder/ny` | ⬜ |
| `/beskeder/om/[id]` | ⬜ |
| `/beskeder/send` | ⬜ |
| `/gruppe-kanal` | ⬜ |
| `/gruppe-kanal/[slug]` | ⬜ |

## Notifikationer (1)

| Side | Status |
|---|---|
| `/notifikationer` | ✅ v1 |

## Begivenheder (6)

| Side | Status |
|---|---|
| `/begivenheder` | ⬜ |
| `/begivenheder/[id]` | ⬜ |
| `/begivenheder/[id]/diskussion` | ⬜ |
| `/begivenheder/[id]/opslag/[postId]` | ⬜ |
| `/begivenheder/[id]/tilmeld` | ⬜ |
| `/begivenheder/opret` | ⬜ |

## Login, konto og tilmelding (15)

| Side | Status |
|---|---|
| `/adgang/[token]` | ⬜ |
| `/login` | 🟡 v1 (adgangskode) |
| `/login/forgot-password` | ⬜ |
| `/login/kode` | ⬜ |
| `/login/link/[token]` | ⬜ |
| `/login/log-ind` | ✅ v1 |
| `/login/opret-konto` | ⬜ |
| `/login/opret-konto/[token]` | ⬜ |
| `/opret-faellesskab` | ⬜ |
| `/opret-faellesskab/bekraeft/[token]` | ⬜ |
| `/tilmelding/[token]` | ⬜ |
| `/u/activate-account/[token]` | ⬜ |
| `/u/password-reset/[token]` | ⬜ |
| `/velkommen` | ⬜ |
| `/verificer` | ⬜ |

## Invitationer (7)

| Side | Status |
|---|---|
| `/invitationer/[token]` | ⬜ |
| `/invitationer/link/[token]` | ⬜ |
| `/invitationer/messenger/[token]` | ⬜ |
| `/invitationer/personlig/[token]` | ⬜ |
| `/invitationer/samtale/[token]` | ⬜ |
| `/inviter` | ⬜ |
| `/inviter/nyt-link` | ⬜ |

## Indstillinger (9)

| Side | Status |
|---|---|
| `/email-indstillinger/[token]` | ⬜ |
| `/indstillinger` | ⬜ |
| `/indstillinger/eksperimentelt` | ⬜ |
| `/indstillinger/forbundne-apps` | ⬜ |
| `/indstillinger/konto` | ⬜ |
| `/indstillinger/notifikationer` | ⬜ |
| `/indstillinger/privatliv` | ⬜ |
| `/indstillinger/udseende` | ⬜ |
| `/indstillinger/verificering` | ⬜ |

## Profil, søgning og kort (5)

| Side | Status |
|---|---|
| `/forbind/[uid]` | ⬜ |
| `/kort/naal` | ⬜ |
| `/kort/punkt` | ⬜ |
| `/profil/[id]` | ⬜ |
| `/soeg` | ⬜ |

## Anmeldelser, afgørelser og feedback (3)

| Side | Status |
|---|---|
| `/feedback` | ⬜ |
| `/afgoerelser/[id]` | ⬜ |
| `/anmeld` | ⬜ |

## Info og jura (statiske sider) (9)

| Side | Status |
|---|---|
| `/boernesikkerhed` | ⬜ |
| `/hent-appen` | ⬜ |
| `/om` | ⬜ |
| `/om/anbefalet` | ⬜ |
| `/om/brugervejledning` | ⬜ |
| `/om/nyheder` | ⬜ |
| `/privatlivspolitik` | ⬜ |
| `/tilgaengelighed` | ⬜ |
| `/vilkaar-for-brug` | ⬜ |

## Site-admin (kun Thetas team) (6)

| Side | Status |
|---|---|
| `/admin` | ⏭️ foreslået udeladt |
| `/admin/experiments` | ⏭️ foreslået udeladt |
| `/admin/feedback` | ⏭️ foreslået udeladt |
| `/admin/opkald` | ⏭️ foreslået udeladt |
| `/admin/reports` | ⏭️ foreslået udeladt |
| `/admin/verificering` | ⏭️ foreslået udeladt |

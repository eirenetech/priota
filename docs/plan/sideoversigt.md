# Sideoversigt: Thetas web-frontend

Alle 102 sider i `next-app/app` (osogdata/theta, december 2026), grupperet efter område. Status opdateres, efterhånden som de portes.

✅ portet · 🟡 delvist (se docs/dev/status/) · ⬜ ikke startet · ⏭️ udeladt med vilje

## Feed og opslag (4)

| Side | Status |
|---|---|
| `/` | ✅ portet |
| `/feed` | ✅ portet |
| `/feed/nyheder` | ✅ portet |
| `/opslag/[id]` | ✅ portet |

## Grupper (16)

| Side | Status |
|---|---|
| `/grupper` | 🟡 delvist |
| `/grupper/[slug]` | 🟡 delvist |
| `/grupper/[slug]/begivenheder` | 🟡 delvist |
| `/grupper/[slug]/dokumenter` | 🟡 delvist |
| `/grupper/[slug]/dokumenter/[id]` | ✅ portet |
| `/grupper/[slug]/emojis` | ✅ portet |
| `/grupper/[slug]/inviter` | 🟡 delvist |
| `/grupper/[slug]/medier` | ✅ portet |
| `/grupper/[slug]/medlemmer` | ✅ portet |
| `/grupper/[slug]/om` | ✅ portet |
| `/grupper/[slug]/opslag/[id]` | 🟡 delvist |
| `/grupper/[slug]/opslag/[id]/rediger` | ✅ portet |
| `/grupper/[slug]/skriv` | ✅ portet |
| `/grupper/[slug]/undergrupper` | ✅ portet |
| `/grupper/mine` | ✅ portet |
| `/grupper/opret` | 🟡 delvist |

## Gruppeadministration (14)

| Side | Status |
|---|---|
| `/grupper/[slug]/admin` | ✅ portet |
| `/grupper/[slug]/admin/anmodninger` | ✅ portet |
| `/grupper/[slug]/admin/bot` | ✅ portet |
| `/grupper/[slug]/admin/faner` | ✅ portet |
| `/grupper/[slug]/admin/gruppechat` | ✅ portet |
| `/grupper/[slug]/admin/indstillinger` | 🟡 delvist |
| `/grupper/[slug]/admin/invitationer` | 🟡 delvist |
| `/grupper/[slug]/admin/massepost` | ✅ portet |
| `/grupper/[slug]/admin/medlemmer` | ✅ portet |
| `/grupper/[slug]/admin/messenger` | 🟡 delvist |
| `/grupper/[slug]/admin/moderering` | ✅ portet |
| `/grupper/[slug]/admin/spam` | ✅ portet |
| `/grupper/[slug]/admin/statistik` | 🟡 delvist |
| `/grupper/[slug]/admin/undergrupper` | ✅ portet |

## Beskeder og gruppekanaler (7)

| Side | Status |
|---|---|
| `/beskeder` | ✅ portet |
| `/beskeder/[id]` | ✅ portet |
| `/beskeder/ny` | ✅ portet |
| `/beskeder/om/[id]` | ✅ portet |
| `/beskeder/send` | ✅ portet |
| `/gruppe-kanal` | 🟡 delvist |
| `/gruppe-kanal/[slug]` | 🟡 delvist |

## Notifikationer (1)

| Side | Status |
|---|---|
| `/notifikationer` | ✅ portet |

## Begivenheder (6)

| Side | Status |
|---|---|
| `/begivenheder` | ✅ portet |
| `/begivenheder/[id]` | 🟡 delvist |
| `/begivenheder/[id]/diskussion` | ✅ portet |
| `/begivenheder/[id]/opslag/[postId]` | ✅ portet |
| `/begivenheder/[id]/tilmeld` | ✅ portet |
| `/begivenheder/opret` | ✅ portet |

## Login, konto og tilmelding (15)

| Side | Status |
|---|---|
| `/adgang/[token]` | ✅ portet |
| `/login` | ✅ portet |
| `/login/forgot-password` | ✅ portet |
| `/login/kode` | ✅ portet |
| `/login/link/[token]` | ✅ portet |
| `/login/log-ind` | ✅ portet |
| `/login/opret-konto` | ✅ portet |
| `/login/opret-konto/[token]` | ✅ portet |
| `/opret-faellesskab` | ✅ portet |
| `/opret-faellesskab/bekraeft/[token]` | ✅ portet |
| `/tilmelding/[token]` | ✅ portet |
| `/u/activate-account/[token]` | ✅ portet |
| `/u/password-reset/[token]` | ✅ portet |
| `/velkommen` | ✅ portet |
| `/verificer` | 🟡 delvist |

## Invitationer (7)

| Side | Status |
|---|---|
| `/invitationer/[token]` | ✅ portet |
| `/invitationer/link/[token]` | ✅ portet |
| `/invitationer/messenger/[token]` | ✅ portet |
| `/invitationer/personlig/[token]` | ✅ portet |
| `/invitationer/samtale/[token]` | ✅ portet |
| `/inviter` | ✅ portet |
| `/inviter/nyt-link` | 🟡 delvist |

## Indstillinger (9)

| Side | Status |
|---|---|
| `/email-indstillinger/[token]` | ✅ portet |
| `/indstillinger` | ✅ portet |
| `/indstillinger/eksperimentelt` | ✅ portet |
| `/indstillinger/forbundne-apps` | ✅ portet |
| `/indstillinger/konto` | ✅ portet |
| `/indstillinger/notifikationer` | ✅ portet |
| `/indstillinger/privatliv` | ✅ portet |
| `/indstillinger/udseende` | ✅ portet |
| `/indstillinger/verificering` | 🟡 delvist |

## Profil, søgning og kort (5)

| Side | Status |
|---|---|
| `/forbind/[uid]` | 🟡 delvist |
| `/kort/naal` | 🟡 delvist |
| `/kort/punkt` | ✅ portet |
| `/profil/[id]` | 🟡 delvist |
| `/soeg` | 🟡 delvist |

## Anmeldelser, afgørelser og feedback (3)

| Side | Status |
|---|---|
| `/feedback` | 🟡 delvist |
| `/afgoerelser/[id]` | ✅ portet |
| `/anmeld` | 🟡 delvist |

## Info og jura (statiske sider) (9)

| Side | Status |
|---|---|
| `/boernesikkerhed` | ✅ portet |
| `/hent-appen` | ✅ portet |
| `/om` | ✅ portet |
| `/om/anbefalet` | 🟡 delvist |
| `/om/brugervejledning` | 🟡 delvist |
| `/om/nyheder` | ✅ portet |
| `/privatlivspolitik` | ✅ portet |
| `/tilgaengelighed` | ✅ portet |
| `/vilkaar-for-brug` | ✅ portet |

## Site-admin (kun Thetas team) (6)

| Side | Status |
|---|---|
| `/admin` | ⏭️ udeladt (kun Thetas team) |
| `/admin/experiments` | ⏭️ udeladt (kun Thetas team) |
| `/admin/feedback` | ⏭️ udeladt (kun Thetas team) |
| `/admin/opkald` | ⏭️ udeladt (kun Thetas team) |
| `/admin/reports` | ⏭️ udeladt (kun Thetas team) |
| `/admin/verificering` | ⏭️ udeladt (kun Thetas team) |

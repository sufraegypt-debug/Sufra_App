# سفرة / Sufra

Native Flutter app for Sufra (ready-to-cook Egyptian meal kits), mirroring `https://sufra.site/ar` against `https://sufra.site/api/v1`.

## Asset folder contract

Drop the owner's assets file into `assets/images/` and `assets/brand/` keeping the website's exact filenames; `assets/icons/` holds UI and category icons (SVG preferred), `assets/illustrations/` holds onboarding and marketing artwork, and `assets/fonts/` holds `Poppins-*.ttf` (400/500/600/700/800) and `Almarai-*.ttf` (400/700). Reference every bundled asset from `lib/core/assets.dart` so no path is written twice; product photography served by Cloudinary is loaded by URL (`w_800`) rather than bundled. Anything missing from the owner's file is pulled from `Sufra_Shop@Develop`'s `public/` folder and reported as missing if absent from both.

## Owner decisions (§11)

| # | Decision | Recorded answer |
|---|---|---|
| D1 | Display name / bundle ID | `سفرة` / `Sufra`, `com.sufra.app` |
| D2 | Arabic font | Almarai (app intentionally differs from the web's Cairo) |
| D3 | Phase 1 add to cart | Real guest cart with persisted `x-session-id` and live badge count |
| D4 | Menu / Wallet / Account tabs | Hidden until their phase (routes still exist as `قريبًا` placeholders) |
| D5 | Target backend build | Production as deployed today, with cookie-to-bearer auth rules |
| D6 | Onboarding illustrations | Reuse `Sufra_Shop` SVG set, restyled to the §4 palette |
| D7 | Onboarding copy | Draft exact Arabic slides and submit for approval before task 7 ships |
| D8 | Language | Arabic + English (Arabic default, RTL); broader than §3's Arabic-only default |
| D9 | Assets format | As delivered, keeping filenames and Cloudinary `w_800` URLs |
| D10 | `sounds/notification.ogg` | Deferred to phase 6 (native push) |

## Missing assets (to be supplied by the owner)

- `assets/fonts/`: `Poppins-Regular.ttf`, `Poppins-Medium.ttf`, `Poppins-SemiBold.ttf`, `Poppins-Bold.ttf`, `Poppins-ExtraBold.ttf`, `Almarai-Regular.ttf`, `Almarai-Bold.ttf`
- `assets/images/`: product and marketing photography from the owner's assets file
- `assets/brand/`: owner's final logo files (SVGs from the web repo's `public/` are staged as fallbacks)
- Design reference images from §4.4 and the five on-device comparison screenshots

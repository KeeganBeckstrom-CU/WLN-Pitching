# WLN Pitching

The Walled Lake Northern Knights pitching app: throwing schedules, today's work, the clubhouse, LVC standings and coach announcements. Pitchers add it to their Home Screen.

**Live:** https://keeganbeckstrom-cu.github.io/WLN-Pitching/

It's kept feature-for-feature in step with the Cleary pitching app ([Cleary-PDP-s](https://github.com/KeeganBeckstrom-CU/Cleary-PDP-s)), in the Knights theme. Coach credit is "Coach Beck" only. Stats and leaderboards stay empty until the season.

## Files

| File | What it is |
|---|---|
| `app/index WLN.html` | The whole app (one file). Edit this one |
| `screens/` | The title bar, bottom bar and styling on top of the app |
| `builder/`, `static/`, `build.sh` | The build tool, written in [Blood](https://github.com/anomalyco/blood), and its fonts and pictures |
| `index.html` and files with a fingerprint in the name | The built app. Do not edit |
| `index WLN.html` | Sends old links and notifications to the site address, keeping anything after `?` or `#` (sign-in links use those) |
| `sw.js` | Offline support and push notifications |
| `version.json` | Newest build number; phones check it and reload themselves |
| `manifest.webmanifest`, icons | Home Screen install |
| `clubhouse.jpg`, `clubhouse-phone.jpg`, `tex/`, `fest/`, `lvc/` | Clubhouse art, textures, holiday banners, LVC team logos |
| `push/` | Push scripts (`send.mjs` morning reminder, `announce.mjs` coach announcements) and their Supabase tables |
| `.github/workflows/` | `morning-reminder.yml` (9 AM reminder) and `announcements.yml` |

## Data

Accounts and logs use the WLN Supabase project (URL set at the top of `app/index WLN.html`). The two GitHub secrets the push jobs need are listed in [PUSH-SETUP.md](PUSH-SETUP.md).

## Updating

1. Edit `app/index WLN.html` or `screens/`.
2. Run `./build.sh` (needs Blood 0.0.28 and Node) and commit everything it changed. It sets the build number, so phones pick up the change without closing the app.
3. When a change is made in the Cleary app, make the same change here unless it's Cleary-only.

GitHub pauses scheduled jobs after 60 days with no commits. Any commit, or re-enabling the job in the Actions tab, turns it back on.

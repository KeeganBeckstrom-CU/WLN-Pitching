# WLN Pitching

The Walled Lake Northern Knights pitching app: throwing schedules, today's work, the clubhouse, LVC standings and coach announcements. Pitchers add it to their Home Screen.

**Live:** https://keeganbeckstrom-cu.github.io/WLN-Pitching/

It's kept feature-for-feature in step with the Cleary pitching app ([Cleary-PDP-s](https://github.com/KeeganBeckstrom-CU/Cleary-PDP-s)), in the Knights theme. Coach credit is "Coach Beck" only. Stats and leaderboards stay empty until the season.

## Files

| File | What it is |
|---|---|
| `index WLN.html` | The whole app (one file) |
| `index.html` | Sends the site address to `index WLN.html`, keeping anything after `?` or `#` (sign-in links use those) |
| `sw.js` | Offline support and push notifications |
| `version.json` | Newest build number; phones check it and reload themselves |
| `manifest.webmanifest`, icons | Home Screen install |
| `clubhouse.jpg`, `clubhouse-phone.jpg`, `tex/`, `fest/`, `lvc/` | Clubhouse art, textures, holiday banners, LVC team logos |
| `push/` | Supabase table setup (SQL) and `recap_core.mjs`, which the app uses for the weekly recap |

## Data

Accounts and logs use the shared Cleary + WLN Supabase project (URL set at the top of `index WLN.html`); WLN rows are tagged team `wln`.

Push notifications (2:10 PM weekday reminder, coach announcements, weekly recap) are sent from the **Cleary-PDP-s** repo, which reads the same database with `TEAM=wln`. This repo has no push jobs of its own.

## Updating

1. Edit `index WLN.html`.
2. Raise the build number in `version.json` (and the matching build in the app) so phones pick up the change without closing the app.
3. When a change is made in the Cleary app, make the same change here unless it's Cleary-only.


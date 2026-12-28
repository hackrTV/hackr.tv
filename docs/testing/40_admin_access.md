---
title: Admin Access + Dashboard
area: Admin
minutes: 12
---
# Admin Access + Dashboard (/root)

## Steps

1. Logged out: visit `/root`. → Denied (login redirect / 404), never
   admin content.
2. As the OPERATIVE (non-admin): `/root`. → Denied: back on the home
   page with "Admin privileges required" (on `/grid` instead once THE
   PULSE GRID part is open).
3. As admin: `/root`. → The dashboard is a console screen (the music
   screens' idiom): a `ROOT · ADMIN · /root · @alias` bar with
   `[>] SITE`, `// SYSTEM //` stat tiles (ONLINE lit green when anyone
   is on the grid, ARTISTS / TRACKS / LOGS / CODEX, the three MAIL
   counts), one `// SECTION //` rule per admin section (MUSIC, CONTENT,
   STREAMS, MODERATION, WORLD, SYSTEMS, HACKRS, META) of aligned
   `[TAG] Name  description` rows, then `// RECENT TRACKS //`,
   `// RECENT LOGS //` and `// ONLINE HACKRS //` ledgers numbered
   through, `// END OF LINE //` and the `>` prompt. No TuiCss window,
   table or button anywhere on it. The nav is one thin row (the public
   menu's height) — `/root` + your alias left, the sections right,
   Dashboard lit (tab tint + cyan bar); while data-audit flags are open
   a one-line `[!] RED FLAGS: n open | [>] VIEW ALL` strip sits flush
   under it (no strip at zero flags). Scroll the dashboard. → Nav +
   strip stay pinned at the top on desktop; under 768px they scroll
   away with the page.
4. The prompt: type `artists` + Enter. → `CONNECTING /root/artists ...`
   then a full load of the artists ledger. Back on `/root`, type `?`. →
   Every `[TAG]` on screen is listed, lowercase. Type the number of a
   recent track (`01`). → Its record screen opens. Type `nope`. →
   `UNKNOWN COMMAND`.
5. The admin nav lists every section (Dashboard, Music/, Logs, Codex,
   Handbook/, Streams, PulseWire, Emotes, Uplink, Grid/, Hackrs, Meta/ —
   Errors / Red Flags / Analytics / Overlays / World Feed / Parts /
   Redirects / Test Guide — and `[<] EXIT`; no arrow glyphs anywhere in the chrome).
   Hover each dropdown (the Grid menu fits a 900px-tall window and
   scrolls when it doesn't; Meta opens inward), then click through each
   top item once. → Every index page renders without error, and the
   section you are in is lit — inside a dropdown the current entry is
   barred too (Music/ → Artists on `/root/artists`); Hackrs lights
   Hackrs, not Grid/ (deep testing follows in later articles — this is
   the reachability sweep).
6. History: on `/root/artists` open an artist's `[HISTORY]` (or any
   versioned record's). → A console screen: the record's name in the
   bar with `[<] BACK` / `[EDIT]`, a VERSIONS readout, the
   `// VERSIONS //` ledger with a dim column-key row then
   `[NN] · CREATE / UPDATE / DESTROY · SOURCE · BY · WHEN · CHANGES`
   (each changed key as `key: old > new`, old struck red, new green;
   `+N more` past eight). Edit the record, save, come back. → A new
   `[01]` UPDATE row on top naming you under BY. A mission's history
   folds its objectives / rewards in as cyan `SOURCE` rows and the
   readout counts the child changes. Type `back` at the prompt. → The
   ledger.
7. No legacy screen left: Meta/ → Test Guide, then Test Guide's
   `[>] RUNS`. → Both are console screens — the guide as one `// AREA //`
   ledger per area numbered through (`[NN] · title over slug · the
   open run's STATUS · ~MIN`), a `// START A RUN //` form (or
   `// ACTIVE RUN //` naming the next article with `[>] CONTINUE` /
   `[>] RUN` while one is open), the runs as `[NN] · label over by /
   started · OPEN / COMPLETE · recorded · PASS · FAIL · DONE`. Open an
   article. → The console bar (`[<] PREV [>] NEXT [<] GUIDE`, also
   `prev` / `next` / `back` at the prompt) over the serif reading body with its numbered step
   cards and checkboxes, then — while a run is open — `// RECORD //`
   with `// NOTES //` and `[PASS] [FAIL] [BLOCKED] [SKIP]` /
   `[>] SKIP AHEAD`. A run's screen: `// RESULTS //` tiles,
   `[MARK RUN COMPLETE]` / `[DELETE RUN]` (confirming), `// FAILURES //`
   with the notes whole, `// ARTICLES //` numbered through. Outside the
   map editor no `/root` screen shows a TuiCss window, table or button
   (the old click-to-sort headers are gone with the tables; ledgers are
   server-ordered and FILTER finds).
8. Dev-tools gate: if DEV TOOLS are enabled in this environment the
   Hackrs link shows the warning state, the dashboard bar carries a
   `DEV TOOLS ON` badge and `// HACKRS //` lists `[SANDBOX] [NPC] [PAC]`;
   with the gate off none of the three appear and opening
   `/root/grid_breach_sandbox/new` bounces to `/root` with an `[ERR] DEV
   TOOLS DISABLED` reply under the bar. Confirm the expectation matches
   the environment (ON locally, OFF in prod).
9. Site parts: Meta/ → Parts (`/root/site_parts`, `parts` at any Meta
   prompt). → A console ledger of the sixteen switchable parts of the
   public site (hackr.fm, The.CyberPul.se, XERAEN, VIDZ, Schedule, The Codex, Hackr Handbook,
   Hackr Logs, Code, Timeline, The WIRE, Uplink, THE PULSE GRID,
   TACTICAL GRID, World Feed, Terminal): `[NN] · title over slug and
   what it covers · OPEN (green) / ADMINS ONLY (red) · [HISTORY]
   [CLOSE] / [OPEN]`, with the open / admins-only counts in the ON
   RECORD row. Keep a logged-out browser on `/codex`. `[CLOSE]` The
   Codex (a confirm asks first). → `[OK] The Codex closed to everyone
   but admins.`; the row reads ADMINS ONLY with `[OPEN]`. Reload the
   logged-out `/codex`. → "THE CODEX will open soon" inside the normal
   site chrome; as the OPERATIVE the same; as admin the codex renders
   under the amber ADMIN PREVIEW banner. `[OPEN]` it again. → The
   logged-out reload is the codex, and the admin's banner is gone. While
   it is closed the logged-out header menu has no Codex entry and its
   numbers close up (Logs takes Codex's number); the admin's menu keeps
   every entry. The per-part hidden states are in the area guides (10
   step 14 for home and the menu, 14 step 12 for the artists and VIDZ against music, 15
   step 13 for the player bar). `[HISTORY]` on the row. → The two
   flips as UPDATE rows, `enabled: true > false` then `false > true`,
   naming you under BY; no `[EDIT]` on this history, `back` returns to
   the ledger. TACTICAL GRID while THE PULSE GRID is closed: `[OPEN]`
   it. → Its row reads `ADMINS ONLY · VIA GRID` and `/grid/1337` stays
   closed to non-admins until the grid itself is opened; `[CLOSE]` it
   again to leave things as they were. Home, login / registration /
   identity and `/root` have no row: they are always on.

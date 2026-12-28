---
title: Home Page + Live Banner
area: Music & Player
minutes: 15
---
# Home Page + Live Banner

## Steps

1. Visit `/` logged out at desktop width. → The home console (2026-10-28):
   the ASCII banner sits at the LEFT with the status block beside it
   (SYSTEM / STATUS ● ONLINE / YEAR / SIGNAL / OPERATIVE ANONYMOUS ·
   [>] CONNECT / NEXT TX / LAST TX — the LAST TX title opens the
   recording on `/thecyberpulse/vidz/<id>` when the broadcast has a
   `vod_url`, marked `· VOD` at the end of the row; otherwise it opens
   `/schedule` like NEXT TX), then the welcome line, `// FEATURED
   ARTISTS //` and `// PLATFORM SERVICES //` as one aligned line per entry
   (`[TAG]  Name  description`), the `// TRANSMISSION READY //` rule and a
   `>` prompt. The lines flick on top to bottom in about a second; any
   key or click skips to the end. No centered logo above, no footer menu
   (dropped 2026-10-28; only the player bar is fixed at the bottom). No
   console errors.
2. Prompt: type `?` Enter → `COMMANDS: 0 1 2 fm vault codex logs
   schedule · clear` echoes under the rules (`grid` and `wire` join the
   list, and the rows, once those parts are open; an admin always has
   them); `xyzzy` Enter → `UNKNOWN
   COMMAND: xyzzy` in red; `clear` wipes the replies; `fm` Enter → `/fm`
   opens as a Turbo visit (a playing track keeps playing). On a phone the
   screen renders at once (no boot), the banner shrinks to fit, and each
   row stacks its description under the name.
3. Log in as the operative and revisit `/`. → Logged-in nav state (alias
   visible / grid entry present); the console's OPERATIVE line names
   `@alias` (ADMIN / OP badge for those roles) and an `[UPLINK]` row joins
   the services (`uplink` is now a prompt command).
4. **Stream offline state**: with no live stream, the live panel /
   banner is absent or shows the offline state.
5. **Go live** (admin browser): `/root` → Streams → create/start a
   stream marked live (or use the admin API `POST /api/admin/streams/go_live`).
   → In the operative's browser the live banner appears WITHOUT a manual
   reload (stream-status broadcast).
6. With the stream live, check the home live panel: embedded player and
   the **docked Uplink chat** beside/below it, the same height as the
   player (the log scrolls inside the panel; it never grows the row).
7. Type a message into the docked chat. → It appears in the log; also
   visible in the second browser's `/uplink` (dual-surface check).
8. Click the popout control (`[^]`) on the docked chat. → `/uplink/popout`
   opens in a slim window and receives new messages live.
9. End the stream from admin. → Banner/panel clears live in the
   operative's browser.
10. Watch-time credit: while the stream is live and the tab visible, stay
   2+ minutes, then check the operative's profile stats
   (`/wire/<alias>`) later for increased watch time. (Coarse check —
   exact seconds not required.)
11. **Theater mode**: with the stream live, click `[=] THEATER`. → The
    embed and the docked chat fill the whole viewport, the LIVE NOW bar
    is gone, and the chat log is full height. `[x] EXIT` (top right) or
    Esc returns to the normal layout.
12. **Notice placement**: every top notice — the LIVE NOW banner on other
    pages, the NEXT STREAM countdown on `/` when a stream is scheduled
    but not live, flashes, the login page's prerelease banner, ADMIN
    PREVIEW — renders fully visible directly below the header menu, never
    underneath it, as the same thin strip (~28px, small type) at desktop
    width; LIVE NOW keeps its green sweep and glow. Check logged out and
    logged in (the menu wraps to more rows) and at a narrow desktop
    width, where a long NEXT STREAM line wraps to two rows (expected).
13. **Popped-out Uplink**: with the stream live, click `[^]` on the docked
    chat (normal layout, then again from theater mode). → The inline chat
    disappears and the player widens into its space (fills the viewport
    in theater). Close the popout window → the inline chat returns within
    a couple of seconds.
14. **Closed site parts** (admin browser on `/root/site_parts`, article
    40 step 9; a logged-out browser and the operative's on `/`). In the
    default state the header menu has no WIRE entry and THE PULSE GRID
    dropdown holds no grid pages (`/terminal` `/login` `/register` logged
    out; `/terminal` `/identity` `/playlists` `/code` logged in), and the
    menu numbers run without a gap (logged out `0`–`8`, the operative
    `0`–`10`). `[CLOSE]` hackr.fm and reload `/`. → hackr.fm and FNet
    leave the menu and the numbers close up; The.CyberPul.se and
    XERAEN.net stay. `// FEATURED ARTISTS //` keeps only `[0]`
    The.CyberPul.se, the `[FM]` `[VAULT]` rows are gone, and the player
    bar is still in the page. `[CLOSE]` XERAEN. → XERAEN.net leaves the
    menu. `[CLOSE]` The.CyberPul.se. → Its dropdown keeps only `/vidz`,
    `// FEATURED ARTISTS //` is gone, the prompt hint no longer offers an
    artist index, and there is no player bar (`#player-bar` is not in
    the page). With hackr.fm open and The.CyberPul.se closed instead,
    the section lists Wavelength Zero as `[0]` and Voiceprint as `[1]`.
    `[CLOSE]` VIDZ too. → The.CyberPul.se leaves the menu and LAST TX opens
    `/schedule` with no `· VOD` mark. `[CLOSE]` The Codex, Hackr Logs and
    Schedule in turn. → Each row and menu entry goes (the home dropdown
    loses `/schedule`). `[CLOSE]` Terminal. → `/terminal` leaves the grid
    dropdown, and Ctrl+` or typing `/terminal` opens nothing. With a
    stream live, `[CLOSE]` Uplink and reload `/`. → The video with no
    chat column beside it, and no Uplink entry in the menu. The admin's
    own `/` shows every entry, row and panel throughout. `[OPEN]`
    everything again.

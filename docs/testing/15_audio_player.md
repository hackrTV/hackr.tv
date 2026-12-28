---
title: Audio Player Deep-Dive
area: Music & Player
minutes: 15
---
# Audio Player Deep-Dive

The permanent player is the highest-risk cross-cutting component. Beyond
the survival invariant (article 02), verify its controls end-to-end.

## Steps

1. Start a vault track. → Play/pause button flips to PAUSE; time
   advances; seek bar moves.
2. Pause, wait 3s, resume. → Resumes at the same position.
3. Drag the seek bar to ~80%. → Audio jumps; time display matches.
4. Adjust volume; then mute/unmute if present. → Takes effect
   immediately and persists across a Turbo navigation.
5. Queue panel: open it. → Shows current + upcoming tracks; click a
   queued track → jumps to it.
6. **Auto-advance**: seek near the end and let it finish. → Next track
   starts by itself (watchdog also recovers stalled advance — if
   playback ever freezes between tracks for >5s that's a FAIL).
7. **Crossfade/gapless via playlist settings**: play a playlist with a
   crossfade configured. → Transition honors it (no hard gap).
8. **Radio vs on-demand**: tune a radio station, then click a vault
   track. → Cleanly switches source; then back to radio.
9. **Now-playing publication**: while playing, hit
   `GET /api/overlay/now-playing` (curl or browser). → JSON shows your
   current track (the player POSTs state — this feeds OBS overlays).
10. **Cover art**: player bar + queue show covers; a track with no
    release cover shows the fallback, not a broken image.
11. Keyboard/media keys if wired (play/pause via media key). → Controls
    the player (best-effort; note behavior).
12. Kill the network briefly (devtools offline) mid-track, restore. →
    Player either continues from buffer or recovers on the next action;
    no wedged UI.
13. **Music closed** (admin on `/root/site_parts`; the operative's
    browser playing a vault track). The bar is rendered while hackr.fm,
    The.CyberPul.se or XERAEN is open, so `[CLOSE]` all three. → The operative's
    track keeps playing until they navigate; on their next menu click
    (say Codex) the bar is gone, the audio stops, the tab title is the
    page's own, Space starts nothing, and
    `GET /api/overlay/now-playing` no longer names the track. Their
    later pages have no bar and no console errors. The admin's bar stays
    and plays throughout. `[OPEN]` XERAEN only. → The operative's next page
    has the bar again (hidden until a track is started) with no
    `+ Playlist`; a track started from `/xeraen/releases/<slug>` plays
    in it, and the row's right-click menu has no playlist section.
    `[OPEN]` hackr.fm and reload. → `+ Playlist` and the menu's playlist
    section are back.

---
title: Artist Catalog — Releases, Trackz, Vidz
area: Music & Player
minutes: 15
---
# Artist Catalog (releases / trackz / vidz)

## Steps — releases

1. Visit `/system-rot/releases` (any band outside the console — XERAEN's
   and The.CyberPul.se's catalogs are the console, article 13 step 5). →
   Release index for the artist: released grid + coming-soon strip;
   registers a release-index view (achievement source) silently. Any
   artist in the DB resolves here, not only the routed slug list
   (`/synthia/releases`, article 13 step 12); an unknown slug 404s.
2. Open a release (`/system-rot/releases/<slug>`). → Detail page:
   cover, track list, disc length; play works.
3. A release whose tracks are all vault-hidden must 404 here; a
   coming-soon release renders but does not play. A release under
   another artist's slug (`/system-rot/releases/<an XERAEN release
   slug>`) → SIGNAL LOST 404, never the foreign release; same for
   `/<artist>/trackz/<another artist's track>`.
4. Numeric-id URL for the same release. → Also resolves (slug-or-id),
   still only within that artist's catalog.

## Steps — trackz

5. Open a track page (`/<artist>/trackz/<slug>`). → Track detail renders
   (cover, release link, duration); play works. (XERAEN's and
   The.CyberPul.se's track pages are the console — article 13 step 5.)
6. A track belonging to a coming-soon release. → Redirects to the
   release page instead of rendering.
7. Legacy `/trackz/:id` URL (old bookmark shape). → Redirects to the
   canonical artist-scoped page of the track's own artist (try a XERAEN
   track slug → `/xeraen/trackz/<slug>`); an unknown slug lands on
   `/thecyberpulse/trackz/<slug>` SIGNAL LOST.

## Steps — vidz (VODs)

8. Visit `/thecyberpulse/vidz`. → The VIDZ archive as a console screen
   (2026-10-29): `THE.CYBERPUL.SE · VIDZ · VISUAL TRANSMISSIONS` bar with
   `[<] TCP` / `[>] SCHEDULE`, ARCHIVE / LATEST rows, then `// ARCHIVE //`
   rows (`[01]`, a 64px YouTube thumb, the title, `date · artist ·
   LIVESTREAM`) — TCP's and XERAEN's streams that have a vod_url (no
   other artist's appear). Typing a row's number at the prompt opens it;
   an empty archive reads `NO RECORDINGS ARCHIVED YET`. Hovering a thumb
   opens the full-size frame beside it.
9. Open a VOD. → `/thecyberpulse/vidz/<id>`: bar (title · `THE.CYBERPUL.SE
   · VIDZ`, `● LIVESTREAM` badge when it was one, `[<] VIDZ`), ARTIST /
   RECORDED / FORMAT rows, `// PLAYBACK //` with the click-to-play embed,
   `// ALSO IN THE ARCHIVE //` rows (their numbers work at the prompt),
   destinations. While logged in, playing credits a VOD watch (feeds
   `vods_watched`) via the watch ping — check the network tab for the
   `POST /api/artists/<the stream's artist>/vods/<id>/watch` beacon
   (`xeraen` for an XERAEN recording). An unknown id is
   `// SIGNAL LOST //` with a 404.
10. Visit `/xeraen/vidz` and `/xeraen/vidz/<id>`. → Both redirect onto
    `/thecyberpulse/vidz…`; an XERAEN recording's page loads there.
11. From `/schedule`, click a past stream's `[VOD]` link. → Lands on the
    vidz page via Turbo (player survives).
12. **The.CyberPul.se, XERAEN, VIDZ and hackr.fm are separate site
    parts** (admin on `/root/site_parts`, a logged-out browser and the
    operative's beside it). `[CLOSE]` hackr.fm, leave the other three
    open. → Both artists stay in the header menu with `/root` `/bio`
    `/releases`; hackr.fm and FNet leave it. `/thecyberpulse`,
    `/xeraen`, their bios, release ledgers, release and track pages all
    load; `/fm`, `/vault`, `/f/net` and `/wavelength-zero` are "HACKR.FM
    will open soon". On those artist screens there is no `[>] VAULT`, no
    `[LISTEN]` row, no `[VAULT]` or `[FNET]` destination row (nor `[GRID]`
    while the grid is closed), and the prompt hint lists only the tags
    still shown; a release or track with no platform links has no
    `// FREQUENCIES //` rule at all. Play a track from
    `/xeraen/releases/<slug>`. → It plays in the player bar; the
    operative's bar has no `+ Playlist` and a right-click on the row
    offers Play / Go to Artist / Copy only. Let it run past 30 seconds
    as the operative. → `POST /api/tracks/<id>/play_credit` answers 204
    (403 for a track of any other artist), and opening `/xeraen/bio`
    posts `bio_viewed` with 204. `/trackz` and `/trackz/<slug>` still
    redirect to the artist's pages. `[CLOSE]` XERAEN. → `/xeraen*` is
    "XERAEN will open soon", XERAEN.net leaves the menu, and on
    `/thecyberpulse` the HOSTS row reads XERAEN as plain text with no
    `[XERAEN]` destination row; The.CyberPul.se is untouched. `[OPEN]`
    XERAEN, `[CLOSE]` The.CyberPul.se, leave VIDZ open. → The menu's
    The.CyberPul.se dropdown holds only `/vidz`; `/thecyberpulse/vidz`
    and a recording page load and play, with no `[<] TCP` in the bar, no
    `[TCP]` `[BIO]` `[RELEASES]` rows and the recording's ARTIST as
    plain text; `/xeraen/vidz` still redirects there. `[OPEN]`
    The.CyberPul.se and `[CLOSE]` VIDZ. → The dropdown keeps `/root`
    `/bio` `/releases` and loses `/vidz`; `/thecyberpulse/vidz` is "VIDZ
    will open soon"; the VIDZ status row and `[VIDZ]` destination on
    `/thecyberpulse` and the `[▶ VIDEO]` / `[VOD]` links on the catalog
    screens are gone, while the `[VOD]` links on `/schedule` stay and
    lead to that page. `[OPEN]` hackr.fm and `[CLOSE]` XERAEN. → The
    vault still lists and plays XERAEN's tracks and credits them; "Go to
    Artist" leads to "XERAEN will open soon". As admin every row and
    link is present throughout. `[OPEN]` everything again.

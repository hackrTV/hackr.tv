---
title: World Event Feed
area: Social & Comms
minutes: 5
---
# World Event Feed (/feed)

## Steps

1. Check the switch first: `/root` → Meta/ → Parts, the `World Feed`
   row (`/root/world_event_feed` shows a `HIDDEN` badge while it is
   closed and links there). While it reads ADMINS ONLY, `/feed` in a
   logged-out browser is the "WORLD FEED will open soon" page (not a
   redirect home), `GET /api/world_events` answers 403, and as admin
   `/feed` renders under the ADMIN PREVIEW banner — verify, then
   `[OPEN]` it for the rest.
2. Visit `/feed`. → Event stream renders (population simulator output +
   real events), newest first, styled lines.
3. Leave it open; in the grid terminal (other browser) unlock an
   achievement or trigger a public event (level up, mission complete).
   → The event line appends LIVE without a reload.
4. Admin push: `/root` → World Feed → create a manual event (or
   `POST /api/admin/world_events` with the Bearer token). → Appears
   live in the open `/feed`.
5. `GET /api/world_events` returns recent events as JSON (feeds the
   HUD app, which also follows `WorldEventFeedChannel` live).

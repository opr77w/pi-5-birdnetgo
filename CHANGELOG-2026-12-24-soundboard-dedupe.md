# Soundboard: one card per species (24/12/2026)

## What changed

The soundboard main page (`http://pi-5-birdnetgo.local:3000`) now shows one card
per species, ordered by each species' most recent detection, newest first.

| | Before | After |
|---|---|---|
| Detections fetched from BirdNET-Go | 10 | 200 (`FETCH_LIMIT`) |
| Dedupe key | species per calendar day | species only |
| Cards shown | up to 10, often 3 to 6 | up to 10 species (`MAX_SPECIES`) |
| Order | API order | sorted explicitly by date and time, newest first |

## Why

With only 10 detections fetched, a repetitive bird used most of the slots: at
15:40 on 24/12/2026 the last 10 detections held 3 species. TTW asked for
de-duped detections, most recent first, one per species.

## Known limit

The page looks at the last 200 detections, not a time window. On 24/12/2026
that covered about 1 h 40 min and 12 species (500 detections: about 4 h,
14 species). In a busy period dominated by a few species the page can show
fewer than 10 cards. Raise `FETCH_LIMIT` in `app/page.tsx` if that bites.

A species last heard on an earlier day still appears, with that day's date,
if it falls inside the last 200 detections.

## Where

- Repo: opr77w/birdnet-soundboard, commit `71ee0ea`, file `app/page.tsx`.
- Deploy: `sudo systemctl restart birdnet-soundboard.service` on pi-5-birdnetgo
  (pulls, rebuilds, restarts the container).
- Rollback: `git revert 71ee0ea`, push, restart the service.

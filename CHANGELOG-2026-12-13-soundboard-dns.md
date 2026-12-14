# 13–14/12/2026: Soundboard cross-check DNS fix, buildx plugin

## Fault

The Soundboard `/crosscheck` page (BirdNET-Go vs nearby BirdWeather stations) showed "Cross-check failed: TypeError: fetch failed". `/api/crosscheck` returned 502 after about 10 s.

The `birdnet-soundboard` container could not resolve `app.birdweather.com` (`EAI_AGAIN`), while the Pi and the `birdnet-go` container resolved it normally. The container's `/etc/resolv.conf` was empty. It runs with `--network host`, so Docker gives it a copy of the Pi's `/etc/resolv.conf`; NetworkManager rewrote that file at 08:14 UTC on 13/12 (likely a Wi-Fi reconnect) and the container was left with an empty copy.

BirdNET-Go detection, BirdWeather uploads and the weekly `birdnet-crosscheck` timer were not affected.

## Fix

- 13/12: `docker restart birdnet-soundboard` restored DNS; cross-check working again.
- Permanent fix in [opr77w/birdnet-soundboard](https://github.com/opr77w/birdnet-soundboard) `deploy.sh` (commit `af2972f`): the container mounts a static `/etc/birdnet-soundboard/resolv.conf` read-only over `/etc/resolv.conf`. `--dns` is not allowed with host networking. `deploy.sh` stops before removing the old container if the file is missing.
- `/etc/birdnet-soundboard/resolv.conf` on this Pi: `nameserver 192.168.4.1`, `nameserver 1.1.1.1` (fallback). Restoring the Pi from Timeshift brings it back; a fresh build needs it created before running `birdnet-soundboard.service`.
- 14/12: redeployed via `birdnet-soundboard.service`; container mount and DNS confirmed, `/api/crosscheck` HTTP 200 in 1.5 s.

## buildx plugin

Each `docker build` logged `fork/exec /usr/local/lib/docker/cli-plugins/docker-buildx: exec format error`. That file was 9 bytes ("Not Found"), left by a failed download on 23/11/2026, and it shadowed the working Debian `docker-buildx` package (0.13.1, `/usr/libexec/docker/cli-plugins`). Moved to `/usr/local/lib/docker/docker-buildx.broken-20261214`; `docker buildx version` now works and builds no longer log the error. `docker-compose` in the same folder is a real binary and was left alone.

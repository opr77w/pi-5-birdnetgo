# pi-5-birdnetgo

Garden BirdNET node. Raspberry Pi 5 with NVMe, same USB sound card (Clippy EM272 into C-Media `0d8c:0014`) and position as the original Pi 4 build. Live since the 09/11/2026 cutover from `pi-4-birdnet`; see [CUTOVER.md](CUTOVER.md) for what moved and when.

## Network and access

| | |
|---|---|
| Hostname | `pi-5-birdnetgo` (`pi-5-birdnetgo.local`) |
| IP | Wired `192.168.7.44` (eth0, preferred route since 30/12/2026; no fixed IP on the UniFi UCG yet). Wi-Fi `192.168.7.228` (fallback; fixed on the UCG) |
| User | `pi`, passwordless sudo, key auth from the MacBook |
| Fleet | `PI-FLEET/hosts.json` |
| Web UI | `http://pi-5-birdnetgo.local:8080` |
| Frame kiosk | `http://pi-5-birdnetgo.local:8081` (Fugleramme) |

## Audio sources

- **Sound Card 1:** garden mic on the local USB card.
- **Workshop RTSP:** `rtsp://192.168.7.229:8554/birdmic` from [`pi-4-rtsp`](../PI-4-RTSP/). Addressed by reserved IP, not `pi-4-rtsp.local`, since 30/11/2026 (see [CHANGELOG-2026-11-30-workshop-rtsp.md](CHANGELOG-2026-11-30-workshop-rtsp.md)).

## Storage

- NVMe via the Pi 5 M.2 HAT. BirdNET-Go config, DB, models and clips all at `/srv/birdnet-go-app` and `/mnt/birdnet-go/external` (same paths as the Pi 4's USB layout, so the units didn't change). Live DB, WAL and SHM are excluded from backups; `birdnet-db-snapshot` takes a consistent `sqlite3 .backup` at 11:45 for the 12:00 Timeshift run. See [CHANGELOG-2026-11-06-storage.md](CHANGELOG-2026-11-06-storage.md).
- Bootloader `BOOT_ORDER=0xf461` (SD first, then NVMe): pull the SD to boot NVMe.

## Backup and restore

Timeshift only — no bare-metal image. Daily (5), weekly (3), monthly (2) snapshots, mirrored to the Synology by `timeshift-to-nas` at 05:00. Clips go separately via `birdnet-clips-to-nas` (rsync, 03:30). Full restore procedure in [RESTORE.md](RESTORE.md).

`timeshift-to-nas`, its units and `pi-notify` are the shared copies in [`PI-FLEET/backup/`](../PI-FLEET/backup/) (synced 29/11/2026). The unused `pi-image-to-nas` script and units left over from the Pi 4 build were moved to `/root/retired-20261129/` on 29/11/2026.

## What's in this repo

| Path | What |
|---|---|
| `birdnet-go.service` | BirdNET-Go systemd unit (Docker, `/srv/birdnet-go-app` paths) |
| `birdnet-crosscheck{,.service,.timer}` | Weekly cross-check against the BirdWeather station (Mon 07:40) |
| `birdnet-clips-to-nas{,.service,.timer}` | Daily rsync of clips to the NAS (03:30) |
| `birdnet-db-snapshot{,.service,.timer}` | Daily consistent DB copy before Timeshift (11:45) |
| `timeshift-exclude.json` | Timeshift exclusions (live DB/WAL/SHM, HLS tmpfs, caches) |
| `zz-persistent.conf` | The Pi 4's persistent journald file. Never installed on the Pi 5; superseded by the `50-persistent.conf` below |
| `config/etc/systemd/journald.conf.d/50-persistent.conf` | Persistent journald, capped at 300 MB (30/12/2026) |
| `config/etc/systemd/system/birdnet-soundboard.service` | Soundboard deploy unit (pull is non-fatal since 30/12/2026) |
| `config/usr/local/sbin/wifi-watchdog.sh`, `config/etc/systemd/system/wifi-watchdog.{service,timer}` | Restarts Wi-Fi after 3 failed gateway checks on wlan0 (30/12/2026) |
| `config/birdnet-go/config.yaml` | BirdNET-Go runtime config (locale, retention, thresholds, Workshop RTSP source). Secrets redacted; other sections may lag the live file |
| `config/fugleramme/frame.env` | Fugleramme frame env (`DETECTOR_URL`, port 8081) |
| `config/etc/modprobe.d/alsa-birdnet.conf` | Pin USB card to ALSA index 0 by vendor/product ID |
| `config/etc/nut/{nut,upsmon}.conf` | NUT secondary of `pi-4-netutil.local` (Eaton 3S 550) |
| `config/etc/pi-notify.conf` | HA webhook used by the timers on failure (URL redacted; the script is in `PI-FLEET/backup/`) |
| `config/etc/sudoers.d/010_pi-nopasswd` | `pi` passwordless sudo, `verifypw = any` |
| `diagrams/estate_*` | Estate diagram (BirdNET node, UPS shutdown, backups). Dates from the Pi 4 build; still largely accurate |
| `reports/crosscheck-*` | Weekly cross-check reports |
| `CUTOVER.md`, `RESTORE.md` | 09/11/2026 cutover log; Timeshift restore procedure |
| `archive/pi-4/` | Pi 4-specific config and the original PI-4-BIRDNET README, kept for reference (pi-image-to-mac backups, USB-stick fstab, Pi 4 audio-off boot config, pre-06/11 service unit, Argon ONE case notes) |

## Soundboard

`birdnet-soundboard` (repo [opr77w/birdnet-soundboard](https://github.com/opr77w/birdnet-soundboard), checked out at `/home/pi/birdnet-soundboard`) runs on port 3000 with `--network host`. `birdnet-soundboard.service` pulls, rebuilds and restarts it via `deploy.sh`; secrets come from `/home/pi/.secrets/soundboard.env` (not in any repo). The repo is private: the Pi pulls over SSH with a read-only deploy key, `/home/pi/.ssh/birdnet-soundboard-deploy` (see [CHANGELOG-2026-12-30-soundboard-deploy-key.md](CHANGELOG-2026-12-30-soundboard-deploy-key.md)). The container's DNS is pinned by `/etc/birdnet-soundboard/resolv.conf`, which must exist before deploying. See [CHANGELOG-2026-12-13-soundboard-dns.md](CHANGELOG-2026-12-13-soundboard-dns.md). The main page shows one card per species (latest detection, newest first, up to 10 species from the last 200 detections); see [CHANGELOG-2026-12-24-soundboard-dedupe.md](CHANGELOG-2026-12-24-soundboard-dedupe.md).

## Operations

```
systemctl status birdnet-go
journalctl -u birdnet-go -f
docker logs birdnet-go
systemctl list-timers | grep -E 'birdnet|timeshift'
```

## Open items

- Set a fixed IP for 192.168.7.44 on the UCG.
- Test restore to an SD card (see [RESTORE.md](RESTORE.md)).
- Decide whether the Argon ONE V2 case (installed on the Pi 4 on 06/11/2026) is moving to the Pi 5. If yes, promote `archive/pi-4/argononed.conf` and `archive/pi-4/CHANGELOG-2026-11-06-argon.md` back up and re-install the Argon daemon on the Pi 5.
- Set a web UI password before any remote exposure.

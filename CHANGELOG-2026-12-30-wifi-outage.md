# 30/12/2026: Wi-Fi outage, wired link, persistent journal, Wi-Fi watchdog

## Fault

The Fugleramme frame (`pi-0-frame`) showed "offline". The frame was fine: this Pi dropped off Wi-Fi at 01:48 and did not rejoin for 14.5 hours, until a power cycle at about 16:14.

- `pi-4-rtsp` logged "reader is too slow" on the Workshop RTSP session from 01:44, then an i/o timeout at 01:48:14.
- No reply on 192.168.7.228 from the Mac, the frame or `pi-4-rtsp`; no mDNS answer.
- BirdNET-Go kept detecting from the garden mic throughout (97 detections in the 13:00 hour, 140 at 14:00, 100 at 15:00), so the host was up and only the network was down.
- Cause not found. The journal was volatile (RAM only, the Pi OS default), so the power cycle wiped it. `zz-persistent.conf` in this repo was the Pi 4's file and had never been installed here: `/etc/systemd/journald.conf.d/` did not exist.

Not checked: BirdWeather uploads and the Workshop RTSP source during the outage (both need the network).

## Changes

- **Wired.** Ethernet connected 30/12/2026: `eth0` 192.168.7.44 (MAC `2c:cf:67:e3:d8:24`), route metric 100, so it is the preferred path. Wi-Fi stays up as the fallback on 192.168.7.228 (MAC `2c:cf:67:e3:d8:25`, fixed on the UniFi UCG). DHCP and reservations are on the UCG now, not eero.
- **Persistent journal.** `/etc/systemd/journald.conf.d/50-persistent.conf` (`Storage=persistent`, `SystemMaxUse=300M`); sorts after the stock `40-rpi-volatile-storage.conf`. Copy in `config/etc/systemd/journald.conf.d/`.
- **Wi-Fi watchdog.** `wifi-watchdog.timer` runs `/usr/local/sbin/wifi-watchdog.sh` every minute: it pings the wlan0 gateway through wlan0 and, after 3 failed checks in a row, turns the Wi-Fi radio off and on with `nmcli`. Logs under the `wifi-watchdog` tag. Copies in `config/`.
- **Frame.** `pi-0-frame` now reads this Pi at `http://192.168.7.44:8080` instead of `pi-5-birdnetgo.local` (see `PI-FLEET/pi-0-frame.md`).

## Follow-ups

- **NAS backups were broken by the wired link.** With the wired route preferred, this Pi reaches the DiskStation from 192.168.7.44, and DSM only allows 192.168.7.228: `mount.nfs: access denied by server` on `/mnt/netbackup` (tested 16:33). `birdnet-clips-to-nas` (03:30) and `timeshift-to-nas` (05:00) will fail. Fix: add 192.168.7.44 to DSM > Shared Folder > NetBackup > NFS Permissions. **Done 30/12/2026:** permission added; mount, root write and delete re-tested from 192.168.7.44. The newest snapshot on the NAS was then 28/12/2026 15:00, because the 05:04 mirror on 30/12 ran during the outage.
- Set a fixed IP for 192.168.7.44 on the UCG. The frame and the NFS permission both depend on it.
- `birdnet-soundboard.service` failed at boot: `git pull` over HTTPS cannot authenticate (`could not read Username for 'https://github.com'`). The container is up, so the Soundboard works, but it is not pulling updates. Fixed the same day: see [CHANGELOG-2026-12-30-soundboard-deploy-key.md](CHANGELOG-2026-12-30-soundboard-deploy-key.md).

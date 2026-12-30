# 30/12/2026: Soundboard deploy key; the 24/12 de-dupe goes live

## Fault

`birdnet-soundboard.service` failed at boot on 30/12/2026: `fatal: could not read Username for 'https://github.com'`. The repo [opr77w/birdnet-soundboard](https://github.com/opr77w/birdnet-soundboard) is private, the Pi's remote was HTTPS, and the Pi had no stored GitHub credential and no SSH key, so every unattended `git pull` failed. The container still came up through its own `unless-stopped` restart policy.

Because of this, the one-card-per-species change (commit `71ee0ea`, 24/12/2026) had never deployed. The Pi was still on `af2972f` with the image built on 14/12/2026.

## Fix

- Read-only deploy key for this Pi: `/home/pi/.ssh/birdnet-soundboard-deploy` (ed25519, no passphrase). Public half added to the repo on GitHub under Settings > Deploy keys, without write access.
- Remote switched to `git@github.com:opr77w/birdnet-soundboard.git`. The checkout uses only that key: `git config core.sshCommand "ssh -i /home/pi/.ssh/birdnet-soundboard-deploy -o IdentitiesOnly=yes -o BatchMode=yes"`.
- Unit: `ExecStartPre` pull made non-fatal (`-` prefix). Original at `/etc/systemd/system/birdnet-soundboard.service.bak-20261230`; current copy in `config/etc/systemd/system/`.
- `sudo systemctl restart birdnet-soundboard.service` at 16:59: pulled `71ee0ea`, rebuilt, restarted. Service active, no failed units, `/` and `/api/crosscheck` HTTP 200, `/api/detections?limit=200` returns 200 items.

Not checked in a browser: the cards render client-side, so the one-per-species layout was confirmed from the deployed code (`FETCH_LIMIT = 200`, `MAX_SPECIES = 10`), not from the rendered page.

## deploy.sh: failed pull no longer stops the script

`deploy.sh` ran its own `git pull` under `set -e`, so a boot with no route to GitHub would still have marked the unit failed. Fixed in the soundboard repo, commit `e36b97a`: if the pull fails and the container is already running, the script leaves it alone and exits 0; if there is no container, it builds from the local checkout.

Deployed 17:02 on 30/12/2026. Tested on the Pi by running `deploy.sh` with git's transport forced to fail (`GIT_SSH_COMMAND=/bin/false`): exit 0, container untouched, UI and `/api/crosscheck` HTTP 200.

## Restore note

The key lives in `/home/pi/.ssh`, inside Timeshift, so a snapshot restore brings it back. On a fresh build without the snapshot, generate a new key and add it as a deploy key.

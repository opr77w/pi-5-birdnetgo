# 30/11/2026: Workshop RTSP source

## Fault

The Workshop RTSP source stopped receiving audio at 13:48 UTC. Two causes, both on pi-4-rtsp:

1. A new USB sound card was fitted, and `mediamtx` was still addressing the old card by ALSA name, so the stream never came up. Fixed on pi-4-rtsp; see `PI-4-GENERAL/CHANGELOG-2026-11-30-soundcard.md`.
2. After the reboot, avahi on pi-4-rtsp hit a name conflict and advertised `pi-4-rtsp-2.local`. BirdNET-Go's URL used `pi-4-rtsp.local`, which no longer resolved (`Failed to resolve hostname` from inside the container; the same URL by IP worked).

## Fix

- `/srv/birdnet-go-app/config/config.yaml`: Workshop RTSP `url` changed from `rtsp://pi-4-rtsp.local:8554/birdmic` to `rtsp://192.168.7.229:8554/birdmic` (eero reservation). Original kept on the Pi as `config.yaml.bak-20261130`.
- `birdnet-go` container restarted 16:18 UTC; healthy. Workshop RTSP analysis resumed 16:19 UTC.
- The repo copy of `config/birdnet-go/config.yaml` now includes the Workshop RTSP stream entry (it previously had `streams: []`). Only the `rtsp.streams` block was updated; other sections of the repo copy may lag the live file.

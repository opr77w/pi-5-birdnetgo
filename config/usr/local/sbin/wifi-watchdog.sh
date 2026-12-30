#!/bin/bash
# Added 30/12/2026. Restarts Wi-Fi if wlan0 cannot reach its gateway for 3 consecutive checks (about 3 min).
STATE=/run/wifi-watchdog.fails
GW=$(ip route show default dev wlan0 2>/dev/null | awk '/default/{print $3; exit}')
if [ -n "$GW" ] && ping -I wlan0 -c 3 -W 3 -q "$GW" >/dev/null 2>&1; then
  rm -f "$STATE"; exit 0
fi
N=$(( $(cat "$STATE" 2>/dev/null || echo 0) + 1 ))
echo "$N" > "$STATE"
logger -t wifi-watchdog "wlan0 gateway check failed ($N/3), gw='${GW:-none}'"
if [ "$N" -ge 3 ]; then
  logger -t wifi-watchdog "restarting Wi-Fi radio"
  nmcli radio wifi off; sleep 5; nmcli radio wifi on
  rm -f "$STATE"
fi

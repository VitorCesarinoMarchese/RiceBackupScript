#!/bin/bash
PLAYER="spotify"
last=""

while true; do
  now=$(playerctl --player="$PLAYER" metadata --format "{{title}} - {{artist}}" 2>/dev/null)
  if [ "$now" != "$last" ]; then
    pkill -RTMIN+9 waybar
    last="$now"
  fi
  sleep 0.3
done

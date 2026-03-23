#!/bin/bash

# --- CONFIG ---
FORMAT_FILE="/tmp/waybar_spotify_format"

# --- Read current format setting ---
[ ! -f "$FORMAT_FILE" ] && echo "0" >"$FORMAT_FILE"
read -r FORMAT <"$FORMAT_FILE"

# --- Get first available player (spotify, firefox, vlc, etc.) ---
# PLAYER=$(playerctl --list-all 2>/dev/null | head -n 1)
PLAYER="spotify"

# ---- Click handlers (called via args from Waybar) ----
case "$1" in
playpause)
  [ -n "$PLAYER" ] && playerctl --player="$PLAYER" play-pause
  exit 0
  ;;
next)
  [ -n "$PLAYER" ] && playerctl --player="$PLAYER" next
  exit 0
  ;;
previous)
  [ -n "$PLAYER" ] && playerctl --player="$PLAYER" previous
  exit 0
  ;;
toggle)
  echo "$(((FORMAT + 1) % 2))" >"$FORMAT_FILE"
  # Refresh Waybar if you set "signal": 9 in the module
  pkill -RTMIN+9 waybar 2>/dev/null
  exit 0
  ;;
esac

# --- No player running ---
if [ -z "$PLAYER" ]; then
  echo '{"text": "󰎊", "class": "music"}'
  exit 0
fi

# --- Check player status ---
status="$(playerctl --player="$PLAYER" status 2>/dev/null)"

if [ -z "$status" ]; then
  echo '{"text": "󰝛", "class": "music"}'
  exit 0
fi

# --- Choose metadata format ---
if [ "$FORMAT" -eq 0 ]; then
  META="{{ trunc(title,25) }} - {{ trunc(artist,25) }}"
else
  META="{{ trunc(title,25) }} - {{ trunc(album,25) }}"
fi

# --- Set icon based on status ---
if [ "$status" = "Playing" ]; then
  ICON=" "
else
  ICON=" "
fi

# --- Get metadata ---
output="$ICON$(playerctl metadata --player="$PLAYER" --format "$META" 2>/dev/null)"

# --- Escape quotes for JSON ---
output=$(echo "$output" | sed 's/"/\\"/g')

# --- Output JSON for Waybar ---
echo "{\"text\": \"$output\", \"tooltip\": \"${PLAYER^} Status\", \"class\": \"music\"}"

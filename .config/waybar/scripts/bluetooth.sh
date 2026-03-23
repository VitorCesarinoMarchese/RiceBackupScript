#!/bin/bash

BLUETOOTHSHOW=$(echo "show" | bluetoothctl --timeout 5)
BLUETOOTHCONNECTED=$(echo "devices Connected" | bluetoothctl --timeout 3)

if [ -z "$BLUETOOTHSHOW" ]; then
  echo '{"text": " Error", "class": "off"}'
  exit 1
fi

if echo "$BLUETOOTHSHOW" | grep -q "Powered: yes"; then
  if echo "$BLUETOOTHCONNECTED" | grep -q "Device"; then
    echo '{"text": "On 󰂱", "class": "connected"}'
  else
    echo '{"text": "On ", "class": "on"}'
  fi
else
  echo '{"text": "Off 󰂲", "class": "off"}'
fi

#!/bin/bash
# Stops Shift Dictate and removes it from login items. Delete the folder afterwards.
PLIST="$HOME/Library/LaunchAgents/com.ultimateconductor.shiftdictate.plist"
launchctl bootout "gui/$(id -u)" "$PLIST" >/dev/null 2>&1 || true
rm -f "$PLIST"
pkill -f "dictate_mac.py" || true
echo "Shift Dictate stopped and removed from login. You can now delete this folder."

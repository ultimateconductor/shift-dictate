#!/bin/bash
# Shift Dictate for macOS - one-time setup. Run:  bash setup.sh
set -e
cd "$(dirname "$0")"
DIR="$(pwd)"
APP="$DIR/Shift Dictate.app"
PLIST="$HOME/Library/LaunchAgents/com.ultimateconductor.shiftdictate.plist"

PY=""
for c in python3.13 python3.12 python3.11 python3.10 python3; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' 2>/dev/null; then
    PY="$(command -v "$c")"; break
  fi
done
if [ -z "$PY" ]; then
  echo "Python 3.10+ not found. Install Python 3.12 from python.org, then run this again."
  open "https://www.python.org/downloads/macos/"
  exit 1
fi
echo "Using $PY"

echo "Installing packages (a few minutes)..."
"$PY" -m venv .venv
.venv/bin/python -m pip install -q --upgrade pip
.venv/bin/python -m pip install -q -r requirements.txt

[ -f api_key.txt ] || echo "PASTE-YOUR-ANTHROPIC-API-KEY-HERE" > api_key.txt
[ -f words.txt ] || echo "Claude" > words.txt

echo "Building Shift Dictate.app..."
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Shift Dictate</string>
  <key>CFBundleDisplayName</key><string>Shift Dictate</string>
  <key>CFBundleIdentifier</key><string>com.ultimateconductor.shiftdictate</string>
  <key>CFBundleExecutable</key><string>ShiftDictate</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleVersion</key><string>1.0</string>
  <key>LSUIElement</key><true/>
  <key>NSMicrophoneUsageDescription</key><string>Shift Dictate listens while you hold Left Shift and turns your speech into text.</string>
</dict></plist>
EOF
cat > "$APP/Contents/MacOS/ShiftDictate" <<EOF
#!/bin/bash
cd "$DIR"
exec "$DIR/.venv/bin/python" "$DIR/dictate_mac.py"
EOF
chmod +x "$APP/Contents/MacOS/ShiftDictate"
codesign --force --deep -s - "$APP" >/dev/null 2>&1 || true

echo "Setting it to start at login..."
mkdir -p "$HOME/Library/LaunchAgents"
cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.ultimateconductor.shiftdictate</string>
  <key>ProgramArguments</key><array><string>/usr/bin/open</string><string>-a</string><string>$APP</string></array>
  <key>RunAtLoad</key><true/>
</dict></plist>
EOF
launchctl bootout "gui/$(id -u)" "$PLIST" >/dev/null 2>&1 || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"

echo
echo "Done. Shift Dictate is starting (look for 🎙 in the menu bar)."
echo
echo "macOS will ask for permissions. Allow 'Shift Dictate' for:"
echo "  1. Microphone"
echo "  2. Input Monitoring  (to notice Left Shift)"
echo "  3. Accessibility     (to paste the text)"
echo "If it isn't listed, click + in that settings page and choose:"
echo "  $APP"
echo "Then click 🎙 > Restart."
open "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent" || true

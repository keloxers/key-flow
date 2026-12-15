#!/bin/zsh
# Cleanly uninstalls KeyFlow from macOS.
# Usage:
#   ./uninstall.sh          # Removes app, LaunchAgents, and engine binary (preserves models & recordings)
#   ./uninstall.sh --purge  # Also deletes ~/Library/Application Support/KeyFlow (models, recordings, settings)
set -euo pipefail

PURGE=0
for arg in "$@"; do
  case "$arg" in
    --purge) PURGE=1 ;;
    -h|--help)
      echo "Usage: ./uninstall.sh [--purge]"
      exit 0
      ;;
  esac
done

UID_NUM="$(id -u)"
APP_SUPPORT="$HOME/Library/Application Support/KeyFlow"
LAUNCH_AGENTS="$HOME/Library/LaunchAgents"

echo "Stopping KeyFlow app and local Whisper engine..."
osascript -e 'tell application "KeyFlow" to quit' >/dev/null 2>&1 || true
pkill -x KeyFlow >/dev/null 2>&1 || true

launchctl bootout "gui/${UID_NUM}/com.keyflow.app" >/dev/null 2>&1 || true
launchctl bootout "gui/${UID_NUM}/com.keyflow.whisper" >/dev/null 2>&1 || true
pkill -f "key-whisper-fast" >/dev/null 2>&1 || true

rm -f "$LAUNCH_AGENTS/com.keyflow.app.plist"
rm -f "$LAUNCH_AGENTS/com.keyflow.whisper.plist"
rm -f /tmp/key-whisper-fast.sock /tmp/key-whisper-abort.sock
rm -rf /Applications/KeyFlow.app
rm -rf "$APP_SUPPORT/bin"

if [[ "$PURGE" -eq 1 ]]; then
  rm -rf "$APP_SUPPORT"
  echo "✅ KeyFlow completely uninstalled and all local models/recordings removed."
else
  echo "✅ KeyFlow uninstalled."
  echo "   Local models, settings, and recordings were preserved in:"
  echo "   $APP_SUPPORT"
  echo "   Run './uninstall.sh --purge' to delete them as well."
fi

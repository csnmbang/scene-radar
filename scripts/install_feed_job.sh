#!/bin/bash
# Install (or remove) the daily Beatport-feed job on this Mac.
#
#   scripts/install_feed_job.sh              install and start it
#   scripts/install_feed_job.sh uninstall    stop it and remove it
#
# The job runs scripts/refresh_beatport_feed.sh at 06:30, 12:30 and 18:30, and
# at login. Log: ~/Library/Logs/scene-radar-feed.log
set -euo pipefail

LABEL="com.scene-radar.beatport-feed"
AGENT="$HOME/Library/LaunchAgents/$LABEL.plist"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
DOMAIN="gui/$(id -u)"

# Safe to call whether or not the job is loaded.
launchctl bootout "$DOMAIN/$LABEL" 2>/dev/null || true

if [ "${1:-}" = "uninstall" ]; then
  rm -f "$AGENT"
  echo "Removed $LABEL."
  exit 0
fi

mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
sed -e "s|__REPO__|$REPO|g" -e "s|__HOME__|$HOME|g" \
  "$REPO/scripts/$LABEL.plist.template" > "$AGENT"
plutil -lint "$AGENT" >/dev/null

launchctl bootstrap "$DOMAIN" "$AGENT"
echo "Installed $LABEL (06:30 / 12:30 / 18:30 and at login)."
echo "Log:       $HOME/Library/Logs/scene-radar-feed.log"
echo "Remove:    $REPO/scripts/install_feed_job.sh uninstall"

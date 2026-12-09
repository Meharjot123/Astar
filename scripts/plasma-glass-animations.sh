#!/usr/bin/env bash
# Safe, reversible KWin animation + built-in blur setup for KDE Plasma 6.
# Run as your normal desktop user; never with sudo.
set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
KWINRC="$CONFIG_HOME/kwinrc"
STATE_DIR="$STATE_HOME/plasma-glass-setup"
LATEST_BACKUP="$STATE_DIR/latest-backup"

usage() {
  cat <<'EOF'
Usage:
  ./scripts/plasma-glass-animations.sh          Apply the suggested settings
  ./scripts/plasma-glass-animations.sh --restore Restore the most recent backup

This changes only your user's KWin settings. It does not install themes or edit
panels. Run it from your Plasma desktop account, not with sudo.
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

if ! command -v kwriteconfig6 >/dev/null 2>&1; then
  echo "Error: kwriteconfig6 was not found. This script is for KDE Plasma 6." >&2
  exit 1
fi

mkdir -p "$CONFIG_HOME" "$STATE_DIR"

if [[ "${1:-}" == "--restore" ]]; then
  if [[ ! -f "$LATEST_BACKUP" ]]; then
    echo "No backup record found at $LATEST_BACKUP" >&2
    exit 1
  fi
  backup="$(<"$LATEST_BACKUP")"
  if [[ ! -f "$backup" ]]; then
    echo "The recorded backup does not exist: $backup" >&2
    exit 1
  fi
  cp -p "$backup" "$KWINRC"
  echo "Restored KWin settings from: $backup"
  if command -v qdbus6 >/dev/null 2>&1 && [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    qdbus6 org.kde.KWin /KWin reconfigure || true
  else
    echo "No active desktop D-Bus session found; sign out and back in to reload KWin."
  fi
  echo "If the visual effects do not update, sign out and back in."
  exit 0
fi

if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
  echo "Error: do not run this setup as root or with sudo." >&2
  echo "It must run as the user currently signed in to the KDE Plasma desktop." >&2
  echo "Exit the root shell, open Konsole in your desktop session, then run this script there." >&2
  exit 1
fi

if [[ $# -gt 0 ]]; then
  usage >&2
  exit 2
fi

stamp="$(date +%Y%m%d-%H%M%S)"
backup="$STATE_DIR/kwinrc.$stamp.bak"
if [[ -f "$KWINRC" ]]; then
  cp -p "$KWINRC" "$backup"
else
  # An empty backup lets --restore remove settings created by this script.
  : > "$backup"
fi
printf '%s\n' "$backup" > "$LATEST_BACKUP"

# A modest speed-up keeps transitions lively without making the desktop feel abrupt.
kwriteconfig6 --file "$KWINRC" --group KDE --key AnimationDurationFactor 0.80

# Enable Plasma/KWin's built-in blur and familiar, lightweight window transitions.
# If an effect is not included in this Plasma build, its setting is harmless and
# can be ignored; available effects can be checked in System Settings.
kwriteconfig6 --file "$KWINRC" --group Plugins --key blurEnabled true
kwriteconfig6 --file "$KWINRC" --group Plugins --key kwin4_effect_fadeEnabled true
kwriteconfig6 --file "$KWINRC" --group Plugins --key kwin4_effect_scaleEnabled true
kwriteconfig6 --file "$KWINRC" --group Plugins --key kwin4_effect_maximizeEnabled true
kwriteconfig6 --file "$KWINRC" --group Plugins --key kwin4_effect_magiclampEnabled true

if command -v qdbus6 >/dev/null 2>&1 && [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  qdbus6 org.kde.KWin /KWin reconfigure || true
else
  echo "No active desktop D-Bus session found; sign out and back in to reload KWin."
fi

cat <<EOF
Applied KWin settings. Backup saved to:
  $backup

For the macOS-style minimize-to-dock animation, open System Settings →
Workspace Behavior → Desktop Effects and enable/configure Magic Lamp (if it is
available in your Plasma build). Then make a floating bottom panel with
Icons-only Task Manager; this script intentionally does not rewrite your panel
layout. If changes do not appear, sign out and back in.

To undo the last run:
  $0 --restore
EOF

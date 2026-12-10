#!/usr/bin/env bash
# One-command, user-local macOS-inspired KDE setup for CachyOS/Plasma 6.
# Fetches pinned upstream theme/dock sources; does not install system packages.
set -euo pipefail

readonly STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/macos-plasma-setup"
readonly LATEST_BACKUP="$STATE_DIR/latest-backup"
readonly WHITESUR_URL="https://github.com/vinceliuice/WhiteSur-kde.git"
readonly WHITESUR_COMMIT="cf4df59ce91004f7ea39358b1b8ff917d5c329f7"
readonly ICON_URL="https://github.com/vinceliuice/WhiteSur-icon-theme.git"
readonly ICON_COMMIT="73d8040da51a9ed74e47c7366e7e9ff437601a5c"
readonly CURSOR_URL="https://github.com/vinceliuice/WhiteSur-cursors.git"
readonly CURSOR_COMMIT="e190baf618ed95ee217d2fd45589bd309b37672b"
readonly ISLAND_URL="https://github.com/luminarysrc/plasmaIsland.git"
readonly ISLAND_COMMIT="d72735fb841a82b21974c8bc37adcd07b10bb50f"
readonly ZOOM_TASK_URL="https://github.com/Medi223/MacOS-Like-dock-for-KDE-Plasma.git"
readonly ZOOM_TASK_COMMIT="6eec8185ec6da5fa77bd96d3c612dadb178d8bfc"
readonly DOCK_URL="https://github.com/atarico/dock-glass-kde.git"
readonly DOCK_COMMIT="f557505ff156133591b3654574fbf7d26ef005ee"

error() { printf 'ERROR: %s\n' "$*" >&2; }
info() { printf '\n==> %s\n' "$*"; }

usage() {
  cat <<'EOF'
Usage:
  ./scripts/macos-plasma-setup.sh             Install the user-level look/effects
  ./scripts/macos-plasma-setup.sh --restore-settings

This installs WhiteSurLiquid themes, WhiteSur icons/cursors, the Plasma Island
widget, and (only on the upstream-tested Plasma 6.8 + KWin 6.8.1 Wayland setup)
the Dock Glass widget, or installs an icon-zoom task manager as a fallback.
It enables KWin's built-in blur, window transitions, and Magic Lamp. It never
uses sudo and never creates, removes, or replaces panels. Panel setup is manual.

Run in Konsole inside the Plasma desktop as your regular user, not as root.
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

if [[ "${1:-}" == "--restore-settings" ]]; then
  if [[ ! -f "$LATEST_BACKUP" ]]; then
    error "No saved settings backup was found at $LATEST_BACKUP"
    exit 1
  fi
  backup="$(<"$LATEST_BACKUP")"
  if [[ ! -d "$backup" || ! -f "$backup/manifest" ]]; then
    error "The last settings backup is missing or incomplete: $backup"
    exit 1
  fi
  while IFS=' ' read -r status file; do
    [[ -n "$file" ]] || continue
    if [[ "$status" == "present" ]]; then
      mkdir -p "$HOME/.config"
      cp -p "$backup/$file" "$HOME/.config/$file"
    elif [[ "$status" == "absent" ]]; then
      rm -f "$HOME/.config/$file"
    fi
  done < "$backup/manifest"
  echo "Restored KDE config files from $backup. This does not uninstall themes/widgets or undo panel edits."
  if command -v qdbus6 >/dev/null 2>&1 && [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    qdbus6 org.kde.KWin /KWin reconfigure || true
  else
    echo "Sign out and back in to reload KWin settings."
  fi
  exit 0
fi

if [[ $# -gt 0 ]]; then
  usage >&2
  exit 2
fi

if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
  error "never run this as root or with sudo; use Konsole in your normal Plasma session."
  exit 1
fi

for cmd in git bash kwriteconfig6 plasmashell; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    error "required command '$cmd' is missing. Install/repair the KDE Plasma 6 and git packages, then retry."
    exit 1
  fi
done

if ! plasmashell --version 2>/dev/null | grep -Eq 'plasmashell 6\.'; then
  error "this script targets KDE Plasma 6. No changes made."
  exit 1
fi

cat <<'EOF'
This will install user-level WhiteSurLiquid theme assets, WhiteSur icons and
cursors, and KWin animation settings. If your session is the exact supported
Dock Glass setup, it will also install the animated dock widget/style.

It will not install packages with pacman, run anything as root, or alter your
panel layout. Some theme installer scripts will run from pinned upstream
commits. Review the project sources/licenses in README.md if desired.

Continue? [y/N]
EOF
read -r answer
if [[ ! "$answer" =~ ^[Yy]$ ]]; then
  echo "Cancelled; no changes made."
  exit 0
fi

mkdir -p "$STATE_DIR"
stamp="$(date +%Y%m%d-%H%M%S)"
backup="$STATE_DIR/backup-$stamp"
mkdir -p "$backup"
: > "$backup/manifest"
for file in kwinrc plasmarc kdeglobals plasma-org.kde.plasma.desktop-appletsrc; do
  if [[ -f "$HOME/.config/$file" ]]; then
    cp -p "$HOME/.config/$file" "$backup/$file"
    printf 'present %s\n' "$file" >> "$backup/manifest"
  else
    printf 'absent %s\n' "$file" >> "$backup/manifest"
  fi
done
printf '%s\n' "$backup" > "$LATEST_BACKUP"
echo "Backed up key KDE config files to $backup"

workdir="$(mktemp -d "${TMPDIR:-/tmp}/macos-plasma-setup.XXXXXXXX")"
trap 'rm -rf "$workdir"' EXIT

clone_pinned() {
  local url="$1" commit="$2" destination="$3"
  git clone --quiet --no-checkout --filter=blob:none "$url" "$destination"
  git -C "$destination" fetch --quiet --depth 1 origin "$commit"
  git -C "$destination" checkout --quiet --detach "$commit"
}

info "Installing WhiteSurLiquid Plasma theme assets (user account only)"
clone_pinned "$WHITESUR_URL" "$WHITESUR_COMMIT" "$workdir/whitesur-kde"
if [[ ! -f "$workdir/whitesur-kde/install.sh" ]]; then
  error "WhiteSur upstream installer was not found or is not executable. Stopping."
  exit 1
fi
# Upstream always installs the WhiteSurLiquid Plasma/Aurorae variants in its
# standard run. Avoid --name here: the current upstream parser mishandles it.
bash "$workdir/whitesur-kde/install.sh" --color light

echo "WhiteSurLiquid assets installed. You can also choose its dark variant in System Settings."

info "Installing WhiteSur icon theme"
clone_pinned "$ICON_URL" "$ICON_COMMIT" "$workdir/whitesur-icons"
if [[ -f "$workdir/whitesur-icons/install.sh" ]]; then
  # The upstream default theme is blue; the script calls that variant 'default'
  # and rejects the literal word 'blue' when passed to --theme.
  if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    bash "$workdir/whitesur-icons/install.sh" --dest "$HOME/.local/share/icons" --name WhiteSur
  else
    echo "gtk-update-icon-cache is missing; skipping the optional WhiteSur icon install."
    echo "On CachyOS you can install it with: sudo pacman -S gtk3"
  fi
else
  echo "Icon installer missing; skipped icons."
fi

info "Installing WhiteSur cursor theme"
clone_pinned "$CURSOR_URL" "$CURSOR_COMMIT" "$workdir/whitesur-cursors"
if [[ -f "$workdir/whitesur-cursors/install.sh" ]]; then
  bash "$workdir/whitesur-cursors/install.sh"
else
  echo "Cursor installer missing; skipped cursors."
fi

island_installed="no"
info "Installing the centered Dynamic Island widget"
if ! command -v kpackagetool6 >/dev/null 2>&1; then
  echo "kpackagetool6 is missing; skipped Plasma Island."
else
  clone_pinned "$ISLAND_URL" "$ISLAND_COMMIT" "$workdir/plasma-island"
  if [[ -f "$workdir/plasma-island/package/metadata.json" ]]; then
    if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -qx 'io.github.luminarysrc.plasmaisland'; then
      kpackagetool6 -t Plasma/Applet -u "$workdir/plasma-island/package"
    else
      kpackagetool6 -t Plasma/Applet -i "$workdir/plasma-island/package"
    fi
    island_installed="yes"
  else
    echo "Plasma Island package was missing; skipped Dynamic Island."
  fi
fi

# Put a backup in place before touching KWin; save the exact pre-change version above.
info "Applying KWin blur and animation preferences"
kwriteconfig6 --file "$HOME/.config/kwinrc" --group KDE --key AnimationDurationFactor 0.85
kwriteconfig6 --file "$HOME/.config/kwinrc" --group Plugins --key blurEnabled true
kwriteconfig6 --file "$HOME/.config/kwinrc" --group Plugins --key kwin4_effect_fadeEnabled true
kwriteconfig6 --file "$HOME/.config/kwinrc" --group Plugins --key kwin4_effect_scaleEnabled true
kwriteconfig6 --file "$HOME/.config/kwinrc" --group Plugins --key kwin4_effect_maximizeEnabled true
kwriteconfig6 --file "$HOME/.config/kwinrc" --group Plugins --key kwin4_effect_magiclampEnabled true
kwriteconfig6 --file "$HOME/.config/kwinrc" --group Plugins --key kwin4_effect_squashEnabled false
kwriteconfig6 --file "$HOME/.config/kwinrc" --group Plugins --key kwin4_effect_slideEnabled true
# Apply the installed icon theme to KDE's themed system-tray icons as well.
kwriteconfig6 --file "$HOME/.config/kdeglobals" --group Icons --key Theme WhiteSur

# Dock Glass is an early Plasma 6.8/Wayland project. Keep theme/effects usable
# even when the user's Plasma version/session is outside the tested dock setup.
plasma_version="$(plasmashell --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n1 || true)"
kwin_bin=""
for candidate in kwin_wayland kwin; do
  if command -v "$candidate" >/dev/null 2>&1; then kwin_bin="$candidate"; break; fi
done
kwin_version=""
if [[ -n "$kwin_bin" ]]; then
  kwin_version="$("$kwin_bin" --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n1 || true)"
fi

version_68() { [[ "$1" =~ ^6\.8(\.|$) ]]; }
version_at_least_681() {
  [[ -n "$1" ]] && [[ "$(printf '%s\n%s\n' "$1" 6.8.1 | sort -V | head -n1)" == "6.8.1" ]]
}
dock_installed="no"
zoom_taskmanager_installed="no"
if [[ "${XDG_SESSION_TYPE:-}" == "wayland" ]] && version_68 "$plasma_version" && version_68 "$kwin_version" && version_at_least_681 "$kwin_version" && command -v kpackagetool6 >/dev/null 2>&1; then
  info "Installing the pinned Dock Glass widget/style for the tested Plasma 6.8 Wayland session"
  clone_pinned "$DOCK_URL" "$DOCK_COMMIT" "$workdir/dock-glass"
  if [[ ! -f "$workdir/dock-glass/package/metadata.json" || ! -f "$workdir/dock-glass/plasma-style/metadata.json" ]]; then
    error "Dock Glass files were not found; skipping the dock widget."
  else
    if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -q 'io.github.atarico.dockglass'; then
      kpackagetool6 -t Plasma/Applet -u "$workdir/dock-glass/package"
    else
      kpackagetool6 -t Plasma/Applet -i "$workdir/dock-glass/package"
    fi
    if kpackagetool6 -t Plasma/Theme -l 2>/dev/null | grep -q 'dockglass'; then
      kpackagetool6 -t Plasma/Theme -u "$workdir/dock-glass/plasma-style"
    else
      kpackagetool6 -t Plasma/Theme -i "$workdir/dock-glass/plasma-style"
    fi
    if command -v plasma-apply-desktoptheme >/dev/null 2>&1; then
      plasma-apply-desktoptheme dockglass
    fi
    dock_installed="yes"
  fi
else
  echo "Dock Glass was skipped: it is only upstream-tested on Wayland + Plasma 6.8 + KWin 6.8.1 or newer."
  echo "Installing the Plasma 6 icon-zoom task-manager fallback instead."
  if command -v kpackagetool6 >/dev/null 2>&1; then
    clone_pinned "$ZOOM_TASK_URL" "$ZOOM_TASK_COMMIT" "$workdir/zoom-taskmanager"
    if [[ -f "$workdir/zoom-taskmanager/metadata.json" ]]; then
      if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -qx 'org.kde.plasma.icontasks2'; then
        kpackagetool6 -t Plasma/Applet -u "$workdir/zoom-taskmanager"
      else
        kpackagetool6 -t Plasma/Applet -i "$workdir/zoom-taskmanager"
      fi
      zoom_taskmanager_installed="yes"
    else
      echo "Icon-zoom task manager package was missing; use a standard Plasma panel dock."
    fi
  else
    echo "kpackagetool6 is missing; could not install the icon-zoom task-manager fallback."
  fi
fi

if command -v qdbus6 >/dev/null 2>&1 && [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  qdbus6 org.kde.KWin /KWin reconfigure || true
else
  echo "No active KDE D-Bus session detected; sign out and back in to reload KWin effects."
fi

cat <<EOF

SETUP FINISHED
Config backup: $backup
Plasma Island installed in this run: $island_installed
Dock Glass installed in this run: $dock_installed
Zoom task manager installed in this run: $zoom_taskmanager_installed

NEXT STEPS (manual, to keep your existing panels safe):
1. In System Settings → Colors & Themes → Global Theme, select WhiteSurLiquid.
   Leave 'Desktop and window layout' unchecked if offered. Then set Icons to
   WhiteSur, Cursors to WhiteSur-cursors, and choose a matching wallpaper.
2. Enter top-panel Edit Mode. Remove or move the existing centered Digital
   Clock, add **Plasma Island**, and put a **Panel Spacer** on each side (set
   both flexible if that option appears). This centers the pill; its animated
   equalizer, hover expansion, media controls, weather and calendar are built in.
   Configure the city from the widget menu.
3. For minimize/maximize motion, open System Settings → Workspace Behavior →
   Desktop Effects. Confirm **Magic Lamp** (minimize/restore Genie), **Maximize**,
   **Scale**, **Fade**, **Slide**, and **Blur** are enabled. Sign out/in if they
   do not show. Animation speed is set to 0.85 of Plasma's default.
4. For the bottom dock, use only one task widget. If Dock Glass was installed,
   set its Plasma Style after WhiteSurLiquid and add a new bottom Empty Panel,
   then add only Dock Glass. Otherwise, replace the stock Icons-only Task
   Manager with **Icons-Only Task Manager 2** in Edit Mode. Its zoom/parabolic
   rise defaults are enabled; configure Appearance for zoom strength and rise.
   Increase panel thickness if the enlarged icons clip. Do not put both widgets
   on the same panel. Dock Glass is bottom-only/single-screen upstream.
5. Keep the existing top bar; arrange launcher/global menu on the left, Island
   centered, and System Tray on the right. Omit the Digital Clock unless you want
   a second time display. Global Menu depends on app support.

If changes do not show, sign out and back in. To restore the backed-up KDE
configuration files (themes/widgets remain installed):
  $0 --restore-settings
EOF

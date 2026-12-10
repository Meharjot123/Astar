#!/usr/bin/env bash
# Install the Dock Glass Plasma widget/style and enable compatible KWin effects.
# This installs user-level packages only; it does not rewrite panels.
set -euo pipefail

readonly REPO_URL="https://github.com/atarico/dock-glass-kde.git"
readonly REPO_COMMIT="f557505ff156133591b3654574fbf7d26ef005ee"
readonly MIN_KWIN="6.8.1"

say_error() { printf 'Error: %s\n' "$*" >&2; }

version_at_least() {
  local actual="$1" required="$2" first
  first="$(printf '%s\n%s\n' "$actual" "$required" | sort -V | head -n1)"
  [[ "$first" == "$required" ]]
}

extract_version() {
  grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n1 || true
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  cat <<'EOF'
Usage: ./scripts/install-dock-glass.sh

Installs the Dock Glass widget and Plasma Style for a supported Plasma 6
Wayland session, then applies this repo's reversible KWin blur/animation setup.
It does not create or delete panels. Run as your normal desktop user, never sudo.
EOF
  exit 0
fi

if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
  say_error "do not run this installer as root or with sudo. Use Konsole in your Plasma desktop session."
  exit 1
fi

if [[ "${XDG_SESSION_TYPE:-}" != "wayland" ]]; then
  say_error "Dock Glass requires a Plasma Wayland session; detected '${XDG_SESSION_TYPE:-unset}'."
  say_error "Choose 'Plasma (Wayland)' on the login screen, then run this installer again."
  exit 1
fi

for cmd in git kpackagetool6 kwriteconfig6 plasmashell sort; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    say_error "required command not found: $cmd. Install/repair the KDE Plasma 6 desktop packages first."
    exit 1
  fi
done

kwin_bin=""
for candidate in kwin_wayland kwin; do
  if command -v "$candidate" >/dev/null 2>&1; then
    kwin_bin="$candidate"
    break
  fi
done
if [[ -z "$kwin_bin" ]]; then
  say_error "could not find kwin_wayland or kwin to check the KWin version."
  exit 1
fi

plasma_version="$(plasmashell --version 2>/dev/null | extract_version)"
kwin_version="$("$kwin_bin" --version 2>/dev/null | extract_version)"
if [[ -z "$plasma_version" || -z "$kwin_version" ]]; then
  say_error "could not determine Plasma/KWin versions. Run this inside your Plasma desktop session."
  exit 1
fi
if [[ ! "$plasma_version" =~ ^6\.8(\.|$) ]]; then
  say_error "upstream only reports testing on Plasma 6.8; detected Plasma $plasma_version. No changes were made."
  say_error "Use the built-in Plasma panel dock in README.md on other Plasma versions."
  exit 1
fi
if [[ ! "$kwin_version" =~ ^6\.8(\.|$) ]] || ! version_at_least "$kwin_version" "$MIN_KWIN"; then
  say_error "upstream tested KWin 6.8.1; detected KWin $kwin_version. No changes were made."
  say_error "Use the built-in Plasma panel dock in README.md on other KWin versions."
  exit 1
fi

printf '%s\n' "Detected Plasma $plasma_version, KWin $kwin_version, Wayland."
cat <<'EOF'
This will install the open-source Dock Glass widget and Plasma Style into your
user account. It provides a magnifying glass dock, icon spread, launch bounce,
labels, and the minimize/restore Genie animation through KWin's built-in Magic
Lamp. It does not install the experimental custom KWin Genie/Glass plugins.

Compatibility caveats: upstream describes this as early software tested on
Plasma 6.8 / Wayland with one screen and a bottom dock. Keep your existing panel
until the new dock works. Continue? [y/N] 
EOF
read -r answer
if [[ ! "$answer" =~ ^[Yy]$ ]]; then
  echo "Cancelled; no changes made."
  exit 0
fi

if [[ ! -x "$(dirname "$0")/plasma-glass-animations.sh" ]]; then
  say_error "plasma-glass-animations.sh is missing or not executable beside this script."
  exit 1
fi

workdir="$(mktemp -d "${TMPDIR:-/tmp}/dock-glass-install.XXXXXXXX")"
trap 'rm -rf "$workdir"' EXIT

echo "Downloading the reviewed Dock Glass source revision..."
git clone --quiet --no-checkout --filter=blob:none "$REPO_URL" "$workdir/source"
git -C "$workdir/source" fetch --quiet --depth 1 origin "$REPO_COMMIT"
git -C "$workdir/source" checkout --quiet --detach "$REPO_COMMIT"

source_dir="$workdir/source"
if [[ ! -f "$source_dir/package/metadata.json" || ! -f "$source_dir/plasma-style/metadata.json" ]]; then
  say_error "the downloaded revision is missing expected widget/style metadata; stopping."
  exit 1
fi

dock_qml="$source_dir/package/contents/ui/main.qml"
expected_group_line='groupMode: TaskManager.TasksModel.GroupApplications'
if ! grep -Fq "$expected_group_line" "$dock_qml"; then
  say_error "Dock Glass source changed; refusing to install without the task-activation fix."
  exit 1
fi
# The pinned upstream version sends clicks to a grouped row, which cannot
# activate a window. Use leaf window rows so clicking another app switches to
# it reliably; multiple windows of the same app will appear as separate icons.
sed -i 's/groupMode: TaskManager.TasksModel.GroupApplications/groupMode: TaskManager.TasksModel.GroupDisabled/' "$dock_qml"
echo "Applied Dock Glass app-switching fix; each window will appear as a separate task icon."

# Update an existing user install, or install it fresh. No sudo/system paths used.
if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -q 'io.github.atarico.dockglass'; then
  kpackagetool6 -t Plasma/Applet -u "$source_dir/package"
else
  kpackagetool6 -t Plasma/Applet -i "$source_dir/package"
fi
if kpackagetool6 -t Plasma/Theme -l 2>/dev/null | grep -q 'dockglass'; then
  kpackagetool6 -t Plasma/Theme -u "$source_dir/plasma-style"
else
  kpackagetool6 -t Plasma/Theme -i "$source_dir/plasma-style"
fi

if command -v plasma-apply-desktoptheme >/dev/null 2>&1; then
  plasma-apply-desktoptheme dockglass
else
  echo "plasma-apply-desktoptheme not found; choose Dock Glass manually in System Settings → Colors & Themes → Plasma Style."
fi

"$(dirname "$0")/plasma-glass-animations.sh"

cat <<'EOF'

Install step complete. Now create the dock panel manually (existing panels are
left untouched):
  1. Right-click desktop → Enter Edit Mode → Add Panel → Empty Panel.
  2. Set it to Bottom, Center, Fit Content, Floating, height about 64 px,
     visibility Dodge Windows.
  3. Add the Dock Glass widget to that panel and no other widgets.
  4. Move your old bottom panel to the top or remove it only after testing.
  5. In System Settings → Workspace Behavior → Desktop Effects, confirm Blur
     and Magic Lamp are enabled. Magic Lamp is the built-in minimize/restore
     Genie; the custom app-launch Genie is intentionally not installed.
  6. Sign out and back in if the dock or effects do not appear.

Rollback:
  - Remove the Dock Glass panel/widget in Edit Mode.
  - Remove packages with:
      kpackagetool6 -t Plasma/Applet -r io.github.atarico.dockglass
      kpackagetool6 -t Plasma/Theme -r dockglass
  - Restore KWin settings from this repo with:
      ./scripts/plasma-glass-animations.sh --restore
EOF

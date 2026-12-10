# CachyOS KDE Plasma: macOS-inspired frosted-glass desktop

This guide takes a stock CachyOS KDE Plasma desktop toward a macOS look: a floating dock, a slim top bar, rounded/translucent surfaces, and blurred backgrounds behind panels and widget popups. The safe baseline uses Plasma's built-in options; optional sections cover the WhiteSurLiquid theme and an early, version-limited Dock Glass widget. No custom compositor is needed.

> **Note:** Plasma settings labels can vary slightly by Plasma release and language. These steps target Plasma 6. The glass effect is blur behind a translucent surface—not a transparent desktop everywhere. Some app windows do not support compositor blur without extra per-app configuration.

## One-file setup (recommended)

The all-in-one user-level installer is `scripts/macos-plasma-setup.sh`. From this repository, run it in Konsole inside your KDE session as your normal account—never as root:

```bash
./scripts/macos-plasma-setup.sh
```

It backs up core KDE settings, fetches pinned upstream revisions of WhiteSurLiquid plus WhiteSur icons/cursors and the **Plasma Island** Dynamic Island widget, selects the WhiteSur icon theme for KDE (including themed tray icons), and enables KWin blur and window animations. It installs the animated Dock Glass widget only if the session is Wayland with the upstream-tested Plasma/KWin 6.8 versions; otherwise it installs a Plasma 6 icon-zoom task-manager fallback. It does not replace panel layouts or use `sudo`. The script is an installer/orchestrator, not a copy of those projects' source; their install scripts run from their own pinned repositories: [WhiteSur KDE](https://github.com/vinceliuice/WhiteSur-kde), [WhiteSur icons](https://github.com/vinceliuice/WhiteSur-icon-theme), [WhiteSur cursors](https://github.com/vinceliuice/WhiteSur-cursors), [Plasma Island](https://github.com/luminarysrc/plasmaIsland), [Icons-Only Task Manager 2](https://github.com/Medi223/MacOS-Like-dock-for-KDE-Plasma), and [Dock Glass KDE](https://github.com/atarico/dock-glass-kde). Afterward, apply WhiteSurLiquid first, add Plasma Island to the top panel, and use the installed zoom-task-manager or Dock Glass widget for the bottom dock. Restore core KDE settings with `./scripts/macos-plasma-setup.sh --restore-settings` (theme assets and widgets remain installed).

## 1. Make a quick recovery point

Before changing themes or panels:

1. Take a screenshot of your current desktop and note your current theme, colors, and panel layout.
2. In **System Settings → Colors & Themes**, note the active Global Theme, Plasma Style, Colors, Icons, and Cursors.
3. If you want a panel backup, right-click the desktop and choose **Enter Edit Mode**. Use the panel menu's **More Options** / **Export** option if it is available in your Plasma version. At minimum, avoid deleting the existing panel until the replacement is working.

## 2. Turn on the built-in blur

1. Open **System Settings → Workspace Behavior → Desktop Effects** (or search System Settings for “Blur”).
2. Enable **Blur** and, if available, **Background Contrast**. Configure Blur and choose a moderate blur strength; leave noise low for a clean glass appearance.
3. Apply the settings. If the result does not show immediately, sign out and back in once.

Keep Plasma's built-in Blur enabled for this first setup. Do not install a second KWin blur effect yet: blur plugins that replace the built-in effect can conflict with it, and compiled effects can stop working after a KWin update.

## 3. Add a macOS-style look

1. For a current macOS-like option, the open-source [WhiteSur KDE](https://github.com/vinceliuice/WhiteSur-kde) project includes a **WhiteSurLiquid** translucent variant. Its upstream installer is not part of this repo; if you choose to use it, read the upstream instructions first and run it only as your normal user, never with `sudo`.
2. Once installed, open **System Settings → Colors & Themes → Global Theme** and choose **WhiteSurLiquid** (or its dark variant). If Plasma offers **Desktop and window layout**, leave that unchecked initially so your panels are not replaced.
3. Choose matching Icons and Cursors if available. A colorful wallpaper with light and dark detail makes blur more visible than a flat color.

For WhiteSurLiquid's user-level files, the upstream project documents this install flow (review its README before running; do not use `sudo`):

```bash
git clone https://github.com/vinceliuice/WhiteSur-kde.git ~/WhiteSur-kde
cd ~/WhiteSur-kde
./install.sh --color light
```

Then select **WhiteSurLiquid** in Global Theme settings. A global theme controls many surfaces but cannot force every app to be transparent.

## 4. Build a floating dock from a Plasma panel

Using Plasma's own panel is the simplest and most update-friendly dock setup.

1. Right-click the desktop → **Enter Edit Mode** → **Add Panel → Default Panel** (or **Empty Panel**).
2. Move the new panel to the **bottom** edge.
3. In panel settings, set **Floating** on, **Fit content** (or a centered/fitted width), and **Translucent** opacity. If available, choose **Dodge Windows** or **Auto Hide** for visibility.
4. Add **Icons-only Task Manager** to the panel. Pin your favorite applications by launching them, then using their task-manager context menu.
5. Add a **Panel Spacer** on either side if needed to center the icons. Adjust panel height and icon size until it feels balanced.
6. Once it works, remove the old bottom panel only if you no longer need it.

A dock can only blur what is behind its translucent panel surface. If the dock looks solid, check the panel opacity, the active Plasma Style, and the Blur effect before installing anything else.

## 5. Make a slim top bar (optional)

1. In desktop Edit Mode, add another panel and move it to the **top** edge.
2. Add a launcher and optional **Global Menu** on the left, **Plasma Island** in the center, and **System Tray** on the right. Put a **Panel Spacer** on each side of Plasma Island (set them flexible if that option appears); remove the ordinary Digital Clock if it duplicates the pill's time.
3. Set a short panel height and **Translucent** opacity. Try **Always visible** first; use **Auto Hide** if you prefer a cleaner screen.
4. Global Menu only shows menus for applications that support exporting their menu to Plasma. The one-file setup installs Plasma Island; add it from the widget picker after installation.

### Make the system tray cleaner and more modern

The one-file setup selects the installed **WhiteSur** icon theme in KDE settings. In Plasma, right-click the **System Tray** widget → **Configure System Tray** → **Entries**. Set icons you use often (for example audio, network, Bluetooth, and battery) to **Always shown**, and hide entries you never use. Adjust panel height and icon size to match the dock. Some applications draw their own tray icons, so the global icon theme may not change their appearance; those need an app-specific icon or theme setting.

## 6. Give widget popups a glass feel

Plasma widgets and their popups inherit much of their appearance from the active Plasma Style and color scheme. After enabling Blur:

1. Open a widget or its popup (calendar, system tray, launcher, etc.) and check whether the surface is translucent and blurred.
2. If the popup is opaque, try a different Plasma Style that explicitly supports translucent/blurred popups. Apply the matching color scheme when the theme provides one.
3. For desktop widgets, use a consistent style and avoid placing text directly over very busy parts of the wallpaper. Some individual widgets have their own **background**, **opacity**, or **frame** setting.
4. Do not expect every third-party widget or application to blur: it must expose a translucent surface for KWin to blur behind it.

## 7. Optional: animated magnifying glass dock (Dock Glass)

For hover magnification, the one-file installer chooses one bottom-dock widget: the open-source [Dock Glass for KDE](https://github.com/atarico/dock-glass-kde) on its tested Plasma 6.8/KWin 6.8.1 Wayland setup, or [Icons-Only Task Manager 2](https://github.com/Medi223/MacOS-Like-dock-for-KDE-Plasma) as a Plasma 6 fallback. Both provide growing/animated task icons. Dock Glass adds its glass pill and launch bounce; Task Manager 2 adds configurable zoom, neighboring-icon spread, parabolic rise, optional click bounce, and window-manager icon geometry. Use only one of them on the bottom panel.

**Compatibility warning:** upstream describes Dock Glass as early software tested on Plasma 6.8 / KWin 6.8.1, Wayland, one screen, and a bottom dock. The installer is deliberately limited to Plasma/KWin 6.8 on Wayland and exits without installing if your session does not match. It does not build the optional custom KWin launch-Genie or refraction-Glass plugins; those are version-coupled and can break KWin after updates.

Run the installer as your regular Plasma user, from the cloned repo—not as root:

```bash
./scripts/install-dock-glass.sh
```

After it completes, follow its printed steps. If it installed Dock Glass, add a new bottom **Empty Panel**, apply **Dock Glass** style, and add only the **Dock Glass** widget. If it installed **Icons-Only Task Manager 2**, remove the stock Icons-only Task Manager and add the new widget to the bottom panel. In its **Appearance** settings, enable zoom on hover, neighboring-icon zoom, and parabolic rise; adjust the zoom/duration to taste. Increase panel thickness if enlarged icons clip. Keep the old panel until the replacement works. The installer never replaces or edits your panel layout.

For a top bar, create a separate top panel manually; the Dock Glass upstream suggests a non-floating 32 px panel with launcher, spacers, clock, and tray. The dock currently has limitations: bottom-only, single screen, and it may need adjustment after Plasma updates.

## 8. Apply the animation and blur settings from a script

This repository includes `scripts/plasma-glass-animations.sh` for effects-only setup. It backs up your current `kwinrc`, then enables built-in blur, Magic Lamp (minimize/restore), maximize, scale, and fade effects, with animation speed set to 0.80 (slightly quicker than the default). The all-in-one setup uses a 0.85 factor and also enables desktop-slide transitions.

Run it from a terminal in this repository as your normal desktop user:

```bash
chmod +x scripts/plasma-glass-animations.sh
./scripts/plasma-glass-animations.sh
```

No `sudo` is needed. To undo the most recent run:

```bash
./scripts/plasma-glass-animations.sh --restore
```

The script only changes KWin effects and animation timing. It does **not** create or restyle your panels: Plasma stores panel layouts in its own version-dependent configuration, so create the floating dock and top bar through the Edit Mode steps above. For the macOS minimize-to-dock feel, open **System Settings → Workspace Behavior → Desktop Effects** and enable/configure **Magic Lamp** if it is available in your Plasma build. Effects may have different names or availability between releases.

If you prefer editing `~/.config/kwinrc` manually, these are the core settings the script applies:

```ini
[KDE]
AnimationDurationFactor=0.80

[Plugins]
blurEnabled=true
kwin4_effect_fadeEnabled=true
kwin4_effect_scaleEnabled=true
kwin4_effect_maximizeEnabled=true
kwin4_effect_magiclampEnabled=true
```

Back up `kwinrc` before editing it by hand. Sign out and back in if KWin does not reload the changes.

## 9. Optional: enable blur for application windows

Start without this step. Plasma's built-in blur is usually enough for panels and Plasma popups, but many application windows are intentionally opaque. Forcing blur on them may require a separately maintained KWin effect, compatible with the exact Plasma/KWin version, and may add GPU load. If you try one:

- Use its current installation and compatibility instructions from its upstream project; do not paste an unfamiliar install script into a terminal.
- Install only one blur effect at a time. Disable the built-in Blur only if that effect's instructions specifically say it replaces it.
- Expect to rebuild/reinstall after some KWin updates. If the desktop glitches, disable the added effect in **System Settings → Desktop Effects** and return to the built-in Blur.

## 10. Troubleshooting

- **No blur at all:** Confirm Blur is enabled, the surface is translucent, and the Plasma Style supports blur. Log out and back in. Check that no other blur plugin is replacing/conflicting with the built-in effect.
- **Panels look opaque:** Edit the panel and set opacity to **Translucent**; then check the Plasma Style and color scheme. A global theme may have applied a different style.
- **Only some popups blur:** This is normal. Widget authors and themes control whether a surface is translucent and exposes a blur region.
- **Text is hard to read:** Use a less busy wallpaper or a more opaque/darker color scheme. Avoid maximizing blur and transparency at the same time.
- **Desktop feels slow or flickers:** Disable any third-party KWin effects first, then test the built-in effects. Keep the effect set modest, especially on battery-powered or older GPUs.
- **Theme changed too much:** Return to **System Settings → Colors & Themes** and reselect your noted theme/style/colors/icons. Recreate the panel from the steps above if a theme replaced the layout.

## Suggested end result

- **Top:** short translucent panel with launcher, centered Plasma Island, spacers, and a curated system tray.
- **Bottom:** centered floating panel with either Dock Glass or the hover-zoom Icons-Only Task Manager 2 (never both).
- **Effects:** built-in Blur and Background Contrast enabled.
- **Theme:** one compatible macOS-inspired Plasma Style and matching colors/icons/cursors.
- **Wallpaper:** colorful, high-resolution image that gives the blur something to diffuse.

This keeps the familiar CachyOS/Plasma desktop underneath while borrowing the visual cues—rather than the proprietary system behavior—of macOS.

# CachyOS KDE Plasma: macOS-inspired frosted-glass desktop

This guide takes a stock CachyOS KDE Plasma desktop toward a macOS look: a floating dock, a slim top bar, rounded/translucent surfaces, and blurred backgrounds behind panels and widget popups. It uses Plasma's built-in options first, so you do not need to install a custom compositor or run a theme-install script.

> **Note:** Plasma settings labels can vary slightly by Plasma release and language. These steps target Plasma 6. The glass effect is blur behind a translucent surface—not a transparent desktop everywhere. Some app windows do not support compositor blur without extra per-app configuration.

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

1. Open **System Settings → Colors & Themes → Global Theme → Get New Global Themes…**.
2. Search the KDE Store for a maintained **WhiteSur**-style Plasma global theme, or pick another macOS-inspired theme you prefer. Read its description and compatibility notes before installing.
3. Apply the theme. If Plasma offers checkboxes for **Desktop and window layout**, leave that option unchecked at first; applying a layout can replace your panels.
4. In **Colors & Themes**, choose matching Icons and Cursors if the theme provides them. Keep the theme's Plasma Style and color scheme together for consistent popup transparency.
5. Set a colorful wallpaper with light and dark detail. Blur is much more visible over a varied wallpaper than a flat color.

You can also install a Plasma Style separately through **Plasma Style → Get New…**. Prefer styles marked compatible with your installed Plasma major version. Avoid downloading theme files from random “one-click” sites.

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
2. Add a launcher, **Global Menu** (optional), a **Panel Spacer**, **System Tray**, and **Digital Clock**.
3. Set a short panel height and **Translucent** opacity. Try **Always visible** first; use **Auto Hide** if you prefer a cleaner screen.
4. Global Menu only shows menus for applications that support exporting their menu to Plasma.

## 6. Give widget popups a glass feel

Plasma widgets and their popups inherit much of their appearance from the active Plasma Style and color scheme. After enabling Blur:

1. Open a widget or its popup (calendar, system tray, launcher, etc.) and check whether the surface is translucent and blurred.
2. If the popup is opaque, try a different Plasma Style that explicitly supports translucent/blurred popups. Apply the matching color scheme when the theme provides one.
3. For desktop widgets, use a consistent style and avoid placing text directly over very busy parts of the wallpaper. Some individual widgets have their own **background**, **opacity**, or **frame** setting.
4. Do not expect every third-party widget or application to blur: it must expose a translucent surface for KWin to blur behind it.

## 7. Apply the animation and blur settings from a script

This repository includes `scripts/plasma-glass-animations.sh`. It backs up your current `kwinrc`, then enables built-in blur and a small set of familiar window transitions, with animation speed set to 0.80 (slightly quicker than the default).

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

## 8. Optional: enable blur for application windows

Start without this step. Plasma's built-in blur is usually enough for panels and Plasma popups, but many application windows are intentionally opaque. Forcing blur on them may require a separately maintained KWin effect, compatible with the exact Plasma/KWin version, and may add GPU load. If you try one:

- Use its current installation and compatibility instructions from its upstream project; do not paste an unfamiliar install script into a terminal.
- Install only one blur effect at a time. Disable the built-in Blur only if that effect's instructions specifically say it replaces it.
- Expect to rebuild/reinstall after some KWin updates. If the desktop glitches, disable the added effect in **System Settings → Desktop Effects** and return to the built-in Blur.

## 9. Troubleshooting

- **No blur at all:** Confirm Blur is enabled, the surface is translucent, and the Plasma Style supports blur. Log out and back in. Check that no other blur plugin is replacing/conflicting with the built-in effect.
- **Panels look opaque:** Edit the panel and set opacity to **Translucent**; then check the Plasma Style and color scheme. A global theme may have applied a different style.
- **Only some popups blur:** This is normal. Widget authors and themes control whether a surface is translucent and exposes a blur region.
- **Text is hard to read:** Use a less busy wallpaper or a more opaque/darker color scheme. Avoid maximizing blur and transparency at the same time.
- **Desktop feels slow or flickers:** Disable any third-party KWin effects first, then test the built-in effects. Keep the effect set modest, especially on battery-powered or older GPUs.
- **Theme changed too much:** Return to **System Settings → Colors & Themes** and reselect your noted theme/style/colors/icons. Recreate the panel from the steps above if a theme replaced the layout.

## Suggested end result

- **Top:** short translucent panel with launcher, spacer, tray, and clock.
- **Bottom:** centered floating panel with Icons-only Task Manager.
- **Effects:** built-in Blur and Background Contrast enabled.
- **Theme:** one compatible macOS-inspired Plasma Style and matching colors/icons/cursors.
- **Wallpaper:** colorful, high-resolution image that gives the blur something to diffuse.

This keeps the familiar CachyOS/Plasma desktop underneath while borrowing the visual cues—rather than the proprietary system behavior—of macOS.

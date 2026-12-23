# Caelestia rice

[🇷🇺 Русский](omarchy-shell-caelestia.ru.md)

[caelestia-dots/shell](https://github.com/caelestia-dots/shell) on Omarchy, through the
[omacale](https://github.com/AyushKr2003/omacale) port (both GPL-3.0). The frame, the bar and every panel are one window
per screen, so panels flow out of the frame instead of floating next to it. The code lives in
`omarchy-themes/rices/caelestia/shell/` and is **not edited by hand**: changes go to `adapters/` or `vendor.json`, then
`python3 vendor.py`.

## Variants

The variant is the shape of the shell; the colour scheme (29 of them, or any other Omarchy theme) is chosen separately.
Switch it in `Super+M` → *Look* → *Variant* — the theme and the wallpaper stay — or take a preset with its own theme in
Customizer → Rices → Caelestia (dark and light).

| Variant | Shape |
| --- | --- |
| **Classic** | bar on the left, a 10 px frame, corners 25, solid background |
| **Glass** | the same frame in frosted glass with a lens along the edges; panels are drops of the same glass. In a light scheme the glass is milkier, so dark text stays readable over a dark wallpaper |
| **Notch** | no frame: a live island at the top, a dock with the running apps at the bottom |
| **Zen** | the bar is hidden and comes out at the left edge; the desktop has a large clock **behind** the object of the wallpaper, the lines of the song and a visualiser |
| **Slate** | a dense bar at the top with the window icons in the workspaces, square corners, small gaps, no shadows |

### Notch: what the island shows

In order of importance: volume / brightness → a notification → a timer or a focus session → music → the clock. Pointing
at it opens more (date and weather, player buttons). Left click — dashboard (on a notification — its action), right click —
sidebar, middle — play / pause, wheel — volume. In fullscreen it is hidden and notifications come as ordinary cards.

### Zen: where the clock goes

`scripts/zen-place.py` takes the cut-out of the wallpaper made by the wallpaper-effects plugin and looks for a place where
the object covers the digits only partly — no digit is ever hidden more than half. No object — the clock stands on the
calmest part of the picture. It fades out behind tiled windows. Lines of the song need lyrics found for the track.

## Keys

`Super+M` — quick panel, `Super+N` — sidebar, `Super+Alt+D` — dashboard, `Super+Alt+I` — settings, `Super+Space` — launcher.
More about them: [widgets](omarchy-shell-widgets.md).

## Under the hood

| | |
| --- | --- |
| Settings | `~/.config/omarchy/caelestia/settings.json`, re-read live; the variant is `look.variant` (`classic`, `glass`, `notch`, `zen`, `slate`) |
| Switch from a script | `backend/run.py apply variant Caelestia-Notch` in the Customizer plugin (`Caelestia` is Classic) |
| Presets | Customizer `presets/Caelestia*.json` over `styles/caelestia.json`; the style resets every key a variant may change |
| Island, Zen | `adapters/modules/island/Island.qml`, `adapters/modules/background/ZenScene.qml` |
| Checks | `test/compile/run.sh` — every QML file compiles; `test/host/run.sh` — the shell in a separate process |
| Login screen | `omarchy-themes/sddm-themes/caelestia` |

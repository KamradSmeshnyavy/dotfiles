# Hyprland

[🇷🇺 Русский](hyprland.ru.md)

The dynamic tiling Wayland compositor, configured in **Lua** on top of Omarchy 4 (Quattro) defaults.

## Paths

- **In the repo:** `apps/hyprland`
- **Linked to:** `~/.config/hypr` (Dotbot, `install/install.conf.yaml`)

## How the config is built

`hyprland.lua` loads Omarchy's bootstrap and defaults (`default.hypr.omarchy`), then my overrides, then Omarchy's
toggles. Package updates improve the defaults without rewriting these files.

| File | What it holds |
|---|---|
| `hyprland.lua` | load order: Omarchy defaults → `hypr.monitors`, `input`, `bindings`, `windows`, `looknfeel`, `autostart`, `env` → toggles |
| `bindings.lua` | my binds (`o.bind`) and re-binds of keys Omarchy 4.5 took (`o.rebind`, otherwise both actions fire) |
| `input.lua` | keyboard, touchpad, 4-finger gestures (3 fingers are `drag_3fg`) |
| `looknfeel.lua` | gaps 2/4, border 2, `dwindle`, rounding 10, inactive opacity 0.9 + dim, blur (xray, popups, special), shadow |
| `windows.lua` | window and layer rules (blur under the bar, dashboard, OSD, notifications) |
| `autostart.lua` | KDE Connect, cliphist for text and images, the cursor |
| `env.lua` | Wayland environment (Firefox, GTK portal) |
| `monitors.lua` | monitors |
| `animations/` | animation presets (HyDE, ML4W, end-4, …) — the Customizer applies them |
| `scripts/` | `smart_focus.sh`, `focus_float_toggle.sh`, `kbptr-wrapper.sh` |

**Apply changes with `hyprctl eval`** (or `hyprctl reload`). With the Lua config `hyprctl keyword` and plain
`hyprctl dispatch` do nothing — dispatchers go through `hyprctl eval 'hl.dsp…'`.

## Key bindings (my own)

| Keys | Action |
|---|---|
| `Super + Return` | terminal in the current directory |
| `Super + Shift + F` / `Shift + B` | Nautilus / browser |
| `Super + Shift + T` | **Customizer** (`omarchy-shell shell toggle kamradsmeshnyavy.customizer`) |
| `Super + M` | DOT-MATRIX settings panel (Wi-Fi, BT, sound, DND, night light) |
| `` Super + ` `` | workspace overview |
| `Super + Alt + D` | dashboard |
| `Super + Alt + X` (hold) | X-ray: PID, CPU, memory and connections over every window |
| `Super + Shift + ;` | command line of the desktop: `:ws 3`, `:vol 40`, `:run obs`, Tab completes |
| `Super + Alt + Space` | app grid by rice (`omarchy-apps`): surface — the «Programs» launcher, Cozytile — its launcher with the app list, others — the stock dock grid |
| `Super + Esc` | power menu from the right edge |
| `Super + Alt + C` / `+ Shift` | screen shader on/off / next (CRT, TFT) |
| `Super + Alt + O` / `+ Shift` | next / previous transparency preset |
| `Super + Alt + U` / `+ Shift` | next / previous blur preset |
| `Super + Alt + W` | toggle the shell layout |
| `Super + Alt + E` / `Super + Shift + V` | emoji / clipboard |
| `Super + H/J/K/L` | smart focus (moves between floating and tiled sensibly) |
| `Super + Shift + H/J/K/L` | swap window |
| `Super + Ctrl + H/J/K/L` | resize; `Super + R` — resize submap |
| `Super + Ctrl + Shift + S` / `Super + .` / `Super + Shift + .` | toggle split / consume / expel |
| `Super + A` / `S` / `D` | three scratchpads: show and hide; with `Shift` — send the window there. Select all is `Super + Ctrl + Alt + A` |
| `Super + Tab` | smart float toggle |
| `Super + ;` / `Super + Ctrl + ;` | toggle workspace layout / keybindings cheatsheet |
| `Super + P` | tape layout: the main window on the left, the others in a column that scrolls to the focused one; again — the previous layout (`hypr/tape.lua` in the Customizer, no Hyprland plugins; shares are in Customizer → Windows) |
| `Super + Ctrl + Alt + P` | niri mode for any rice (see below); again — everything as it was |
| `Pause`, `Scroll_Lock`, `Break` | play/pause, next, previous (work on the lock screen too) |
| `F19` | switch keyboard layout (sent by kanata; `all`, because mouseless sits in between) |
| 4 fingers ← → / ↑ / ↓ | workspaces / overview / dashboard |

Everything else is Omarchy's stock bindings (`Super + Ctrl + ;` lists all of them).

**Screenshots (`PrtSc`, omasnap).** `~/.config/uwsm/env` sets a global `QT_SCALE_FACTOR=2.0`. On Wayland, Qt already
gets scale 2 from Hyprland, so the factor doubles it: omasnap saw a 720×450 screen and cropped the wrong area. The
wrapper `scripts/bin/omasnap` (→ `~/.local/bin`, first in `PATH`) starts it with `QT_SCALE_FACTOR=1`, so every way of
taking a screenshot is covered and nothing else changes. OCR (`Super + Ctrl + PrtSc`) reads Russian and English
(`OMARCHY_OCR_LANGS` in `env.lua`) once `tesseract-data-rus` is installed.

## Niri mode

`Super + Ctrl + Alt + P` turns the workspaces into a stack of strips, as in niri: a workspace is an endless row of columns (Hyprland's own
`scrolling` layout), workspaces change from top to bottom, empty numbers are skipped and there is always one new workspace at the bottom. No
Hyprland plugins: it is all in the Customizer's `hypr/niri.lua`. The mode is remembered in `~/.local/state/omarchy/niri`; the keys and gestures below work only while it is on.

| Keys | Action |
| --- | --- |
| `Super + ← →` / `H L` | column on the left, on the right |
| `Super + ↑ ↓` / `K J` | window in the column, from its edge — the next workspace |
| `Super + Shift +` the same | move the column; the window — inside the column or to the next workspace |
| `Super + Ctrl + ↑ ↓` | the whole column to the next workspace |
| `Super + PgUp / PgDn`, `Super + wheel` | workspaces; `Super + Ctrl + wheel` — columns |
| `Super + Home / End` | first, last column |
| `Super + [` / `]` | join the next column or leave the own one |
| `Super + R` | next column width (resize mode moves to `Super + Shift + R`) |
| `Super + Ctrl + Home / End` | centre the column / widen it to the free space |
| 4 fingers ← → / ↑ ↓ / pinch in | the strip / workspaces / overview |
| `` Super + ` `` | overview: the workspace zooms out, the whole strip and the neighbours are visible; arrows, `Enter`, `Shift + arrows` move, `Delete` closes, windows can be dragged |

Column width, a lone column filling the screen, focus in the middle and the overview scale are in Customizer → Windows and in the settings panel, group "Niri mode".
The four-finger gestures that the mode takes off for the time are listed in `gestures_4` in `input.lua`.

## Look

Animations, transparency, blur and the window-corner rule are set from the Customizer and survive a reload: it writes
`~/.local/state/omarchy-customizer/animations.lua` and `~/.local/state/hypr/{opacity,blur,screen-shader}` and re-applies
them after every `hyprctl reload`. For a reload without a flash of defaults, `looknfeel.lua` loads the Customizer hook
`hypr/customizer.lua`.

Extra window borders come from the [borders-plus-plus](https://github.com/hyprwm/hyprland-plugins/tree/main/borders-plus-plus)
plugin (official hyprwm/hyprland-plugins). `just hypr-plugins` builds it for the running Hyprland (the commit from
`hyprpm.toml`, otherwise `main`) into `~/.local/lib/hypr-plugins/`; rebuild after a Hyprland update. `looknfeel.lua` loads
it when the file is there and takes its settings from the global table `omarchy_theme_borders`, which a theme's
`hyprland.lua` may set (the rumda themes do: Rumda's double border); with any other theme there are no extra borders.
Window titlebars come the same way from [hyprbars](https://github.com/hyprwm/hyprland-plugins/tree/main/hyprbars): a theme
asks for them with the table `omarchy_theme_bars` (`config` — `plugin:hyprbars` keys, `buttons` — a list for
`hl.plugin.hyprbars.add_button`; the bruteon themes do, as in Bruteon's own `hyprland.lua`: a 38 px bar with a bold centred title and a 󰅖 key).
Without the table the plugin is not loaded at all; if Omarchy's own titlebars (`omarchy-hyprland-titlebars`) are installed,
ours are skipped, since both are called hyprbars.

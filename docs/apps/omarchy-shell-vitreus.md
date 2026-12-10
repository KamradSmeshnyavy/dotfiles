# Vitreus rice (liquid style)

[🇷🇺 Русский](omarchy-shell-vitreus.ru.md)

A port of [natepayn3/Vitreus](https://github.com/natepayn3/Vitreus) (MIT; his shell is written in pleamar, everything
here is my own QML that copies its look and motion). One entry in Customizer → Rices; the profiles **Glass, Retro, UwU,
Cyber, Milkbox, Doodle, Paper, Proxy** are the `Liquid-*` presets (style `liquid`, a theme `vitreus-*` or
`dynamic-vitreus`, and a `base` in `~/.config/omarchy/style.json` that changes the shape: glass or plastic).

## Panels flow out of the bar ("drip")

The dashboard, the settings panel, the power menu, the launcher (`liquid` skin), the stock module panels (audio,
network…) and the OSD grow out of their bar button the way Vitreus's drawers do: one piece of glass with the bar,
widening first and then pouring down, 7 % narrower mid-way, with a wide neck that becomes the concave join. When it
lands it sags and wobbles a little, then the content fades in rising 12 px; on close the content goes first, the
shape pulls back into the bar and the bar's edge ripples.

- His springs (mass 1, stiffness / damping): drip 235/21, settings 120/13, sag 360/38, wobble 581/22.
  `Spring.qml`, `DripMotion.qml`, the drip geometry in `DrawerGeom.qml` (kamradsmeshnyavy.widgets; copies in the
  bar, OSD and launcher plugins).
- The ripple: the closing panel writes `$XDG_RUNTIME_DIR/omarchy-bar-ripple.json`, the bar's glass frame
  (`ScreenBorder.qml`) plays it in `shaders/liquidglass.frag` (`ripple`).
- **For any rice**: Customizer → Widgets → *How panels appear*: `auto` (as the style says — `appear` in
  `style.json`; `liquid` → drip), `drip`, `classic` (`~/.config/omarchy/panel-shadow.json` `panelAppear`).
- Retro and Cyber (square bases) have almost no neck, as in Vitreus; Retro pixelates while it moves
  (`px = 16 · min(1, √(2.4 · |d − pq|))`, `Pixelate.qml`).
- **The launcher**, as in his code (`vitreus.plm`: `edg`, `lp.ty`) and his video: with a frame layout it lowers out of
  the middle of the top frame edge, hangs there as a drop, lets go and settles above the middle of the screen
  (`max(middle − 210, top + 24 + half its height)`, spring 180/16); with the bar on top (his Island) it hangs from the
  bar. The old look — flowing out of the menu button — is the separate skin `liquid-bar`.

## Joins

Anything at the bar or the frame is one piece with it (smooth union of the shapes, concave curve ≈ 22 px). A desktop
card closer than 64 px to the frame reaches for it (the gap closes by `1 − (gap − 14) / 50`, the rest is bridged by
the neck); two glass cards closer than 26 px merge into one piece of glass (`WidgetCard.qml`, `StyleCard.glassJoin3`).
An open panel (dashboard, settings, power menu) merges with a glass desktop card next to it as well, although they live in
different windows: the desk layer writes its cards to `$XDG_RUNTIME_DIR/omarchy-desk-cards[-float]-<screen>.json`,
`DeskNeighbour.qml` finds the nearest one and the panel's glass reaches for it without drawing over it (`cut3`).

## Parts

| Part | What | Where |
|---|---|---|
| OSD | a drop out of the right frame edge, 316 px plate: icon tile, pencil slider, percent in Space Grotesk 21/700 | `osdStyle: vitreus`, `kamradsmeshnyavy.osd/VitreusOsd.qml` |
| Player | 288 × 148 card: cover, visualizer bars, buttons, seek bar; floating — grip and pin | `mediaStyle: vitreus`, `VitMediaCard.qml` |
| Pulling the player out | from the dashboard: follows the pointer on a 415/24 spring, lifts, gets its own glass after 16 px; dropped outside the panel it stays there and settles | `Dashboard.qml` |
| Module panels | glass base: the stock card turns into liquid glass joined to the bar; a thin grip instead of the moulded tab (Retro keeps the tab) | `kamradsmeshnyavy.bar/PopDress.qml` |
| Clock, monitor | the big "2 / 42" clock and the CPU / memory / GPU rings | `clockStyle` / `sysinfoStyle: vitreus` |
| Colours | the settings panel (Super+Alt+I → COLORS) shows his theme cards: name, tagline, swatches; Glass (wallpaper colours) first | `sheet/Sheet.qml` |
| UwU | his "candy plastic", not glass: a pastel gradient across the screen (#ffb3dc → #cfc4ff → #aab4ff → #ffd0ea), a 3 px grape outline, a lit lip and a hard pink shadow — on the frame (skin `vitreus-frame-uwu`, key `candy`), panels, cards, launcher, OSD and the bar's module panels; cat ears, whiskers, stars, hearts and paw prints everywhere, the launcher too | `StyleCard.qml`, `BaseDecor.qml` |
| Cyber | dark glass frame (theme background at 86 %), near-square inner corners to match the windows, an accent hairline along the inner edge and glowing HUD brackets at its corners | skin `vitreus-frame-cyber` (`glassTint`, `hairline`, `hud`) |
| Settings | his Settings: rises out of the bottom frame's middle to the centre, sections in a column on the left, "SETTINGS › section", the body of the base | `sheet/Sheet.qml` (`Theme.vit`) |

`dashStyle: vitreus` is the glass-tile dashboard (`DashGlass.qml`), `pencils` the pencil one (`DashVitreus.qml`);
the Vitreus profiles keep the default dashboard, which plays the part of his calendar drawer with the player.

Only Glass and Cyber are glass in Vitreus; Retro, UwU, Milkbox, Doodle, Paper and Proxy have solid bodies of their own.
The Glass profile builds `dynamic-vitreus` in its own look (preset key `dynamic`: engine `rice`, scheme `vitreus`,
`dark`) on its own wallpaper and saves that in Customizer → Dynamic, so it no longer inherits the previous profile's look.

In Glass the windows look like the bar. A terminal (kitty, ghostty, alacritty, foot) has a clear background at 0.28, the bar's
tint, while its text stays sharp. kitty also makes the theme's panel colours see-through
(`transparent_background_colors`), so nvim and zellij turn to glass too. Window borders take the colour of the bar's rim (the theme tint plus a white highlight), with no shadow. With
`blur.xray` windows see only the wallpaper, as the bar does; the blur preset `vitreus-glass` blurs softly and dims bright
spots by 25% (brightness 0.75, contrast 0.8, vibrancy 0), so light text stays readable over neon signs. Other windows use the opacity preset `vitreus-glass`
(0.82 / 0.72), which fades the whole window, text included. `vitreus/build.py` → `add_glass_windows` appends all of this to
`dynamic-vitreus`, but only when the look's preset has `base: glass`. Dynamic in the Retro look stays solid.
How readable the glass is: settings panel (Super+Alt+I → Screen → Terminal → Glass windows), from *Like the bar* through
*Soft* and *Dimmed* (default) to *Tinted*, *Dense* and *Frosted*, where the terminal background gets denser and the
wallpaper under windows darker. `vitreus/glass.py` (`omarchy-vitreus-glass get | set LEVEL`) keeps the levels and
rewrites the blocks in the theme on the fly; the choice is `~/.config/omarchy/vitreus-glass.json`.
The Variant row in the settings panel (Super+Alt+I → Core) lists all the rice's profiles.

## Wallpapers

Vitreus has none of its own; his demos use paintings by Ismail Inceoglu from Wallhaven. `omarchy-themes/rices/vitreus/build.py`
downloads them by id (`6oqzgq`, `dpwq6o`, `dp35yo`, `725zyy`, plus one more of his per profile) into
`vitreus/walls/` (not in git) and links them into each theme: `0-original.jpg` is the profile's own, the presets start
on it. Customizer → Dynamic → *find wallpapers on Wallhaven* searches the month's toplist, like his `vitreus-wallhaven`.

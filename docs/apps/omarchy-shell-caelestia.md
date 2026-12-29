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
| **Matrix** | one line runs along the frame and round every open panel; scales, rings and workspaces are made of dots, so are the clock and big numbers. The text is in the system font (`omarchy font`), or, if you like, a pixel one or Google Sans. The colours can come from the theme or be black and white with one signal colour |
| **Islands** | no frame: three islands float over the wallpaper — workspaces, the clock with the track, status. The middle one grows into the dashboard or the launcher |
| **Solo** | a single dynamic island and nothing else: under the pointer it opens into a bar, and every panel grows out of it |
| **Skew** | everything at one angle: slanted bar pieces and panels, the launcher is a row of slices, volume is a row of ticks at the bottom |
| **Duo** | a thin line at the top (window title, clock, status) and a dock at the bottom that magnifies under the pointer; the launcher grows out of the dock |

**Settings of a variant** — `Super+Alt+I` → "Variant": thumbnails of every variant, the edge the bar sits on (in Notch: bottom,
left or right, the top belongs to the island), its thickness and contents, the frame and the rounding, and below them each
variant's own: the glass of Glass, what the island of Notch, Solo, Islands and Skew shows, the clock of Zen, its size and the song line, the line,
the dots and the font of Matrix, the distance from the screen edges in Islands, Solo and Skew, the magnification and hiding of the dock in Duo.
Changes are kept
for each variant separately (`~/.config/omarchy/caelestia/variants.json`); "Original look of the variant" forgets them, and a
preset from the Customizer applies the variant without them.

**Windows flush with the bar** (Classic, Glass, Matrix; off by default) — no gaps and no borders, as in DOT-MATRIX: windows touch the
bar, the frame and each other, and the frame rounds the outer corners. It is Omarchy's own "no gaps" toggle plus `windowFlush` in
`~/.config/omarchy/customizer/windows.json`; your gaps and rounding come back when it is off.

### Solo, Islands, Skew, Duo: details

- **Solo** — the island shows the same as in Notch, and for a second the workspace you have switched to. The bar is only there while
  the pointer is on it (or after the bar focus key); music playing adds a player row under it. Wi-Fi, sound and tray menus hang from the bar. "Keep its row free" off — the
  island hangs over the windows.
- **Islands and Skew** — the bar can be on any edge, the clock stays at the top; pointing at it opens the dashboard. If the dashboard does not fit between the pieces
  of the bar, it drops under the bar instead.
- **Skew** — `←` / `→` or the wheel walk along the slices; the Omarchy menu, the clipboard and files stay a list. The Super+M panel,
  the sidebar and settings are straight, and so are the windows: Hyprland cannot slant them.
- **Duo** — the dock is the same list as "Apps" of the bar (pins, groups, folders). Right click — the menu of the app, middle click
  — a new window. There is no application menu (File, Edit…): Wayland apps do not give it to the shell.

### Notch: what the island shows

In order of importance: volume / brightness → a notification → a timer or a focus session → music → the clock. Pointing
at it opens more (date and weather, player buttons). Left click — dashboard (on a notification — its action), right click —
sidebar, middle — play / pause, wheel — volume. In fullscreen it is hidden and notifications come as ordinary cards.

While a song is sung, its current line stands in place of the title (also in Solo, Islands and Skew); in the breaks, and when
lrclib.net has no synced lyrics, it is the title. Off — "Song line" in the settings of the variant.

### Zen: where the clock goes

`scripts/zen-place.py` takes the cut-out of the wallpaper made by the wallpaper-effects plugin and looks for a place where
the object covers the digits only partly — no digit is ever hidden more than half. No object — the clock stands on the
calmest part of the picture. It fades out behind tiled windows. Lines of the song need lyrics found for the track.

## Wallpapers

The carousel (`Super+Space`, then `>wallpaper `, or `Super+M` → Look → Wallpaper) has three tabs; Up / Down switches the
tab, Left / Right browses:

- **Theme** — the current theme's wallpapers;
- **Library** — the folders in `launcher.wallpaperFolders` (`~/Pictures/Wallpapers` by default, with subfolders);
- **Live** — videos and GIFs from the library and every installed theme; the launcher action is `>live wallpapers`.

Live wallpapers move while you browse: a short silent clip on the card, and the video itself on the desktop through `owe`,
Omarchy's wallpaper engine (there is no second video engine). Leave without choosing and the previous wallpaper comes back.
To turn it off: Settings → Launcher → Live wallpaper preview.

While a live wallpaper is set, `Super+M` → Look shows pause, sound and volume. Sound is off by default and goes silent while
something else plays. Under windows and in full screen `owe` itself stops the video, and the sound with it (Customizer →
Wallpaper FX → Live wallpapers).

**Colours from the wallpaper** (same place) is the `dynamic-caelestia` theme, made from the picture or a representative frame
of the video. The accents are the colours that catch the eye, at their real saturation: a small pink light matters more than
a large grey wall (`eye.py`; the original takes the most common colour and turns it into a pastel). The second and third
accents are the picture's next colours, panels take the hue of its dark or light areas, and the terminal and code highlighting also use only the picture's colours: with no green in it, a grey or another of its
colours takes that slot. The exception is red for errors, which is always there.
Chosen separately from the scheme: the leading colour (the most striking one or the second: blue or pink for a blue lake under a
pink sunset) and the panel background (neutral or the wallpaper's own colour): `--lead bright|second`, `--panels dark|colour`. The
theme follows the wallpaper; browsing the carousel leaves it alone, choosing changes it. Schemes: Auto, Soft, Vivid, Exact (no
saturation limits), One tone, Pywal (the 16 most common colours, as in Modern; the too dark ones are lifted until they read);
light and dark. While the theme follows the wallpaper, the carousel shows a strip under the selected card: the exact colours it
would set. The first look at a wallpaper takes a moment, then it is remembered (`omarchy-rice-dynamic palette caelestia <files>`). From a terminal: `omarchy-rice-dynamic build caelestia [wallpaper]`.

**Colours in code** (same place, `--code classic|accent|calm`) decides what each wallpaper colour paints in nvim, Helix, VS Code,
lazygit and other apps; the terminal's 16 colours stay the same. *Original* is the original's layout, tied to terminal slots.
*Accent* goes by importance: functions get the main colour, keywords the second, types the third, strings the calmest of the
rest. *Calm* keeps two colours, for functions and for values, and leaves everything else neutral. In the last two, errors are
always a real red, even if the wallpaper has none (`syntax.py`).

**Shell colours** (`Super+M` → Look, or Settings → Wallpaper & style):

- *Omarchy theme* — the theme's colours as they are, the way DOT-MATRIX takes them: its background, text and accent untouched,
  its own card and selection colours. What is on lights up in the text colour, what is chosen in the accent; the second and
  third are other theme colours unlike the accent. Matrix does not darken the background here. Only pale secondary text
  changes: it is raised until it reads;
- *One colour* — the theme's background and text, with the second colour mixed from the accent;
- *Material* — a Material 3 palette built from one colour (the theme's accent or a picked swatch), which also tints the
  background and text. Caelestia's own themes bring their exact scheme;
- *By role* — Material, with a meaning for each colour: the main one is what is chosen, the second what is on and how much,
  the third the clock, weather and calendar. If the second colour is almost grey, what is on keeps the main one.

**Options shared by every rice** are in the settings window too: Windows, Effects, Window animations, Mouse and keyboard,
Reading, Idle and screen, plus the wallpaper look and the font set in Wallpaper & style. The pages are in
`adapters/modules/settings/SheetPages.js`; values are read and applied by the shared settings sheet (`sheet.py` of
kamradsmeshnyavy.widgets) through `SheetStore.qml`. "Undo changes on this page" returns what the variant and Customizer set;
gaps, border and rounding belong to Customizer itself and are undone there.

**Launcher modes**: `>files` finds files in the home folder with `fd` (words in any order, the newest files when empty):
`Enter` opens, `Shift+Enter` copies the path, `Alt+Enter` opens the folder, `Ctrl+Enter` puts it on the shelf; a preview is
shown next to the list. `>keys` (`Super+Ctrl+;`) is a sheet of every Hyprland binding by topic, with search; titles and topics
are in `adapters/i18n/keys.json`, unknown bindings go to "Other" under their own description.

**Utilities panel** (bottom corner): *From the screen* reads text, a QR code or a colour; the *shelf* keeps files for later.
Drag a file to the side of the screen or to that corner and the panel opens by itself; drag a tile out to take one file, the
icon to take all. The shelf keeps only paths (`~/.local/state/omarchy/caelestia-shelf.json`), the files stay where they are.
Both cards can be turned off in Settings → Panels → Utilities.

**Webcam mirror** — in the same panel (or `omarchy-shell caelestia mirror`): look at yourself before a call, flip the picture, take a
photo (`~/Pictures`), switch cameras. The camera is on only while the panel is open.

**Dictation** — a button among the quick toggles (or `omarchy-shell caelestia dictation`). It starts the program chosen in Omarchy
(Voxtype or Superwhisper) and offers to install Voxtype if there is none. While it listens, the island shows the time, the bar a red
icon; a click on either stops it.

**Clipboard** — colours (hex, rgb, hsl) and palettes are shown as swatches, the preview gives a colour in all three notations; links have an
icon of the site kind and open with `Alt+Enter`. Nothing is looked up on the network.

**Clock and tray** — nine clock styles (plain, contrast, badge, flip board, dots, DOT-MATRIX, hands, ring, binary) for the bar and the island:
Settings → "Variant" or Taskbar → Clock. Tray icons: as they are, grey or in one colour (Taskbar → Tray). The logo of the bar is Arch by
default; others are in "Logo and power".

**Side menu** (`Super+N`) — notifications on top, the tools under them as a row of tiles: a click opens one card, a second click closes it. A lit
tile is on (keep awake, the camera, files on the shelf); while the screen is recorded the tile is red with the time. Right click on
"Awake" switches it at once, on a running recording — stops it. Settings → Sidebar → "Tools as tiles" (`sidebar.tiles`) brings all the
cards back; the separate tools panel always shows them all.

**Battery** — nine styles as well (icon, icon and number, number inside, DOT-MATRIX, segments, ring, line, terminal, hearts):
Taskbar → Status icons → "Battery style", key `bar.status.batteryStyle`. In a side bar the scales stand upright; while charging the
next division blinks, in DOT-MATRIX a light runs to the end of the row. Red — 20 % and less on battery.

**Countdown**: shutting down, rebooting and logging out wait 5 seconds. Pressing again goes at once; `Esc`, another button or
closing the menu cancels. The length is in Settings → Panels → Session (0 turns it off).

`fastfetch` in every Caelestia theme shows the Caelestia logo in the theme's colours and a strip of them below. kitty and
Ghostty get a picture, tmux and other terminals the same logo drawn with characters; a window narrower than 70 columns gets none.

The original's 26 wallpaper transitions are in Customizer → Wallpaper FX → Transitions of Caelestia (`cae-*`) and work in
any rice.

## Install

`install.sh --with caelestia` of the Customizer adds the plugins, the themes and the shell code; what each optional program is for —
[README of the rice](https://github.com/KamradSmeshnyavy/omarchy-rices/blob/main/caelestia/README.md). In these dotfiles
`just link` does it.

## Keys

`Super+M` — quick panel, `Super+N` — sidebar, `Super+Alt+D` — dashboard, `Super+Alt+I` — settings, `Super+Alt+Space` — launcher, `Super+Space` — the centre.
More about them: [widgets](omarchy-shell-widgets.md).

## Under the hood

| | |
| --- | --- |
| Settings | `~/.config/omarchy/caelestia/settings.json`, re-read live; the variant is `look.variant` (`classic`, `glass`, `notch`, `zen`, `slate`, `matrix`, `islands`, `solo`, `skew`, `duo`) |
| Switch from a script | `backend/run.py apply variant Caelestia-Notch` in the Customizer plugin (`Caelestia` is Classic); `variant-reset` is the original look |
| Presets | Customizer `presets/Caelestia*.json` over `styles/caelestia.json`; the style resets every key a variant may change |
| Wallpaper tabs | `adapters/services/WallLibrary.qml`, `adapters/scripts/walls.py` (list, thumbnails, clips; cache `~/.cache/omarchy-caelestia/walls`) |
| Colours from the wallpaper | `eye.py` (finds the colours), `dynamic()` in `build.py`; the HCT colour maths is in `hct.py` |
| Island, Zen | `adapters/modules/island/Island.qml`, `adapters/modules/background/ZenScene.qml` |
| Checks | `test/compile/run.sh` — every QML file compiles; `test/host/run.sh` — the shell in a separate process |
| Login screen | `omarchy-themes/sddm-themes/caelestia` |

### Keeping it cheap

Any running animation makes Qt redraw the whole window at the refresh rate, even when it moves something off screen. So:

- decoration that moves while music plays (cover, wave, drifting shapes) and the gauges share one 30 Hz tick:
  `adapters/services/Ticks.qml`, subscribed to through `adapters/components/Ticker.qml`;
- pages of the dashboard that are not on screen do not animate (`live: root.active`);
- a value that creeps (song position) is set, not animated; only a jump of more than 2 % glides;
- no `ClippingRectangle` or `layer` around content that changes all the time: each one adds a frame per change.

Measured in an isolated session, frames per second of the open dashboard: 72 → 5 without a player, 85 → 44 with music.

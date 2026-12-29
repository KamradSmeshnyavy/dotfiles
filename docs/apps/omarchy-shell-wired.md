# Wired rice (ASCII desktop)

[🇷🇺 Русский](omarchy-shell-wired.ru.md)

After [erdajt/hyprdots](https://github.com/erdajt/hyprdots): a dark desktop drawn in text, cards tagged
`[ node NN ]`, seven palettes that recolour everything. His repository has **no licence**, so nothing of his code or
art is used: every part here is my own QML and Python, and the pictures are my own **operator** character (low
ponytail, round glasses, big headphones, hoodie) and her room, drawn as SVG and turned into ASCII. From him come the
idea, the 16 named colour roles and the choice of palettes; a few of his landscape wallpapers are downloaded at
build time (below). One entry in Customizer → Rices; the palettes are its profiles.

## Themes — `omarchy-themes/rices/wired/`

| | |
| --- | --- |
| Themes | `wired-rose-pine` (main), `-catppuccin-mocha`, `-dracula`, `-everforest`, `-nord`, `-tokyo-night`, `-tokyo-dracula`, `-mono` (greyscale, own) |
| Roles | `base love pine gold foam iris rose text muted surface overlay highlight_med highlight_high iris_bright subtle text_bright` — every theme ships them in `wired.json`, every shell part reads it |
| Terminal | the palettes' own terminal ports, CaskaydiaCove, a steady block cursor |
| Neovim | the palette's official scheme **or** my generated `wired-<palette>` (syntax roles laid out like the official one); `omarchy-wired-nvim gen\|official` picks which loads |
| Windows | 3 px gradient border (`rose` → second colour, 45°), corners 7, quick `popin 3%` motion (Customizer style `wired`) |

`python3 build.py` builds all seven; `python3 cells.py` redraws the ASCII scenes (portrait and room, 40 / 48 frames).

## The ASCII pipeline

- `art/operator.svg`, `art/scene.py` — the character and the room (cables, CRT stacks, racks, desk), grey only.
- `cells.py` — picture → cells: each 8×16 cell holds a glyph and two colour **roles** (glyph and backing), so one
  animation is drawn in any palette. The *shaded* method picks the glyph closest to the cell's shape and a dark backing
  from its darker half — lines and edges read, flat areas get a dense texture.
- `kamradsmeshnyavy.background` → `AsciiLayer.qml` + `shaders/ascii.frag`: plays `<wallpaper>.cells.json` over the still
  wallpaper; stops under fullscreen windows and after 5 idle minutes.

## Shell parts

| Part | Where | Notes |
| --- | --- | --- |
| Bar | bar `modules/WiredModule.qml`, skin and layout `wired` | Arch mark, workspaces with a `rose` underline, clock (hover: calendar, wheel: months), focus / keep-on, VPN, volume / network / cpu / memory / temperature with sliding details; a strip of the operator's face under the bar (background plugin, `wiredStrip` in the skin) |
| VPN | `scripts/bin/omarchy-wired-vpn` | v2rayN (tunnel + current profile name) and Tailscale (exit node); the exit country from `cloudflare.com/cdn-cgi/trace` through the VPN (cached 5 min, only the country code is kept), else GeoIP of the server, else the profile name |
| Dashboard | widgets `DashWired.qml` (Super+Alt+D) | block clock, GitHub year (`omarchy-wired-github`, through `gh`, cached 15 min), incoming notifications (discard / mute only hide them — `~/.local/state/omarchy-wired/hidden.json`), signal switches, an ASCII globe turning to the exit country (Natural Earth 110 m land, public domain), time per app (own counter, focused window class every 10 s) |
| Super+M | widgets `menus/MenuWired.qml` | «layers»: sections stacked like cards, j / k dive deeper, Enter opens one (Wi-Fi, Bluetooth, audio lists; display, uplink, power pages) |
| Settings | widgets `sheet/SheetWired.qml` (Super+Alt+I) | card window, sections as `[ NN ] name` rows |
| Player | widgets `players/PlayerWired.qml` (Super+Alt+M) | «now playing» card, level bars, block progress |
| Launcher | menu `WiredView.qml` (Super+Alt+Space) | vim modes: insert (type), normal (j/k, gg/G, Ctrl+d/u, `/`, Enter), visual (`v` marks, Enter starts all marked) — the menu plugin asks a skin's `keys(event)` first |
| Lock | lock `designs/Wired.qml` | the operator's portrait in ASCII, a block clock, a «session sealed» window |
| OSD, notifications | osd `WiredOsd.qml`, notifications `components/WiredCard.qml` | cards like the dashboard's |
| Wallpaper picker | image-picker style `wired` | straight cards, corner 6 |

## ASCII for any wallpaper (any rice)

- **Live look** — Customizer → **ASCII** → *ascii* / *ascii-mono* (or the glyph picker's *look*): the background shader
  redraws whatever wallpaper is set in CaskaydiaCove glyphs, in its own colours or the theme's tone
  (`~/.config/omarchy/wallpaper-look.json`, `look.frag`).
- **Files** — Customizer → **ASCII**: the current wallpaper, a folder (`O`) or images (`o`) become new wallpapers of the
  current theme (`scripts/asciify.py`). *Colours* (picture / theme tone) and *Method* (by shape — finer — / by density)
  are switches at the top and apply to every conversion, source images included (`~/.config/omarchy/ascii.json`).

## His wallpapers

`build.py` downloads his landscapes and abstract pictures (Tokyo street, flowers, cat, katana, squiggly, space,
Arch logos, forests) into `~/.cache/omarchy-wired/walls` and puts them into the themes as `0r-*.jpg` (not in git).
Pictures of characters from other franchises are left out; drop any picture into a theme's wallpapers yourself, and the
ASCII tools work on it.

## Boot and login (sudo; each script can undo)

| | Install | Undo |
| --- | --- | --- |
| SDDM login | `omarchy-lock-themes sddm wired` (look first: `sddm-test wired`, Ctrl+Q closes) | `omarchy-lock-themes sddm reset` |
| Boot menu (Limine) | `rices/wired/install-limine.sh` (`--dry` shows it) | `install-limine.sh --undo` |
| Splash and disk prompt (Plymouth) | `rices/wired/install-plymouth.sh` | `install-plymouth.sh --undo` |

- Limine draws its menu as a text terminal, so the window, the WIRED header and the hints are painted on the wallpaper
  (`limine_wall.py`) and the menu is fitted into the window with `term_margin`. Tested in QEMU with the real Limine.
- Plymouth: the rebuild goes through `limine-mkinitcpio` (`plymouth-set-default-theme -R` calls plain mkinitcpio,
  which Omarchy has no presets for). Test it only from a text console with `--tty`:
  `sudo plymouthd --tty=/dev/tty3; sudo plymouth --show-splash; sleep 6; sudo plymouth quit` (back: Ctrl+Alt+F1).
- If a boot screen goes wrong: type the disk password blind; or press `E` in Limine and remove `splash`; or boot a
  snapshot from *Snapshots* (they keep their old images). Then run the script's `--undo`.

Re-run the SDDM, Limine and Plymouth installers after switching palettes — they bake the current colours in.

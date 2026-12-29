# HEX rice (operator's workstation)

[🇷🇺 Русский](omarchy-shell-hex.ru.md)

My own hacker rice, not a port: the desktop is put together from tmux, msfconsole, nmap, dmesg, hexdump and menuconfig,
and it shows live data of this very computer instead of decoration. One entry in Customizer → Rices, 13 profiles plus
your own palette. This page is the map: which key, which file, where the state is. How each part behaves is described in the
[rice README](https://github.com/KamradSmeshnyavy/omarchy-rices/blob/main/hex/README.md).

## Keys

| Key | What opens |
| --- | --- |
| Super+M | console (msfconsole): modules, `set volume 40`, `use wifi` |
| Super+Shift+; | command line `:` of the whole desktop |
| Super+Alt+X (hold) | x-ray: PID, CPU, memory, connections and watts over every window |
| Super+Alt+D | dashboard, the recon board |
| Super+Alt+M | player (ncmpcpp) |
| Super+` | workspace overview (tmux `choose-tree`) |
| Super+Alt+I | settings (`menuconfig`), palette editor |
| Super+Space | the centre (clock, search, mixer, system), common to all rices; `>` or `?` in it opens the launcher |
| Super+Alt+Space | launcher (fzf) |

The keys are common to all rices (`apps/hyprland/bindings.lua`), the rice only changes what they open. The command line and
the x-ray work with any rice.

## Parts

Every QML file of the rice starts with `Hx` or has `Hex` / `Hx` in its name. Plugins are `kamradsmeshnyavy.<name>`.

| Part | Plugin and file |
| --- | --- |
| Bar | bar: `modules/HxModule.qml`, skin and layout `hex` |
| Live wallpaper | background: `HxLive.qml`, `HxNetMap.qml` (network map), `HxRain.qml` (digit rain) |
| Console, dashboard, player, overview | widgets: `menus/MenuHx.qml`, `DashHex.qml`, `players/PlayerHx.qml`, `OverviewHx.qml` |
| Command line, x-ray | widgets: `HxCmd.qml`, `HxXray.qml` |
| Decode effect | widgets: `HxDecode.qml` (labels), `HxBreach.qml` + `shaders/hxdecode.frag` (windows) |
| Activity sounds | widgets: `HxSound.qml`, script `omarchy-hex-sound` |
| Login intro | widgets: `BootHx.qml` |
| Settings sheet | widgets: `sheet/SheetHx.qml` |
| OSD, notifications | osd: `HxOsd.qml`; notifications: `components/HxCard.qml` |
| Lock | lock: `designs/Hex.qml` |
| Launcher | menu: `HxView.qml` |
| Wallpaper and theme picker | image-picker: `HexFiles.qml` |
| Boot menu, splash | `omarchy-themes/rices/hex/install-limine.sh`, `install-plymouth.sh`, pictures by `boot/boot.py` |
| Login screen | `omarchy-themes/sddm-themes/hex/` |

## HEX Minimal

The profile `hex-minimal` keeps the terminal look, the data and the keys, with less on the screen and one font (JetBrains Mono).
Every part checks `look.variant === "minimal"` in `hex.json` (`calm` in the code).

| Part | File | Differs from HEX |
| --- | --- | --- |
| Bar | layout and skin `hex-tmux` (bar) | session tag, workspace numbers, VPN, sound, battery, clock; the icon bars `hex-calm`, `hex-calm-center` (`HxCalm.qml`) stay in the Customizer |
| Dashboard | `DashHex.qml` | a window with clock, traffic and top, no hexdump; `1`, `3`, `5` open hosts, sockets and auth |
| Super+M | `menus/MenuHx.qml` | no header, banner, paths or table head; one line of log |
| Player | `players/PlayerHx.qml` | no header and no list of played tracks, the spectrum sits beside the cover |
| Super+Alt+I | `sheet/SheetHx.qml` | one frame, no instructions or buttons, groups on the first page; `Tab` moves along the rows |

The other parts still have the full HEX look with the new font.
Windows of the profile are square. The launcher stays as in HEX.

Super+M in every HEX profile: `tray` opens the menus of the programs in place (`→` in, `←` back, or `menu <program>`), `alerts` keeps the log
(Enter reads a message, `→` goes to its window), `vpn` opens the v2rayN menu and copies the local address, `display` has the keyboard backlight,
screenshot and text capture. `?` is the help for the open module, `man <word>` explains a module, an option or a command.

## Files

| File | What it is |
| --- | --- |
| `hex.json` in the theme | roles and look of the profile; every shell part reads its colours from here through `HxPal.qml` |
| `~/.config/omarchy/hex.json` | your options: `decode`, `activity`, `activityVolume`, `wall`, `mask`, `view` |
| `~/.config/omarchy/hexcmd.json` | your own `:` commands |
| `~/.local/state/omarchy/hex-history` | history of the command line |
| `~/.local/state/omarchy-hex/` | what stood before the boot menu and the splash were installed, for `--undo` |

| Script | |
| --- | --- |
| `omarchy-hex-colors` | your own palette from three colours: background, accent, alert |
| `omarchy-hex-recon` | data for the map, the dashboard and the x-ray; reads what the system knows, scans nothing |
| `omarchy-hex-sound` | synthesizes the activity sounds |

## Boot and login (sudo)

| | Install | Undo |
| --- | --- | --- |
| Boot menu (Limine) | `rices/hex/install-limine.sh` (`--dry` only builds) | `install-limine.sh --undo` |
| Splash and disk passphrase (Plymouth) | `rices/hex/install-plymouth.sh` (`--build` only builds) | `install-plymouth.sh --undo` |
| Login screen (SDDM) | `omarchy-lock-themes sddm hex` (look first: `sddm-test hex`) | `omarchy-lock-themes sddm reset`, or `sddm wired` for another theme |

- The colours and the font of the current profile are baked in: run the installers again after changing it.
- `--undo` brings back what stood before the first install, `sddm reset` always returns the stock Omarchy screen.
- If the splash does not show up, Esc usually switches Plymouth to text; the passphrase can also be typed blind. Or press `E` in Limine and
  remove `splash`, then run `install-plymouth.sh --undo`.

## Changing the rice

- `HxPal.qml` is the same file in every plugin, `HxDecode.qml` in bar and widgets: carry an edit over to all copies.
- `HxRain.qml` and its shader in lock, the shader and `hex-atlas.png` in `sddm-themes/hex` are copies from background.
- Shaders: `just shaders-wallpaper`, `just shaders-picker`, `just shaders-widgets`.
- Themes: `python3 omarchy-themes/rices/hex/build.py [profile…]`. Do not edit the built themes, the next build overwrites them.
- After an edit run `omarchy restart shell` and look for `plugin load failed` in `journalctl --user`.

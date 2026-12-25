# Kitty

[🇷🇺 Русский](kitty.ru.md)

A fast GPU-accelerated terminal emulator — the main terminal here.

## Paths

- **In the repo:** `apps/kitty`
- **Linked to:** `~/.config/kitty`

## What differs from the defaults

### Fonts

- `kitty.conf` keeps the stock font: **Maple Mono NF CN**; feature sets come from the chosen look (by default the same as in ghostty: `ss01`–`ss04`, `-calt`), size 12
  (on screen — times the GNOME text scale, as in ghostty).
- The system font profile (`omarchy-font-profile`) overrides family, variants and size in a generated
  `fonts.conf`, included last (`globinclude fonts.conf`) and ignored by git — switching fonts leaves no diff.

### Two looks: like ghostty and the classic one

`omarchy-kitty-look` switches the look, open windows change at once (the cursor shape at the prompt — in new windows):

| Command | Look |
|---|---|
| `omarchy-kitty-look ghostty` | like ghostty (default) — `look-ghostty.conf` |
| `omarchy-kitty-look classic` | the previous kitty — `look-classic.conf`: size 14, denser antialiasing, its own Maple sets, a beam cursor at the prompt |
| `omarchy-kitty-look toggle` | switch to the other one |
| `omarchy-kitty-look` | show the current one |

The choice is kept in the untracked file `apps/kitty/look`, read by `look.py` (`geninclude` in `kitty.conf`). The settings that differ live
only in the `look-*.conf` files. Colours, opacity, the profile font and keys do not depend on the look.

### Rendering matched to ghostty

In the `ghostty` look letters, ligatures, box lines, padding and the cursor were compared with ghostty pixel by pixel.

- `text_composition_strategy legacy`, `dim_opacity`, `box_drawing_scale`, `underline_exclusion 0`, `disable_ligatures cursor`,
  the grid starts at the top left corner (`placement_strategy top-left`).
- The cursor is a steady block, at the prompt too (`shell_integration no-cursor`).
- `ghostty-match.py` (`geninclude`, runs when the config loads) multiplies the size by the text scale and corrects line height,
  baseline and underline per font, from the measurements in `ghostty-match.json`.
- New font, other text or monitor scale — measure again: `apps/kitty/ghostty-calibrate.py` (windows on workspace 9, half a minute);
  verify with `--check`. Each font is measured as if its profile were on (the font is the system monospace too).
- Settings cannot reproduce: `░▒▓` drawn as dots instead of a fill, the curly underline shape, the place of the beam and underline cursors
  (a few pixels off), wide bold italic letters clipped by the cell.

### Neovim integration (kitty-scrollback.nvim)

- `Alt + P` — open the whole scrollback in Neovim.
- `Super + Shift + P` — open only the output of the last command.
- `Ctrl + Shift + right click` — open the clicked command output in Neovim.

### Look and windows

- Background blur `background_blur 64`; opacity comes from the theme / Customizer transparency presets. Since Omarchy 4.6
  terminal configs of git themes are dropped: `omarchy-app-themes` writes their opacity number to `style.conf`.
- Window decorations hidden (`hide_window_decorations titlebar-only`).
- Colours follow the Omarchy theme: `include ./themes/theme.conf` points at the current theme.
- `globinclude style.conf` — the Customizer style (window padding, cursor shape), written by `omarchy-app-themes`.

### System tweaks

- Remote control is allowed over a socket (`allow_remote_control socket-only`) for scripts and kitty-scrollback.
- macOS: Option works as Alt (`macos_option_as_alt`), the title bar matches the background.

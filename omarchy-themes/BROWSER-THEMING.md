# Browser theming for Omarchy themes

Dark Reader, Stylus and Surfingkeys in Helium, Firefox and Zen follow the current Omarchy theme, and so do the Firefox and Zen interfaces.

## Pieces

| Path | What it does |
|---|---|
| `hooks/theme-set` | Omarchy `theme-set` hook (→ `~/.config/omarchy/hooks/theme-set`); runs the sync scripts |
| `hooks/post-boot.d/darkreader-sync` | applies Dark Reader / Surfingkeys themes left pending at logout |
| `scripts/omarchy-darkreader` | picks the theme's `dark-reader.json` or generates one from `browser-templates/efterklang/Dark-Reader-Settings.json` (colors only), turns itself off on sites that a checked Stylus style already colours, writes it into Dark Reader's storage while the browser is closed; also sets the browsers' own page fonts and light/dark sites (see below) |
| `scripts/omarchy-stylus` | recolors the official Catppuccin userstyles (`browser-templates/catppuccin/stylus-import.json`, lib inlined from `lib-std-v1.less`) to the theme palette and makes them active at the next browser start (Firefox: written into Stylus' database; Helium: `helium-launch`) |
| `scripts/web_look.py` | shared by both: the page font, which extension owns which site, parsing of a theme's `web.css` |
| `scripts/firefox_idb.py`, `scripts/stylus-compile.cjs` | read and write Firefox extension IndexedDB (structured clone + snappy); compile usercss with Stylus' own `worker.js` / `less.js` under node |
| `scripts/omarchy-firefox-chrome` | Firefox interface (userChrome / userContent) in theme colors: `stock` view for the stock font profile, `dotmatrix` view for the others |
| `scripts/omarchy-zen-theme` | Zen interface (userChrome / userContent, accent, window scheme, transparency, mods) in theme colors and the Customizer style, see [Zen](#zen) |
| `scripts/omarchy-surfingkeys` | swaps the theme block (`const hintsCss` … `settings.theme`, or appends it if missing) inside Surfingkeys' `snippets` in Helium and Firefox, keeping the rest of the config; uses the theme's `surfingkeys.js` (rose-pine-hacker*, kept as-is) or generates one from `browser-templates/surfingkeys/rose-pine.js` (colors only); font is the font profile's mono |
| `scripts/omarchy-stylus-serve` + `systemd/omarchy-stylus-server.service` | serve the styles on `127.0.0.1:47860–47875` (Stylus throttles per host:port) |
| `scripts/helium-browser` | `~/.local/bin` wrapper: runs `omarchy-darkreader apply` and `omarchy-surfingkeys apply`, then starts Helium through `omarchy-stylus helium-launch` |

After a theme change, fully close and reopen the browser. Firefox and Zen apply styles
before startup. Helium gets them in a short windowless run before the real one, 3–6 seconds.

- **Firefox.** While Firefox is closed, `omarchy-stylus` builds each changed style with Stylus' own
  `worker.js` and `less.js` (taken from the installed XPI, run under node) and writes it straight into the
  `stylish` IndexedDB. The result is byte-identical to what Stylus produces itself: same sections, same
  `originalDigest` = sha1 of the source, user variable values kept.
- **Helium.** The local desktop entry calls `helium-omarchy`, a second name for the wrapper
  that avoids a collision with the system launcher. On the first launch after a theme change,
  the wrapper starts Helium without windows, waits for Stylus to load its database, then uses `API.usercss.install()` in the
  service worker to install missing or changed styles from `www/import.json`. It preserves
  disabled styles and variable values. The wrapper checks the stored source and compiled
  sections before recording success in `primed.json`. Failures appear in
  `~/.local/state/omarchy/stylus/log.txt` and are retried on the next launch.
  The wrapper then closes that Helium and starts the normal one, so the previous session's tabs stay intact. The private
  CDP pipe must not stay on the browser you use: with it `navigator.webdriver` is `true`, and Cloudflare refuses the
  "are you human" check (ChatGPT, pwn.college). No debugging port is opened.

If a browser is open during a theme or font-profile change, `omarchy-darkreader` shows a notification
with a **Перезапустить** button. It sends SIGTERM to the browser's main process (a clean quit that saves
the session), applies everything, runs `omarchy-stylus prime`, and starts the browser again with its tabs
(`helium-browser --restore-last-session`; Firefox gets `browser.sessionstore.resume_session_once`).
After any close, the waiter also runs `omarchy-stylus prime` and `omarchy-surfingkeys apply` for that browser.
Without the button, the changes apply on the next close.

The browsers themselves follow the theme too, so pages look the same in both:

- **Light or dark sites.** Helium takes `prefers-color-scheme` from gsettings, which Omarchy sets per theme.
  Firefox gets `layout.css.prefers-color-scheme.content-override` in `prefs.js` (0 dark, 1 light, from
  `omarchy-theme-color mode`). It must not be set in `user.js`. A forced dark value there made sites
  serve their dark markup on light themes, which Dark Reader then recolored badly.
- **Page fonts.** These are the sans and mono of the font profile (`WEB_TEXT` in `web_look.py` overrides the sans: IBM Plex Sans in `nodes`). Helium: `webkit.webprefs.fonts` in
  `Preferences` (standard, sans-serif and serif get sans; fixed gets mono). Firefox: `font.name.*` for
  `x-western` and `x-cyrillic`.
- The **DOT-MATRIX fonts** userstyle gets a new `@version` whenever its rules change; Stylus skips updates that
  are not newer. It sets the page font on every site and in every profile, leaving icon fonts, code, SVG and formulas
  alone. Dark Reader's own font option is off: it did nothing on the sites it is disabled for, so the font used to change
  only on some of them.
- **One site, one owner.** Two extensions colouring the same page undo each other (links went back to blue). Sites whose
  style was checked (`VERIFIED` in `web_look.py`) are added to Dark Reader's `disabledFor`; styles that lag behind the
  site's markup (`OUTDATED`) are not served, and Dark Reader colours those sites. Sites that could not be checked without
  signing in keep both. `omarchy-stylus` writes the list to `~/.local/state/omarchy/stylus/sites.json`, so it runs before
  `omarchy-darkreader`.
- **Theme look for sites.** A theme may ship a `web.css`: `@-moz-document` blocks with `{{name}}` for palette colours
  (Catppuccin role names, plus `accent` and `on_accent`) and `@styled` for "all sites that have a style". It is appended
  to the DOT-MATRIX fonts style. Nodes uses it for square corners, thin frames, the selection, scrollbars and touches for
  Gmail, YouTube, GitHub, Google, Wikipedia, ArchWiki, chess.com, lichess, Habr, pwn.college and Codeberg. `@dark` before
  a condition limits the block to dark themes.
- **Dark Reader colours matched to the palette.** Dark Reader leaves dark sites almost as they are. It keeps every
  recalculated colour in a `--darkreader-<kind>-<colour>` variable, and `browser-templates/surfingkeys/web-tint.js` gives
  those new values: the page background becomes the theme's (layers keep their steps), greys become the theme's greys,
  blues become the accent. Red, green and yellow stay. The script lives in the Surfingkeys settings, so it covers any
  site, but only for themes with a `web.css`; in a light theme it leaves dark sites alone. On a heavy page it costs
  0.3–0.9 s of CPU per load. Right after a settings change the first tab may open without it; reload the page.
- **Built-in list of dark sites.** Dark Reader switches itself off on 1318 sites. `DARK_SITES` in `web_look.py` turns it
  back on (`enabledFor`) for Steam, HackTheBox and others. Do not add Discord: its login QR code becomes unreadable.
- **Accent.** Stylus passes the values of a style's `@var` lines to Less as `modifyVars`, and those win over anything
  written in the code, so the accent cannot be set in the override block: it stayed `mauve`, which in grey themes is the
  text colour (white buttons with white text). `default_accent()` moves the default in the `accentColor` list to
  `lavender` (the theme accent). An accent picked by hand in Stylus still wins.
- **Chess boards.** Grey themes with or without a bright accent (Nodes) get a neutral board: two mid greys, white pieces
  lighter than both and black ones darker (`chess_gray()`, `gray_cells()`). Other themes keep `text` and the accent, but
  the dark square is moved towards `base` until its WCAG contrast with the light one is at least 1.9 (`apart()`). Move
  ratings on chess.com keep the site's own colours. Button text is `crust` or, if that is unreadable on the accent, the
  most contrasting colour (`on_accent()`).
- **Gmail and Stack Overflow.** The Catppuccin Gmail style lags behind Gmail's markup and left white blocks with light
  text, so it is not served (`OUTDATED` in `web_look.py`, browsers get an empty stub) and Dark Reader colours Gmail.
  On Stack Overflow Dark Reader works on top of the style. `DARK_READER_SITES` in `omarchy-darkreader` removes Gmail
  from `disabledFor`, including in themes with their own full Dark Reader config.

## Firefox

The default profile comes from `~/.config/mozilla/firefox/profiles.ini`. Everything is written while
Firefox is closed: on a theme change if it is closed, otherwise by a background waiter right after
it closes. No wrapper is needed (the desktop entry runs `/usr/lib/firefox/firefox` directly).

- Dark Reader keeps its settings in `storage.sync` (`syncSettings: true`) = `storage-sync-v2.sqlite`,
  plain JSON per extension; `omarchy-darkreader` updates the `addon@darkreader.org` row and bumps
  `sync_change_counter`. Backups go to `~/.local/state/omarchy/darkreader/backups/`.
- Surfingkeys reads its config at startup from `storage.local` only: the `snippets` string in IndexedDB
  `webExtensions-storage-local`. The `storage.sync` copy in `storage-sync-v2.sqlite` is only for syncing and
  can hold an older config. Both are updated; only the theme block changes.
- Stylus: the styles must already be imported with the localhost update URLs (same `import.json`).
  - Styles live in IndexedDB `stylish`:
    `storage/default/moz-extension+++<uuid>/idb`, one row per style.
  - Values are SpiderMonkey structured clone compressed with snappy (system `libsnappy`). Large values
    sit in `<db>.files/<id>` as framed snappy. Written values go back into the row with `file_ids =
    NULL`, and the file refcount is lowered (`update_refcount` is Firefox's own SQL function; the
    triggers need it).
  - Backup before each write: `~/.local/state/omarchy/stylus/backups/<ts>-firefox-idb`.
  - Fallback `prime_firefox`: `lastUpdateTime = 1` in `storage.local` (IndexedDB
    `webExtensions-storage-local` under `moz-extension+++<uuid>^userContextId=4294967295`). Keys there are
    `0x30` + chars shifted by +1.
- Interface: `omarchy-firefox-chrome` keeps `<profile>/chrome/` in sync.
  - `userChrome.css`, `userContent.css`, `userColors.css` are links into
    `apps/browser/configs/firefox/chrome/`.
  - `omarchy/colors.css` holds `--om-*` colors from colors.toml and the profile fonts.
  - `omarchy/style.css` imports `stock.css` or `dotmatrix.css`; both build on `base.css`, which maps
    Firefox's variables to the theme, including Firefox 15x names such as `--toolbar-background-color`.
  - No `@namespace xul` in these files. With it, selectors without a type (`.urlbar-background`) only
    match XUL elements, and the urlbar is HTML now.

### Firefox views by style

`omarchy-firefox-chrome` picks the userChrome view from the Customizer style (`~/.config/omarchy/style.json` id):
`chrome/<id>.css` (`vars.css` holds the variable mapping shared with Zen) — flat, glass, liquid, fluent, paper, neumorph, brutal, retro, neon, bruteon (neo-brutalism: tabs as outlined tiles with a
hard shadow, the selected one peach, the urlbar a card turning green on focus, outlined menus) (dotmatrix → `dotmatrix.css`). Without a style it
falls back to the font profile (DOT-MATRIX profiles → `dotmatrix.css`, otherwise `stock.css`). All views sit on `base.css` and the
theme's `--om-*`; `--om-font-title` is the profile's title font, `--om-texture` the Paper grain (light / dark variant,
linked into `chrome/omarchy/`). Visual check: a throwaway `--profile <scratch> --no-remote --new-instance` with only
`chrome/` + `user.js`, then grim the window — it does not touch profiles.ini.

## Zen

`omarchy-zen-theme` does for Zen what `omarchy-firefox-chrome` does for Firefox, and runs from the same places (theme-set
hook, `omarchy-font-profile`, Customizer style apply).

- `sync` writes `<profile>/chrome/omarchy/`: `colors.css` (Firefox's `--om-*` plus the style's shape: `--om-radius` = form
  radius × `cornerScale`, `--om-chrome-bg` = theme background, translucent only in a transparent rice: Customizer window
  opacity `active` < 1, read via `opacity.sh list`; `opacity.sh` calls `sync` on change. A glass style alone does not count), `style.css` and `content.css`.
  `userChrome.css` / `userContent.css` become symlinks into `apps/browser/configs/zen/chrome/` (old files go to
  `~/.local/state/omarchy/zen-backups/chrome/`). CSS is safe to write while Zen runs; Zen reads it at start.
- The view is Zen's own `stock.css` / `mono.css` or a Firefox view by style (`<id>.css`, then the rice's `base`, then the
  DOT-MATRIX font profiles). Zen's `base.css` replaces Firefox's under the same name, so Firefox views build on it:
  it maps `--zen-*` (accent, colors, main background incl. the `-old` animation layer, urlbar, dialogs, tabs, radius) to the
  theme with `!important`, which beats the inline gradient Zen sets on `:root`. `zen-after.css` adapts Firefox views to the
  vertical sidebar (no second background or bottom border on `#navigator-toolbox`).
- Compact mode: the floating sidebar's own background (`--zen-compact-mode-toolbar-*`, #101010 in Zen) is the theme
  background too; the bruteon view draws it as his card (outline + hard shadow); its pastels come from the theme
  (`--om-brute-*`: the `bruteon_*` keys of Bruteon themes, otherwise accent / red / green / magenta) in Firefox as well;
  outlines and hard shadows use `--om-brute-line` — the same dark edge as the bar (`bruteon_line`, else the darkest theme
  background darkened like `Qt.darker(…, 1.8)`, light themes: the text colour), text stays `--brute-ink`.
- Bonjourr (new tab): userContent does not reach extension pages, so `apply` writes a marked block into Bonjourr's own
  "Custom CSS" (`css` in `storage-sync-v2.sqlite`, the user's own CSS outside the block is kept) with the theme colours
  filled in, plus `font.color` and `dark`. Its inline `--font-color` loses to the block's `!important`. Opaque rices
  replace its photo with the theme background and a soft accent glow, transparent ones hide the photo.
- Per-theme override: `zen.css` (interface) and `zen-content.css` (pages) in the theme folder win.
- `apply` writes prefs (block in `user.js`) and mods only while Zen is closed: `zen.theme.accent-color`,
  `zen.view.window.scheme`, transparency (`zen.widget.linux.transparency`, `browser.tabs.allow_transparent_browser`) and the
  Transparent Zen mod in transparent rices, plus the Zen Internet extension (transparent sites): its
  `transparentZenSettings.enableStyling` in storage.local (IndexedDB) is turned on only there; rice Mono gets all its mods and Bonjourr settings. Off values are written
  explicitly, because dropping a line from user.js does not reset prefs.js. When Zen is open, `sync` leaves
  `~/.local/state/omarchy/zen/pending.json` and starts `omarchy-darkreader wait zen` (the "Restart" notification); the
  waiter calls `apply` once Zen closes. The post-boot hook runs `apply` too.
- `omarchy-zen mono` pins the Mono view for every theme (`~/.config/omarchy/zen.json`), `omarchy-zen plain` unpins.

## New machine

1. `install/install.py` links everything above (Linux entries in `install/install.conf.yaml`).
2. `omarchy pkg add python-plyvel`
3. `systemctl --user enable --now omarchy-stylus-server`
4. Install Stylus and run `omarchy-themes/scripts/omarchy-stylus sync`. Start Helium from the application menu.
5. Only in Firefox and Zen, open Stylus → Manage → Import and select
   `~/.local/state/omarchy/stylus/www/import.json` (once). Do not edit the update interval field.

State and backups live in `~/.local/state/omarchy/{darkreader,stylus,surfingkeys}/`. Firefox needs `node`
for the Stylus build (falls back to `prime` without it).

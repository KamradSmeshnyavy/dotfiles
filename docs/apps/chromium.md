# Chromium / browsers

[🇷🇺 Русский](chromium.ru.md)

Browser configs (they used to live in `apps/chromium`, now in `apps/browser`).

## Paths

- **In the repo:** `apps/browser`
- **Linked file by file** (the `~/.config/chromium` directory is the browser profile — never link it whole):
  - `apps/browser/chromium-flags.conf` → `~/.config/chromium-flags.conf`
  - `apps/browser/configs/helium/helium-flags.conf` → `~/.config/helium-browser-flags.conf`
  - `apps/browser/configs/tridactyl` → `~/.config/tridactyl`

## What differs from the defaults

- Launch flags for Chromium / Helium (overlay scrollbars and more), extension settings (Dark Reader, Stylus,
  Surfingkeys, Vimium C).
- Firefox and Helium follow the Omarchy theme and the font profile: Dark Reader, Stylus, Surfingkeys and a generated
  Firefox `userChrome.css` — see `omarchy-themes/BROWSER-THEMING.md`.
- `bookmarks-sync` — a 3-way bookmark merge between Firefox and Helium.

## Video translation (Voice Over Translation)

Yandex Browser-style voice-over for videos in Firefox: the
[Voice Over Translation](https://github.com/ilyhalight/voice-over-translation) extension, installed from
[AMO](https://addons.mozilla.org/firefox/addon/voice-over-translation/) (the official build linked from the
repo's README; it is preferred over the userscript, being reviewed, signed and auto-updated by Mozilla).
It uses the Yandex translation API and supports YouTube, VK, Twitch, Rutube, Coursera, Udemy, X and more.

- Installed by hand, like the other extensions — nothing in the repo.
- In the VOT menu on the player: target language Russian, original volume ~15–20 %.
- Allow audio and video autoplay for the sites you translate on (Settings → Privacy & Security → Permissions →
  Autoplay), otherwise the extension errors out.
- Videos longer than 4 hours are not translated (API limit). Video URLs are sent to Yandex.

## Page translation (Read Frog + Gemini)

Firefox's built-in translator is blocked (`browser.ai.control.default = "blocked"` in `user.js`) and is weak on
technical and chess texts anyway. Whole pages are translated by an LLM instead:

- **[Read Frog](https://github.com/mengxi-ream/read-frog)** (GPL-3.0), installed by hand from
  [AMO](https://addons.mozilla.org/firefox/addon/read-frog-open-ai-translator/).
- **Provider: Google Gemini** with a free API key from [Google AI Studio](https://aistudio.google.com/apikey)
  (Get API key). ChatGPT Plus / Claude Pro / Gemini subscriptions do not include API access. The key is entered
  in the extension only — never commit it.
- **Prompts:** `apps/browser/configs/read-frog/prompts.json` — `Chess` (piece letters K/Q/R/B/N → Кр/Ф/Л/С/К,
  moves and annotation symbols untouched, a fixed glossary), `Tech` (code, commands and API names untouched),
  `Precise` (books and papers). Import: Options → Web Pages → Customize page prompts → Manage prompts → Import;
  switch prompts in the popup.
- Options → Web Pages → Translation mode: `Bilingual` (original + translation under each paragraph).
- Shortcuts: Alt+E — translate the page (again — back), Alt+T — selection, hold Ctrl — paragraph under the cursor.

**Hard paragraphs** go to the sidebar chatbot, which runs on the subscription: select text → right click →
the chatbot menu, or Ctrl+Alt+X. The provider is ChatGPT (`browser.ml.chat.provider` in `user.js`): Claude Pro
limits are shared with Claude Code. Only `browser.ai.control.sidebarChatbot` is enabled; local models stay off.

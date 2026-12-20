# Chromium / браузеры

[🇬🇧 English](chromium.md)

Краткое описание: конфиги браузеров (раньше лежали в `apps/chromium`, теперь в `apps/browser`).

## Пути
- **Исходники в репозитории:** `apps/browser`
- **Линкуются отдельными файлами** (каталог `~/.config/chromium` — профиль браузера, его не трогаем):
  - `apps/browser/chromium-flags.conf` → `~/.config/chromium-flags.conf`
  - `apps/browser/configs/helium/helium-flags.conf` → `~/.config/helium-browser-flags.conf`
  - `apps/browser/configs/tridactyl` → `~/.config/tridactyl`

## Отличия от дефолтной конфигурации и добавленные фичи
- Флаги запуска Chromium/Helium, настройки расширений (Dark Reader, Stylus, Surfingkeys, Vimium C).
- Синхронизация с темой Omarchy — см. `omarchy-themes/BROWSER-THEMING.md`.

## Перевод видео (Voice Over Translation)

Закадровый перевод видео в Firefox, как в Яндекс Браузере: расширение
[Voice Over Translation](https://github.com/ilyhalight/voice-over-translation), установленное с
[AMO](https://addons.mozilla.org/ru/firefox/addon/voice-over-translation/). Это официальная сборка, на неё
ссылается README репозитория. Расширение выбрано вместо userscript, потому что его проверяет и подписывает
Mozilla и оно само обновляется.
Работает через API перевода Яндекса и поддерживает YouTube, VK, Twitch, Rutube, Coursera, Udemy, X и другие сайты.

- Ставится вручную, как и остальные расширения: в репозитории ничего нет.
- В меню VOT на плеере: язык перевода — русский, громкость оригинала ~15–20 %.
- Сайтам, на которых переводишь видео, нужно разрешить автовоспроизведение аудио и видео («Настройки → Приватность и
  защита → Разрешения → Автовоспроизведение»), иначе расширение выдаёт ошибки.
- Видео длиннее 4 часов не переводятся (ограничение API). Ссылки на видео уходят в Яндекс.

## Перевод страниц (Read Frog + Gemini)

Встроенный переводчик Firefox заблокирован (`browser.ai.control.default = "blocked"` в `user.js`), да и с
технической и шахматной литературой он справляется плохо. Страницы целиком переводит LLM:

- **[Read Frog](https://github.com/mengxi-ream/read-frog)** (GPL-3.0), ставится вручную с
  [AMO](https://addons.mozilla.org/ru/firefox/addon/read-frog-open-ai-translator/).
- **Провайдер — Google Gemini**, бесплатный ключ API из [Google AI Studio](https://aistudio.google.com/apikey)
  (Get API key). Подписки ChatGPT Plus / Claude Pro / Gemini доступа к API не дают. Ключ вводится только в
  расширении — в репозиторий не коммитить.
- **Промпты:** `apps/browser/configs/read-frog/prompts.json` — `Chess` (буквы фигур K/Q/R/B/N → Кр/Ф/Л/С/К, ходы и
  знаки оценки не трогаются, единый глоссарий), `Tech` (код, команды, имена API не переводятся), `Precise`
  (книги и статьи). Импорт: Options → Web Pages → Customize page prompts → Manage prompts → Import; промпт
  переключается во всплывающем окне расширения.
- Options → Web Pages → Translation mode: `Bilingual` (оригинал + перевод под каждым абзацем).
- Клавиши: Alt+E — перевести страницу (ещё раз — вернуть), Alt+T — выделенное, зажатый Ctrl — абзац под курсором.

**Трудные абзацы** — в чатбот боковой панели, он работает по подписке: выделить текст → ПКМ → меню чатбота,
или Ctrl+Alt+X. Провайдер — ChatGPT (`browser.ml.chat.provider` в `user.js`): лимиты Claude Pro общие с
Claude Code. Включён только `browser.ai.control.sidebarChatbot`, локальные модели по-прежнему выключены.

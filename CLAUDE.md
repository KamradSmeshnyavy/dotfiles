# CLAUDE.md

Этот файл даёт Claude Code (claude.ai/code) указания по работе с этим репозиторием.
Полная база знаний — в `AGENTS.md`.

## Обзор

Личные dotfiles для Arch Linux + Omarchy (Hyprland), macOS — вторичная платформа. Симлинки раскладывает
[Dotbot](https://github.com/anishathalye/dotbot) по `install/install.conf.yaml`, команды — в `justfile`.
Репозиторий публичный. Документация — на английском (`name.md`) с русским переводом рядом (`name.ru.md`, переключатель
языка вверху); правка доки — в обоих файлах. Комментарии в коде и сообщения коммитов — на русском.

## Установка

```sh
just link                              # Dotbot + git hooks + AI-скиллы
python3 install/install.py --dry-run   # предпросмотр; флаги идут в Dotbot как есть
python3 install/install.py --only link
just check-links                       # ручные симлинки, не описанные в install.conf.yaml
```

После установки Dotbot выполняет `bat cache --build`.

## Структура

```
dotfiles/
├── justfile             # все команды (рецепты разделены на [linux] / [macos])
├── install/             # install.py, install.conf.yaml, setup-скрипты, packages/
├── .dotbot/             # Dotbot (сабмодуль)
├── apps/                # GUI и окружение (hyprland на Lua, kitty, ghostty, vscode, …)
├── tui/                 # терминальные инструменты (nvim, helix, git, lazygit, yazi, tmux, …)
├── shells/              # nushell (основной), zshrc, fish, starship.toml
├── cli/                 # ssh, p10k, todo
├── omarchy-themes/      # темы Omarchy, хуки и скрипты синхронизации тем; rices/ — сабмодуль omarchy-rices (темы райсов)
├── scripts/             # bin/ → ~/.local/bin, check-links, install-skill.nu
├── skills/              # AI-скиллы + linux_install_map.json
├── macos/               # nix-darwin flake
├── docs/                # описание каждого конфига (EN + .ru.md)
├── wiki/                # исходники GitHub Wiki (EN + -ru), публикация — just wiki-sync
└── archive/             # старое, не трогать
```

## Как работают симлинки

`install/install.conf.yaml` сопоставляет путь в системе → путь в репо. Linux/Darwin-only ссылки защищены
``if: "[ `uname` = Linux ]"`` / ``if: "[ `uname` = Darwin ]"``.

Новый конфиг: создать каталог в нужной категории, добавить `link` в `install/install.conf.yaml`, запустить
`just link` и `just check-links`. Ручная симлинка без записи в конфиге — это баг.

## Ключевые конфиги

- **Оболочка**: Nushell (`shells/nushell/` → `~/.config/nushell`); Zsh — `shells/zshrc/.zshrc`
- **Редактор**: Neovim (`tui/nvim/`), VS Code (`apps/vscode/`)
- **Git**: `tui/git/` → `~/.config/git` (SSH-подпись коммитов); UI — lazygit
- **WM**: Hyprland, конфиг на Lua (`apps/hyprland/` → `~/.config/hypr`); применять через `hyprctl eval`
- **Терминал**: Kitty, Ghostty (шейдеры — сабмодули)
- **Темы**: `omarchy-themes/`; TUI-приложения следуют теме через слоты (`omarchy-themes/APP-THEMING.md`)

## Правила

- Слоты тем (симлинки из `.gitignore`, например `tui/lazygit/theme.yml`) не править и не коммитить —
  менять файл внутри темы и запускать `just app-themes`.
- Не коммитить секреты; pre-commit прогоняет gitleaks.
- Коммиты — Conventional Commits: `feat(theme)!: …`, `fix(vscode): …`, `chore(install): …`.
- `cat` здесь — `bat`, `curl` — `curlie`: в командах использовать `command cat` / `command curl`.
- Не делать `rm` по путям из переменных.

- Сайты: один сайт — один хозяин (Stylus или Dark Reader), списки — `omarchy-themes/scripts/web_look.py`; шрифт страниц ставит только Stylus;
  облик сайтов из темы — `web.css` (у Nodes — `rices/nodes/web.css`, затем `build.py`). Подробно — `omarchy-themes/BROWSER-THEMING.md`.

## Сабмодули

`.dotbot`, `apps/ghostty/shaders`, `apps/ghostty/cursors`, `apps/sketchybar`,
`omarchy-themes/thinkpad-boot-screen`, `omarchy-themes/rices`. После клонирования: `git submodule update --init --recursive`.

Темы райсов (vitreus, unit3, yami, bruteon, cozytile, rumda, surface, mono, nothing/Glyph, dot-matrix), их генераторы и
`omarchy-rice-dynamic` (+ Iris) — сабмодуль `omarchy-themes/rices` = публичный репо omarchy-rices (GPL-3.0; у него свой
`install.sh`, ставит Customizer компаньоном `rices`). Правка темы райса = коммит и пуш в сабмодуле, затем указатель.
Оригинальные обои райсов (`0-original.*`, `0r-*`) в его git не входят — скачиваются при сборке.
Райс Mono (`rices/mono`, id `mono`, по мотивам agridyne/dotfiles-dt — KDE без лицензии и кода, всё своё): его видео-обои
скачиваются и обесцвечиваются в `build.py`; части — `Mono*.qml` в bar / widgets / osd / lock / menu; облик — с его видео на r/unixporn (бар —
прозрачный с пилюлями `#1e1e20`, Super+M — его Control Station), а не со скриншота режима редактирования из репо.
Райс AngelOS (`rices/angelos`, порт angelOS by MixaDoDs, MIT) — на его же коде: `vendor.py` копирует его оболочку в
`angelos/shell/` (не править руками — правки в `adapters/` или `vendor.json`, затем `python3 vendor.py`), плагины грузят её
из `~/.local/share/omarchy-angelos/shell` (`Ang*.qml`); проверка — `test/compile`, `test/host`, IPC `angelos`.
Райс Caelestia (`rices/caelestia`, порт omacale, GPL-3.0) устроен так же: `shell/` собирает `vendor.py` из `adapters/` и `vendor.json`, руками не
править; десять вариантов формы — ключ `look.variant` и пресеты `Caelestia-*` в Customizer; проверки — `test/compile/run.sh`, `test/host/run.sh`;
страница — `docs/apps/omarchy-shell-caelestia.md`.

Свои плагины omarchy-shell — тоже сабмодули, это отдельные публичные репо (правка = коммит и пуш в
сабмодуле, затем коммит нового указателя в dotfiles): `kamradsmeshnyavy.bar` → omarchy-bar-skins,
`.lock` → omarchy-lock-designs, `.background` → omarchy-wallpaper-fx, `.image-picker` →
omarchy-image-picker-styles, `.customizer` → omarchy-customizer (GPL-3.0: пресеты анимаций из HyDE/ML4W/end-4;
в нём же шейдеры экрана, opacity/blur, перекраска обоев, хук `hypr/customizer.lua` и i18n — строки на
английском, перевод в `i18n/ru.json`, язык из `~/.config/omarchy/customizer.json`; бэкенд — Python в `backend/`
(один процесс `serve`, пока открыт overlay), описания настроек — `settings.json`; правку бэкенда сверять
`tests/compare_*.py` с эталоном `tests/legacy/customizer.sh`), `.widgets` →
omarchy-desktop-widgets (виджеты, дашборд, меню выключения, обзор столов), `.osd` → omarchy-edge-osd,
`.notifications` → omarchy-drawer-notifications (оба — клоны стока, правки помечены `// edge:` / `// drawer:`).
`BarStyle.qml`, `StyleCard.qml`, `LiquidGlass.qml` (+ `shaders/liquidglass.frag`, его копия есть и в bar), `MergeFillet.qml`, `MergeInfo.qml` и `BaseDecor.qml` одинаковые в widgets/osd/notifications — правку переносить во все три (BarStyle читает
токены стиля из `~/.config/omarchy/style.json`, их пишет Customizer → Пресеты → Стиль). Так же `dotmatrix/Palette.qml`
(палитра стиля DOT-MATRIX, `docs/apps/omarchy-shell-dotmatrix.md`) одинаковый в widgets/osd/notifications/bar/menu/lock/customizer
и шести DOT-MATRIX-панелях:
цвета DOT-MATRIX — только через него, не hex.
Райс Quest (пиксельный, свой; `omarchy-themes/rices/quest`, общий набор `rices/pixel/kit.py`): `QuestPal.qml` и `QuestWin.qml`
одинаковые в bar/modules, widgets, osd, notifications/components, lock/designs, image-picker (только Pal) и menu —
правку переносить во все; цвета окон — из `quest.json` темы.
Так же райс Cozy Room (`rices/room`, id `room`): `RoomPal.qml`, `RoomWood.qml`, `RoomNote.qml` одинаковые в тех же
плагинах (image-picker — только Pal); цвета — из `room.json` темы.
И райс Handheld (`rices/handheld`, id `handheld`, 27 палитр + свои цвета `omarchy-handheld-colors`): `HhPal.qml`, `HhBox.qml`,
`HhGrid.qml` одинаковые в тех же плагинах (image-picker — только Pal); цвета — из `handheld.json` темы.
И райс Fantasy (`rices/fantasy`, id `fantasy`, 12 палитр Lospec + свои 16 цветов `omarchy-fantasy-colors`): `FxPal.qml`, `FxWin.qml`
одинаковые в тех же плагинах (image-picker — только Pal); цвета — из `fantasy.json` темы.
Райс HEX (`rices/hex`, id `hex`, свой, 13 профилей + своя палитра `omarchy-hex-colors`): роли и вид профиля — в `hex.json` темы,
обои рисует `hexart.py` при сборке (в git их нет); QML-префикс частей — `Hx`; `HxPal.qml` (пока в bar/modules, background, widgets, osd, notifications/components, lock/designs, menu и image-picker) — одинаковый во всех плагинах.
`HxDecode.qml` (расшифровка надписей) — одинаковый в bar/modules и widgets; шейдер окон `hxdecode.frag` — `just shaders-widgets`.
Настройка одного райса в `settings.json` Customizer — с полями `rice`, `group`, `short`, затем `python3 …widgets/sheet/rice-schema.py` (страница Rice в Super+Alt+I;
`--check` проверяет). Клавиши райса — `keys.lua` темы, его загружает `hypr/customizer.lua`. Райс Nodes (`rices/nodes`, id `nodes`): `NdPal.qml` одинаковый
в bar/modules, widgets, notifications, menu, `NdBox.qml` — в widgets, notifications и menu, `NdT.qml` — в widgets и menu. Центр (Super+Space, во всех райсах; вне Nodes цвета берёт из темы, размытие — `nodes/veil.lua`) — `NdCross.qml` в widgets: панели вокруг часов отдают ему список
`cells`, фокус, мышь и рамку ведёт он сам; события — `nd cross …` и `nd pull …`. Страницы вместо часов — `NdApps` (лаунчер), `NdClip`
(буфер обмена, `nodes/clips.py`), `NdOver` (обзор столов); меню Omarchy в том же виде — `NdView.qml` в menu.
Системное у Nodes: `Nodes.qml` в lock/designs (выход доигрывает `Service.qml` — `exitMs`, `leaving`), `NdOsd.qml` в osd, `NdPass.qml` в widgets — окно пароля sudo
(`scripts/bin/omarchy-sudo` → `omarchy-askpass` → сокет; polkit стоковый), панель настроек — `sheet/SheetNd.qml`; `NdPal`, `NdBox`, `NdT` лежат и там.
Системные страницы настроек (звук, сеть, Bluetooth, экран, питание, уведомления, программы, клавиши, о системе) — `sheet/SysShared.qml` (данные последних трёх — `sheet/system.py`): отдаёт строки, облик их рисует (пока только `SheetNd`: `extra: SysShared.tabs`);
правило — любое действие доступно с клавиатуры. Открыть страницу: `host.openPage("sound")` или `omarchy-shell widgets openPrefsPage sound`.
Звуки интерфейса играет `pw-play --latency 0` с именем узла `omarchy-sound` (`omarchy-themes/scripts/omarchy-sound`, `play-sound.sh` в Customizer, `NdTimer`): со своей задержкой каждый щелчок переключал размер блока PipeWire и рвал музыку; микшеры этот узел не показывают.
Ещё страницы `NdCross`: дашборд `NdDash` (нагрузка — `NdStat`, города — `nodes/zones.py`), плеер `NdPlay` (мозаика `NdMosaic` общая с `NdStory`), меню выключения `NdPower` (значки — `NdBits`); флаги хозяина ведут `ndPage` / `ndSync` в `Widgets.qml`.
Меню у панели центра (трей, Wi-Fi, Bluetooth) — `NdFly`. Панель настроек Nodes по-русски: `sheet/sheet-ru.js` (схема) и `sheet/sys-ru.js` (системные страницы) — новой строке нужен перевод там.
Инструменты Nodes в widgets: `NdTimer` / `NdTime`, `NdNote`, `NdHole`, `NdShot`, `NdVol`, `NdInfo`, `NdKeys`, `NdEmoji`, помощники — `nodes/*.py`, события — `nodes/bridge.lua`; `NdHub` (режим узлов; список панелей — `names` / `homes`, убранные — `off` в `nodes-hub.json`), `NdLyrics`, `NdStory` (запись 9:16), `NdSong`, `NdEdge` (громкость у левого края), `NdLow` (серый экран), `NdSnd` (звуки, пакеты `nodes` и `nodes-video`), шейдеры `nd*.frag` — `just shaders-widgets` (`ndgrey.frag` — шейдер Hyprland, ему qsb не нужен)
(набранные символы из Hyprland не выходят; `NodesBridge.hush` ставит блокировка). `NdSquare.qml` одинаковый в widgets и osd. Отпечаток в окне sudo — `omarchy-askpass --watch`.
Раскладка «лента» (Super+P, для любого райса) — `hypr/tape.lua` в Customizer (`hl.layout.register`, имя `lua:tape`).
Режим niri (Super+Ctrl+Alt+P, для любого райса) — `hypr/niri.lua` в Customizer (клавиши, жесты, столы стопкой; `Niri.*`; грузится последним, состояние — `~/.local/state/omarchy/niri`),
обзор — `OverviewNiri.qml` в widgets. Слой с исключительной клавиатурой фокус окну не отдаёт, а команды ленты действуют на окно с фокусом: см. `lend` там же.
Окна модулей бара (звук, сеть, меню трея) срастаются с баром в облике райса: `PopLook.qml` в bar, таблица `own` — новому райсу нужна строка там.
Дашборд HEX — `DashHex.qml` в widgets (данные — `omarchy-hex-recon board` / `log`), обзор столов — `OverviewHx.qml` (`tree`),
заставка входа — `BootHx.qml` (`boot`); OSD — `HxOsd.qml`, уведомления — `HxCard.qml`;
блокировка — `Hex.qml` в lock/designs (`HxRain.qml` и `hxrain.frag` в `designs/hex/` — копии из background, правку переносить); лаунчер — `HxView.qml` в menu;
выбор обоев и тем — `HexFiles.qml` в image-picker (шейдер — `just shaders-picker`).
Панель настроек HEX (Super+Alt+I) — `sheet/SheetHx.qml` (menuconfig, свои строки вместо `SkPage`), редактор палитры — `omarchy-hex-colors preview`.
Спокойный HEX — тема `hex-minimal` (`look.variant: "minimal"` в `hex.json`), бар — раскладка `hex-tmux` (`slim` в `HxModule.qml`; варианты со значками — `HxCalm.qml`), в widgets — ветки `calm` в тех же `DashHex` / `MenuHx` / `SheetHx`. Карта HEX (клавиши, части, файлы) — `docs/apps/omarchy-shell-hex.md`. Загрузка HEX: `rices/hex/install-{limine,plymouth}.sh` (картинки — `boot/boot.py`), экран входа — `sddm-themes/hex` (шейдер дождя и атлас — копии из background).
Super+M у HEX — консоль `menus/MenuHx.qml` (модули и `set`), набор звуков `hex` — `scripts/sound-pack.py` в Customizer.
Живые обои HEX — `HxLive.qml` / `HxNetMap.qml` / `HxRain.qml` в background, данные карты сети — `scripts/bin/omarchy-hex-recon`.
Terminess напрямую не ставить: вместо него своя сборка `DotMatrix Term` (русские «в д и й», курсив в ячейке; `omarchy-font-profile`).
Клоны стоковых виджетов бара в стиле DOT-MATRIX — `kamradsmeshnyavy.{tray,network,bluetooth,audio,monitor,agents}` —
тоже сабмодули, репо `omarchy-dotmatrix-<имя>` (правки помечены `// dotmatrix:`, у каждого своя копия `dotmatrix/Palette.qml`). Лаунчер `kamradsmeshnyavy.menu` остаётся в dotfiles (в нём порты без
лицензии); публичная копия без портов — `just publish-launcher` в клон `~/src/omarchy-launcher-skins`.

# Райс HEX (рабочее место оператора)

[🇬🇧 English](omarchy-shell-hex.md)

Свой хакерский райс, не порт: рабочий стол собран из tmux, msfconsole, nmap, dmesg, hexdump и menuconfig и вместо
украшений показывает живые данные этого компьютера. Одна запись в Customizer → Райсы, 13 профилей и своя палитра.
Эта страница — карта: какая клавиша, какой файл, где состояние. Как ведёт себя каждая часть, описано в
[README райса](https://github.com/KamradSmeshnyavy/omarchy-rices/blob/main/hex/README.ru.md).

## Клавиши

| Клавиша | Что открывает |
| --- | --- |
| Super+M | консоль (msfconsole): модули, `set volume 40`, `use wifi` |
| Super+Shift+; | командная строка `:` всего стола |
| Super+Alt+X (держать) | рентген: PID, процессор, память, соединения и ватты поверх каждого окна |
| Super+Alt+D | дашборд «recon board» |
| Super+Alt+M | плеер (ncmpcpp) |
| Super+` | обзор столов (`choose-tree` из tmux) |
| Super+Alt+I | настройки (`menuconfig`), редактор палитры |
| Super+Space | центр (часы, поиск, микшер, система), общий для всех райсов; `>` или `?` в нём открывает лаунчер |
| Super+Alt+Space | лаунчер (fzf) |

Клавиши общие для всех райсов (`apps/hyprland/bindings.lua`), райс меняет только то, что они открывают. Командная строка и
рентген работают с любым райсом.

## Части

У QML-файлов райса в имени есть `Hx` или `Hex`. Плагины — `kamradsmeshnyavy.<имя>`.

| Часть | Плагин и файл |
| --- | --- |
| Бар | bar: `modules/HxModule.qml`, скин и раскладка `hex` |
| Живые обои | background: `HxLive.qml`, `HxNetMap.qml` (карта сети), `HxRain.qml` (дождь цифр) |
| Консоль, дашборд, плеер, обзор столов | widgets: `menus/MenuHx.qml`, `DashHex.qml`, `players/PlayerHx.qml`, `OverviewHx.qml` |
| Командная строка, рентген | widgets: `HxCmd.qml`, `HxXray.qml` |
| Расшифровка | widgets: `HxDecode.qml` (надписи), `HxBreach.qml` и `shaders/hxdecode.frag` (окна) |
| Звуки активности | widgets: `HxSound.qml`, скрипт `omarchy-hex-sound` |
| Заставка входа в сеанс | widgets: `BootHx.qml` |
| Панель настроек | widgets: `sheet/SheetHx.qml` |
| OSD, уведомления | osd: `HxOsd.qml`; notifications: `components/HxCard.qml` |
| Блокировка | lock: `designs/Hex.qml` |
| Лаунчер | menu: `HxView.qml` |
| Выбор обоев и тем | image-picker: `HexFiles.qml` |
| Меню загрузки, заставка | `omarchy-themes/rices/hex/install-limine.sh`, `install-plymouth.sh`, картинки рисует `boot/boot.py` |
| Экран входа | `omarchy-themes/sddm-themes/hex/` |

## HEX Minimal

Профиль `hex-minimal` сохраняет терминальный вид, данные и клавиши, но на экране меньше лишнего и один шрифт (JetBrains Mono).
Каждая часть проверяет `look.variant === "minimal"` в `hex.json` (в коде — `calm`).

| Часть | Файл | Чем отличается от HEX |
| --- | --- | --- |
| Бар | раскладка и скин `hex-tmux` (bar) | метка сеанса, номера столов, VPN, звук, батарея, часы; бары со значками `hex-calm`, `hex-calm-center` (`HxCalm.qml`) остались в Customizer |
| Дашборд | `DashHex.qml` | окно с часами, трафиком и программами, без hexdump; `1`, `3`, `5` открывают узлы, сокеты и вход |
| Super+M | `menus/MenuHx.qml` | без шапки, баннера, путей и заголовков таблицы; одна строка журнала |
| Плеер | `players/PlayerHx.qml` | без шапки и списка прошлых треков, спектр рядом с обложкой |
| Super+Alt+I | `sheet/SheetHx.qml` | одна рамка, без пояснений и кнопок, группы на первой странице; `Tab` ходит по строкам |

Остальные части пока в полном виде HEX с новым шрифтом.
Окна в профиле квадратные. Лаунчер остаётся как в HEX.

Super+M во всех профилях HEX: `tray` открывает меню программ прямо в консоли (`→` внутрь, `←` назад или `menu <программа>`), `alerts` хранит журнал
(Enter — весь текст, `→` — к окну), `vpn` открывает меню v2rayN и копирует локальный адрес, в `display` — подсветка клавиатуры,
снимок и текст с экрана. `?` — справка по открытому модулю, `man <слово>` — по модулю, настройке или команде.

## Файлы

| Файл | Что это |
| --- | --- |
| `hex.json` в теме | роли и вид профиля; отсюда через `HxPal.qml` берут цвета все части оболочки |
| `~/.config/omarchy/hex.json` | ваши настройки: `decode`, `activity`, `activityVolume`, `wall`, `mask`, `view` |
| `~/.config/omarchy/hexcmd.json` | свои команды для строки `:` |
| `~/.local/state/omarchy/hex-history` | история командной строки |
| `~/.local/state/omarchy-hex/` | что стояло до установки меню загрузки и заставки, для `--undo` |

| Скрипт | |
| --- | --- |
| `omarchy-hex-colors` | своя палитра из трёх цветов: фон, акцент, тревога |
| `omarchy-hex-recon` | данные для карты, дашборда и рентгена; читает то, что система уже знает, ничего не сканирует |
| `omarchy-hex-sound` | синтезирует звуки активности |

## Загрузка и вход (sudo)

| | Поставить | Вернуть |
| --- | --- | --- |
| Меню загрузки (Limine) | `rices/hex/install-limine.sh` (`--dry` — только собрать) | `install-limine.sh --undo` |
| Заставка и пароль диска (Plymouth) | `rices/hex/install-plymouth.sh` (`--build` — только собрать) | `install-plymouth.sh --undo` |
| Экран входа (SDDM) | `omarchy-lock-themes sddm hex` (сначала посмотреть: `sddm-test hex`) | `omarchy-lock-themes sddm reset` или `sddm wired` для другой темы |

- Цвета и шрифт текущего профиля запекаются: сменили профиль — запустите установку ещё раз.
- `--undo` возвращает то, что стояло до первой установки, а `sddm reset` — всегда стоковый экран Omarchy.
- Если заставка не показалась, Esc обычно переключает Plymouth на текст; пароль можно ввести и вслепую. Или нажмите `E` в Limine и
  уберите `splash`, затем запустите `install-plymouth.sh --undo`.

## Как менять райс

- `HxPal.qml` одинаковый во всех плагинах, `HxDecode.qml` — в bar и widgets: правку переносить во все копии.
- `HxRain.qml` с шейдером в lock, шейдер и `hex-atlas.png` в `sddm-themes/hex` — копии из background.
- Шейдеры: `just shaders-wallpaper`, `just shaders-picker`, `just shaders-widgets`.
- Темы: `python3 omarchy-themes/rices/hex/build.py [профиль…]`. Собранные темы не править: следующая сборка их перезапишет.
- После правки — `omarchy restart shell` и поиск `plugin load failed` в `journalctl --user`.

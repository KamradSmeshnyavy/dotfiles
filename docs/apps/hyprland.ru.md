# Hyprland

[🇬🇧 English](hyprland.md)

Динамический тайлинговый композитор Wayland, конфиг на **Lua** поверх настроек Omarchy 4 (Quattro).

## Пути

- **В репозитории:** `apps/hyprland`
- **Линкуется в:** `~/.config/hypr` (Dotbot, `install/install.conf.yaml`)

## Как собран конфиг

`hyprland.lua` грузит bootstrap и настройки Omarchy (`default.hypr.omarchy`), затем мои переопределения, затем
переключатели Omarchy. Обновления пакета улучшают настройки по умолчанию, не переписывая эти файлы.

| Файл | Что в нём |
|---|---|
| `hyprland.lua` | порядок загрузки: Omarchy → `hypr.monitors`, `input`, `bindings`, `windows`, `looknfeel`, `autostart`, `env` → toggles |
| `bindings.lua` | мои бинды (`o.bind`) и перебинды клавиш, занятых Omarchy 4.5 (`o.rebind`, иначе срабатывают оба действия) |
| `input.lua` | клавиатура, тачпад, жесты на 4 пальца (3 пальца — `drag_3fg`) |
| `looknfeel.lua` | отступы 2/4, рамка 2, `dwindle`, скругление 10, прозрачность неактивных 0.9 + затемнение, блюр (xray, попапы, special), тень |
| `windows.lua` | правила окон и слоёв (блюр под баром, дашбордом, OSD, уведомлениями) |
| `autostart.lua` | KDE Connect, cliphist для текста и картинок, курсор |
| `env.lua` | окружение Wayland (Firefox, GTK portal) |
| `monitors.lua` | мониторы |
| `animations/` | пресеты анимаций (HyDE, ML4W, end-4, …) — их применяет Customizer |
| `scripts/` | `smart_focus.sh`, `focus_float_toggle.sh`, `kbptr-wrapper.sh` |

**Применять через `hyprctl eval`** (или `hyprctl reload`). С Lua-конфигом `hyprctl keyword` и обычный
`hyprctl dispatch` ничего не делают — диспетчеры идут через `hyprctl eval 'hl.dsp…'`.

## Бинды (свои)

| Клавиши | Действие |
|---|---|
| `Super + Return` | терминал в текущей папке |
| `Super + Shift + F` / `Shift + B` | Nautilus / браузер |
| `Super + Shift + T` | **Customizer** (`omarchy-shell shell toggle kamradsmeshnyavy.customizer`) |
| `Super + M` | панель настроек DOT-MATRIX (Wi-Fi, BT, звук, DND, ночной свет) |
| `` Super + ` `` | обзор рабочих столов |
| `Super + Alt + D` | дашборд |
| `Super + Alt + X` (держать) | рентген: PID, процессор, память и соединения поверх каждого окна |
| `Super + Shift + ;` | командная строка стола: `:ws 3`, `:vol 40`, `:run obs`, Tab дополняет |
| `Super + Alt + Space` | сетка приложений по райсу (`omarchy-apps`): у surface — лаунчер «Programs», у Cozytile — его лаунчер со списком приложений, у остальных — стоковая сетка дока |
| `Super + Esc` | меню выключения у правого края |
| `Super + Alt + C` / `+ Shift` | шейдер экрана вкл/выкл / следующий (CRT, TFT) |
| `Super + Alt + O` / `+ Shift` | следующий / предыдущий пресет прозрачности |
| `Super + Alt + U` / `+ Shift` | следующий / предыдущий пресет блюра |
| `Super + Alt + W` | переключить раскладку оболочки |
| `Super + Alt + E` / `Super + Shift + V` | эмодзи / буфер обмена |
| `Super + H/J/K/L` | умный фокус (разумно ходит между плавающими и тайловыми) |
| `Super + Shift + H/J/K/L` | поменять окна местами |
| `Super + Ctrl + H/J/K/L` | размер; `Super + R` — режим изменения размера |
| `Super + Ctrl + Shift + S` / `Super + .` / `Super + Shift + .` | направление сплита / consume / expel |
| `Super + A` / `S` / `D` | три scratchpad: открыть и убрать; с `Shift` — отправить туда окно. Выделить всё — `Super + Ctrl + Alt + A` |
| `Super + Tab` | умное переключение float |
| `Super + ;` / `Super + Ctrl + ;` | раскладка рабочего стола / шпаргалка биндов |
| `Super + P` | раскладка «лента»: главное окно слева, остальные столбцом справа, и он едет к окну с фокусом; ещё раз — прежняя раскладка (`hypr/tape.lua` в Customizer, без плагинов Hyprland; доли — Customizer → Windows) |
| `Super + Ctrl + Alt + P` | режим niri для любого райса (см. ниже); ещё раз — всё как было |
| `Pause`, `Scroll_Lock`, `Break` | пауза, следующий, предыдущий трек (и на экране блокировки) |
| `F19` | сменить раскладку клавиатуры (шлёт kanata; `all`, потому что между ними mouseless) |
| 4 пальца ← → / ↑ / ↓ | рабочие столы / обзор / дашборд |

Остальное — стоковые бинды Omarchy (`Super + Ctrl + ;` показывает все).

**Скриншоты (`PrtSc`, omasnap).** В `~/.config/uwsm/env` задан глобальный `QT_SCALE_FACTOR=2.0`. На Wayland Qt и так
получает масштаб 2 от Hyprland, и множитель его удваивает: omasnap видел экран 720×450 и вырезал не ту область.
Обёртка `scripts/bin/omasnap` (→ `~/.local/bin`, первый в `PATH`) запускает его с `QT_SCALE_FACTOR=1`. Так чинятся
все способы снять скриншот, а остальное не меняется. OCR (`Super + Ctrl + PrtSc`) читает русский и английский
(`OMARCHY_OCR_LANGS` в `env.lua`), когда установлен `tesseract-data-rus`.

## Режим niri

`Super + Ctrl + Alt + P` превращает столы в стопку лент, как в niri: на столе — бесконечный ряд колонок (раскладка `scrolling` самого
Hyprland), столы сменяются сверху вниз, пустые номера пропускаются, внизу всегда есть один новый. Плагинов Hyprland нет:
всё в `hypr/niri.lua` из Customizer. Режим помнится в `~/.local/state/omarchy/niri`; клавиши и жесты ниже действуют, только пока он включён.

| Клавиши | Действие |
| --- | --- |
| `Super + ← →` / `H L` | колонка слева, справа |
| `Super + ↑ ↓` / `K J` | окно в колонке, с её края — соседний стол |
| `Super + Shift +` то же | переставить колонку; окно — в колонке или на соседний стол |
| `Super + Ctrl + ↑ ↓` | всю колонку — на соседний стол |
| `Super + PgUp / PgDn`, `Super + колесо` | столы; `Super + Ctrl + колесо` — колонки |
| `Super + Home / End` | первая, последняя колонка |
| `Super + [` / `]` | войти в соседнюю колонку или выйти из своей |
| `Super + R` | следующая ширина колонки (режим размера — на `Super + Shift + R`) |
| `Super + Ctrl + Home / End` | колонку на середину / растянуть на свободное место |
| 4 пальца ← → / ↑ ↓ / щипок | лента / столы / обзор |
| `` Super + ` `` | обзор: стол отдаляется, видны вся лента и соседние столы; стрелки, `Enter`, `Shift + стрелки` — перенести, `Delete` — закрыть, окна можно тащить |

Ширина колонки, одинокая колонка во весь экран, фокус посередине и масштаб обзора — Customizer → Windows и панель настроек, группа «Режим niri».
Жесты четырьмя пальцами, которые режим на время снимает, перечислены в `gestures_4` в `input.lua`.

## Внешний вид

Анимации, прозрачность, блюр и правило углов окон задаются из Customizer и переживают перезагрузку: он пишет
`~/.local/state/omarchy-customizer/animations.lua` и `~/.local/state/hypr/{opacity,blur,screen-shader}` и применяет их
заново после каждого `hyprctl reload`. Чтобы при перезагрузке не мелькали значения по умолчанию, `looknfeel.lua`
подключает хук Customizer `hypr/customizer.lua`.

Добавочные рамки окон даёт плагин [borders-plus-plus](https://github.com/hyprwm/hyprland-plugins/tree/main/borders-plus-plus)
(официальный hyprwm/hyprland-plugins). `just hypr-plugins` собирает его под запущенный Hyprland (коммит из `hyprpm.toml`,
иначе `main`) в `~/.local/lib/hypr-plugins/`; после обновления Hyprland — пересобрать. `looknfeel.lua` грузит его, если
файл есть, и берёт настройки из глобальной таблицы `omarchy_theme_borders`, которую может задать `hyprland.lua` темы
(так делают темы rumda: двойная рамка Rumda); у остальных тем добавочных рамок нет.
Так же приходят заголовки окон из [hyprbars](https://github.com/hyprwm/hyprland-plugins/tree/main/hyprbars): тема просит их
таблицей `omarchy_theme_bars` (`config` — ключи `plugin:hyprbars`, `buttons` — список для `hl.plugin.hyprbars.add_button`;
так делают темы bruteon, как в `hyprland.lua` самого Bruteon: полоса 38 px с жирным заголовком по центру и клавишей 󰅖). Без таблицы плагин не
грузится вовсе; если стоят заголовки самой Omarchy (`omarchy-hyprland-titlebars`), свои пропускаем — оба зовутся hyprbars.

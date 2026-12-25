# Ghostty

[🇬🇧 English](ghostty.md)

Быстрый кроссплатформенный терминал с нативным UI и GPU-рендерингом — здесь второй терминал, в основном ради шейдеров.

## Пути

- **В репозитории:** `apps/ghostty` (`shaders/` и `cursors/` — сабмодули)
- **Линкуется в:** `~/.config/ghostty`

## Отличия от настроек по умолчанию

### Внешний вид и шрифты

- `config` держит шрифт stock: **Maple Mono NF CN**, размер 12, с её наборами лигатур `ss01` (`!=`, `===`), `ss02`
  (`<=`, `>=`), `ss03` (`->`), `ss04` (`</>`) и `-calt`.
- Профиль шрифтов (`omarchy-font-profile`) пишет неотслеживаемый `fonts.conf` (`config-file = ?fonts.conf`): сбрасывает
  `font-family` / `font-feature` пустым значением и ставит шрифт профиля, `calt` и размеры.
- Цвета: `theme = theme.conf` — текущая тема Omarchy. `config-file = ?style.conf` — стиль Customizer.
- Прозрачность фона — из темы. С Omarchy 4.6 у тем из git `ghostty.conf` отбрасывается, поэтому `omarchy-app-themes` берёт
  из исходной темы одно число (`ghostty.conf`, затем `kitty.conf`, `alacritty.toml`; у kitty — так же) и пишет его в `style.conf`.
- Свои шейдеры и шейдеры курсора (`shaders/`, `cursors/`, `my_shaders*/`), `custom-shader-animation = true`.

### Поведение

- Запись в буфер обмена разрешена, чтение программами (OSC 52) — по запросу; `copy-on-select = true`.
- `shell-integration-features = no-cursor,ssh-env`: на серверы уходит `TERM=xterm-256color`.
- Состояние окна запоминается (`window-save-state = always`, работает только на macOS), без подтверждения при закрытии.
- `start-tmux.sh` — открыть терминал сразу в сессии tmux.

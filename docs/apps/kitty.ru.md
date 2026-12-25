# Kitty

[🇬🇧 English](kitty.md)

Быстрый эмулятор терминала с GPU-ускорением — здесь основной терминал.

## Пути

- **В репозитории:** `apps/kitty`
- **Линкуется в:** `~/.config/kitty`

## Отличия от настроек по умолчанию

### Шрифты

- `kitty.conf` держит шрифт stock: **Maple Mono NF CN**; наборы — из выбранного вида (по умолчанию те же, что в ghostty: `ss01`–`ss04`, `-calt`), размер 12
  (на экране — с масштабом текста GNOME, как у ghostty).
- Профиль шрифтов системы (`omarchy-font-profile`) переопределяет семейство, варианты и размер в сгенерированном
  `fonts.conf`, который подключается последним (`globinclude fonts.conf`) и не отслеживается git — смена шрифтов не
  оставляет диффов.

### Два вида: как в ghostty и прежний

`omarchy-kitty-look` переключает вид, открытые окна меняются сразу (форма каретки у приглашения — в новых окнах):

| Команда | Вид |
|---|---|
| `omarchy-kitty-look ghostty` | как в ghostty (по умолчанию) — `look-ghostty.conf` |
| `omarchy-kitty-look classic` | прежний kitty — `look-classic.conf`: размер 14, плотнее сглаживание, свои наборы Maple, каретка-черта у приглашения |
| `omarchy-kitty-look toggle` | переключить |
| `omarchy-kitty-look` | показать, что включено |

Выбор лежит в неотслеживаемом файле `apps/kitty/look`, его читает `look.py` (`geninclude` в `kitty.conf`). Настройки, которые различаются, —
только в файлах `look-*.conf`. Цвета, прозрачность, шрифт профиля и клавиши от вида не зависят.

### Отображение как в ghostty

В виде `ghostty` буквы, лигатуры, рамки, отступы и каретка сверены с ghostty попиксельно.

- `text_composition_strategy legacy`, `dim_opacity`, `box_drawing_scale`, `underline_exclusion 0`, `disable_ligatures cursor`,
  сетка от левого верхнего угла (`placement_strategy top-left`).
- Каретка — блок без мигания, и у приглашения тоже (`shell_integration no-cursor`).
- `ghostty-match.py` (`geninclude`, выполняется при загрузке конфига) домножает размер на масштаб текста и поправляет высоту
  строки, базовую линию и подчёркивание под шрифт по замерам из `ghostty-match.json`.
- Новый шрифт, другой масштаб текста или монитора — повторить замеры: `apps/kitty/ghostty-calibrate.py` (окна на столе 9, полминуты),
  проверить — с `--check`. Каждый шрифт меряется так, как при включённом профиле с ним (шрифт — ещё и системный monospace).
- Настройками не повторить: `░▒▓` точками вместо заливки, форма волнистого подчёркивания, место каретки-черты и каретки-подчёркивания (на
  несколько пикселей), обрезка широких жирных курсивных букв по ячейке.

### Интеграция с Neovim (kitty-scrollback.nvim)

- `Alt + P` — открыть весь буфер прокрутки в Neovim.
- `Super + Shift + P` — только вывод последней команды.
- `Ctrl + Shift + правый клик` — открыть кликнутый вывод команды в Neovim.

### Внешний вид и окна

- Размытие фона `background_blur 64`; прозрачность — из темы и пресетов прозрачности Customizer. С Omarchy 4.6 у тем из
  git конфиги терминалов отбрасываются: число прозрачности из них `omarchy-app-themes` пишет в `style.conf`.
- Декорации окна скрыты (`hide_window_decorations titlebar-only`).
- Цвета следуют теме Omarchy: `include ./themes/theme.conf` указывает на текущую тему.
- `globinclude style.conf` — стиль Customizer (отступы окна, форма курсора), пишет `omarchy-app-themes`.

### Системное

- Remote control по сокету (`allow_remote_control socket-only`) — для скриптов и kitty-scrollback.
- macOS: Option работает как Alt (`macos_option_as_alt`), заголовок в цвет фона.

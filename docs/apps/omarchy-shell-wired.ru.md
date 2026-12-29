# Райс Wired (рабочий стол из ASCII)

[🇬🇧 English](omarchy-shell-wired.md)

По мотивам [erdajt/hyprdots](https://github.com/erdajt/hyprdots): тёмный стол, нарисованный текстом, карточки с метками
`[ node NN ]`, семь палитр, которые перекрашивают всё. У его репозитория **нет лицензии**, поэтому ни код, ни арт оттуда
не взяты: все части — мой QML и Python, а картинки — мой собственный персонаж **оператор** (низкий хвост, круглые очки,
большие наушники, худи) и её комната, нарисованные в SVG и переведённые в ASCII. От него — идея, 16 именованных ролей
цвета и выбор палитр; несколько его пейзажных обоев скачиваются при сборке (ниже). Одна запись в Customizer → Rices,
палитры — её профили.

## Темы — `omarchy-themes/rices/wired/`

| | |
| --- | --- |
| Темы | `wired-rose-pine` (основная), `-catppuccin-mocha`, `-dracula`, `-everforest`, `-nord`, `-tokyo-night`, `-tokyo-dracula`, `-mono` (серая, своя) |
| Роли | `base love pine gold foam iris rose text muted surface overlay highlight_med highlight_high iris_bright subtle text_bright` — у каждой темы в `wired.json`, их читают все части оболочки |
| Терминал | терминальные порты самих палитр, CaskaydiaCove, курсор-блок без мигания |
| Neovim | официальная схема палитры **или** моя сгенерированная `wired-<палитра>` (роли синтаксиса разложены как в официальной); какая грузится — `omarchy-wired-nvim gen\|official` |
| Окна | градиентная рамка 3 px (`rose` → второй цвет, 45°), скругление 7, быстрый `popin 3%` (стиль Customizer `wired`) |

`python3 build.py` собирает все семь; `python3 cells.py` перерисовывает ASCII-сцены (портрет и комната, 40 / 48 кадров).

## ASCII-конвейер

- `art/operator.svg`, `art/scene.py` — персонаж и комната (провода, стопки CRT, стойки, стол), только серое.
- `cells.py` — картинка → ячейки: в каждой клетке 8×16 символ и две **роли** цвета (символ и подложка), поэтому одна
  анимация рисуется в любой палитре. Точный способ (*shaded*) берёт символ, ближайший к рисунку клетки, и тёмную
  подложку из её тёмной половины — линии и края читаются, ровные области получают плотную фактуру.
- `kamradsmeshnyavy.background` → `AsciiLayer.qml` + `shaders/ascii.frag`: играет `<обои>.cells.json` поверх
  неподвижных обоев; стоит под окном во весь экран и после 5 минут простоя.

## Части оболочки

| Часть | Где | Что |
| --- | --- | --- |
| Бар | bar `modules/WiredModule.qml`, скин и раскладка `wired` | значок Arch, столы с чертой `rose`, часы (наведение — календарь, колесо — месяцы), focus / keep on, VPN, громкость / сеть / cpu / память / температура с выдвижными подробностями; под баром — полоса лица оператора (плагин обоев, `wiredStrip` в скине) |
| VPN | `scripts/bin/omarchy-wired-vpn` | v2rayN (туннель и имя текущего профиля) и Tailscale (выходной узел); страна выхода — `cloudflare.com/cdn-cgi/trace` через VPN (кэш 5 минут, хранится только код страны), иначе GeoIP сервера, иначе имя профиля |
| Дашборд | widgets `DashWired.qml` (Super+Alt+D) | блочные часы, год на GitHub (`omarchy-wired-github` через `gh`, кэш 15 минут), уведомления (discard / mute только скрывают — `~/.local/state/omarchy-wired/hidden.json`), переключатели signal, ASCII-глобус, поворачивающийся к стране выхода (Natural Earth 110 m, общественное достояние), время в приложениях (свой счётчик: класс окна в фокусе раз в 10 с) |
| Super+M | widgets `menus/MenuWired.qml` | «layers»: разделы стопкой карточек, j / k — глубже, Enter раскрывает (списки Wi-Fi, Bluetooth, звука; страницы display, uplink, power) |
| Настройки | widgets `sheet/SheetWired.qml` (Super+Alt+I) | окно-карточка, разделы строками `[ NN ] раздел` |
| Плеер | widgets `players/PlayerWired.qml` (Super+Alt+M) | карточка «now playing», столбики уровня, прогресс блоками |
| Лаунчер | menu `WiredView.qml` (Super+Alt+Space) | режимы vim: insert (ввод), normal (j/k, gg/G, Ctrl+d/u, `/`, Enter), visual (`v` отмечает, Enter запускает все отмеченные) — плагин меню сначала спрашивает `keys(event)` скина |
| Замок | lock `designs/Wired.qml` | ASCII-портрет оператора, блочные часы, окно «session sealed» |
| OSD, уведомления | osd `WiredOsd.qml`, notifications `components/WiredCard.qml` | карточки как на дашборде |
| Пикер обоев | стиль image-picker `wired` | прямые карточки, скругление 6 |

## ASCII для любых обоев (любой райс)

- **Живой вид** — Customizer → **ASCII** → *ascii* / *ascii-mono* (или *look* в пикере glyph): шейдер фона рисует
  любые текущие обои символами CaskaydiaCove — в их цветах или в тоне темы (`~/.config/omarchy/wallpaper-look.json`,
  `look.frag`).
- **Файлы** — Customizer → **ASCII**: текущие обои, папка (`O`) или картинки (`o`) становятся новыми обоями текущей
  темы (`scripts/asciify.py`). *Цвета* (картинки / тон темы) и *Способ* (по форме — точнее — / по плотности) —
  переключатели сверху, действуют на все конвертации, включая исходные картинки (`~/.config/omarchy/ascii.json`).

## Его обои

`build.py` скачивает его пейзажи и абстракцию (токийская улица, цветы, кот, катана, squiggly, космос, логотипы Arch,
леса) в `~/.cache/omarchy-wired/walls` и кладёт в темы как `0r-*.jpg` (не в git). Картинки с персонажами чужих
франшиз не берутся; любую картинку можно положить в обои темы самому — ASCII-инструменты с ней работают.

## Загрузка и вход (sudo; у каждого скрипта есть откат)

| | Поставить | Вернуть |
| --- | --- | --- |
| Экран входа SDDM | `omarchy-lock-themes sddm wired` (сначала посмотреть: `sddm-test wired`, Ctrl+Q закрывает) | `omarchy-lock-themes sddm reset` |
| Меню загрузки (Limine) | `rices/wired/install-limine.sh` (`--dry` — показать) | `install-limine.sh --undo` |
| Заставка и пароль диска (Plymouth) | `rices/wired/install-plymouth.sh` | `install-plymouth.sh --undo` |

- Limine рисует меню текстовым терминалом, поэтому окно, шапка WIRED и подсказки нарисованы на фоне
  (`limine_wall.py`), а меню вписано в окно через `term_margin`. Проверено в QEMU с настоящим Limine.
- Plymouth: пересборка — через `limine-mkinitcpio` (`plymouth-set-default-theme -R` зовёт обычный mkinitcpio, для
  которого у Omarchy нет пресетов). Проверять только из текстовой консоли и с `--tty`:
  `sudo plymouthd --tty=/dev/tty3; sudo plymouth --show-splash; sleep 6; sudo plymouth quit` (назад — Ctrl+Alt+F1).
- Если экран загрузки сломался: набрать пароль диска вслепую; или `E` в меню Limine и убрать `splash`; или загрузить
  снимок из *Snapshots* (у них свои старые образы). Потом — `--undo` нужного скрипта.

После смены палитры перезапустите установщики SDDM, Limine и Plymouth — они вписывают текущие цвета.

-- User Custom Bindings
-- "all", а не "kanata": между kanata и Hyprland стоит mouseless, и клавиши
-- приходят от его устройства (mouseless-keyboard). "all" работает в обоих случаях.
o.bind("F19", "Switch Language", "hyprctl switchxkblayout all next")

hl.unbind("SUPER + RETURN")
o.bind("SUPER + RETURN", "Terminal", 'uwsm-app -- xdg-terminal-exec --dir="$(omarchy-cmd-terminal-cwd)"')

hl.unbind("SUPER + ALT + RETURN")
o.bind(
	"SUPER + ALT + RETURN",
	"Tmux",
	'uwsm-app -- xdg-terminal-exec --dir="$(omarchy-cmd-terminal-cwd)" bash -c "tmux attach || tmux new -s Work"'
)

-- Сетка приложений по райсу: у surface — «Programs» (скин surface-wide), у остальных — стоковая (scripts/bin/omarchy-apps)
hl.unbind("SUPER + ALT + SPACE")
o.bind("SUPER + ALT + SPACE", "Apps", "omarchy-apps")
-- Плеер райса (kamradsmeshnyavy.widgets PlayerHost.qml): у каждого райса свой вид
hl.unbind("SUPER + ALT + M")
o.bind("SUPER + ALT + M", "Player", "omarchy-shell widgets togglePlayer")

hl.unbind("SUPER + SHIFT + B")
o.bind("SUPER + SHIFT + B", "Browser", "omarchy-launch-browser")
o.rebind("SUPER + SHIFT + ALT + B", "Browser (private)", "omarchy-launch-browser --private")

o.rebind("SUPER + SHIFT + M", "Music", "omarchy-launch-or-focus spotify")
o.rebind("SUPER + SHIFT + ALT + M", "Music TUI", "omarchy-launch-or-focus-tui cliamp")

-- rebind, а не bind (здесь и у SUPER + I/Q/M/grave ниже): с Omarchy 4.5 эти клавиши заняты стоковыми
-- биндами — без снятия срабатывали оба действия (или одно и то же дважды).

-- Media Controls
o.bind("Pause", "Play/Pause", "playerctl play-pause", { locked = true })
o.bind("Scroll_Lock", "Next track", "playerctl next", { locked = true })
o.bind("Break", "Previous track", "playerctl previous", { locked = true })

-- Window Management
-- Три scratchpad: Super + A / S / D — открыть и убрать, с Shift — отправить туда окно (D — обычный scratchpad Omarchy)
for key, name in pairs({ A = "a", S = "s", D = "scratchpad" }) do
	o.rebind("SUPER + " .. key, "Scratchpad " .. key, hl.dsp.workspace.toggle_special(name))
	o.rebind(
		"SUPER + SHIFT + " .. key,
		"Move window to scratchpad " .. key,
		hl.dsp.window.move({ workspace = "special:" .. name, follow = false })
	)
end
-- что стояло на этих клавишах
o.rebind("SUPER + CTRL + ALT + A", "Select all", function()
	hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "A", state = "down" }))
	hl.timer(function()
		hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "A", state = "up" }))
	end, { timeout = 50, type = "oneshot" })
end)
o.rebind("SUPER + CTRL + SHIFT + S", "Toggle window split", hl.dsp.layout("togglesplit"))
o.rebind("SUPER + CTRL + ALT + G", "ChatGPT", { webapp = "https://chatgpt.com" })
o.rebind("SUPER + SHIFT + ALT + S", "Google Maps", { webapp = "https://maps.google.com/", focus = true })
o.bind("SUPER + semicolon", "Toggle workspace layout", "omarchy-hyprland-workspace-layout-toggle")
-- Режим niri: бесконечная лента колонок, столы стопкой, свои клавиши и обзор (hypr/niri.lua в Customizer); ещё раз — как было
o.bind("SUPER + CTRL + ALT + P", "Niri mode: scrolling columns, workspaces in a stack", function()
	if Niri then
		Niri.toggle()
	end
end)
-- Главное окно слева, остальные — лентой справа (раскладка — hypr/tape.lua в Customizer); ещё раз — прежняя раскладка
o.bind("SUPER + P", "Tape layout: main window and a scrolling column", function()
	if Tape then
		Tape.toggle()
	end
end)
-- у райса Caelestia своя шпаргалка; у остальных такой команды нет, и откроется список Omarchy
o.bind("SUPER + CTRL + semicolon", "Keybindings Cheatsheet", "omarchy-shell caelestia keys >/dev/null || omarchy-menu-keybindings")

hl.unbind("SUPER + CTRL + D")
o.bind("SUPER + CTRL + D", "Move to workspace 0", hl.dsp.window.move({ workspace = "+0" }))

hl.unbind("SUPER + H")
hl.unbind("SUPER + J")
hl.unbind("SUPER + K")
hl.unbind("SUPER + L")

o.bind("SUPER + H", "Smart focus left", "~/.config/hypr/scripts/smart_focus.sh l")
o.bind("SUPER + L", "Smart focus right", "~/.config/hypr/scripts/smart_focus.sh r")
o.bind("SUPER + K", "Smart focus up", "~/.config/hypr/scripts/smart_focus.sh u")
o.bind("SUPER + J", "Smart focus down", "~/.config/hypr/scripts/smart_focus.sh d")

o.bind("SUPER + SHIFT + H", "Swap window left", hl.dsp.window.swap({ direction = "l" }))
o.bind("SUPER + SHIFT + L", "Swap window right", hl.dsp.window.swap({ direction = "r" }))
o.bind("SUPER + SHIFT + K", "Swap window up", hl.dsp.window.swap({ direction = "u" }))
o.bind("SUPER + SHIFT + J", "Swap window down", hl.dsp.window.swap({ direction = "d" }))

hl.unbind("SUPER + CTRL + H")
hl.unbind("SUPER + CTRL + J")
hl.unbind("SUPER + CTRL + K")
hl.unbind("SUPER + CTRL + L")

o.bind("SUPER + CTRL + H", "Resize window left", hl.dsp.window.resize({ x = -100, y = 0, relative = true }))
o.bind("SUPER + CTRL + L", "Resize window right", hl.dsp.window.resize({ x = 100, y = 0, relative = true }))
o.bind("SUPER + CTRL + K", "Resize window up", hl.dsp.window.resize({ x = 0, y = -100, relative = true }))
o.bind("SUPER + CTRL + J", "Resize window down", hl.dsp.window.resize({ x = 0, y = 100, relative = true }))

-- Вход в режим изменения размера (SUPER + R)
hl.bind("SUPER + R", hl.dsp.submap("resize"))

-- Определение субкарты "resize"
hl.define_submap("resize", function()
	-- Изменение размера окон (L, H, K, J)
	hl.bind("L", hl.dsp.window.resize({ x = 20, y = 0, relative = true }), { repeating = true })
	hl.bind("H", hl.dsp.window.resize({ x = -20, y = 0, relative = true }), { repeating = true })
	hl.bind("K", hl.dsp.window.resize({ x = 0, y = -20, relative = true }), { repeating = true })
	hl.bind("J", hl.dsp.window.resize({ x = 0, y = 20, relative = true }), { repeating = true })

	-- Перемещение плавающих окон (SHIFT + L, H, K, J)
	hl.bind("SHIFT + L", hl.dsp.window.move({ x = 20, y = 0, relative = true }), { repeating = true })
	hl.bind("SHIFT + H", hl.dsp.window.move({ x = -20, y = 0, relative = true }), { repeating = true })
	hl.bind("SHIFT + K", hl.dsp.window.move({ x = 0, y = -20, relative = true }), { repeating = true })
	hl.bind("SHIFT + J", hl.dsp.window.move({ x = 0, y = 20, relative = true }), { repeating = true })

	-- Выход из субкарты (escape или return)
	hl.bind("escape", hl.dsp.submap("reset"))
	hl.bind("return", hl.dsp.submap("reset"))
end)

o.bind("SUPER + Period", "Layout consume", hl.dsp.layout("consume"))
o.bind("SUPER + SHIFT + Period", "Layout expel", hl.dsp.layout("expel"))

hl.unbind("SUPER + TAB")
o.bind("SUPER + TAB", "Smart float toggle", "~/.config/hypr/scripts/focus_float_toggle.sh")

-- Omarchy Menus & UI
hl.unbind("SUPER + CTRL + W")
hl.unbind("SUPER + ALT + W")
o.bind("SUPER + ALT + W", "Toggle Shell Layout", "~/.config/omarchy/hooks/shell-layout-toggle")

-- Customizer on SHIFT T: Quickshell overlay (plugin kamradsmeshnyavy.customizer).
-- The old fzf version is still at ~/.local/bin/omarchy-customizer.
-- rebind: с обновления Omarchy на SUPER + SHIFT + T по умолчанию «Activity» (btop) — без снятия запускались оба.
o.rebind("SUPER + SHIFT + T", "Omarchy Customizer", "omarchy-shell shell toggle kamradsmeshnyavy.customizer")

-- Screen shaders (CRT etc.): toggle / next, damage_tracking switches with them
o.bind("SUPER + ALT + C", "Toggle screen shader", "~/.config/omarchy/plugins/kamradsmeshnyavy.customizer/scripts/crt-toggle.sh")
o.bind("SUPER + ALT + SHIFT + C", "Next screen shader", "~/.config/omarchy/plugins/kamradsmeshnyavy.customizer/scripts/crt-toggle.sh next")

-- Режим чтения: экран как печатная страница (шейдер reading, плоские окна без анимаций)
-- QR из области экрана (omarchy-capture-qr; OCR — стоковый SUPER+CTRL+PRINT) и шторка для стрима
-- Скриншот — Shot из glyph-rice (kamradsmeshnyavy.widgets, glyph/Shot.qml): прицел над замёрзшим кадром, лупа,
-- окно / экран / запись, карточка и редактор. Нет плагина — стоковый omarchy-capture-screenshot (он же на SUPER+CTRL+ALT+C).
o.rebind("PRINT", "Screenshot (Shot)", "omarchy-shell widgets shot || omarchy-capture-screenshot")
-- панель настроек Sheet (kamradsmeshnyavy.widgets/sheet): облик по райсу, управляется с клавиатуры; остальное — Customizer (Super+Shift+T)
o.bind("SUPER + ALT + I", "Settings sheet", "omarchy-shell widgets togglePrefs")
-- Менеджер буфера: стоковый или Clip из glyph-rice — решает clipboardPanel в widgets.json (Customizer → Виджеты)
o.rebind("SUPER + CTRL + V", "Clipboard manager", "omarchy-shell widgets clip || omarchy-shell shell toggle omarchy.clipboard")
o.bind("SUPER + ALT + PRINT", "Decode QR from screenshot", "omarchy-capture-qr")
o.bind("SUPER + CTRL + ALT + S", "Stream curtain: hide windows from screen sharing", "omarchy-curtain")
o.bind("SUPER + ALT + R", "Toggle reading mode", "~/.config/omarchy/plugins/kamradsmeshnyavy.customizer/scripts/reading-mode.sh")

-- System transparency presets: cycle forward / back (also in the customizer)
o.bind("SUPER + ALT + O", "Next transparency preset", "~/.config/omarchy/plugins/kamradsmeshnyavy.customizer/scripts/opacity.sh next")
o.bind("SUPER + ALT + SHIFT + O", "Previous transparency preset", "~/.config/omarchy/plugins/kamradsmeshnyavy.customizer/scripts/opacity.sh prev")

-- Background blur presets behind translucent windows: forward / back
o.bind("SUPER + ALT + U", "Next blur preset", "~/.config/omarchy/plugins/kamradsmeshnyavy.customizer/scripts/blur.sh next")
o.bind("SUPER + ALT + SHIFT + U", "Previous blur preset", "~/.config/omarchy/plugins/kamradsmeshnyavy.customizer/scripts/blur.sh prev")

-- Emojis
o.bind("SUPER + ALT + E", "Emojis", "omarchy menu emoji")

-- Clipboard
hl.unbind("SUPER + SHIFT + V")
o.bind("SUPER + SHIFT + V", "Clipboard", "omarchy menu clipboard")

-- Power Menu
-- Меню выключения из правого края / рамки (kamradsmeshnyavy.widgets) вместо стокового System-меню;
-- оно по-прежнему в меню Omarchy (Super+Ctrl+Alt+Space → System). Вернуть: удалить эти две строки.
hl.unbind("SUPER + ESCAPE")
o.bind("SUPER + ESCAPE", "Power menu", "omarchy-shell widgets togglePower")

o.bind("SUPER + ALT + A", "Audio controls", "omarchy-shell shell toggle omarchy.audio")
-- Обзор рабочих столов с живыми превью окон (kamradsmeshnyavy.widgets).
o.rebind("SUPER + grave", "Workspace overview", "omarchy-shell widgets toggleOverview")
-- Super+Shift+` (Super+~) в стоке отправляет окно в Quake-консоль, но показать её нечем (Super+` — обзор), и окно
-- терялось. Вместо этого — вернуть окна оттуда на текущий стол; спрятать окно — скретчпад (Super+Shift+D / Super+D).
o.rebind("SUPER + SHIFT + grave", "Return windows from Quake console", "omarchy-qconsole-return")
-- Быстрая смена профиля текущего райса (Customizer scripts/rice-profile.py): следующий / предыдущий
o.bind("SUPER + ALT + P", "Next rice profile", "~/.config/omarchy/plugins/kamradsmeshnyavy.customizer/scripts/rice-profile.py next")
o.bind("SUPER + ALT + SHIFT + P", "Previous rice profile", "~/.config/omarchy/plugins/kamradsmeshnyavy.customizer/scripts/rice-profile.py prev")
-- Режим правки виджетов: перетаскивание, «поверх окон», вернуть на место (kamradsmeshnyavy.widgets)
o.bind("SUPER + CTRL + W", "Edit desktop widgets", "omarchy-shell widgets toggleEdit")
-- Дашборд из-под бара / рамки (плагин kamradsmeshnyavy.widgets).
o.bind("SUPER + ALT + D", "Dashboard", "omarchy-shell widgets toggleDashboard")
-- Панель настроек DOT-MATRIX из правого края / рамки (kamradsmeshnyavy.widgets): Wi-Fi, BT, звук, яркость.
o.rebind("SUPER + M", "Settings", "omarchy-shell widgets toggleSettings")
-- Уведомления: история, а у райса Caelestia — её боковая панель (уведомления, запись экрана, выключатели)
o.bind("SUPER + N", "Notifications", "omarchy-shell widgets toggleNotifications")
-- Super+Space: центр Nodes (kamradsmeshnyavy.widgets, NdCross.qml) в цветах текущей темы — у всех райсов. Часы, от них
-- стрелками — микшер, уведомления, музыка и система; начать печатать — поиск программ, «/» — меню Omarchy
o.rebind("SUPER + SPACE", "Centre", hl.dsp.event("nd cross toggle"))
-- Прежнее Super+Space: у райса AngelOS — его «Пуск» (в нём есть пункт «Omarchy»), у остальных — меню Omarchy
o.rebind("SUPER + CTRL + ALT + SPACE", "Omarchy menu / AngelOS Start", "omarchy-angelos space")
-- Масштаб экрана стоковые Super+/ и Super+Alt+/ меняли от случайного нажатия. Он — в панели настроек (экран) или
-- командой omarchy-hyprland-monitor-scaling 2
hl.unbind("SUPER + SLASH")
hl.unbind("SUPER + ALT + SLASH")

-- Командная строка стола, как «:» в vim (kamradsmeshnyavy.widgets, HxCmd.qml)
o.bind("SUPER + SHIFT + semicolon", "Command line", "omarchy-shell widgets cmd")
-- Рентген окон (kamradsmeshnyavy.widgets, HxXray.qml): пока клавиша зажата, поверх окон — PID, процессор, память,
-- соединения. Номер нажатия нужен на случай, когда «отпустили» дойдёт до оболочки раньше, чем «нажали».
local xray_press, xray_id = 0, ""
o.bind_hold("SUPER + ALT + X", "X-ray windows (hold)", function()
	xray_press = xray_press + 1
	xray_id = os.time() .. "-" .. xray_press
	hl.exec_cmd("omarchy-shell widgets xray on " .. xray_id)
end, "X-ray windows off", function()
	hl.exec_cmd("omarchy-shell widgets xray off " .. xray_id)
end)

hl.unbind("SUPER + SHIFT + ALT + Z")
o.bind("SUPER + SHIFT + CTRL + Z", "Reset zoom", "hyprctl keyword cursor:zoom_factor 1")

-- wl-kbptr через обёртку: она гасит mouseless на время выбора метки
-- и возвращает его после выхода (в т.ч. по Esc).
-- Из mouse-mode эти бинды доступны через правый Super (altgr в слое mouse).
o.rebind(
	"SUPER + I",
	"Mouse hints (wl-kbptr detect)",
	"~/.config/hypr/scripts/kbptr-wrapper.sh -o modes=floating,click -o mode_floating.source=detect"
)
o.rebind("SUPER + Q", "Mouse grid (wl-kbptr tile)", "~/.config/hypr/scripts/kbptr-wrapper.sh -o modes=tile,click")

-- Bruteon: его «динамический остров» показывает Caps Lock / Num Lock — глобальные клавиши его DynamicOsd
-- (GlobalShortcut quickshell:capslock / numlock в оболочке Omarchy; без райса bruteon их просто никто не слушает)
hl.bind("Caps_Lock", hl.dsp.global("quickshell:capslock"), { non_consuming = true, ignore_mods = true, locked = true })
hl.bind("Num_Lock", hl.dsp.global("quickshell:numlock"), { non_consuming = true, ignore_mods = true, locked = true })
-- Обои (Super+Ctrl+Space): у райса Bruteon — его выбор обоев, у остальных — меню обоев Omarchy (omarchy-bruteon picker)
o.rebind("SUPER + CTRL + SPACE", "Background switcher", "omarchy-bruteon picker")

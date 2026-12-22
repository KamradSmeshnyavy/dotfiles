-- Yazi file picker (xdg-desktop-portal-termfilechooser)
o.window("^yazi-picker$", { float = true, size = "800 600", center = true })

-- Yazi folder opener (from Chromium "Show in folder", etc)
o.window("^yazi-folder$", { float = true, size = "800 600", center = true })

-- Блюр под полупрозрачным баром (скины kamradsmeshnyavy.bar). Пиксели с альфой
-- ниже 0.2 — зазоры floating/islands и прозрачные скины — не размываются.
hl.layer_rule({ match = { namespace = "omarchy-bar" }, blur = true, ignore_alpha = 0.2 })
-- Стекло у панелей рядом с баром (дашборд, меню выключения, уведомления, OSD — BarStyle.qml
-- делает их полупрозрачными, когда бар прозрачный). Пустые части окон (альфа < 0.2) не размываются.
-- omarchy-widgets / omarchy-widgets-float — карточки виджетов рабочего стола и открепленные поверх окон
-- (стекло и жидкое стекло без размытия за ними читаются плохо). omarchy-menu — лаунчер: скин liquid — стеклянная карточка.
for _, ns in ipairs({ "omarchy-dashboard", "omarchy-power", "omarchy-notifications", "omarchy-osd", "omarchy-dotmatrix-settings",
	"omarchy-widgets", "omarchy-widgets-float", "omarchy-deck", "omarchy-home", "omarchy-menu" }) do
	hl.layer_rule({ match = { namespace = ns }, blur = true, ignore_alpha = 0.2 })
end
-- «Расшифровка» окон HEX (HxBreach.qml) сама рисует появление
hl.layer_rule({ match = { namespace = "omarchy-hex-decode" }, no_anim = true, animation = "none" })
-- … и закрытие: к этому времени окна уже нет в hyprctl, поэтому его место уходит оболочке событием custom
hl.on("window.close", function(w)
	if w and w.at and w.size and w.workspace then
		hl.dispatch(hl.dsp.event(string.format("hexclose %d %d %d %d %d", w.at.x, w.at.y, w.size.x, w.size.y, w.workspace.id)))
	end
end)
-- Блюр под оверлеем Customizer задаёт сам плагин (hypr/customizer.lua).

-- Быстрый браузер-панель (WaveTerm style)
o.window("^chrome-google.com__-Default$", { float = true })

-- Шторка для стрима (scripts/bin/omarchy-curtain): пока есть файл состояния, окна не попадают в запись экрана.
do
	local f = io.open((os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/omarchy/curtain", "r")
	if f then
		f:close()
		hl.window_rule({ match = { class = ".*" }, no_screen_share = true })
	end
end

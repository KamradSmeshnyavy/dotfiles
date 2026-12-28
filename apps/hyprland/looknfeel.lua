-- У райса Nodes затемнение неактивных окон своё (0.22, как на видео): его задаёт тема, здесь его не перебиваем
local dim_strength = 0.1
do
	local f = io.open((os.getenv("XDG_STATE_HOME") or os.getenv("HOME") .. "/.local/state") .. "/omarchy/current/theme.name")
	if f then
		if (f:read("*l") or ""):find("^nodes%-") then
			dim_strength = nil
		end
		f:close()
	end
end

-- General look and feel overrides
hl.config({
	general = {
		gaps_in = 2,
		gaps_out = 4,
		border_size = 2,
		layout = "dwindle",
	},
	decoration = {
		rounding = 10,
		-- active_opacity = 0.90,
		active_opacity = 1.00,
		inactive_opacity = 0.90,
		fullscreen_opacity = 1.0,
		dim_inactive = true,
		dim_strength = dim_strength,
		blur = {
			enabled = true,
			size = 6,
			passes = 3,
			new_optimizations = true,
			xray = true,
			ignore_opacity = true,
			special = true,
			popups = true,
		},
		shadow = {
			enabled = true,
			range = 3,
			render_power = 1,
		},
	},
	dwindle = {
		preserve_split = true,
		special_scale_factor = 0.8,
	},
})

-- Screen shader, transparency, blur and animation presets picked in the Customizer
-- (plugin kamradsmeshnyavy.customizer). The hook re-applies them while the config loads,
-- so `hyprctl reload` never flashes back to the defaults.
do
	local hook = os.getenv("HOME") .. "/.config/omarchy/plugins/kamradsmeshnyavy.customizer/hypr/customizer.lua"
	local f = io.open(hook, "r")
	if f then
		f:close()
		dofile(hook)
	end
end

-- Панель настроек Sheet (Super+Alt+I, kamradsmeshnyavy.widgets/sheet): то, что поменяли в ней, — поверх Customizer
-- (как overrides.lua у elifouts/Dotfiles). Файл пишет sheet.py; нет файла — ничего.
do
	local sheet = os.getenv("HOME") .. "/.config/omarchy/sheet.lua"
	local f = io.open(sheet, "r")
	if f then
		f:close()
		dofile(sheet)
	end
end

-- Добавочные рамки окон — плагин borders-plus-plus (hyprwm/hyprland-plugins, собирает `just hypr-plugins`).
-- Тема просит их глобальной таблицей `omarchy_theme_borders` в своём hyprland.lua (он грузится раньше, см. rumda);
-- Без настроек рамок плагин не загружаем. После загрузки Hyprland перечитает конфиг,
-- и настройки применятся, когда плагин зарегистрирует свои ключи.
do
	local spec = omarchy_theme_borders
	omarchy_theme_borders = nil
	if spec then
		local so = os.getenv("HOME") .. "/.local/lib/hypr-plugins/borders-plus-plus.so"
		local f = io.open(so, "r")
		if f then
			f:close()
			hl.plugin.load(so)
			if hl.get_config("plugin.borders_plus_plus.add_borders") ~= nil then
				hl.config({ plugin = { borders_plus_plus = spec } })
			end
		end
	end
end

-- Заголовки окон — плагин hyprbars (оттуда же). Тема просит их таблицей `omarchy_theme_bars` в своём hyprland.lua:
-- { config = { …ключи plugin:hyprbars… }, buttons = { { bg_color, fg_color, size, icon, action }, … } } (см. bruteon).
-- Не просит — плагин не грузим вовсе, и при смене темы Hyprland его выгрузит. Кнопки плагин сбрасывает при перечитывании.
-- Стоят заголовки самой Omarchy (omarchy-hyprland-titlebars, плавающие столы) — свой hyprbars не грузим: имя то же.
do
	local so = os.getenv("HOME") .. "/.local/lib/hypr-plugins/hyprbars.so"
	local f = io.open(so, "r")
	local spec = omarchy_theme_bars
	omarchy_theme_bars = nil
	local stock = io.open("/usr/lib/omarchy-hyprland-titlebars/titlebars.so", "r")
	if stock then
		stock:close()
		spec = nil
	end
	if f then
		f:close()
		if spec then
			hl.plugin.load(so)
			-- плагин не загрузился (Hyprland обновился, .so старый — «Version mismatch»): ключей нет, не трогаем
			if hl.plugin.hyprbars and hl.get_config("plugin.hyprbars.bar_height") ~= nil then
				hl.config({ plugin = { hyprbars = spec.config or {} } })
				for _, b in ipairs(spec.buttons or {}) do
					pcall(hl.plugin.hyprbars.add_button, b)
				end
			end
		end
	end
end

-- Opt another application in to Omarchy's standard transparency.
-- Find its class with: hyprctl clients
-- o.transparent_window("my-app")
-- o.transparent_window("my-app", "0.9 0.85") -- Custom active/inactive opacity.

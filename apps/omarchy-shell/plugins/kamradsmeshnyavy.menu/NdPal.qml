import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons

// Палитра райса Nodes (omarchy-rices/nodes, по видео u/Sturdy_Individual): роли из nodes.json текущей темы.
// Без него (тема другого райса) — то же из цветов темы, чтобы части не ломались.
// Одинаковый файл в kamradsmeshnyavy.{widgets, …} — правку переносить во все.
QtObject {
  id: pal
  property var t: ({})
  property FileView file: FileView {
    path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme/nodes.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: { pal.tries = 0; try { pal.t = JSON.parse(text()) || {} } catch (e) { pal.t = {} } }
    onLoadFailed: { pal.t = ({}); if (pal.tries < 6) { pal.tries++; pal.again.restart() } }
  }
  // Смена темы подменяет её каталог целиком: файла миг нет, и слежение за ним теряется — несколько повторов и
  // перечитывание, когда сменились цвета темы.
  property int tries: 0
  property Timer again: Timer { interval: 400; onTriggered: pal.file.reload() }
  property Connections themed: Connections {
    target: Commons.Color
    function onBackgroundChanged() { pal.tries = 0; pal.again.restart() }
    function onAccentChanged() { pal.tries = 0; pal.again.restart() }
  }
  readonly property bool ok: !!t.roles
  function c(key, fallback) { return ok && t.roles[key] ? t.roles[key] : fallback }
  function mix(a, b, k) { return Qt.rgba(a.r + (b.r - a.r) * k, a.g + (b.g - a.g) * k, a.b + (b.b - a.b) * k, 1) }
  function alpha(col, a) { return Qt.rgba(col.r, col.g, col.b, a) }
  readonly property color black: "#000000"
  readonly property color white: "#ffffff"
  readonly property color back: Commons.Color.background
  readonly property color fore: Commons.Color.foreground

  readonly property color bg: c("bg", back)                    // стол
  readonly property color dim: c("dim", mix(back, black, light ? 0.06 : 0.2))   // стол под панелями
  readonly property color box: c("box", light ? mix(back, white, 0.6) : mix(back, black, 0.45))  // плашка
  readonly property color ink: c("ink", fore)                  // текст, уголки, горящая точка
  readonly property color sub: c("sub", mix(back, fore, 0.5))
  readonly property color faint: c("faint", mix(back, fore, 0.3))
  readonly property color line: c("line", mix(back, fore, 0.2))
  readonly property color cell: c("cell", mix(back, fore, 0.04))     // погасшая точка номера
  readonly property color seg: c("seg", mix(back, fore, 0.36))
  readonly property color accent: c("accent", Commons.Color.accent)
  readonly property color win: c("win", back)
  readonly property color inv: c("inv", back)                  // текст на белом
  readonly property color alert: c("alert", Commons.Color.urgent)
  readonly property bool light: bg.hslLightness > 0.5

  // Язык подписей — как в Customizer ("lang" в customizer.json), иначе локаль системы
  property string lang: ""
  property FileView langFile: FileView {
    path: Quickshell.env("HOME") + "/.config/omarchy/customizer.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: { try { pal.lang = String(JSON.parse(text()).lang || "") } catch (e) { pal.lang = "" } }
  }
  readonly property var locale: lang === "" ? Qt.locale() : Qt.locale(lang === "ru" ? "ru_RU" : lang)
  readonly property bool ru: locale.name.indexOf("ru") === 0
  function tr(en, rus) { return ru ? rus : en }
  // число со словом: count(3, ["app", "apps"], ["программа", "программы", "программ"])
  function count(n, en, rus) {
    var d = n % 10, h = n % 100
    return n + " " + (ru ? rus[d === 1 && h !== 11 ? 0 : d >= 2 && d <= 4 && (h < 12 || h > 14) ? 1 : 2] : en[n === 1 ? 0 : 1])
  }

  readonly property var families: Qt.fontFamilies()
  function pick(list) { return list.find(f => families.indexOf(f) !== -1) || "sans-serif" }
  readonly property string font: pick(["IBM Plex Sans", "IBM Plex Sans Var", "Inter", "Noto Sans"])
  // Share Tech Mono — без кириллицы: русские подписи этим шрифтом не писать
  readonly property string tech: pick(["Share Tech Mono", "IBM Plex Mono", "JetBrainsMono Nerd Font"])
  readonly property string label: ru ? font : tech
  readonly property string code: pick(["DotMatrix Code", "DotMatrix Term", "IBM Plex Mono", "JetBrainsMono Nerd Font"])   // текст как в терминале

  // Масштаб: размеры в частях даны пикселями видео (1920×1080); на ноутбуке 1440×900 — 0,88, мелкий текст не меньше 11
  function scale(w, h) { return Math.max(0.7, Math.min(w / 1440, h / 900) * 0.88) }
  function snap(v) { return Math.round(v * 2) / 2 }   // до половины точки: на экране 2× это целый пиксель

  // Отметки у края экрана (пиксели видео): столы сверху, scratchpad снизу. Место отметки — от середины экрана;
  // по нему же раскрывается карточка уведомления.
  readonly property int tickPitch: 20
  readonly property var pads: ["@a", "@s", "@scratchpad"]
  function tickPads(list) { return pads.concat(list.filter(t => t[0] === "@" && pads.indexOf(t) === -1).sort()) }
  function tickCount(list) { return list.reduce((n, t) => t[0] === "@" ? n : Math.max(n, Math.min(20, Number(t) || 0)), 10) }
  function tickX(tab, list) {
    var row = tickPads(list), i = tab[0] === "@" ? row.indexOf(tab) : Number(tab) - 1
    return (i - ((tab[0] === "@" ? row.length : tickCount(list)) - 1) / 2) * tickPitch
  }
}

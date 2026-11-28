import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons

// Палитра райса Fantasy (omarchy-rices/fantasy): 16 цветов и роли из fantasy.json текущей темы — bg, fg, panel, dim,
// red (акцент — строка редактора), blue, green, yellow, orange, cyan, magenta, skin, brown, pink, onAccent; colors —
// все 16 по порядку палитры. Без fantasy.json — Sweetie 16 и цвета темы.
// Одинаковый файл в kamradsmeshnyavy.{bar/modules, widgets, osd, notifications/components, lock/designs, image-picker,
// menu} — правку переносить во все.
QtObject {
  id: pal
  readonly property string themeDir: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme"
  property var t: ({})
  property FileView file: FileView {
    path: pal.themeDir + "/fantasy.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: { try { pal.t = JSON.parse(text()) } catch (e) { pal.t = {} } }
    onLoadFailed: pal.t = ({})
  }
  readonly property bool ok: t.rice === "fantasy"
  function c(key, fallback) { return ok && t[key] ? t[key] : fallback }
  function mix(a, b, k) { return Qt.rgba(a.r + (b.r - a.r) * k, a.g + (b.g - a.g) * k, a.b + (b.b - a.b) * k, 1) }
  function alpha(col, a) { return Qt.rgba(col.r, col.g, col.b, a) }

  readonly property var colors: ok && t.colors && t.colors.length === 16 ? t.colors
    : ["#1a1c2c", "#5d275d", "#b13e53", "#ef7d57", "#ffcd75", "#a7f070", "#38b764", "#257179",
       "#29366f", "#3b5dc9", "#41a6f6", "#73eff7", "#f4f4f4", "#94b0c2", "#566c86", "#333c57"]
  function col(i) { return colors[((i % 16) + 16) % 16] }

  readonly property color bg: c("bg", Commons.Color.background)
  readonly property color fg: c("fg", Commons.Color.foreground)
  readonly property color panel: c("panel", mix(Commons.Color.background, Commons.Color.foreground, 0.12))
  readonly property color dim: c("dim", mix(Commons.Color.foreground, Commons.Color.background, 0.45))
  readonly property color red: c("red", Commons.Color.accent)
  readonly property color accent: red
  readonly property color onAccent: c("onAccent", Commons.Color.background)
  readonly property color blue: c("blue", "#3b5dc9")
  readonly property color green: c("green", "#38b764")
  readonly property color yellow: c("yellow", "#ffcd75")
  readonly property color orange: c("orange", "#ef7d57")
  readonly property color cyan: c("cyan", "#73eff7")
  readonly property color magenta: c("magenta", "#5d275d")
  readonly property color skin: c("skin", "#ef7d57")
  readonly property color brown: c("brown", "#5d275d")
  readonly property color pink: c("pink", "#b13e53")

  function has(f) { return Qt.fontFamilies().indexOf(f) !== -1 }
  readonly property string title: has("Press Start 2P") ? "Press Start 2P" : "monospace"
  readonly property string mono: has("Departure Mono") ? "Departure Mono" : "monospace"

  // спрайты есть только у тем fantasy-*; «?вариант+цвета» — свой адрес у каждой палитры (иначе кэш картинок QML)
  function sprite(name) { return ok ? "file://" + themeDir + "/fx/" + name + ".png?" + t.variant + String(colors.join("")).replace(/#/g, "").slice(0, 48) : "" }
}

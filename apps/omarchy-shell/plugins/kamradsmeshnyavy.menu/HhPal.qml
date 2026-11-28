import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons

// Палитра райса Handheld (omarchy-rices/handheld): четыре тона экрана из handheld.json текущей темы — bg (фон экрана),
// ink (текст), mid / soft (средние), c0…c3 (от тёмного к светлому), invert. Без handheld.json — из цветов темы.
// Одинаковый файл в kamradsmeshnyavy.{bar/modules, widgets, osd, notifications/components, lock/designs, image-picker,
// menu} — правку переносить во все.
QtObject {
  id: pal
  readonly property string themeDir: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme"
  property var t: ({})
  property FileView file: FileView {
    path: pal.themeDir + "/handheld.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: { try { pal.t = JSON.parse(text()) } catch (e) { pal.t = {} } }
    onLoadFailed: pal.t = ({})
  }
  readonly property bool ok: t.rice === "handheld"
  function c(key, fallback) { return ok && t[key] ? t[key] : fallback }
  function mix(a, b, k) { return Qt.rgba(a.r + (b.r - a.r) * k, a.g + (b.g - a.g) * k, a.b + (b.b - a.b) * k, 1) }
  function alpha(col, a) { return Qt.rgba(col.r, col.g, col.b, a) }

  readonly property color bg: c("bg", Commons.Color.background)
  readonly property color ink: c("ink", Commons.Color.foreground)
  readonly property color mid: c("mid", mix(Commons.Color.foreground, Commons.Color.background, 0.4))
  readonly property color soft: c("soft", mix(Commons.Color.foreground, Commons.Color.background, 0.7))
  readonly property bool invert: ok && t.invert === true

  function has(f) { return Qt.fontFamilies().indexOf(f) !== -1 }
  readonly property string title: has("Press Start 2P") ? "Press Start 2P" : "monospace"
  readonly property string mono: has("Departure Mono") ? "Departure Mono" : "monospace"

  // спрайты есть только у тем handheld-*; у другой темы — пусто
  // «?тоны» — у каждой палитры свой адрес (и у своих цветов): иначе кэш картинок QML держит прежние спрайты
  function sprite(name) { return ok ? "file://" + themeDir + "/hh/" + name + ".png?" + t.variant + String(t.c0 + t.c1 + t.c2 + t.c3).replace(/#/g, "") : "" }
}

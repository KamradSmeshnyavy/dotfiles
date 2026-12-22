import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons

// Палитра райса HEX (omarchy-rices/hex): роли профиля и его вид (шрифт, свечение) из hex.json текущей темы. Без
// hex.json (тема другого райса) — то же из цветов темы, чтобы модули не ломались.
// Одинаковый файл в kamradsmeshnyavy.{bar/modules, …} — правку переносить во все.
QtObject {
  id: pal
  property var t: ({})
  property FileView file: FileView {
    path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme/hex.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: { pal.tries = 0; try { pal.t = JSON.parse(text()) || {} } catch (e) { pal.t = {} } }
    onLoadFailed: { pal.t = ({}); if (pal.tries < 6) { pal.tries++; pal.again.restart() } }
  }
  // Смена темы подменяет её каталог целиком: файла миг нет, и слежение за ним теряется — поэтому несколько повторов и
  // перечитывание, когда сменились цвета темы.
  property int tries: 0
  property Timer again: Timer { interval: 400; onTriggered: pal.file.reload() }
  property Connections themed: Connections {
    target: Commons.Color
    function onBackgroundChanged() { pal.tries = 0; pal.again.restart() }
    function onAccentChanged() { pal.tries = 0; pal.again.restart() }
  }
  readonly property bool ok: !!t.roles
  readonly property var look: t.look || ({})
  readonly property string profile: String(t.profile || "hex")
  function c(key, fallback) { return ok && t.roles[key] ? t.roles[key] : fallback }
  function mix(a, b, k) { return Qt.rgba(a.r + (b.r - a.r) * k, a.g + (b.g - a.g) * k, a.b + (b.b - a.b) * k, 1) }
  function alpha(col, a) { return Qt.rgba(col.r, col.g, col.b, a) }

  readonly property color bg: c("bg", Commons.Color.background)
  readonly property color panel: c("panel", mix(Commons.Color.background, Commons.Color.foreground, 0.05))
  readonly property color line: c("line", mix(Commons.Color.background, Commons.Color.foreground, 0.2))
  readonly property color dim: c("dim", mix(Commons.Color.background, Commons.Color.foreground, 0.5))
  readonly property color fg: c("fg", Commons.Color.foreground)
  readonly property color bright: c("bright", Commons.Color.foreground)
  readonly property color accent: c("accent", Commons.Color.accent)
  readonly property color accent2: c("accent2", Commons.Color.accent)
  readonly property color alert: c("alert", Commons.Color.urgent)
  readonly property color warn: c("warn", Commons.Color.urgent)
  readonly property color okay: c("ok", Commons.Color.accent)

  // ── «расшифровка» ── "decode" в ~/.config/omarchy/hex.json (команда :decode): off — нет, text — надписи, windows — ещё и
  // новые окна (по умолчанию), windows++ — и закрытие окон, all — ещё и окна стола, на который перешли
  property var opt: ({})
  property FileView optFile: FileView {
    path: Quickshell.env("HOME") + "/.config/omarchy/hex.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: { try { pal.opt = JSON.parse(text()) || {} } catch (e) { pal.opt = {} } }
    onLoadFailed: pal.opt = ({})
  }
  readonly property string decode: ["off", "text", "windows++", "all"].indexOf(opt.decode) !== -1 ? opt.decode : "windows"
  // ── звуки ── "activity" там же (команда :sound): off (по умолчанию) | events | net | keys | all; "activityVolume" — 0…100
  readonly property string activity: ["events", "net", "keys", "all"].indexOf(opt.activity) !== -1 ? opt.activity : "off"
  readonly property int activityVolume: opt.activityVolume === undefined ? 30 : Math.max(0, Math.min(100, Number(opt.activityVolume) || 0))
  // кадр расшифровки: k 0…1, слева направо — готовые знаки, пять шестнадцатеричных цифр, дальше прежний текст old
  function scramble(s, k, old) {
    if (k >= 1) return s
    var to = Array.from(s), was = Array.from(old || ""), n = Math.max(to.length, was.length), lead = Math.floor(k * (n + 5)), out = ""
    for (var i = 0; i < n; i++) {
      var t = to[i] || " ", f = was[i] || " "
      out += i < lead - 5 || (t === f && t !== " ") ? t : i >= lead ? f : t === " " && f === " " ? " " : "0123456789abcdef"[Math.floor(Math.random() * 16)]
    }
    return out
  }

  // шрифт профиля; нет его в системе — DotMatrix Term / Terminess
  readonly property string font: [String(look.font || ""), "DotMatrix Term", "Terminess Nerd Font Mono"]
    .find(f => f !== "" && Qt.fontFamilies().indexOf(f) !== -1) || "monospace"
  // кегль, при котором буквы разных шрифтов одного роста: VT323 мельче своего кегля, Departure Mono чёткий на 11
  readonly property int size: ({ "VT323 HEX": 17, "Departure Mono": 11 })[font] || 14
}

import QtQuick
import Quickshell
import Quickshell.Hyprland

// hex — лаунчер райса HEX (свой) в духе fzf: окно терминала, строка «$ exec запрос█», под ней «12/143 ────», список с
// указателем «▌» и подсветкой совпавших букв, справа — предпросмотр выбранного: у программы её .desktop (Name, Comment,
// Exec…, действия и на каких столах уже открыты её окна), у раздела и команды меню — путь, число пунктов, что выполнится.
// Tab — команды оболочки (префикс «>»), остальные клавиши — как у всех скинов (Menu.qml, SkinBase). Цвета — hex.json темы.
SkinBase {
  id: root
  HxPal { id: pal }

  readonly property bool tabCmd: true     // Menu.qml: Tab — программы ↔ команды оболочки
  readonly property bool cmd: query.charAt(0) === ">"
  readonly property string typed: cmd ? query.slice(1) : query
  readonly property int rows: 16
  readonly property int rh: pal.size + 8
  readonly property bool home: ["", "Go", "Apps", "Omarchy"].indexOf(title) !== -1

  component T: Text {
    font.family: pal.font; font.pixelSize: pal.size
    color: pal.fg
    textFormat: Text.PlainText
    height: root.rh; verticalAlignment: Text.AlignVCenter
  }
  TextMetrics { id: ch; font.family: pal.font; font.pixelSize: pal.size; text: "0000000000" }
  readonly property real cw: ch.advanceWidth / 10

  onWoke: Hyprland.refreshToplevels()
  onLiveChanged: if (live) Hyprland.refreshToplevels()

  // ── совпавшие буквы: Menu.qml ищет каждое слово запроса подстрокой ──
  function esc(s) { return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/  /g, " &nbsp;") }
  function marked(label, ink) {
    var low = label.toLowerCase(), on = [], out = "", words = typed.toLowerCase().trim().split(/\s+/)
    for (var w = 0; w < words.length; w++) {
      var at = words[w] ? low.indexOf(words[w]) : -1
      for (var i = at; at >= 0 && i < at + words[w].length; i++) on[i] = true
    }
    for (var a = 0; a < label.length;) {
      var b = a
      while (b < label.length && !!on[b] === !!on[a]) b++
      var part = esc(label.slice(a, b))
      out += on[a] ? "<font color=\"" + ink + "\"><u>" + part + "</u></font>" : part
      a = b
    }
    return out
  }

  // ── предпросмотр: [вид, ключ, значение] ──
  readonly property var entry: current && current.appId ? DesktopEntries.byId(current.appId) || DesktopEntries.heuristicLookup(current.appId) : null
  readonly property string places: {
    if (!entry) return ""
    var names = [entry.id, entry.startupClass].map(s => String(s || "").toLowerCase()).filter(s => s), ws = {}, n = 0
    var all = Hyprland.toplevels.values
    for (var i = 0; i < all.length; i++) {
      var o = all[i].lastIpcObject || {}, c = String(o.class || "").toLowerCase(), ic = String(o.initialClass || "").toLowerCase()
      if (names.indexOf(c) === -1 && names.indexOf(ic) === -1) continue
      n++; if (all[i].workspace) ws[all[i].workspace.name] = true
    }
    return n ? n + (n === 1 ? " window" : " windows") + " on " + Object.keys(ws).sort().join(", ") : ""
  }
  readonly property var preview: {
    var r = current, e = entry, out = []
    if (!r) return out
    function add(k, v) { if (v !== undefined && v !== null && String(v) !== "") out.push(["key", k, String(v)]) }
    if (e) {
      out.push(["note", "", "# " + e.id + ".desktop"], ["head", "", "[Desktop Entry]"])
      add("Name", e.name); add("GenericName", e.genericName); add("Comment", e.comment)
      add("Exec", e.execString); add("Path", e.workingDirectory); add("Terminal", e.runInTerminal ? "true" : "false")
      add("Categories", Array.from(e.categories || []).join(";"))
      if (places) out.push(["gap", "", ""], ["live", "", "# running: " + places])
      var acts = Array.from(e.actions || []).slice(0, 5)
      for (var i = 0; i < acts.length; i++) out.push(["gap", "", ""], ["head", "", "[Desktop Action " + acts[i].id + "]"], ["key", "Name", acts[i].name])
      return out
    }
    out.push(["note", "", "# " + (r.path || r.itemId || r.label)])
    add("name", String(r.label).replace(/^>\s*/, "")); add("about", r.detail)
    if (isBranch(r.kind)) add("entries", r.childCount); else add("run", r.action)
    return out
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: function(m) { if (m.button === Qt.RightButton) root.backRequested(); else root.dismissRequested() }
  }

  Rectangle {
    id: win
    anchors.centerIn: parent
    width: Math.min(Math.round(root.cw * 122), root.width - 60)
    height: root.rh * (root.rows + 4) + 22
    color: pal.alpha(pal.bg, 0.97)
    border { width: 1; color: pal.accent }
    readonly property real split: Math.round(width * 0.52)
    MouseArea { anchors.fill: parent; onWheel: function(w) { root.wheelStep(w) } }

    // строка ввода
    Row {
      x: root.cw * 2; y: 8
      T { text: root.cmd ? "# " : root.home ? "$ " : "~/" + root.title.toLowerCase() + " $ "; color: root.cmd ? pal.warn : pal.okay; font.bold: true }
      T { text: root.cmd ? "sh " : "exec "; color: pal.dim }
      T { text: root.typed; color: pal.bright; elide: Text.ElideLeft; width: Math.min(implicitWidth, root.cw * 70) }
      Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: root.cw; height: pal.size + 3; color: pal.accent
        opacity: blink.on ? 1 : 0
        Timer { id: blink; property bool on: true; interval: 530; repeat: true; running: root.live; onTriggered: on = !on }
      }
      Connections { target: root; function onQueryChanged() { blink.on = true; blink.restart() } }
    }
    // счётчик и черта
    T { id: tally; x: root.cw * 2; y: 8 + root.rh; text: (root.count ? root.selectedIndex + 1 : 0) + "/" + root.count; color: pal.warn }
    Rectangle { x: tally.x + tally.width + root.cw; y: tally.y + root.rh / 2; width: win.width - x - root.cw * 2; height: 1; color: pal.line }

    ListView {
      id: list
      x: root.cw; y: 8 + root.rh * 2
      width: win.split - root.cw * 2; height: root.rows * root.rh
      interactive: false; clip: true
      model: root.rowModel
      currentIndex: root.selectedIndex
      highlightFollowsCurrentItem: false
      boundsBehavior: Flickable.StopAtBounds
      onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
      delegate: Rectangle {
        id: row
        required property int index
        required property string kind
        required property string icon
        required property string iconFont
        required property string label
        required property string detail
        readonly property bool on: root.cursorActive && index === root.selectedIndex
        width: list.width; height: root.rh
        color: on ? pal.mix(pal.panel, pal.accent, 0.16) : "transparent"
        T { text: "▌"; color: pal.accent; visible: row.on }
        T {
          id: sign
          visible: row.icon !== ""
          x: root.cw * 2; width: root.cw * 3
          text: row.icon; color: row.on ? pal.accent : pal.dim
          font.family: row.iconFont || root.fontFamily
        }
        T {
          id: name
          x: root.cw * (sign.visible ? 5 : 2)
          width: Math.min(implicitWidth, row.width - x - root.cw)
          textFormat: Text.StyledText; elide: Text.ElideRight
          text: root.marked(root.cmd ? row.label.replace(/^>\s*/, "") : row.label, pal.accent)
          color: row.on ? pal.bright : pal.fg; font.bold: row.on
        }
        T {
          x: name.x + name.width + root.cw * 2; width: Math.max(0, row.width - x - root.cw * 2)
          text: root.isBranch(row.kind) ? "/" : row.detail
          color: pal.dim; elide: Text.ElideRight
        }
        MouseArea {
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onEntered: root.hoverSelect(row.index, mapToItem(root, mouseX, mouseY))
          onPositionChanged: root.hoverSelect(row.index, mapToItem(root, mouseX, mouseY))
          onClicked: root.activated(row.index)
        }
      }
    }
    // ползунок, как у fzf
    Rectangle {
      visible: root.count > root.rows
      x: win.split - root.cw; width: 2; color: pal.dim
      height: Math.max(8, list.height * root.rows / Math.max(1, root.count))
      y: list.y + (list.height - height) * list.contentY / Math.max(1, root.count * root.rh - list.height)
    }
    T {
      visible: root.count === 0 && root.query !== ""
      x: root.cw * 3; y: list.y
      text: (root.cmd ? "sh: " : "exec: ") + root.typed + ": not found"; color: pal.alert
    }

    // предпросмотр
    Rectangle { x: win.split; y: list.y; width: 1; height: list.height; color: pal.line }
    Item {
      id: pane
      x: win.split + root.cw * 2; y: list.y
      width: win.width - x - root.cw * 2; height: list.height
      clip: true
      Image {
        id: shot
        anchors.right: parent.right
        width: visible ? 48 : 0; height: 48; sourceSize: Qt.size(96, 96)
        visible: source != "" && status === Image.Ready
        source: root.current && root.current.appIcon && root.iconResolver ? root.iconResolver(root.current.appIcon) : ""
      }
      Column {
        width: parent.width
        Repeater {
          model: root.preview.length
          Row {
            id: ln
            required property int index
            readonly property var p: root.preview[index] || ["", "", ""]
            T { id: k; visible: ln.p[0] === "key"; text: ln.p[1] + "="; color: pal.accent2 }
            Text {
              // первые строки идут рядом со значком
              width: pane.width - (k.visible ? k.width : 0) - (ln.y < 50 && shot.visible ? shot.width + root.cw : 0)
              topPadding: 4; bottomPadding: 4
              text: ln.p[2] || " "; textFormat: Text.PlainText
              wrapMode: Text.Wrap; maximumLineCount: 4; elide: Text.ElideRight
              font.family: pal.font; font.pixelSize: pal.size; font.bold: ln.p[0] === "head"
              color: ({ note: pal.dim, head: pal.accent, live: pal.okay })[ln.p[0]] || pal.fg
            }
          }
        }
      }
    }

    // подсказки
    Rectangle { y: win.height - root.rh - 9; x: root.cw * 2; width: parent.width - root.cw * 4; height: 1; color: pal.line }
    T {
      x: root.cw * 2; y: win.height - root.rh - 4
      text: "enter run   tab " + (root.cmd ? "programs" : "commands") + "   ctrl+j/k move   " + (root.home ? "" : "backspace up   ") + "esc close"
      color: pal.dim
    }
  }
}

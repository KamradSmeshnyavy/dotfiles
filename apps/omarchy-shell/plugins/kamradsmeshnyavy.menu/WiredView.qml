import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

// wired — лаунчер райса Wired (по мотивам erdajt/hyprdots, его picker с vim-режимами; лицензии у него нет, код свой):
// карточка как у дашборда Wired — base 95 %, рамка highlight_med, «wired :: open a channel» и «[ node 03 ]» в love,
// поле «> search the wired», строки: значок, имя, описание тусклее; выбранная — подложка overlay с рамкой iris,
// отмеченные в visual — точка gold слева. Режимы как в vim (keys(event) — до обработки клавиш Menu.qml):
//   insert (открывается в нём) — ввод ищет, Ctrl+j/k/n/p — выбор, Esc — в normal;
//   normal — j/k, gg / G, Ctrl+d/u (полстраницы), / — новый поиск, i — дописать поиск, Enter / l — запуск, q / Esc — закрыть;
//   visual — v отмечает строку и спускается, Enter запускает все отмеченные разом, Esc снимает отметки.
// Цвета — роли палитры темы (wired.json), иначе цвета темы Omarchy.
SkinBase {
  id: root

  signal filterRequested(string text)

  readonly property string wfont: "CaskaydiaCove Nerd Font"
  readonly property int rowH: 44
  readonly property int rows: 10
  property string vimMode: "insert"
  property var marks: ({})
  property bool gPending: false
  onLiveChanged: if (live) { vimMode = "insert"; marks = ({}) }

  // ── роли ──
  property var roles: ({})
  FileView {
    path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme/wired.json"
    watchChanges: true; printErrors: false
    onFileChanged: reload()
    onLoaded: { try { root.roles = JSON.parse(text()).roles || {} } catch (e) { root.roles = {} } }
  }
  function role(n) {
    if (roles[n]) return roles[n]
    var fb = { base: root.background, text: root.foreground, subtle: Util.alpha(root.foreground, 0.7),
               muted: Util.alpha(root.foreground, 0.45), love: root.accent, rose: root.accent, iris: root.accent,
               gold: root.accent, overlay: Util.alpha(root.foreground, 0.1), highlight_med: Util.alpha(root.foreground, 0.25) }
    return fb[n] || root.foreground
  }

  function sel(i) { if (count > 0) selectRequested(Math.max(0, Math.min(count - 1, i))) }
  function marked() { return Object.keys(marks).map(Number).filter(function(i) { return marks[i] && i < count }).sort(function(a, b) { return a - b }) }
  function launchMarked() {
    var list = marked()
    if (list.length === 0) { activated(selectedIndex); return }
    // все, кроме последней, — напрямую через desktop-файл; последняя — штатно (закроет меню)
    for (var k = 0; k < list.length - 1; k++) {
      var r = rowAt(list[k])
      var e = r && r.appId ? DesktopEntries.byId(r.appId) || DesktopEntries.heuristicLookup(r.appId) : null
      if (e) e.execute()
    }
    activated(list[list.length - 1])
  }

  function keys(e) {
    var k = e.key, ctrl = (e.modifiers & Qt.ControlModifier) !== 0, shift = (e.modifiers & Qt.ShiftModifier) !== 0
    var enter = k === Qt.Key_Return || k === Qt.Key_Enter
    if (vimMode === "insert") {
      if (k === Qt.Key_Escape) { vimMode = "normal"; return true }
      if (ctrl && (k === Qt.Key_J || k === Qt.Key_N)) { sel(selectedIndex + 1); return true }
      if (ctrl && (k === Qt.Key_K || k === Qt.Key_P)) { sel(selectedIndex - 1); return true }
      return false
    }
    // normal / visual: буквы — команды, не поиск
    if (k === Qt.Key_Escape) {
      if (vimMode === "visual") { vimMode = "normal"; marks = ({}); return true }
      dismissRequested(); return true
    }
    if (k === Qt.Key_J || k === Qt.Key_Down) { sel(selectedIndex + 1); gPending = false; return true }
    if (k === Qt.Key_K || k === Qt.Key_Up) { sel(selectedIndex - 1); gPending = false; return true }
    if (ctrl && k === Qt.Key_D) { sel(selectedIndex + Math.floor(rows / 2)); return true }
    if (ctrl && k === Qt.Key_U) { sel(selectedIndex - Math.floor(rows / 2)); return true }
    if (k === Qt.Key_G && shift) { sel(count - 1); gPending = false; return true }
    if (k === Qt.Key_G) { if (gPending) { sel(0); gPending = false } else { gPending = true; gTimer.restart() } return true }
    if (k === Qt.Key_Slash) { vimMode = "insert"; filterRequested(""); return true }
    if (k === Qt.Key_I || k === Qt.Key_A) { vimMode = "insert"; return true }
    if (k === Qt.Key_V) {
      var m = marks; m[selectedIndex] = !m[selectedIndex]; marks = m; marksChanged()
      if (vimMode !== "visual") vimMode = "visual"
      sel(selectedIndex + 1)
      return true
    }
    if (enter || k === Qt.Key_L) { if (vimMode === "visual") launchMarked(); else activated(selectedIndex); return true }
    if (k === Qt.Key_H || k === Qt.Key_Backspace) { backRequested(); return true }
    if (k === Qt.Key_Q) { dismissRequested(); return true }
    return true
  }
  Timer { id: gTimer; interval: 600; onTriggered: root.gPending = false }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: function(m) { if (m.button === Qt.RightButton) root.backRequested(); else root.dismissRequested() }
  }

  Rectangle {
    id: card
    width: Math.min(640, root.width - 80)
    height: root.rows * root.rowH + 150
    anchors.centerIn: parent
    radius: 6
    color: Util.alpha(root.role("base"), 0.95)
    border.width: 1; border.color: root.role("highlight_med")
    MouseArea { anchors.fill: parent; onWheel: function(w) { root.wheelStep(w) } }

    Text {
      x: 16; y: 14
      text: "wired :: " + (root.title && root.title !== "Go" && root.title !== "Apps" ? root.title.toLowerCase() : "open a channel")
      color: root.role("subtle"); font.family: root.wfont; font.pixelSize: 14
    }
    Text {
      anchors.right: parent.right; anchors.rightMargin: 16; y: 14
      text: "[ node 03 ]"; color: root.role("love"); font.family: root.wfont; font.pixelSize: 14
    }

    // поле поиска
    Rectangle {
      x: 16; y: 44; width: parent.width - 32; height: 34; radius: 4
      color: root.role("surface")
      border.width: 1; border.color: root.vimMode === "insert" ? root.role("iris") : root.role("highlight_med")
      Row {
        x: 10; anchors.verticalCenter: parent.verticalCenter
        spacing: 8
        Text { text: ">"; color: root.role("rose"); font.family: root.wfont; font.pixelSize: 14 }
        Text {
          text: root.query || "search the wired"
          color: root.query ? root.role("text") : root.role("muted"); font.family: root.wfont; font.pixelSize: 14
        }
        Rectangle {
          visible: root.vimMode === "insert"
          width: 8; height: 16; anchors.verticalCenter: parent.verticalCenter
          color: root.role("text"); opacity: blink.on ? 1 : 0
          Timer { id: blink; property bool on: true; interval: 530; repeat: true; running: root.live; onTriggered: on = !on }
        }
      }
    }

    ListView {
      id: list
      x: 16; y: 88
      width: parent.width - 32; height: root.rows * root.rowH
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
        required property string appIcon
        required property string label
        required property string detail
        readonly property bool cur: root.cursorActive && index === root.selectedIndex
        readonly property bool mark: !!root.marks[index]
        width: list.width; height: root.rowH; radius: 4
        color: cur ? root.role("overlay") : "transparent"
        border.width: cur ? 1 : 0; border.color: root.role("iris")
        Rectangle {
          x: 6; anchors.verticalCenter: parent.verticalCenter
          width: 6; height: 6; radius: 3
          color: root.role("gold"); visible: row.mark
        }
        Image {
          id: ic
          x: 20; anchors.verticalCenter: parent.verticalCenter
          width: 26; height: 26
          sourceSize.width: 52; sourceSize.height: 52
          visible: row.appIcon !== ""
          source: visible && root.iconResolver ? root.iconResolver(row.appIcon) : ""
        }
        Column {
          x: 58; anchors.verticalCenter: parent.verticalCenter
          width: parent.width - 66
          Text {
            width: parent.width; elide: Text.ElideRight
            text: row.label; color: root.role("text"); font.family: root.wfont; font.pixelSize: 14
            font.weight: row.cur ? Font.Bold : Font.Normal
          }
          Text {
            width: parent.width; elide: Text.ElideRight
            visible: row.detail !== ""
            text: row.detail; color: root.role("muted"); font.family: root.wfont; font.pixelSize: 11
          }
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
      Text {
        visible: root.count === 0 && root.query !== ""
        x: 8; height: root.rowH; verticalAlignment: Text.AlignVCenter
        text: "no signal for “" + root.query + "”"; color: root.role("muted"); font.family: root.wfont; font.pixelSize: 13
      }
    }

    // строка режима
    Text {
      x: 16; y: parent.height - 32
      text: root.vimMode === "insert" ? "-- INSERT --" : root.vimMode === "visual" ? "-- VISUAL -- " + root.marked().length : "-- NORMAL --"
      color: root.vimMode === "visual" ? root.role("gold") : root.vimMode === "normal" ? root.role("iris") : root.role("muted")
      font.family: root.wfont; font.pixelSize: 12; font.bold: true
    }
    Text {
      anchors.right: parent.right; anchors.rightMargin: 16; y: parent.height - 32
      text: root.vimMode === "insert" ? "type to search   ctrl+j/k move   esc normal"
        : root.vimMode === "visual" ? "v mark   enter start all   esc unmark"
        : "j/k move   / search   v mark   enter start   q close"
      color: root.role("muted"); font.family: root.wfont; font.pixelSize: 12
    }
  }
}

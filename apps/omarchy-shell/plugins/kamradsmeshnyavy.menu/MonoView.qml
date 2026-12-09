import QtQuick
import QtQuick.Effects
import Quickshell
import qs.Commons

// mono — лаунчер райса Mono (по мотивам стола agridyne/dotfiles-dt, своё): остров его панелей по центру (тёмная плитка,
// стальные полосы 3 px сверху и снизу), шапка HUD «PROGRAM_INDEX // <раздел>» и «QUERY : запрос▮», ниже до 10 строк —
// обесцвеченный значок, имя капсом, описание тусклее; выбранная строка — светлая заливка #bbbbbc (как его вставки) с
// тёмным текстом; внизу «[ ENTER: EXECUTE ]  [ ESC: ABORT ]» и «N / M». Стрелки / Enter / колесо — SkinBase.
SkinBase {
  id: root

  readonly property string mono: "JetBrainsMono Nerd Font"
  readonly property color ink: "#f2f2f3"
  readonly property color dimInk: Qt.rgba(0.95, 0.95, 0.95, 0.45)
  readonly property int rowH: 32
  readonly property int rows: 10
  property bool blink: true
  Timer { id: blinker; interval: 530; repeat: true; running: root.live; onTriggered: root.blink = !root.blink }
  onQueryChanged: { blink = true; blinker.restart() }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: function(m) { if (m.button === Qt.RightButton) root.backRequested(); else root.dismissRequested() }
  }

  Item {
    id: win
    width: Math.min(640, root.width - 80)
    height: root.rows * root.rowH + 130
    anchors.centerIn: parent
    MouseArea { anchors.fill: parent; onWheel: function(w) { root.wheelStep(w) } }

    Rectangle { width: parent.width; height: 3; color: "#1f4163" }
    Rectangle { y: parent.height - 3; width: parent.width; height: 3; color: "#1f4163" }
    Rectangle {
      y: 4; width: parent.width; height: parent.height - 8; radius: 4
      color: Qt.rgba(0.118, 0.118, 0.125, 0.96); border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.1)
    }

    Text {
      x: 20; y: 18
      text: "PROGRAM_INDEX // " + (root.title && root.title !== "Go" ? root.title.toUpperCase() : "APPS")
      color: root.ink; font.family: root.mono; font.pixelSize: 13; font.bold: true
    }
    Row {
      x: 20; y: 42
      Text { text: "QUERY : " + (root.query || ""); color: root.ink; font.family: root.mono; font.pixelSize: 13 }
      Rectangle { width: 8; height: 16; color: root.ink; opacity: root.blink ? 1 : 0 }
    }
    Rectangle { x: 20; y: 66; width: parent.width - 40; height: 1; color: Qt.rgba(1, 1, 1, 0.2) }

    ListView {
      id: list
      x: 14; y: 74
      width: parent.width - 28; height: root.rows * root.rowH
      interactive: false
      clip: true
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
        width: list.width; height: root.rowH; radius: 2
        color: cur ? "#bbbbbc" : "transparent"
        Image {
          x: 8; anchors.verticalCenter: parent.verticalCenter
          width: 20; height: 20
          sourceSize.width: 40; sourceSize.height: 40
          visible: row.kind === "app" && row.appIcon !== ""
          source: visible && root.iconResolver ? root.iconResolver(row.appIcon) : ""
          layer.enabled: true
          layer.effect: MultiEffect { saturation: -1 }
        }
        Text {
          x: 40; anchors.verticalCenter: parent.verticalCenter; width: parent.width * 0.42 - 40; elide: Text.ElideRight
          text: (row.cur ? "> " : "") + row.label.toUpperCase().replace(/ /g, "_")
          color: row.cur ? "#1e1e20" : root.ink; font.family: root.mono; font.pixelSize: 12
        }
        Text {
          x: parent.width * 0.42 + 8; anchors.verticalCenter: parent.verticalCenter; width: parent.width * 0.58 - 16; elide: Text.ElideRight
          text: row.detail
          color: row.cur ? "#3a3a3c" : root.dimInk; font.family: root.mono; font.pixelSize: 11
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
      Text { visible: root.count === 0 && root.query !== ""; x: 8; height: root.rowH; verticalAlignment: Text.AlignVCenter; text: "> NO_MATCH_FOUND"; color: root.dimInk; font.family: root.mono; font.pixelSize: 12 }
    }
    Text { x: 20; y: parent.height - 30; text: "[ ENTER: EXECUTE ]  [ ESC: ABORT ]"; color: root.dimInk; font.family: root.mono; font.pixelSize: 11 }
    Text { anchors.right: parent.right; anchors.rightMargin: 20; y: parent.height - 30; text: (root.count ? root.selectedIndex + 1 : 0) + " / " + root.count; color: root.ink; font.family: root.mono; font.pixelSize: 11 }
  }
}

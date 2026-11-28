import QtQuick
import Quickshell
import qs.Commons

// handheld — лаунчер райса Handheld (свой): экран консоли «ИГРЫ» (HhBox с сеткой LCD) по центру. Сверху «> запрос_»,
// ниже до 9 строк — значок приложения в четыре тона (12 px, без сглаживания), имя капсом, описание тусклее; выбранная
// строка — перевёрнута и со ▶; внизу «N/M» и «A — ПУСК  B — НАЗАД». Появляется рывком. Стрелки / Enter / колесо — SkinBase.
SkinBase {
  id: root

  HhPal { id: hp }
  readonly property int rowH: 34
  readonly property int rows: 9
  property bool blink: true
  Timer { id: blinker; interval: 500; repeat: true; running: root.live; onTriggered: root.blink = !root.blink }
  onQueryChanged: { blink = true; blinker.restart() }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: function(m) { if (m.button === Qt.RightButton) root.backRequested(); else root.dismissRequested() }
  }

  HhBox {
    id: scr
    pal: hp
    width: Math.min(720, root.width - 80); height: root.rows * root.rowH + 140
    anchors.centerIn: parent
    thick: 4; shadow: 8; pad: 14
    title: root.title && root.title !== "Apps" && root.title !== "Go" ? root.title.toUpperCase() : "ИГРЫ"
    MouseArea { anchors.fill: parent; onWheel: function(w) { root.wheelStep(w) } }

    Row {
      id: q
      spacing: 6
      Text { text: ">"; color: hp.ink; font.family: hp.title; font.pixelSize: 16 }
      Text { text: (root.query || "").toUpperCase(); color: hp.ink; font.family: hp.title; font.pixelSize: 16 }
      Rectangle { width: 14; height: 16; color: hp.ink; opacity: root.blink ? 1 : 0; antialiasing: false }
    }
    ListView {
      id: list
      y: 34
      width: parent.width; height: root.rows * root.rowH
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
        width: list.width; height: root.rowH
        color: cur ? hp.ink : "transparent"
        antialiasing: false
        Text { x: 4; anchors.verticalCenter: parent.verticalCenter; visible: row.cur; text: "▶"; color: hp.bg; font.family: hp.mono; font.pixelSize: 15 }
        Image {
          x: 24; anchors.verticalCenter: parent.verticalCenter
          width: 24; height: 24
          sourceSize.width: 12; sourceSize.height: 12
          smooth: false
          source: row.kind === "app" && row.appIcon !== "" && root.iconResolver ? root.iconResolver(row.appIcon) : hp.sprite("cart")
        }
        Text { x: 60; anchors.verticalCenter: parent.verticalCenter; width: parent.width * 0.45 - 60; elide: Text.ElideRight; text: row.label.toUpperCase(); color: row.cur ? hp.bg : hp.ink; font.family: hp.title; font.pixelSize: 8 }
        Text { x: parent.width * 0.45 + 8; anchors.verticalCenter: parent.verticalCenter; width: parent.width * 0.55 - 12; elide: Text.ElideRight; text: row.detail; color: row.cur ? hp.soft : hp.mid; font.family: hp.mono; font.pixelSize: 14 }
        MouseArea {
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onEntered: root.hoverSelect(row.index, mapToItem(root, mouseX, mouseY))
          onPositionChanged: root.hoverSelect(row.index, mapToItem(root, mouseX, mouseY))
          onClicked: root.activated(row.index)
        }
      }
      Text { visible: root.count === 0 && root.query !== ""; x: 24; height: root.rowH; verticalAlignment: Text.AlignVCenter; text: "НЕТ ТАКОЙ ИГРЫ"; color: hp.ink; font.family: hp.title; font.pixelSize: 8 }
    }
    Text { anchors.bottom: parent.bottom; text: "A — ПУСК   B — НАЗАД"; color: hp.mid; font.family: hp.title; font.pixelSize: 8 }
    Text { anchors.bottom: parent.bottom; anchors.right: parent.right; text: (root.count ? root.selectedIndex + 1 : 0) + "/" + root.count; color: hp.ink; font.family: hp.title; font.pixelSize: 8 }
    HhGrid { anchors.fill: parent; anchors.margins: -14; pal: hp }
  }
}

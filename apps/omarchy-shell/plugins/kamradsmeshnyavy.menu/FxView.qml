import QtQuick
import Quickshell
import qs.Commons

// fantasy — лаунчер райса Fantasy (свой): обозреватель картриджей фэнтези-консоли «CARTS» в окне редактора (FxWin).
// Сверху строка поиска кодом «> find("запрос")█», ниже сетка картриджей 5 × 3: у каждого — наклейка своим цветом
// палитры со значком приложения (24 px, без сглаживания) и имя под картриджем; выбранный — приподнят и в светлой рамке.
// Стрелки — по сетке, Enter — запуск, колесо — листать; внизу «N/M» и подсказки. Появляется рывком.
SkinBase {
  id: root

  FxPal { id: fp }
  readonly property int cols: 5
  readonly property int cartW: 128
  readonly property int cartH: 170
  property bool blink: true
  Timer { id: blinker; interval: 500; repeat: true; running: root.live; onTriggered: root.blink = !root.blink }
  onQueryChanged: { blink = true; blinker.restart() }
  function navigate(dx, dy) { root.step(dy !== 0 ? dy * root.cols : dx) }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: function(m) { if (m.button === Qt.RightButton) root.backRequested(); else root.dismissRequested() }
  }

  FxWin {
    id: win
    pal: fp
    width: root.cols * (root.cartW + 24) + 40; height: 3 * (root.cartH + 30) + 140
    anchors.centerIn: parent
    shadow: 10; pad: 16
    title: root.title && root.title !== "Apps" && root.title !== "Go" ? root.title.toUpperCase() : "CARTS"
    tabs: [(root.count ? root.selectedIndex + 1 : 0) + "/" + root.count]
    tab: -1
    MouseArea { anchors.fill: parent; onWheel: function(w) { root.wheelStep(w) } }

    Row {
      id: q
      spacing: 0
      Text { text: "> find(\""; color: fp.pink; font.family: fp.mono; font.pixelSize: 20 }
      Text { text: root.query || ""; color: fp.green; font.family: fp.mono; font.pixelSize: 20 }
      Text { text: "\")"; color: fp.pink; font.family: fp.mono; font.pixelSize: 20 }
      Rectangle { width: 12; height: 20; color: fp.fg; opacity: root.blink ? 1 : 0; antialiasing: false }
    }
    GridView {
      id: grid
      y: 40
      width: parent.width; height: 3 * (root.cartH + 30)
      interactive: false
      clip: true
      cellWidth: Math.floor(width / root.cols); cellHeight: root.cartH + 30
      model: root.rowModel
      currentIndex: root.selectedIndex
      highlightFollowsCurrentItem: false
      boundsBehavior: Flickable.StopAtBounds
      onCurrentIndexChanged: positionViewAtIndex(currentIndex, GridView.Contain)
      delegate: Item {
        id: cell
        required property int index
        required property string kind
        required property string appIcon
        required property string label
        readonly property bool cur: root.cursorActive && index === root.selectedIndex
        width: grid.cellWidth; height: grid.cellHeight
        Item {
          id: cart
          x: (parent.width - root.cartW) / 2; y: cell.cur ? 0 : 8
          width: root.cartW; height: root.cartH - 30
          Rectangle { x: 5; y: 5; width: parent.width; height: parent.height; color: Qt.rgba(0, 0, 0, 0.5); antialiasing: false }
          Rectangle {
            anchors.fill: parent
            color: cell.cur ? fp.fg : fp.dim
            antialiasing: false
            Rectangle { width: 18; height: 12; color: fp.bg; antialiasing: false }
            Rectangle {
              id: label
              x: 12; y: 18; width: parent.width - 24; height: parent.height - 46
              color: fp.col(cell.index + 8); antialiasing: false
              Image {
                anchors.centerIn: parent
                width: 48; height: 48
                sourceSize.width: 24; sourceSize.height: 24
                smooth: false
                source: cell.kind === "app" && cell.appIcon !== "" && root.iconResolver ? root.iconResolver(cell.appIcon) : fp.sprite("chest")
              }
            }
            Row {
              anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter
              spacing: 8
              Repeater { model: 5; Rectangle { width: 10; height: 14; color: fp.bg; antialiasing: false } }
            }
          }
          Rectangle { visible: cell.cur; anchors.fill: parent; anchors.margins: -4; color: "transparent"; border.width: 2; border.color: fp.accent; antialiasing: false }
        }
        Text {
          anchors.horizontalCenter: parent.horizontalCenter
          y: root.cartH - 14
          width: parent.width - 8; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
          text: cell.label.toUpperCase()
          color: cell.cur ? fp.fg : fp.dim
          font.family: fp.title; font.pixelSize: 6
        }
        MouseArea {
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onEntered: root.hoverSelect(cell.index, mapToItem(root, mouseX, mouseY))
          onPositionChanged: root.hoverSelect(cell.index, mapToItem(root, mouseX, mouseY))
          onClicked: root.activated(cell.index)
        }
      }
    }
    Text { visible: root.count === 0 && root.query !== ""; y: 60; text: "-- nil: НЕТ ТАКОГО КАРТРИДЖА"; color: fp.red; font.family: fp.title; font.pixelSize: 8 }
    Text { anchors.bottom: parent.bottom; text: "ENTER — ЗАПУСК   ESC — НАЗАД"; color: fp.dim; font.family: fp.title; font.pixelSize: 6 }
  }
}

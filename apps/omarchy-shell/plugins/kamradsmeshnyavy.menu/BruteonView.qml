import QtQuick
import Quickshell
import qs.Commons

// bruteon — лаунчер в облике его поиска приложений (Bruteon by Darkkal44, GPL-3.0; applets/Search.qml): карточка
// 440 × 476 цвета его panel с обводкой 2 px на жёсткой тени 5 px, шапка его PanelHeader (плитка-значок цвета акцента,
// заголовок и подпись, клавиша ✕), поле поиска-клавиша с лупой, строки-клавиши 52 px: плитка значка 30 px, имя жирным
// и подпись; выбранная — персиковая (у разделов — lavender), наведение — его container, нажатие опускает на тень.
// Цвета — его Theme из перенесённой оболочки (адаптер BrutePalette.qml в ~/.local/share/omarchy-bruteon/shell);
// нет его кода — цвета темы. Строки — любые меню Omarchy (приложения, система, …).
SkinBase {
  id: root

  Loader { id: pal; source: "file://" + Quickshell.env("HOME") + "/.local/share/omarchy-bruteon/shell/BrutePalette.qml" }
  readonly property var p: pal.item
  readonly property color panel: p ? p.panel : root.background
  readonly property color base: p ? p.base : Util.alpha(root.foreground, 0.06)
  readonly property color container: p ? p.container : Util.alpha(root.foreground, 0.12)
  readonly property color well: p ? p.well : root.background
  readonly property color ink: p ? p.ink : root.foreground
  readonly property color line: p ? p.line : root.foreground
  readonly property color lineOuter: p ? p.lineOuter : root.foreground
  readonly property color shade: p ? p.shadow : "#000000"
  readonly property color peach: p ? p.peach : root.accent
  readonly property color lavender: p ? p.lavender : root.accent
  readonly property color rose: p ? p.rose : root.accent
  readonly property real depth: p ? p.shadowScale : 1
  function on(c) { return p ? p.textOn(c) : root.background }
  readonly property string mono: Qt.fontFamilies().indexOf("JetBrainsMono Nerd Font") !== -1 ? "JetBrainsMono Nerd Font" : root.fontFamily
  readonly property string monoBold: Qt.fontFamilies().indexOf("JetBrainsMono Nerd Font Bold") !== -1 ? "JetBrainsMono Nerd Font Bold" : root.mono

  function navigate(dx, dy) { root.step(dy !== 0 ? dy : dx) }

  // его появление: проявление, масштаб 0.92 → 1 с перелётом
  property real t: 0
  onWoke: { t = 0; t = 1 }
  Component.onCompleted: t = 1
  Behavior on t { NumberAnimation { duration: 200; easing.type: Easing.OutBack; easing.overshoot: 1.15 } }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: function(m) { if (m.button === Qt.RightButton) root.backRequested(); else root.dismissRequested() }
  }

  Item {
    id: card
    anchors.centerIn: parent
    width: 440
    height: 476
    opacity: Math.min(1, root.t * 1.4)
    scale: 0.92 + 0.08 * root.t

    Rectangle { x: 5 * root.depth; y: x; width: card.width; height: card.height; radius: 10; color: root.shade }
    Rectangle {
      anchors.fill: parent
      radius: 10
      color: root.panel
      border.color: root.lineOuter
      border.width: 2
      clip: true
      MouseArea { anchors.fill: parent; onWheel: function(w) { root.wheelStep(w) } }

      // шапка (его PanelHeader)
      Item {
        id: header
        width: parent.width
        height: 56
        Rectangle { x: 16 + 2 * root.depth; y: 13 + 2 * root.depth; width: 30; height: 30; radius: 6; color: root.shade }
        Rectangle {
          id: badge
          x: 16; y: 13; width: 30; height: 30; radius: 6
          color: root.peach; border.color: root.line; border.width: 1.5
          Text { anchors.centerIn: parent; text: "󰀻"; font.family: root.mono; font.pixelSize: 15; color: root.on(root.peach) }
        }
        Column {
          anchors.left: badge.right; anchors.leftMargin: 12; anchors.right: closeKey.left; anchors.rightMargin: 12
          anchors.verticalCenter: parent.verticalCenter
          spacing: 1
          Text {
            width: parent.width; elide: Text.ElideRight
            text: root.title || "Apps"
            font.family: root.monoBold; font.bold: true; font.pixelSize: 13; color: root.ink
          }
          Text {
            width: parent.width; elide: Text.ElideRight
            text: root.subtitle || (root.count + " " + (root.count === 1 ? "item" : "items"))
            font.family: root.mono; font.pixelSize: 9; color: root.ink; opacity: 0.6
          }
        }
        Item {
          id: closeKey
          anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter
          width: 28; height: 28
          Rectangle { x: 1.5 * root.depth; y: x; width: 28; height: 28; radius: 10; color: root.shade }
          Rectangle {
            width: 28; height: 28; radius: 10
            color: closeMouse.containsMouse ? root.rose : root.base
            border.color: root.line; border.width: 1.5
            transform: Translate { x: closeMouse.pressed ? 1.5 : (closeMouse.containsMouse ? -1 : 0); y: x }
            Text { anchors.centerIn: parent; text: "󰅖"; font.family: root.mono; font.pixelSize: 13; color: root.on(parent.color) }
          }
          MouseArea { id: closeMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.dismissRequested() }
        }
        Rectangle { anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; width: parent.width - 32; height: 1.5; color: root.line; opacity: 0.25 }
      }

      // поиск — клавиша с лупой
      Item {
        id: field
        x: 16; y: header.height + 16
        width: parent.width - 32; height: 40
        Rectangle { x: 2 * root.depth; y: x; width: field.width; height: field.height; radius: 10; color: root.shade }
        Rectangle {
          anchors.fill: parent
          radius: 10
          color: root.well
          border.color: root.line; border.width: 2
          Row {
            x: 14; anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            Text { text: "󰍉"; font.family: root.mono; font.pixelSize: 14; color: root.ink; opacity: 0.7; anchors.verticalCenter: parent.verticalCenter }
            Text {
              anchors.verticalCenter: parent.verticalCenter
              textFormat: Text.PlainText
              text: root.query.length ? root.query : "Type to search..."
              font.family: root.monoBold; font.bold: true; font.pixelSize: 13
              color: root.ink; opacity: root.query.length ? 1 : 0.45
            }
            Rectangle {
              anchors.verticalCenter: parent.verticalCenter
              width: 2; height: 16; color: root.ink
              opacity: blink.on ? 1 : 0
              QtObject { id: blink; property bool on: true }
              Timer { interval: 530; repeat: true; running: root.live; onTriggered: blink.on = !blink.on }
            }
          }
        }
      }

      // строки-клавиши
      ListView {
        id: list
        x: 16; y: field.y + field.height + 14
        width: parent.width - 32
        height: parent.height - y - 16
        clip: true
        spacing: 4
        model: root.rowModel
        currentIndex: root.selectedIndex
        highlightFollowsCurrentItem: false
        boundsBehavior: Flickable.StopAtBounds
        onCurrentIndexChanged: if (currentIndex >= 0) positionViewAtIndex(currentIndex, ListView.Contain)
        delegate: Item {
          id: row
          required property int index
          required property string label
          required property string kind
          required property string detail
          required property string appIcon
          required property string icon
          required property string iconFont
          readonly property bool focused: root.cursorActive && index === root.selectedIndex
          readonly property bool hovered: rowMouse.containsMouse || focused
          readonly property color face: focused ? (root.isBranch(kind) ? root.lavender : root.peach) : (rowMouse.containsMouse ? root.container : root.base)
          width: list.width
          height: 52

          Rectangle { x: 2 + 2 * root.depth; y: x; width: row.width - 4; height: row.height - 4; radius: 10; color: root.shade }
          Rectangle {
            x: 2; y: 2
            width: row.width - 4; height: row.height - 4
            radius: 10
            color: row.face
            border.color: root.line; border.width: 1.5
            Behavior on color { ColorAnimation { duration: 90 } }
            transform: Translate {
              x: rowMouse.pressed ? 2 : (row.hovered ? -1 : 0); y: x
              Behavior on x { NumberAnimation { duration: 90 } }
            }
            Rectangle {
              id: iconBox
              x: 12; anchors.verticalCenter: parent.verticalCenter
              width: 30; height: 30; radius: 6
              color: row.focused ? root.base : root.container
              border.color: root.line; border.width: 1.2
              RowIcon {
                anchors.centerIn: parent
                size: 18
                kind: row.kind
                glyph: row.icon
                glyphFont: row.iconFont
                appIcon: row.appIcon
                resolver: root.iconResolver
                color: root.ink
                fontFamily: root.mono
                fallback: root.isBranch(row.kind) ? "󰉋" : "󰘔"
              }
            }
            Text {
              id: arrow
              anchors.right: parent.right; anchors.rightMargin: 14
              anchors.verticalCenter: parent.verticalCenter
              text: root.isBranch(row.kind) ? "󰅂" : ""
              font.family: root.mono; font.pixelSize: 12
              color: root.on(row.face); opacity: 0.6
            }
            Column {
              anchors.left: iconBox.right; anchors.leftMargin: 8
              anchors.right: arrow.left; anchors.rightMargin: 8
              anchors.verticalCenter: parent.verticalCenter
              spacing: 1
              Text {
                width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText
                text: row.label
                font.family: root.monoBold; font.bold: true; font.pixelSize: 11
                color: root.on(row.face)
              }
              Text {
                width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText
                visible: text !== ""
                text: row.detail
                font.family: root.mono; font.pixelSize: 9
                color: root.on(row.face); opacity: 0.65
              }
            }
          }
          MouseArea {
            id: rowMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPositionChanged: root.hoverSelect(row.index, mapToItem(root, mouseX, mouseY))
            onClicked: root.activated(row.index)
          }
        }
      }
      Text {
        visible: root.count === 0
        anchors.centerIn: list
        text: root.emptyText()
        color: root.ink; opacity: 0.5
        font { family: root.mono; pixelSize: 12 }
      }
    }
  }
}

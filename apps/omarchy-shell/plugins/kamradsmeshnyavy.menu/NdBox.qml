import QtQuick

// Плашка Nodes: тёмная заливка, рамка в 1 px и четыре ярких уголка. Одинаковый файл в kamradsmeshnyavy.{widgets, …}.
Rectangle {
  id: box
  required property var pal
  property real arm: 10
  property real thick: 2
  property color corner: pal.ink
  color: pal.box
  border { width: 1; color: pal.line }
  Repeater {
    model: 4
    Item {
      required property int index
      readonly property bool far: index % 2 === 1
      readonly property bool low: index > 1
      x: far ? box.width - box.arm : 0
      y: low ? box.height - box.arm : 0
      width: box.arm; height: box.arm
      Rectangle { width: parent.width; height: box.thick; y: parent.low ? parent.height - height : 0; color: box.corner }
      Rectangle { width: box.thick; height: parent.height; x: parent.far ? parent.width - width : 0; color: box.corner }
    }
  }
}

import QtQuick

// Окно редактора райса Fantasy: тёмное поле, рамка 2 px и строка-заголовок 20 px красным акцентом; title — слева в
// заголовке, tabs — вкладки справа (tab — выбранная: светлая клетка), клик по вкладке — tabClicked(i); shadow — жёсткая
// тень. Одинаковый файл в kamradsmeshnyavy.{bar/modules, widgets, osd, notifications/components, lock/designs, menu} —
// правку переносить во все.
Item {
  id: fw
  required property QtObject pal
  property string title: ""
  property var tabs: []
  property int tab: -1
  property int shadow: 0
  property int thick: 2
  property int pad: 10
  property bool head: true
  property color fill: pal.bg
  readonly property int headH: head ? 20 : 0
  signal tabClicked(int i)
  default property alias content: inner.data
  property alias inner: inner

  Rectangle { visible: fw.shadow > 0; x: fw.shadow; y: fw.shadow; width: parent.width; height: parent.height; color: Qt.rgba(0, 0, 0, 0.55); antialiasing: false }
  Rectangle { anchors.fill: parent; color: fw.fill; border.width: fw.thick; border.color: fw.pal.accent; antialiasing: false }
  Rectangle {
    visible: fw.head
    x: 0; y: 0; width: parent.width; height: fw.headH
    color: fw.pal.accent; antialiasing: false
    Text { x: 8; anchors.verticalCenter: parent.verticalCenter; text: fw.title; color: fw.pal.onAccent; font.family: fw.pal.title; font.pixelSize: 8 }
    Row {
      anchors.right: parent.right; anchors.rightMargin: 4; anchors.verticalCenter: parent.verticalCenter
      spacing: 2
      Repeater {
        model: fw.tabs
        Rectangle {
          id: tb
          required property var modelData
          required property int index
          readonly property bool lit: index === fw.tab
          width: tl.implicitWidth + 10; height: 14
          color: lit ? fw.pal.fg : ta.containsMouse ? fw.pal.alpha(fw.pal.onAccent, 0.25) : "transparent"
          antialiasing: false
          Text { id: tl; anchors.centerIn: parent; text: String(tb.modelData); color: tb.lit ? fw.pal.bg : fw.pal.onAccent; font.family: fw.pal.title; font.pixelSize: 6 }
          MouseArea { id: ta; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: fw.tabClicked(tb.index) }
        }
      }
    }
  }
  Item {
    id: inner
    anchors.fill: parent
    anchors.margins: fw.thick + fw.pad
    anchors.topMargin: fw.headH + fw.pad
  }
}

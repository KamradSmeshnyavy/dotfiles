import QtQuick

// Рамка экрана райса Handheld: фон экрана, рамка 3 px цветом текста (без скругления и сглаживания); title — заголовок
// в перевёрнутой плашке сверху (текст цветом фона на цвете текста); shadow — жёсткая тень в средний тон.
// Одинаковый файл в kamradsmeshnyavy.{bar/modules, widgets, osd, notifications/components, lock/designs, menu} — правку переносить во все.
Item {
  id: bx
  required property QtObject pal
  property string title: ""
  property int thick: 3
  property int shadow: 0
  property bool lit: false
  default property alias content: inner.data
  property alias inner: inner
  property int pad: 10

  Rectangle { visible: bx.shadow > 0; x: bx.shadow; y: bx.shadow; width: parent.width; height: parent.height; color: bx.pal.mid; antialiasing: false }
  Rectangle { anchors.fill: parent; color: bx.lit ? bx.pal.soft : bx.pal.bg; border.width: bx.thick; border.color: bx.pal.ink; antialiasing: false }
  Rectangle {
    id: head
    visible: bx.title !== ""
    x: bx.thick; y: bx.thick
    width: parent.width - bx.thick * 2; height: 22
    color: bx.pal.ink; antialiasing: false
    Text { x: 8; anchors.verticalCenter: parent.verticalCenter; text: bx.title; color: bx.pal.bg; font.family: bx.pal.title; font.pixelSize: 8 }
  }
  Item {
    id: inner
    anchors.fill: parent
    anchors.margins: bx.thick + bx.pad
    anchors.topMargin: bx.thick + bx.pad + (bx.title !== "" ? 22 : 0)
  }
}

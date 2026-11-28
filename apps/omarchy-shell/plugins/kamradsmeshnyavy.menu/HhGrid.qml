import QtQuick

// Сетка LCD райса Handheld поверх области: тонкие линии цветом текста экрана через step px (alpha — их плотность).
// Мышь не перехватывает. Одинаковый файл в kamradsmeshnyavy.{bar/modules, widgets, osd, notifications/components,
// lock/designs, menu} — правку переносить во все.
Canvas {
  id: g
  required property QtObject pal
  property int step: 3
  property real gridAlpha: 0.07
  enabled: false
  onWidthChanged: requestPaint()
  onHeightChanged: requestPaint()
  Connections { target: g.pal; function onInkChanged() { g.requestPaint() } }
  onPaint: {
    var ctx = getContext("2d")
    ctx.reset()
    ctx.fillStyle = Qt.rgba(pal.ink.r, pal.ink.g, pal.ink.b, gridAlpha)
    for (var x = step - 1; x < width; x += step) ctx.fillRect(x, 0, 1, height)
    for (var y = step - 1; y < height; y += step) ctx.fillRect(0, y, width, 1)
  }
}

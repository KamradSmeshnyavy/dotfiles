import QtQuick

// Строка текста в панелях центра Nodes: место и кегль — в пикселях видео, мельче 11 точек не бывает.
// cx / cy — середина строки по этой оси; edge — правый край. tech — моноширинный «технический» (русские подписи — Plex).
Text {
  id: t
  required property var cross
  property real size: 13
  property real px: 0
  property real cx: NaN
  property real edge: NaN
  property real cy: 0
  property real w: 0          // предел ширины: длиннее — многоточие
  property bool tech: false
  property real gap: 0        // разрядка
  x: Math.round((!isNaN(cx) ? cross.u(cx) - width / 2 : !isNaN(edge) ? cross.u(edge) - width : cross.u(px)) * 2) / 2
  y: Math.round((cross.u(cy) - height / 2) * 2) / 2
  width: w > 0 ? Math.min(implicitWidth, cross.u(w)) : implicitWidth
  elide: Text.ElideRight
  maximumLineCount: 1
  textFormat: Text.PlainText
  color: cross.pal.ink
  font {
    family: tech ? (/[А-Яа-яЁё]/.test(text) ? cross.pal.font : cross.pal.tech) : cross.pal.font
    pixelSize: cross.fs(size)
    letterSpacing: cross.u(gap)
  }
}

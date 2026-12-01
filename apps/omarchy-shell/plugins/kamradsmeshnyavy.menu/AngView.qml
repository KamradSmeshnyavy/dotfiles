import QtQuick
import Quickshell
import qs.Commons

// angelos — лаунчер райса AngelOS (порт angelOS by MixaDoDs, MIT) в виде его «Пуска»: окно PxBox с жёсткой тенью,
// шапка — его эмблема-сердце «angel OS», строка поиска «печатай — поиск ♡», строки — его PxMenuItem. Рисует его же
// код (адаптер modules/launcher/AngLaunchList.qml в ~/.local/share/omarchy-angelos/shell); модель, выбор и запуск —
// лаунчера Omarchy. Стрелки ↑↓ — по списку, Enter — запуск. Нет его кода — простой список.
SkinBase {
  id: root

  function navigate(dx, dy) { root.step(dy !== 0 ? dy : dx) }

  onIconResolverChanged: if (list.item) list.item.iconFor = root.iconResolver

  readonly property var rows: {
    root.revision
    root.count
    var a = []
    for (var i = 0; i < root.count; i++) {
      var r = root.rowAt(i)
      a.push({ "label": r ? String(r.label || "") : "", "kind": r ? String(r.kind || "") : "", "appIcon": r ? String(r.appIcon || "") : "" })
    }
    return a
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: function(m) { if (m.button === Qt.RightButton) root.backRequested(); else root.dismissRequested() }
    onWheel: function(w) { root.wheelStep(w) }
  }

  Loader {
    id: list
    anchors.centerIn: parent
    source: "file://" + Quickshell.env("HOME") + "/.local/share/omarchy-angelos/shell/modules/launcher/AngLaunchList.qml"
    Binding { target: list.item; property: "rows"; value: root.rows; when: !!list.item }
    Binding { target: list.item; property: "current"; value: root.selectedIndex; when: !!list.item }
    Binding { target: list.item; property: "query"; value: root.query; when: !!list.item }
    Binding { target: list.item; property: "title"; value: root.title; when: !!list.item }
    onLoaded: item.iconFor = root.iconResolver
    Connections {
      target: list.item
      ignoreUnknownSignals: true
      function onPicked(i) { root.activated(i) }
      function onHovered(i) { root.selectRequested(i) }
    }
  }

  // без его кода
  Column {
    visible: list.status !== Loader.Ready
    anchors.centerIn: parent
    spacing: 4
    Repeater {
      model: Math.min(root.count, 14)
      Text {
        required property int index
        text: (index === root.selectedIndex ? "> " : "  ") + (root.rows[index] ? root.rows[index].label : "")
        color: index === root.selectedIndex ? root.accent : root.foreground
        font.family: root.mono; font.pixelSize: 16
      }
    }
  }
}

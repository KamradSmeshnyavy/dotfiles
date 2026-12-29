import QtQuick
import Quickshell
import Quickshell.Hyprland

// nodes — меню и лаунчер райса Nodes: то же дерево, что в центре (NdTree.qml в widgets): поле поиска, от него ствол со строками,
// выбранная — белая и выдвинута вправо. Стол размыт и притушен (размытие включает мост Nodes), поверх — сетка крестиков.
// Разделы меню помечены стрелкой, путь — в подписи строки; Backspace в пустом поле — назад. Размеры — пиксели видео 1920×1080.
SkinBase {
  id: root
  NdPal { id: pal }
  readonly property bool tabCmd: true     // Menu.qml: Tab — программы ↔ команды оболочки
  readonly property real k: root.width > 0 ? pal.scale(root.width, root.height) : 0.88
  readonly property int most: 8
  readonly property real pitch: 66.3
  function u(v) { return v * k }
  QtObject {
    id: own
    readonly property var pal: root.palette_
    readonly property real k: root.k
    function u(v) { return v * k }
    function fs(v) { return Math.max(11, v * k) }
  }
  readonly property var palette_: pal
  readonly property bool cmd: query.charAt(0) === ">"

  // размытие под меню: мост включает и сам возвращает прежнее
  property bool veiled: false
  function veil(on) { if (on === veiled) return; veiled = on; Quickshell.execDetached(["hyprctl", "eval", "if NodesBridge then NodesBridge.veil(" + on + ", 'menu') end"]) }
  Component.onDestruction: veil(false)

  // ── появление ──
  // Поле и притемнение трогаются с первым показанным кадром: окно меню встаёт на экран через несколько кадров после
  // открытия, и анимация по часам к этому времени наполовину проходила. Из центра Nodes (cameFrom) поле уже стоит на
  // этом же месте, а притемнение и размытие держит сам центр — тогда здесь только дерево, и о своём появлении и уходе
  // оно говорит центру событиями «nd menu in|out» (NdCross.menuEvent).
  property var cameFrom: ({ from: "" })
  readonly property bool placed: cameFrom.from === "centre"
  readonly property real full: Math.max(0.3, Math.min(1, backdrop))
  property real rise: 0
  property bool moving: false            // первый кадр показан
  // Menu.qml держит окно, пока меню гаснет. Верно и у открытого: иначе между «закрыто» и «держать» окно успевало пропасть
  readonly property bool holding: rise > 0.004 || warm
  // Создать окно — это ~60 мс, пока вся оболочка стоит: «>» в центре подвисал. Поэтому, пока открыт центр, окно меню уже
  // есть — пустое, прозрачное и без ввода (Menu.qml: mask, keyboardFocus), а уходит оно вместе с центром.
  property bool warm: false
  Timer { id: heat; interval: 450; onTriggered: root.warm = true }     // после анимации самого центра
  Connections {
    target: Hyprland
    function onRawEvent(e) {
      if (e.data !== "omarchy-nodes-cross") return
      if (e.name === "openlayer") heat.restart()
      else if (e.name === "closelayer") { heat.stop(); root.warm = false }
    }
  }
  property bool guest: false             // открыто из центра (запомнено при открытии)
  function tell(what) { if (guest) Hyprland.dispatch("hl.dsp.event('nd menu " + what + "')") }
  property bool tied: false              // живость привязана (SkinBase создаётся с live = true)
  function wired() { tied = true; turn() }
  onLiveChanged: if (tied) turn()
  function turn() {
    lift.stop(); fade.stop(); moving = false; hold()
    if (live) { guest = placed; rise = guest ? 1 : 0; if (!guest) veil(true) }
    else { tell("out"); fade.start() }
  }
  Connections {
    target: root.Window.window
    enabled: root.tied && root.live && !root.moving
    function onFrameSwapped() { root.moving = true; root.tell("in"); lift.start() }
  }
  NumberAnimation { id: lift; target: root; property: "rise"; to: 1; duration: 160; easing.type: Easing.OutCubic }
  SequentialAnimation {
    id: fade
    NumberAnimation { target: root; property: "rise"; to: 0; duration: 110; easing.type: Easing.OutQuad }
    ScriptAction { script: { root.veil(false); root.out = 0 } }
  }

  // ── прокрутка: окно в восемь строк вокруг выбранной ──
  property int lead: 0
  function reveal() { if (live) lead = Math.max(0, Math.min(Math.max(0, count - most), selectedIndex < lead ? selectedIndex : selectedIndex >= lead + most ? selectedIndex - most + 1 : lead)) }
  onSelectedIndexChanged: reveal()
  onCountChanged: { reveal(); hold() }
  onQueryChanged: { hold(); caret.on = true; blink.restart() }

  // закрываясь, меню сбрасывает поиск: на гаснущем экране остаётся то, что было
  property string said: ""
  property int many: 0
  function hold() { if (live) { said = query; many = count } }

  property int out: 0
  onWoke: out = 0
  Timer { interval: root.out > 0 ? 33 : root.guest ? 16 : 90; repeat: true; running: root.live && root.moving && root.out < root.most; onTriggered: root.out++ }
  property real phase: 0
  Timer { interval: 33; repeat: true; running: root.live; onTriggered: root.phase = (root.phase + 0.0399) % 6.28318 }
  function sway(s) { return s < 0 ? 0 : Math.sin(phase - s * 0.78) * 5 }
  function rowY(s) { return 134 + pitch * s }
  readonly property color wire: pal.mix(pal.dim, pal.ink, 0.62)

  // цвет подобран так, чтобы ровный фон стола стал ровно pal.dim, — как в центре
  Rectangle {
    anchors.fill: parent
    visible: !root.guest
    readonly property real a: Math.max(0.05, root.full)
    function ch(d, b) { return Math.max(0, Math.min(1, (d - b * (1 - a)) / a)) }
    color: Qt.rgba(ch(pal.dim.r, pal.bg.r), ch(pal.dim.g, pal.bg.g), ch(pal.dim.b, pal.bg.b), a)
    opacity: root.rise
  }
  Canvas {
    anchors.fill: parent
    visible: !root.guest
    opacity: root.rise
    readonly property color ink: pal.faint
    onInkChanged: requestPaint()
    onPaint: {
      var g = getContext("2d"), s = Math.round(96 * root.k); g.reset(); g.fillStyle = pal.alpha(ink, 0.55)
      for (var x = Math.round(width / 2) % s; x < width; x += s) for (var y = Math.round(height / 2) % s; y < height; y += s) { g.fillRect(x - 3, y, 7, 1); g.fillRect(x, y - 3, 1, 7) }
    }
  }
  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: function(m) { if (m.button === Qt.RightButton) root.backRequested(); else root.dismissRequested() }
    onWheel: function(w) { root.wheelStep(w) }
  }

  Item {
    id: tree
    // место поля — как у лаунчера в центре (NdCross: середина экрана, дальше по полпикселя)
    x: Math.round(root.width / 2) - root.u(218); y: Math.round(root.height / 2) - root.u(286)
    opacity: root.live ? 1 : root.rise
    NdBox {
      pal: root.palette_
      y: root.live ? root.u(44) * (1 - root.rise) : 0; width: root.u(436); height: root.u(82)
      opacity: Math.min(1, root.rise * 1.3)
      arm: root.u(14); thick: 1; border.color: pal.mix(pal.box, pal.ink, 0.55)
      MouseArea { anchors.fill: parent }
      NdT {
        id: ask
        cross: own; px: 24; cy: 41; size: 27; w: 286; elide: Text.ElideLeft; font.weight: Font.Light
        readonly property bool home: ["", "Go", "Omarchy"].indexOf(root.title) !== -1
        text: root.said !== "" ? root.said : home ? pal.tr("Search", "Найти") : root.title
        color: root.said === "" ? pal.faint : pal.ink
      }
      Rectangle {
        id: caret
        property bool on: true
        x: Math.round(root.said === "" ? root.u(24) : ask.x + ask.width + root.u(/\s$/.test(root.said) ? 9 : 2)); y: root.u(26); width: 2; height: root.u(31)
        color: pal.ink; opacity: on ? 1 : 0
        Timer { id: blink; interval: 530; repeat: true; running: root.live; onTriggered: caret.on = !caret.on }
      }
      NdT { cross: own; edge: 419; cy: 41; size: 12.5; color: pal.sub; text: root.many === 0 ? pal.tr("nothing", "ничего") : pal.count(root.many, ["item", "items"], ["строка", "строки", "строк"]) }
    }

    readonly property int shown: Math.min(root.out, root.many - root.lead, root.most)
    Rectangle { x: root.u(-24); y: root.u(41) - 1; width: root.u(24); height: 2; color: root.wire; opacity: root.rise }
    Rectangle {
      x: root.u(-24); y: root.u(41) - 1; width: 2; color: root.wire
      height: tree.shown > 0 ? Math.max(0, root.u(root.rowY(tree.shown - 1) - 41 + root.sway(tree.shown - 1)) + 2) : 0
    }
    Repeater {
      model: root.most
      Item {
        id: row
        required property int index
        readonly property int at: root.lead + index
        readonly property var now: { root.revision; root.count; return root.live && index < root.out ? root.rowAt(at) : null }
        readonly property bool stay: root.live ? now !== null : index < root.out && was !== null   // гаснет меню — строки гаснут с ним, а не уезжают
        property var was: null
        // строка модели живая: после перестройки списка она пропадёт, поэтому запоминаем копию
        onNowChanged: if (now) was = { label: String(now.label || ""), detail: String(now.detail || ""), icon: String(now.icon || ""), iconFont: String(now.iconFont || ""), appIcon: String(now.appIcon || ""), kind: String(now.kind || "") }
        readonly property var d: was || ({ label: "", detail: "", icon: "", iconFont: "", appIcon: "", kind: "" })
        readonly property bool here: now !== null && root.cursorActive && at === root.selectedIndex
        property bool on: false
        onHereChanged: if (root.live) on = here
        property real r: stay ? 1 : 0
        Behavior on r { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        property real pick: on ? 1 : 0
        Behavior on pick { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }
        visible: r > 0.004 && was !== null
        opacity: r
        width: root.u(436); height: root.u(52)
        transformOrigin: Item.Left; scale: 0.92 + 0.08 * r
        x: root.u(19 * pick - 26 * (1 - r)); y: root.u(root.rowY(index) - 26 + root.sway(index))
        Rectangle { x: -width; anchors.verticalCenter: parent.verticalCenter; width: root.u(24 + 19 * row.pick); height: 2; color: root.wire; opacity: row.r > 0.98 ? 1 : 0 }
        NdBox { anchors.fill: parent; pal: root.palette_; arm: root.u(12); thick: 2 }
        Rectangle { anchors.fill: parent; color: pal.ink; opacity: row.pick }
        Rectangle { anchors { fill: parent; margins: -root.u(4) } color: "transparent"; border { width: 2; color: pal.ink } opacity: row.pick }
        Image {
          id: art
          x: root.u(14); anchors.verticalCenter: parent.verticalCenter; width: root.u(28); height: width
          source: row.d.appIcon !== "" && root.iconResolver ? root.iconResolver(row.d.appIcon) : ""
          sourceSize: Qt.size(64, 64); asynchronous: true; mipmap: true
        }
        Rectangle {
          visible: art.status !== Image.Ready
          x: root.u(14); anchors.verticalCenter: parent.verticalCenter; width: root.u(28); height: width
          color: pal.box; border { width: 1; color: pal.faint }
          Text { anchors.centerIn: parent; text: row.d.icon; color: pal.ink; font { family: row.d.iconFont || root.fontFamily; pixelSize: own.fs(14) } }
          Rectangle { visible: row.d.icon === ""; anchors.centerIn: parent; width: Math.round(root.u(9)); height: width; color: pal.ink }
        }
        NdT { cross: own; px: 57; cy: row.d.detail !== "" ? 18 : 26; size: 15.5; w: row.on ? 310 : 350; font.weight: Font.Medium; color: row.pick > 0.5 ? pal.inv : pal.ink; text: root.cmd ? row.d.label.replace(/^>\s*/, "") : row.d.label }
        NdT { cross: own; px: 57; cy: 36; size: 12; w: row.on ? 310 : 350; color: pal.sub; text: row.d.detail }
        NdT { visible: row.on; cross: own; edge: 420; cy: 26; size: 11.5; gap: 0.6; color: pal.sub; text: "ENTER" }
        NdT { visible: !row.on && root.isBranch(row.d.kind); cross: own; edge: 420; cy: 26; size: 14; color: pal.faint; text: "›" }
        MouseArea {
          anchors.fill: parent
          enabled: row.now !== null
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onEntered: root.hoverSelect(row.at, mapToItem(root, mouseX, mouseY))
          onPositionChanged: root.hoverSelect(row.at, mapToItem(root, mouseX, mouseY))
          onClicked: root.activated(row.at)
          onWheel: function(w) { root.wheelStep(w) }
        }
      }
    }
  }
}

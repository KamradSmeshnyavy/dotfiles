import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Shapes
import "ShapeGeom.js" as Geom

// Экран входа райса Caelestia (SDDM, Qt 6) — карточка его экрана блокировки (rices/caelestia, modules/lock; GPL-3.0):
// квадрат с замком раскрывается в карточку, обои за ней размываются; часы, портрет, поле пароля с фигурами вместо
// точек. По бокам вместо погоды и уведомлений — то, что нужно при входе: сеанс, календарь, питание. Самой Quickshell у
// greeter'а нет, поэтому код свой; размеры, кривые и фигуры — оболочки. Цвета, язык и обои пишет prepare при установке.
// Enter — войти, Esc — стереть, Tab — имя / пароль, Alt+↑ ↓ — сеанс, F10 / F11 / F12 — выключить / перезагрузить / сон.
Rectangle {
  id: root
  width: 1440; height: 900

  function c(k, d) { return config[k] || d }
  function a(k, v) { return Qt.rgba(k.r, k.g, k.b, v) }
  readonly property color surface: c("surface", "#0a0f0f")
  readonly property color box: c("surfaceContainer", "#131b1a")
  readonly property color high: c("surfaceContainerHigh", "#192120")
  readonly property color highest: c("surfaceContainerHighest", "#1d2827")
  readonly property color ink: c("onSurface", "#dce8e6")
  readonly property color dim: c("onSurfaceVariant", "#a2adac")
  readonly property color line: c("outlineVariant", "#3f4a49")
  readonly property color primary: c("primary", "#9bd0cc")
  // не «onPrimary»: имена на «on» QML принимает за обработчики сигналов
  readonly property color inkPrimary: c("onPrimary", "#0d4845")
  readonly property color secondary: c("secondary", "#b0ccc9")
  readonly property color chip: c("secondaryContainer", "#27403e")
  readonly property color inkChip: c("onSecondaryContainer", "#a9c5c2")
  readonly property color tertiary: c("tertiary", "#d5efff")
  readonly property color alert: c("error", "#fa746f")
  readonly property bool light: String(config.light) === "true"
  color: surface

  // ── язык ──
  readonly property bool ru: String(config.lang) === "ru"
  readonly property var locale: ru ? Qt.locale("ru_RU") : Qt.locale("en_US")
  readonly property var words: ({
    "Enter your password": "Введите пароль", "Loading...": "Загрузка…", "User name": "Имя пользователя",
    "Incorrect password%1. Please try again.": "Неверный пароль%1. Попробуйте ещё раз.",
    "Caps lock is ON.": "Включён Caps Lock.", "Keyboard layout: ": "Раскладка: ",
    "Session": "Сеанс", "Power": "Питание", "Sleep": "Сон", "Restart": "Рестарт", "Shut down": "Выкл."
  })
  function tr(s) { return ru && words[s] || s }

  // ── шрифты: у Google Sans Flex нет кириллицы, русские буквы — из Google Sans Cyrillic ──
  FontLoader { id: sans; source: "GoogleSansFlex.ttf" }
  FontLoader { id: cyr; source: "GoogleSansCyrillic.ttf" }
  FontLoader { source: config.icons ? Qt.resolvedUrl(config.icons) : "" }
  function rich(s) {
    return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/\n/g, "<br>")
      .replace(/[\u0400-\u04ff]+/g, "<span style=\"font-family:'" + cyr.name + "'\">$&</span>")
  }

  // Масштаб оболочки (0,85) на экране 1440×900; на других — пропорционально
  readonly property real s: Math.max(0.4, Math.min(width / 1440, height / 900))
  function px(n) { return Math.round(n * s) }

  component T: Text {
    property string say
    property int weight: Font.Normal
    property real size: 14
    property var axes: ({})
    readonly property bool mixed: /[\u0400-\u04ff]/.test(say)
    text: mixed ? root.rich(say) : say
    textFormat: mixed ? Text.RichText : Text.PlainText
    color: root.ink
    font.family: sans.name
    font.pixelSize: Math.max(1, root.px(size))
    font.weight: weight
    font.variableAxes: Object.assign({ "wght": weight, "ROND": 25 }, axes)
  }
  component I: Text {
    property real size: 20
    property real fill: 0
    property int weight: Font.Normal
    color: root.ink
    font.family: "Material Symbols Rounded"
    font.pixelSize: Math.max(1, root.px(size))
    font.weight: weight
    font.variableAxes: ({ "FILL": fill, "GRAD": root.light ? 0 : -25, "wght": weight, "opsz": Math.max(20, Math.min(48, size)) })
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
  }

  // ── движение ──
  component Spatial: NumberAnimation { duration: 500; easing { type: Easing.BezierSpline; bezierCurve: [0.38, 1.21, 0.22, 1, 1, 1] } }
  component Fast: NumberAnimation { duration: 350; easing { type: Easing.BezierSpline; bezierCurve: [0.42, 1.67, 0.21, 0.9, 1, 1] } }
  component Fade: NumberAnimation { duration: 200; easing { type: Easing.BezierSpline; bezierCurve: [0.34, 0.8, 0.34, 1, 1, 1] } }
  component Standard: NumberAnimation { duration: 600; easing { type: Easing.BezierSpline; bezierCurve: [0.2, 0, 0, 1, 1, 1] } }
  component Tint: ColorAnimation { duration: 200 }

  // Фигура Material 3: радиусы — ShapeGeom.js оболочки, переход — интерполяцией радиусов
  component MShape: Item {
    id: ms
    property string shape: "circle"
    property color color: root.primary
    property var from: []
    property var to: []
    property real t: 1
    function mix() { return from.length ? to.map(function(r, i) { return ms.from[i] + (r - ms.from[i]) * ms.t }) : to }
    onShapeChanged: {
      if (!to.length) return
      from = mix(); to = Geom.radii(shape, 96); morph.restart()
    }
    Component.onCompleted: to = Geom.radii(shape, 96)
    Spatial { id: morph; target: ms; property: "t"; from: 0; to: 1 }
    Behavior on color { Tint {} }
    Shape {
      anchors.fill: parent
      preferredRendererType: Shape.CurveRenderer
      ShapePath {
        strokeWidth: -1
        fillColor: ms.color
        PathPolyline {
          path: {
            var rs = ms.mix(), w = ms.width / 2, h = ms.height / 2, pts = []
            for (var i = 0; i < rs.length; i++) {
              var th = i / rs.length * 2 * Math.PI
              pts.push(Qt.point(w + rs[i] * w * Math.cos(th), h + rs[i] * h * Math.sin(th)))
            }
            if (pts.length) pts.push(pts[0])
            return pts
          }
        }
      }
    }
  }

  // ── вход ──
  property bool checking: false
  property int attempts: 0
  property string failure: ""
  function login() {
    if (checking || userField.text === "" || pass.text === "") return
    failure = ""; checking = true
    sddm.login(userField.text, pass.text, sessionIndex)
    pass.text = ""
  }
  function rejected() {
    checking = false; attempts++
    failure = tr("Incorrect password%1. Please try again.").replace("%1", attempts > 1 ? " (" + attempts + ")" : "")
    pass.forceActiveFocus(); shake.restart()
  }
  Connections {
    target: sddm
    function onLoginFailed() { root.rejected() }
    function onLoginSucceeded() { closing.start() }
  }

  property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
  function turn(d) { if (sessions.count) sessionIndex = (sessionIndex + d + sessions.count) % sessions.count }

  readonly property var kb: typeof keyboard === "undefined" ? null : keyboard
  readonly property string layout: kb && kb.layouts && kb.layouts.length > 1 && kb.currentLayout > 0
    ? String(kb.layouts[kb.currentLayout].shortName).toUpperCase() : ""
  readonly property string hint: [kb && kb.capsLock ? tr("Caps lock is ON.") : "", layout ? tr("Keyboard layout: ") + layout : ""]
    .filter(function(x) { return x }).join("\n")

  property date now: new Date()
  Timer { interval: 1000; repeat: true; running: true; onTriggered: { var d = new Date(); if (d.getMinutes() !== root.now.getMinutes()) root.now = d } }

  // ── фон: обои и их размытая копия ──
  Image {
    anchors.fill: parent
    source: config.background ? Qt.resolvedUrl(config.background) : ""
    fillMode: Image.PreserveAspectCrop
    sourceSize { width: root.width * Screen.devicePixelRatio; height: root.height * Screen.devicePixelRatio }
  }
  Image {
    id: blurred
    anchors.fill: parent
    source: config.blurred ? Qt.resolvedUrl(config.blurred) : ""
    fillMode: Image.PreserveAspectCrop
    opacity: 0
  }
  MouseArea { anchors.fill: parent; onClicked: pass.forceActiveFocus() }

  // ── карточка ──
  readonly property int cardH: px(630)
  readonly property int cardW: px(1120)
  readonly property int shutSize: px(164)
  property real open: 0       // 0 — квадрат с замком, 1 — карточка

  Item {
    id: card
    property real dx: 0
    anchors { centerIn: parent; horizontalCenterOffset: dx }
    width: root.shutSize + (root.cardW - root.shutSize) * root.open
    height: root.shutSize + (root.cardH - root.shutSize) * root.open
    rotation: 180; scale: 0

    RectangularShadow {
      anchors.fill: plate
      radius: plate.radius; blur: root.px(24); offset.y: root.px(3)
      color: Qt.rgba(0, 0, 0, 0.55)
    }
    Rectangle {
      id: plate
      anchors.fill: parent
      color: root.surface
      radius: root.px(35)
    }
    I { id: lockIcon; anchors.centerIn: parent; text: "lock"; size: 132; weight: Font.Bold; rotation: 180 }

    RowLayout {
      id: content
      anchors.centerIn: parent
      width: root.cardW - root.px(28); height: root.cardH - root.px(28)
      spacing: root.px(28)
      opacity: 0; scale: 0

      // ── слева: машина и сеанс ──
      ColumnLayout {
        Layout.preferredWidth: 1; Layout.fillWidth: true; Layout.fillHeight: true
        spacing: root.px(10)

        Rectangle {
          Layout.fillWidth: true
          implicitHeight: fetch.implicitHeight + root.px(40)
          radius: root.px(10); topLeftRadius: root.px(24)
          color: root.box
          ColumnLayout {
            id: fetch
            anchors { fill: parent; margins: root.px(20) }
            spacing: root.px(9)
            RowLayout {
              spacing: root.px(10)
              Rectangle {
                implicitWidth: root.px(32); implicitHeight: root.px(32); radius: root.px(10); color: root.primary
                I { anchors.centerIn: parent; text: "chevron_right"; size: 20; color: root.inkPrimary; weight: Font.Bold }
              }
              T { Layout.fillWidth: true; say: sddm.hostName || "localhost"; size: 17; weight: Font.DemiBold; elide: Text.ElideRight }
            }
            Repeater {
              model: [["deployed_code", root.c("os", "Linux")], ["person", userField.text]]
              RowLayout {
                id: info
                required property var modelData
                visible: !!modelData[1]
                spacing: root.px(10)
                I { text: info.modelData[0]; size: 18; color: root.dim; Layout.preferredWidth: root.px(32) }
                T { Layout.fillWidth: true; say: info.modelData[1]; size: 14; color: root.dim; elide: Text.ElideRight }
              }
            }
            Row {
              Layout.topMargin: root.px(6)
              spacing: (fetch.width - root.px(22) * 8) / 7
              Repeater {
                model: 8
                Rectangle {
                  required property int index
                  width: root.px(22); height: width; radius: root.px(8)
                  color: root.c("term" + index, "transparent")
                }
              }
            }
          }
        }

        Rectangle {
          Layout.fillWidth: true; Layout.fillHeight: true
          radius: root.px(10); bottomLeftRadius: root.px(24)
          color: root.box
          T { id: sesTitle; x: root.px(20); y: root.px(16); say: root.tr("Session"); size: 14; weight: Font.DemiBold; color: root.dim }
          Column {
            id: keysCol
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: root.px(20) }
            spacing: root.px(8)
            Repeater {
              model: [["Tab", "User name"], ["Alt ↑↓", "Session"], ["F10", "Shut down"], ["F11", "Restart"], ["F12", "Sleep"]]
              Row {
                id: hk
                required property var modelData
                spacing: root.px(10)
                Rectangle {
                  width: root.px(58); height: root.px(22); radius: root.px(7); color: root.high
                  T { anchors.centerIn: parent; say: hk.modelData[0]; size: 11.5; weight: Font.Medium; color: root.dim }
                }
                T { anchors.verticalCenter: parent.verticalCenter; say: root.tr(hk.modelData[1]); size: 13; color: root.dim }
              }
            }
          }
          ListView {
            id: sessions
            anchors { fill: parent; margins: root.px(12); topMargin: sesTitle.y + sesTitle.height + root.px(8); bottomMargin: keysCol.height + root.px(32) }
            clip: true; spacing: root.px(4)
            boundsBehavior: Flickable.StopAtBounds
            model: sessionModel
            currentIndex: root.sessionIndex
            highlightFollowsCurrentItem: false
            onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
            delegate: Rectangle {
              id: ses
              required property int index
              required property string name
              readonly property bool on: index === root.sessionIndex
              width: ListView.view.width; height: root.px(40)
              radius: on ? height / 2 : root.px(12)
              color: on ? root.chip : hov.hovered ? root.high : "transparent"
              Behavior on radius { Spatial {} }
              Behavior on color { Tint {} }
              HoverHandler { id: hov; cursorShape: Qt.PointingHandCursor }
              TapHandler { onTapped: { root.sessionIndex = ses.index; pass.forceActiveFocus() } }
              I {
                id: tick
                x: root.px(12); height: parent.height
                text: ses.on ? "radio_button_checked" : "radio_button_unchecked"
                size: 18; color: ses.on ? root.inkChip : root.dim
              }
              T {
                anchors { left: tick.right; leftMargin: root.px(10); right: parent.right; rightMargin: root.px(12); verticalCenter: parent.verticalCenter }
                say: ses.name; size: 14; elide: Text.ElideRight
                weight: ses.on ? Font.Medium : Font.Normal
                color: ses.on ? root.inkChip : root.ink
              }
            }
          }
        }
      }

      // ── середина: часы, портрет, пароль ──
      ColumnLayout {
        id: centre
        Layout.preferredWidth: root.px(320); Layout.fillWidth: false; Layout.fillHeight: true
        spacing: root.px(14)

        Item {
          id: clock
          Layout.alignment: Qt.AlignHCenter
          Layout.topMargin: root.px(14)
          component Digits: T {
            size: 190; weight: Font.Medium; axes: ({ "wdth": 30 })
            y: -(met.tightBoundingRect.y - met.boundingRect.y)
            property alias met: met
            TextMetrics { id: met; text: hrs.say; font: hrs.font }
          }
          implicitWidth: hrs.implicitWidth + mins.implicitWidth + root.px(8)
          implicitHeight: hrs.met.tightBoundingRect.height
          Digits { id: hrs; say: Qt.formatTime(root.now, "HH"); color: root.primary }
          Digits { id: mins; anchors.right: parent.right; say: Qt.formatTime(root.now, "mm"); color: root.secondary }
        }
        T {
          Layout.alignment: Qt.AlignHCenter
          say: root.locale.toString(root.now, "dddd • d MMM").toUpperCase()
          size: 17; weight: Font.DemiBold
        }

        Item {
          id: face
          Layout.alignment: Qt.AlignHCenter
          Layout.topMargin: root.px(16); Layout.bottomMargin: root.px(8)
          implicitWidth: root.px(200); implicitHeight: root.px(162)
          MShape {
            id: clam
            anchors.centerIn: parent
            width: parent.width; height: width
            shape: root.failure ? "softBurst" : root.checking ? "cookie12" : "clamShell"
            color: root.failure ? root.alert : root.highest
            RotationAnimation on rotation { running: root.checking; loops: Animation.Infinite; from: 0; to: 360; duration: 6000; onStopped: clam.rotation = 0 }
          }
          Item {
            anchors.fill: clam
            visible: pic.status === Image.Ready
            layer.enabled: visible
            layer.effect: MultiEffect { maskEnabled: true; maskSource: stencil; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
            Image { id: pic; anchors.fill: parent; source: config.face ? Qt.resolvedUrl(config.face) : ""; fillMode: Image.PreserveAspectCrop; sourceSize { width: 512; height: 512 } }
          }
          Item {
            id: stencil
            anchors.fill: clam; visible: false; layer.enabled: true
            MShape { anchors.fill: parent; shape: clam.shape; rotation: clam.rotation; color: "white" }
          }
          I { anchors.centerIn: parent; visible: pic.status !== Image.Ready; text: "person"; size: 84; color: root.failure ? root.surface : root.dim }
        }

        // имя: щёлкнуть или Tab — можно войти другим пользователем
        TextInput {
          id: userField
          Layout.alignment: Qt.AlignHCenter
          Layout.minimumWidth: root.px(180)
          Layout.maximumWidth: centre.width
          text: userModel.lastUser
          color: root.ink; selectionColor: root.primary; selectedTextColor: root.inkPrimary
          font { family: sans.name; pixelSize: root.px(19); weight: Font.Medium; variableAxes: ({ "wght": 500, "ROND": 25 }) }
          horizontalAlignment: TextInput.AlignHCenter
          clip: true
          bottomPadding: root.px(5)
          onTextEdited: root.failure = ""
          onAccepted: pass.forceActiveFocus()
          KeyNavigation.tab: pass; KeyNavigation.backtab: pass
          T { anchors.horizontalCenter: parent.horizontalCenter; visible: !userField.text; say: root.tr("User name"); size: 19; color: root.dim }
          Rectangle {
            anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
            width: userField.activeFocus ? userField.width : 0; height: root.px(2); radius: 1
            color: root.primary
            Behavior on width { Spatial {} }
          }
          HoverHandler { cursorShape: Qt.IBeamCursor }
        }

        Rectangle {
          id: pill
          Layout.alignment: Qt.AlignHCenter
          implicitHeight: root.px(46)
          implicitWidth: pass.text ? centre.width * 0.88 : Math.min(centre.width * 0.88, holder.implicitWidth + root.px(46) * 2 + root.px(20))
          radius: height / 2
          color: root.box
          border { width: root.failure ? Math.max(1, root.px(1.5)) : 0; color: root.alert }
          Behavior on implicitWidth { Spatial {} }

          TextInput {
            id: pass
            anchors.fill: parent
            opacity: 0
            echoMode: TextInput.NoEcho
            enabled: !root.checking
            onTextChanged: { dots.sync(text.length); if (text) root.failure = "" }
            onAccepted: root.login()
            KeyNavigation.tab: userField; KeyNavigation.backtab: userField
          }

          Item {
            width: height; height: parent.height
            I { anchors.centerIn: parent; visible: !root.checking; text: "lock"; size: 21; color: root.dim }
            Shape {
              anchors.centerIn: parent
              width: root.px(24); height: width; visible: root.checking
              preferredRendererType: Shape.CurveRenderer
              ShapePath {
                fillColor: "transparent"; strokeColor: root.secondary; strokeWidth: root.px(3); capStyle: ShapePath.RoundCap
                PathAngleArc { centerX: root.px(12); centerY: root.px(12); radiusX: root.px(10); radiusY: root.px(10); startAngle: 0; sweepAngle: 270 }
              }
              RotationAnimation on rotation { running: root.checking; loops: Animation.Infinite; from: 0; to: 360; duration: 1000 }
            }
          }
          T {
            id: holder
            anchors.centerIn: parent
            say: root.tr(root.checking ? "Loading..." : "Enter your password")
            size: 15; axes: ({ "wdth": 110 })
            color: root.checking ? root.secondary : root.dim
            opacity: pass.text ? 0 : 1
            Behavior on opacity { Fade {} }
          }

          ListView {
            id: dots
            readonly property var queue: {
              var q = ["slanted", "arch", "fan", "arrow", "triangle", "diamond", "clamShell", "pentagon", "gem", "sunny", "verySunny", "cookie4", "ghostish", "softBurst"]
              for (var i = q.length - 1; i > 0; i--) { var j = Math.floor(Math.random() * (i + 1)), x = q[i]; q[i] = q[j]; q[j] = x }
              return q
            }
            readonly property int unit: root.px(16)
            readonly property real room: pill.width - pill.height * 2
            function sync(n) {
              while (marks.count > n) marks.remove(marks.count - 1)
              while (marks.count < n) marks.append({ "fig": queue[marks.count % queue.length] })
            }
            height: unit
            width: Math.min(room, contentWidth)
            anchors.verticalCenter: parent.verticalCenter
            x: pill.height + (room - width) / 2
            orientation: ListView.Horizontal
            spacing: root.px(4)
            interactive: false; clip: contentWidth > room
            onContentWidthChanged: if (contentWidth > width) contentX = contentWidth - width
            model: ListModel { id: marks }
            delegate: Item {
              id: dot
              required property string fig
              width: dots.unit * 1.45; height: dots.unit
              ListView.onRemove: { born.stop(); gone.start() }
              MShape { id: mark; anchors.centerIn: parent; width: dots.unit * 1.4; height: width; shape: dot.fig; color: root.ink }
              SequentialAnimation {
                id: born
                running: true
                ParallelAnimation {
                  Fade { target: dot; property: "opacity"; from: 0; to: 1 }
                  Fast { target: dot; property: "scale"; from: 0; to: 1 }
                }
                PauseAnimation { duration: 180 }
                PropertyAction { target: mark; property: "shape"; value: "circle" }
                ParallelAnimation {
                  Fast { target: mark; property: "scale"; to: 2 / 3 }
                  Fade { target: dot; property: "width"; to: dots.unit }
                }
              }
              SequentialAnimation {
                id: gone
                PropertyAction { target: dot; property: "ListView.delayRemove"; value: true }
                ParallelAnimation {
                  Fade { target: dot; property: "opacity"; to: 0 }
                  Fade { target: dot; property: "scale"; to: 0.5 }
                }
                PropertyAction { target: dot; property: "ListView.delayRemove"; value: false }
              }
            }
          }

          Item {
            anchors.right: parent.right
            width: height; height: parent.height
            MShape {
              anchors.fill: parent; anchors.margins: root.px(4)
              shape: pass.text ? "arrow" : "circle"
              color: pass.text ? root.primary : root.highest
              rotation: 90
              scale: !pass.text ? 1 : go.pressed ? 0.6 : go.containsMouse ? 0.8 : 0.7
              Behavior on scale { Fast {} }
            }
            I { anchors.centerIn: parent; text: "arrow_forward"; size: 21; color: root.dim; opacity: pass.text ? 0 : 1; Behavior on opacity { Fade {} } }
            MouseArea { id: go; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.login() }
          }
        }

        Item {
          Layout.fillWidth: true; Layout.fillHeight: true
          T {
            id: bad
            width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap
            size: 13; color: root.alert
            opacity: root.failure ? 1 : 0; scale: root.failure ? 1 : 0.7
            Behavior on opacity { Fade {} }
            Behavior on scale { Spatial {} }
            Connections { target: root; function onFailureChanged() { if (root.failure) bad.say = root.failure } }
          }
          T {
            id: note
            readonly property bool on: root.hint !== "" && !root.failure
            width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap
            size: 13; color: root.dim
            opacity: on ? 1 : 0; scale: on ? 1 : 0.7
            Behavior on opacity { Fade {} }
            Behavior on scale { Spatial {} }
            Connections { target: root; function onHintChanged() { if (root.hint) note.say = root.hint } }
            Component.onCompleted: say = root.hint
          }
        }
      }

      // ── справа: календарь и питание ──
      ColumnLayout {
        Layout.preferredWidth: 1; Layout.fillWidth: true; Layout.fillHeight: true
        spacing: root.px(10)

        Rectangle {
          Layout.fillWidth: true; Layout.fillHeight: true
          radius: root.px(10); topRightRadius: root.px(24)
          color: root.box
          Column {
            id: cal
            readonly property int first: root.locale.firstDayOfWeek
            readonly property int lead: (new Date(root.now.getFullYear(), root.now.getMonth(), 1).getDay() - first + 7) % 7
            readonly property int days: new Date(root.now.getFullYear(), root.now.getMonth() + 1, 0).getDate()
            readonly property int rows: Math.ceil((lead + days) / 7)
            readonly property real cell: width / 7
            readonly property real rowH: Math.min(cell * 1.4, (parent.height - root.px(40) - title.height - root.px(8) * 2 - heads.height) / rows)
            anchors { fill: parent; margins: root.px(20) }
            spacing: root.px(8)
            T {
              id: title
              readonly property string m: root.locale.standaloneMonthName(root.now.getMonth())
              say: m.charAt(0).toUpperCase() + m.slice(1) + " " + root.now.getFullYear()
              size: 16; weight: Font.DemiBold; color: root.primary
            }
            Row {
              id: heads
              Repeater {
                model: 7
                T {
                  required property int index
                  readonly property int day: (cal.first + index) % 7
                  width: cal.cell; horizontalAlignment: Text.AlignHCenter
                  say: root.locale.standaloneDayName(day, Locale.ShortFormat).slice(0, root.ru ? 2 : 3).toLowerCase()
                  size: 12; color: day === 0 || day === 6 ? root.secondary : root.dim
                }
              }
            }
            Grid {
              columns: 7
              Repeater {
                model: cal.rows * 7
                Item {
                  id: d
                  required property int index
                  readonly property int n: index - cal.lead + 1
                  readonly property bool real: n >= 1 && n <= cal.days
                  readonly property bool today: n === root.now.getDate()
                  width: cal.cell; height: cal.rowH
                  Loader {
                    anchors.centerIn: parent; active: d.today
                    sourceComponent: MShape { width: Math.min(cal.cell, cal.rowH) * 1.08; height: width; shape: "cookie12"; color: root.primary }
                  }
                  T {
                    anchors.centerIn: parent
                    say: d.real ? String(d.n) : ""
                    size: 13; weight: d.today ? Font.Bold : Font.Normal
                    color: d.today ? root.inkPrimary : (d.index + cal.first) % 7 === 0 || (d.index + cal.first) % 7 === 6 ? root.secondary : root.ink
                  }
                }
              }
            }
          }
        }

        Rectangle {
          Layout.fillWidth: true
          implicitHeight: root.px(134)
          radius: root.px(10); bottomRightRadius: root.px(24)
          color: root.box
          Row {
            id: power
            anchors.centerIn: parent
            readonly property real step: (parent.width - root.px(24)) / 3
            Repeater {
              model: [["bedtime", "Sleep", "canSuspend", "suspend", "clamShell"], ["cached", "Restart", "canReboot", "reboot", "cookie12"],
                      ["power_settings_new", "Shut down", "canPowerOff", "powerOff", "softBurst"]]
              Item {
                id: pw
                required property var modelData
                required property int index
                readonly property bool able: !!sddm[modelData[2]]
                readonly property bool hot: able && hv.hovered
                width: power.step; height: root.px(94)
                opacity: able ? 1 : 0.35
                MShape {
                  anchors.horizontalCenter: parent.horizontalCenter
                  width: root.px(62); height: width
                  shape: pw.hot ? pw.modelData[4] : "circle"
                  color: pw.hot ? (pw.index === 2 ? root.alert : root.primary) : root.high
                  scale: tap.pressed ? 0.88 : 1
                  Behavior on scale { Fast {} }
                  I { anchors.centerIn: parent; text: pw.modelData[0]; size: 25; fill: pw.hot ? 1 : 0; color: pw.hot ? (pw.index === 2 ? root.surface : root.inkPrimary) : root.dim }
                }
                T { anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } say: root.tr(pw.modelData[1]); size: 13; color: pw.hot ? root.ink : root.dim }
                HoverHandler { id: hv; cursorShape: Qt.PointingHandCursor }
                TapHandler { id: tap; enabled: pw.able; onTapped: sddm[pw.modelData[3]]() }
              }
            }
          }
        }
      }
    }
  }

  // ── раскрытие и закрытие — LockPanel.qml оболочки ──
  ParallelAnimation {
    id: opening
    Standard { target: blurred; property: "opacity"; to: 1 }
    SequentialAnimation {
      ParallelAnimation {
        Fast { target: card; property: "scale"; to: 1 }
        NumberAnimation { target: card; property: "rotation"; to: 360; duration: 350; easing { type: Easing.BezierSpline; bezierCurve: [0.3, 0, 1, 1, 1, 1] } }
      }
      ParallelAnimation {
        NumberAnimation { target: lockIcon; property: "rotation"; to: 360; duration: 500; easing { type: Easing.BezierSpline; bezierCurve: [0, 0, 0, 1, 1, 1] } }
        Fade { target: lockIcon; property: "opacity"; to: 0 }
        Fade { target: content; property: "opacity"; to: 1 }
        Spatial { target: content; property: "scale"; to: 1 }
        Spatial { target: root; property: "open"; to: 1 }
      }
    }
  }
  ParallelAnimation {
    id: closing
    Spatial { target: root; property: "open"; to: 0 }
    Spatial { target: content; property: "scale"; to: 0 }
    Fade { target: content; property: "opacity"; to: 0 }
    Standard { target: lockIcon; property: "opacity"; to: 1 }
    Standard { target: blurred; property: "opacity"; to: 0 }
  }
  SequentialAnimation {
    id: shake
    NumberAnimation { target: card; property: "dx"; to: -root.px(12); duration: 50 }
    NumberAnimation { target: card; property: "dx"; to: root.px(9); duration: 70 }
    NumberAnimation { target: card; property: "dx"; to: -root.px(5); duration: 70 }
    NumberAnimation { target: card; property: "dx"; to: 0; duration: 70 }
  }

  Shortcut { sequence: "Escape"; onActivated: { pass.text = ""; root.failure = ""; pass.forceActiveFocus() } }
  Shortcut { sequence: "Alt+Up"; onActivated: root.turn(-1) }
  Shortcut { sequence: "Alt+Down"; onActivated: root.turn(1) }
  Shortcut { sequence: "F10"; onActivated: if (sddm.canPowerOff) sddm.powerOff() }
  Shortcut { sequence: "F11"; onActivated: if (sddm.canReboot) sddm.reboot() }
  Shortcut { sequence: "F12"; onActivated: if (sddm.canSuspend) sddm.suspend() }

  Component.onCompleted: { (userField.text ? pass : userField).forceActiveFocus(); opening.start() }
}

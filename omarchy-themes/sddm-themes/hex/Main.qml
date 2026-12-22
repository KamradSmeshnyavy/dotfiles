import QtQuick

// Экран входа райса HEX (SDDM, Qt 6; свой) — тот же терминал, что на экране блокировки (lock/designs/Hex.qml): дождь
// цифр, часы из пар цифр с «расшифровкой», приглашение getty «<машина> login:» и «Password:», сеанс и питание. Цвета и
// шрифт профиля — theme.conf, его пишет prepare при установке. hxrain.frag.qsb и hex-atlas.png — копии из background.
// Tab или ↑ ↓ — имя / пароль, Enter — войти, Esc — стереть, Alt+← → — сеанс, F10 — выключить, F11 — перезагрузить,
// F12 — сон. Неверный пароль — DENIED, «Login incorrect» и счётчик попыток.
Rectangle {
  id: root
  width: 1440; height: 900
  function c(k, d) { return config[k] || d }
  readonly property color bg: c("bg", "#000000")
  readonly property color panel: c("panel", "#0a0c0f")
  readonly property color line: c("line", "#1d2229")
  readonly property color dim: c("dim", "#6e757e")
  readonly property color ink: c("fg", "#e6e1cf")
  readonly property color bright: c("bright", "#ffffff")
  readonly property color accent: c("accent", "#36a3d9")
  readonly property color alert: c("alert", "#f07178")
  readonly property color warn: c("warn", "#e6b673")
  readonly property color okay: c("ok", "#b8cc52")
  function alpha(k, a) { return Qt.rgba(k.r, k.g, k.b, a) }
  color: bg

  FontLoader { id: fnt; source: config.font ? Qt.resolvedUrl(config.font) : "" }
  FontLoader { source: config.fontBold ? Qt.resolvedUrl(config.fontBold) : "" }
  readonly property string family: fnt.status === FontLoader.Ready ? fnt.name : "monospace"
  readonly property real s: Math.max(0.8, Math.min(width / 1440, height / 900))
  readonly property int fs: Math.round((Number(config.fontSize) || 14) * s)
  readonly property int rh: fs + Math.round(6 * s)
  TextMetrics { id: ch; font.family: root.family; font.pixelSize: root.fs; text: "0000000000" }
  readonly property real cw: ch.advanceWidth / 10
  component T: Text {
    color: root.ink; font.family: root.family; font.pixelSize: root.fs
    textFormat: Text.PlainText
    height: root.rh; verticalAlignment: Text.AlignVCenter
  }

  // ── дождь: стоит, если минуту никто не трогал клавиш и мыши ──
  property bool awake: true
  function wake() { awake = true; sleepy.restart() }
  Timer { id: sleepy; interval: 60000; running: true; onTriggered: root.awake = false }
  property real t: 40
  Timer { interval: 83; repeat: true; running: root.awake; onTriggered: root.t = (root.t + 0.083) % 3600 }
  Image { id: digitsImg; visible: false; source: "hex-atlas.png"; smooth: false }
  ShaderEffect {
    anchors.fill: parent
    visible: digitsImg.status === Image.Ready
    property size size: Qt.size(width / root.s, height / root.s)
    property size cell: Qt.size(16, 20)
    property real t: root.t
    property real shine: Number(config.glow) || 0
    property color bg: root.bg
    property color ink: root.accent
    property color hot: root.bright
    property variant atlas: digitsImg
    fragmentShader: "hxrain.frag.qsb"
  }
  Rectangle { anchors.fill: parent; color: root.alpha(root.bg, 0.6) }
  MouseArea { anchors.fill: parent; hoverEnabled: true; onPositionChanged: root.wake(); onClicked: passField.forceActiveFocus() }

  // ── строка статуса ──
  property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
  Repeater { id: sessions; model: sessionModel; Item { required property string name } }
  readonly property int sessionCount: Math.max(1, sessions.count)
  readonly property string sessionName: { var it = sessions.count ? sessions.itemAt(sessionIndex) : null; return it ? it.name : "" }
  function turn(d) { sessionIndex = (sessionIndex + d + sessionCount) % sessionCount }
  readonly property string layout: {
    var k = typeof keyboard === "undefined" ? null : keyboard
    return k && k.layouts && k.layouts.length ? String(k.layouts[k.currentLayout].shortName) : ""
  }
  readonly property bool caps: typeof keyboard !== "undefined" && keyboard.capsLock
  Rectangle {
    width: parent.width; height: root.rh + 4
    color: root.panel
    Row {
      x: root.cw; y: 2; spacing: root.cw
      Rectangle { width: tag.width + root.cw * 2; height: root.rh; color: root.denied ? root.alert : root.accent; T { id: tag; anchors.centerIn: parent; text: "hex"; color: root.bg; font.bold: true } }
      T { text: "no session"; color: root.dim }
    }
    Row {
      anchors { right: parent.right; rightMargin: root.cw }
      y: 2
      T { visible: root.caps; text: "CAPS LOCK"; color: root.warn; font.bold: true }
      T { visible: root.caps && root.layout !== ""; text: " │ "; color: root.line }
      T { visible: root.layout !== ""; text: "kbd "; color: root.dim }
      T { visible: root.layout !== ""; text: root.layout; color: root.layout === "us" || root.layout === "en" ? root.ink : root.warn }
    }
  }

  // ── часы из пар цифр ──
  readonly property var glyphs: ({
    "0": ["01110", "10001", "10011", "10101", "11001", "10001", "01110"], "1": ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
    "2": ["01110", "10001", "00001", "00110", "01000", "10000", "11111"], "3": ["11110", "00001", "00001", "01110", "00001", "00001", "11110"],
    "4": ["00010", "00110", "01010", "10010", "11111", "00010", "00010"], "5": ["11111", "10000", "11110", "00001", "00001", "10001", "01110"],
    "6": ["00110", "01000", "10000", "11110", "10001", "10001", "01110"], "7": ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
    "8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"], "9": ["01110", "10001", "10001", "01111", "00001", "00010", "01100"],
    ":": ["0", "1", "0", "0", "0", "1", "0"],
    "D": ["11110", "10001", "10001", "10001", "10001", "10001", "11110"], "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
    "N": ["10001", "11001", "10101", "10101", "10011", "10001", "10001"], "I": ["111", "010", "010", "010", "010", "010", "111"]
  })
  property date now: new Date()
  Timer { interval: 1000; repeat: true; running: true; onTriggered: root.now = new Date() }
  readonly property string minute: Qt.formatTime(now, "HH:mm")
  onMinuteChanged: clearing.restart()
  readonly property string big: denied ? "DENIED" : minute
  property real clear: 1
  property int tick: 0
  NumberAnimation { id: clearing; target: root; property: "clear"; from: 0; to: 1; duration: 650 }
  Timer { interval: 40; repeat: true; running: root.clear < 1 || root.denied; onTriggered: root.tick++ }
  function pair() { return ("0" + Math.floor(Math.random() * 256).toString(16)).slice(-2) }

  // ── вход ──
  readonly property bool denied: denyFor.running
  property bool failed: false
  property bool checking: false
  property int attempts: 0
  Timer { id: denyFor; interval: 1100; onTriggered: clearing.restart() }
  function login() {
    if (checking || userField.text === "") return
    failed = false; checking = true
    sddm.login(userField.text, passField.text, sessionIndex)
  }
  Connections {
    target: sddm
    function onLoginFailed() {
      root.checking = false; root.failed = true; root.attempts++
      passField.text = ""; clearing.stop(); root.clear = 1; denyFor.restart(); shake.restart()
      passField.forceActiveFocus()
    }
  }

  Rectangle {
    id: gate
    property real dx: 0
    x: Math.round((parent.width - width) / 2 + dx * root.s)
    y: Math.round((parent.height - height) / 2)
    width: Math.round(root.cw * 76); height: body.height + root.rh * 3
    color: root.alpha(root.bg, 0.94)
    border { width: Math.max(1, Math.round(root.s)); color: root.denied || root.failed ? root.alert : root.accent }
    component Label: Rectangle {
      property alias text: lt.text
      property alias ink: lt.color
      y: -height / 2; width: lt.width + root.cw * 2; height: root.rh
      color: root.bg
      T { id: lt; anchors.centerIn: parent }
    }
    Label { x: root.cw * 2; text: root.denied ? "ACCESS DENIED" : "ACCESS TERMINAL"; ink: root.denied ? root.alert : root.bright }
    Label { anchors { right: parent.right; rightMargin: root.cw * 2 } text: "tty1"; ink: root.dim }

    Column {
      id: body
      x: root.cw * 3; y: root.rh * 1.5
      width: parent.width - root.cw * 6
      Column {
        anchors.horizontalCenter: parent.horizontalCenter
        Repeater {
          model: 7
          Item {
            id: row
            required property int index
            readonly property string bits: {
              var n = root.tick, src = root.big.split("").map(function(c) { return (root.glyphs[c] || root.glyphs["0"])[row.index] }).join("0")
              if (root.clear >= 1) return src
              var lead = Math.floor(root.clear * (src.length + 6)) - 6, out = ""
              for (var i = 0; i < src.length; i++) out += i <= lead ? src[i] : i < lead + 6 && Math.random() < 0.5 ? "1" : "0"
              return out
            }
            readonly property color tint: root.denied ? root.alert : root.accent
            width: bits.length * root.cw * 2; height: root.rh
            Item {
              x: root.denied && (root.tick * 7 + row.index * 13) % 5 < 2 ? ((root.tick * 31 + row.index * 17) % 9 - 4) * root.cw : 0
              Repeater {
                model: row.bits.length
                Rectangle {
                  required property int index
                  visible: row.bits[index] === "1"
                  x: index * root.cw * 2; width: root.cw * 2; height: root.rh
                  color: root.alpha(row.tint, 0.28)
                }
              }
              T {
                text: { var n = root.now, m = root.tick; return row.bits.split("").map(function(b) { return b === "1" ? root.pair() : "  " }).join("") }
                color: row.tint; font.bold: true
              }
            }
          }
        }
      }
      Item { width: 1; height: root.rh * 0.75 }
      T { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.locale("en_US").toString(root.now, "dddd, d MMMM yyyy").toLowerCase(); color: root.dim }
      Item { width: 1; height: root.rh }
      Row {
        T { text: "session  "; color: root.dim }
        T { text: "< " + root.sessionName + " >"; color: root.accent; MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.turn(1) } }
      }
      Item { width: 1; height: root.rh * 0.5 }

      component Field: Item {
        id: f
        property string label
        property alias text: input.text
        property alias echo: input.echoMode
        property alias input: input
        property bool shown: true
        signal accepted()
        width: body.width; height: root.rh
        function forceActiveFocus() { input.forceActiveFocus() }
        T { id: lab; text: f.label + " " }
        TextInput {
          id: input
          x: lab.implicitWidth; width: parent.width - x; height: root.rh
          verticalAlignment: TextInput.AlignVCenter
          visible: f.shown
          color: root.bright; font.family: root.family; font.pixelSize: root.fs
          selectionColor: root.accent; selectedTextColor: root.bg
          passwordCharacter: "*"; clip: true
          cursorDelegate: Rectangle {
            width: root.cw; height: root.fs + 2; color: root.accent
            visible: input.activeFocus
            SequentialAnimation on opacity {
              loops: Animation.Infinite; running: input.activeFocus && root.awake
              PauseAnimation { duration: 530 } PropertyAction { value: 0 }
              PauseAnimation { duration: 530 } PropertyAction { value: 1 }
            }
          }
          onTextEdited: { root.failed = false; root.wake() }
          onAccepted: f.accepted()
          Keys.onPressed: function(e) {
            root.wake()
            if ([Qt.Key_Tab, Qt.Key_Backtab, Qt.Key_Up, Qt.Key_Down].indexOf(e.key) !== -1) { (f === userField ? passField : userField).forceActiveFocus(); e.accepted = true }
          }
        }
      }
      Field { id: userField; label: (sddm.hostName || "localhost") + " login:"; text: userModel.lastUser; onAccepted: passField.forceActiveFocus() }
      Item {
        width: parent.width; height: root.rh
        Field { id: passField; label: "Password:"; echo: TextInput.Password; shown: !root.checking; onAccepted: root.login() }
        T { visible: root.checking; x: root.cw * 10; text: "verifying..."; color: root.warn }
      }
      Item { width: 1; height: root.rh * 0.5 }
      Row {
        T { visible: root.failed; text: "Login incorrect  "; color: root.alert; font.bold: true }
        T { visible: root.attempts > 0; text: "[" + root.attempts + " failed]"; color: root.failed ? root.alert : root.dim }
        T { visible: root.attempts === 0; text: "enter — log in, esc — clear, alt+left/right — session"; color: root.dim }
      }
    }
  }

  // питание — под окном, клавишами и мышью
  Row {
    anchors.horizontalCenter: parent.horizontalCenter
    y: gate.y + gate.height + root.rh
    spacing: root.cw * 4
    Repeater {
      model: [["f10", "power off", "canPowerOff", "powerOff"], ["f11", "reboot", "canReboot", "reboot"], ["f12", "suspend", "canSuspend", "suspend"]]
      Row {
        id: pw
        required property var modelData
        visible: !!sddm[modelData[2]]
        T { text: pw.modelData[0] + " "; color: hover.hovered ? root.accent : root.ink }
        T { text: pw.modelData[1]; color: hover.hovered ? root.accent : root.dim }
        HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: sddm[pw.modelData[3]]() }
      }
    }
  }

  SequentialAnimation {
    id: shake
    PropertyAction { target: gate; property: "dx"; value: -14 } PauseAnimation { duration: 45 }
    PropertyAction { target: gate; property: "dx"; value: 11 } PauseAnimation { duration: 45 }
    PropertyAction { target: gate; property: "dx"; value: -6 } PauseAnimation { duration: 60 }
    PropertyAction { target: gate; property: "dx"; value: 4 } PauseAnimation { duration: 60 }
    PropertyAction { target: gate; property: "dx"; value: 0 }
  }

  Shortcut { sequence: "Escape"; onActivated: { passField.text = ""; root.failed = false; passField.forceActiveFocus() } }
  Shortcut { sequence: "F10"; onActivated: if (sddm.canPowerOff) sddm.powerOff() }
  Shortcut { sequence: "F11"; onActivated: if (sddm.canReboot) sddm.reboot() }
  Shortcut { sequence: "F12"; onActivated: if (sddm.canSuspend) sddm.suspend() }
  Shortcut { sequence: "Alt+Left"; onActivated: root.turn(-1) }
  Shortcut { sequence: "Alt+Right"; onActivated: root.turn(1) }

  Component.onCompleted: { (userField.text ? passField : userField).forceActiveFocus(); clearing.restart() }
}

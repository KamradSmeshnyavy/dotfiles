import QtQuick

// Экран входа райса Wired (SDDM, Qt 6; своё — по мотивам erdajt/hyprdots, код и арт свои): на весь экран —
// ASCII-анимация комнаты своего персонажа-оператора (room.cells.png, тот же шейдер, что у обоев Wired, в цветах
// палитры из theme.conf — её пишет prepare при установке); сверху блочные часы и дата; внизу по центру окно
// «login :: wired [ node 00 ]» — пользователь, пароль, сеанс (←/→ на строке сеанса), подсказки. Tab — между полями,
// Enter — войти; Esc — стереть пароль; Ctrl+Q — закрыть greeter (окно sddm-test); F10 — выключить, F11 — перезагрузить, F12 — сон. Неверный пароль — «access denied» и тряска.
Rectangle {
  id: root
  width: 1920; height: 1080
  readonly property string font: "CaskaydiaCove Nerd Font"
  function c(i) { return config["c" + i] || "#e0def4" }
  readonly property color base: c(0)
  readonly property color love: c(1)
  readonly property color gold: c(3)
  readonly property color foam: c(4)
  readonly property color iris: c(5)
  readonly property color rose: c(6)
  readonly property color ink: c(7)
  readonly property color muted: c(8)
  readonly property color surface: c(9)
  readonly property color line: c(11)
  readonly property color subtle: c(14)
  readonly property real s: Math.max(0.7, Math.min(width / 1920, height / 1080) * 1.4)
  color: base

  // ── ASCII-комната ──
  property int frame: 0
  readonly property int frames: Number(config.frames) || 1
  Timer {
    interval: Math.max(40, Math.round((Number(config.frameSeconds) || 0.15) * 1000))
    repeat: true; running: root.frames > 1
    onTriggered: root.frame = (root.frame + 1) % root.frames
  }
  Image { id: cellsImg; visible: false; source: "room.cells.png"; smooth: false; mipmap: false }
  Image { id: atlasImg; visible: false; source: "glyphs.png"; smooth: false; mipmap: false }
  ShaderEffect {
    anchors.fill: parent
    opacity: 0.8
    visible: cellsImg.status === Image.Ready && atlasImg.status === Image.Ready
    property real frame: root.frame
    property size grid: Qt.size(Number(config.columns) || 240, Number(config.lines) || 67)
    readonly property real gridAspect: (grid.width * 8) / Math.max(1, grid.height * 16)
    readonly property real screenAspect: width / Math.max(1, height)
    property size view: screenAspect >= gridAspect ? Qt.size(1, gridAspect / screenAspect) : Qt.size(screenAspect / gridAspect, 1)
    property point offset: Qt.point((1 - view.width) / 2, (1 - view.height) / 2)
    property color c0: root.c(0); property color c1: root.c(1); property color c2: root.c(2); property color c3: root.c(3)
    property color c4: root.c(4); property color c5: root.c(5); property color c6: root.c(6); property color c7: root.c(7)
    property color c8: root.c(8); property color c9: root.c(9); property color c10: root.c(10); property color c11: root.c(11)
    property color c12: root.c(12); property color c13: root.c(13); property color c14: root.c(14); property color c15: root.c(15)
    property variant cells: cellsImg
    property variant atlas: atlasImg
    fragmentShader: "ascii.frag.qsb"
  }

  // ── блочные цифры 5×7 ──
  readonly property var digits: ({
    "0": ["01110", "10001", "10011", "10101", "11001", "10001", "01110"], "1": ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
    "2": ["01110", "10001", "00001", "00110", "01000", "10000", "11111"], "3": ["11110", "00001", "00001", "01110", "00001", "00001", "11110"],
    "4": ["00010", "00110", "01010", "10010", "11111", "00010", "00010"], "5": ["11111", "10000", "11110", "00001", "00001", "10001", "01110"],
    "6": ["00110", "01000", "10000", "11110", "10001", "10001", "01110"], "7": ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
    "8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"], "9": ["01110", "10001", "10001", "01111", "00001", "00010", "01100"],
    ":": ["00000", "00100", "00100", "00000", "00100", "00100", "00000"]
  })
  property date now: new Date()
  Timer { interval: 1000; repeat: true; running: true; triggeredOnStart: true; onTriggered: root.now = new Date() }
  Column {
    anchors.horizontalCenter: parent.horizontalCenter
    y: 60 * root.s
    spacing: 10 * root.s
    Row {
      anchors.horizontalCenter: parent.horizontalCenter
      spacing: 7 * root.s
      Repeater {
        model: Qt.formatTime(root.now, "HH:mm").split("")
        delegate: Grid {
          required property string modelData
          readonly property var g: root.digits[modelData] || root.digits["0"]
          columns: 5
          Repeater {
            model: 35
            delegate: Rectangle {
              required property int index
              width: 7 * root.s; height: 7 * root.s
              color: g[Math.floor(index / 5)].charAt(index % 5) === "1" ? root.rose : "transparent"
            }
          }
        }
      }
    }
    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: Qt.formatDate(root.now, "dddd, d MMMM yyyy").toLowerCase()
      color: root.subtle; font.family: root.font; font.pixelSize: 11 * root.s
    }
  }

  // ── окно входа ──
  property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
  property string failure: ""
  Repeater { id: sessions; model: sessionModel; Item { required property string name } }
  function sessionName() { var it = sessions.itemAt(sessionIndex); return it ? it.name : "" }
  function login() { failure = ""; sddm.login(userField.text, passField.text, sessionIndex) }
  Connections {
    target: sddm
    function onLoginFailed() { root.failure = "access denied :: try again"; passField.text = ""; shake.restart(); passField.forceActiveFocus() }
  }

  Rectangle {
    id: gate
    property real dx: 0
    width: 420 * root.s; height: 200 * root.s
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.horizontalCenterOffset: dx * root.s
    y: parent.height * 0.6
    color: Qt.rgba(root.base.r, root.base.g, root.base.b, 0.94)
    border.width: 1; border.color: root.failure ? root.love : root.iris
    radius: 6

    Text { x: 16 * root.s; y: 12 * root.s; text: "login :: wired"; color: root.subtle; font.family: root.font; font.pixelSize: 12 * root.s }
    Text {
      anchors.right: parent.right; anchors.rightMargin: 16 * root.s; y: 12 * root.s
      text: "[ node 00 ]"; color: root.love; font.family: root.font; font.pixelSize: 12 * root.s
    }

    component Field: Rectangle {
      id: f
      property alias text: input.text
      property alias echo: input.echoMode
      property string label
      function forceActiveFocus() { input.forceActiveFocus() }
      signal accepted()
      width: gate.width - 32 * root.s; height: 28 * root.s
      color: root.surface; border.width: 1; border.color: input.activeFocus ? root.iris : root.line
      Text {
        x: 8 * root.s; anchors.verticalCenter: parent.verticalCenter
        text: f.label; color: root.rose; font.family: root.font; font.pixelSize: 12 * root.s
      }
      TextInput {
        id: input
        x: 72 * root.s; width: parent.width - 80 * root.s; anchors.verticalCenter: parent.verticalCenter
        color: root.ink; font.family: root.font; font.pixelSize: 12 * root.s
        selectionColor: root.line; clip: true
        passwordCharacter: "•"
        KeyNavigation.tab: f === userField ? passField.input : userField.input
        onAccepted: f.accepted()
      }
      readonly property alias input: input
    }
    Column {
      x: 16 * root.s; y: 40 * root.s
      spacing: 8 * root.s
      Field { id: userField; label: "user >"; text: userModel.lastUser; onAccepted: passField.forceActiveFocus() }
      Field { id: passField; label: "pass >"; echo: TextInput.Password; onAccepted: root.login() }
      Item {
        width: gate.width - 32 * root.s; height: 20 * root.s
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: "session  ‹ " + root.sessionName() + " ›"
          color: root.subtle; font.family: root.font; font.pixelSize: 11 * root.s
          MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.sessionIndex = (root.sessionIndex + 1) % Math.max(1, sessionModel.rowCount())
          }
        }
        Text {
          anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
          text: root.failure || "enter connect"
          color: root.failure ? root.love : root.gold; font.family: root.font; font.pixelSize: 11 * root.s
        }
      }
    }
    Text {
      anchors.horizontalCenter: parent.horizontalCenter; y: parent.height - 22 * root.s
      text: "f10 power off   f11 reboot   f12 sleep   alt+←/→ session   ctrl+q quit"
      color: root.muted; font.family: root.font; font.pixelSize: 10 * root.s
    }
  }
  SequentialAnimation {
    id: shake
    NumberAnimation { target: gate; property: "dx"; from: 0; to: -10; duration: 55 }
    NumberAnimation { target: gate; property: "dx"; to: 10; duration: 75 }
    NumberAnimation { target: gate; property: "dx"; to: -6; duration: 65 }
    NumberAnimation { target: gate; property: "dx"; to: 0; duration: 55 }
  }

  Item {
    anchors.fill: parent
    focus: false
    Keys.onPressed: function(e) { root.keys(e) }
  }
  function keys(e) {
    if (e.key === Qt.Key_F10 && sddm.canPowerOff) { sddm.powerOff(); e.accepted = true }
    else if (e.key === Qt.Key_F11 && sddm.canReboot) { sddm.reboot(); e.accepted = true }
    else if (e.key === Qt.Key_F12 && sddm.canSuspend) { sddm.suspend(); e.accepted = true }
    else if ((e.key === Qt.Key_Left || e.key === Qt.Key_Right) && (e.modifiers & Qt.AltModifier)) {
      var n = Math.max(1, sessionModel.rowCount())
      sessionIndex = (sessionIndex + (e.key === Qt.Key_Left ? n - 1 : 1)) % n; e.accepted = true
    }
  }
  // F-клавиши и Alt+←/→ ловятся и в полях ввода
  // Esc — стереть пароль; Ctrl+Q — закрыть greeter (в sddm-test закрывает окно, в настоящем SDDM он перезапустится)
  Shortcut { sequence: "Escape"; onActivated: { passField.text = ""; root.failure = ""; passField.forceActiveFocus() } }
  Shortcut { sequence: "Ctrl+Q"; onActivated: Qt.quit() }
  Shortcut { sequence: "F10"; onActivated: if (sddm.canPowerOff) sddm.powerOff() }
  Shortcut { sequence: "F11"; onActivated: if (sddm.canReboot) sddm.reboot() }
  Shortcut { sequence: "F12"; onActivated: if (sddm.canSuspend) sddm.suspend() }
  Shortcut { sequence: "Alt+Left"; onActivated: root.sessionIndex = (root.sessionIndex + Math.max(1, sessionModel.rowCount()) - 1) % Math.max(1, sessionModel.rowCount()) }
  Shortcut { sequence: "Alt+Right"; onActivated: root.sessionIndex = (root.sessionIndex + 1) % Math.max(1, sessionModel.rowCount()) }

  Component.onCompleted: (userField.text ? passField : userField).forceActiveFocus()
}

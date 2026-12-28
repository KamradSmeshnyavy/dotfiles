import QtQuick
import Quickshell
import Quickshell.Io

// Which skin the menu draws itself with. Kept in a tiny JSON file rather than
// a QML property so the menu can switch itself from one of its own rows and
// the choice survives a shell restart.
Item {
  id: root

  readonly property string path: Quickshell.env("HOME") + "/.config/omarchy/extensions/menu-skin.json"
  // Skin name → the view that draws it. "list" has no view: it is the stock
  // card. The ported ones come from hamzaabde-langjk/omlauch and
  // bjarneo/omarchy-quickapps, recoloured from the active theme.
  readonly property var files: ({
    "constellation": "ConstellationView.qml",
    "terminal": "TerminalView.qml",
    "forge": "ForgeView.qml",
    "aurora": "AuroraView.qml",
    "arcade": "ArcadeView.qml",
    "stark": "StarkView.qml",
    "redroom": "RedRoomView.qml",
    "lofi": "LofiView.qml",
    "board": "BoardView.qml",
    "candy": "CandyView.qml",
    "outrun": "OutrunView.qml",
    "hexgrid": "HexgridView.qml",
    "coffee": "CoffeeView.qml",
    "zen": "ZenView.qml",
    "vaporwave": "VaporwaveView.qml",
    "tron": "TronView.qml",
    "stargate": "StargateView.qml",
    "medieval": "MedievalView.qml",
    "ironman": "IronmanView.qml",
    // Originals.
    "dotmatrix": "DotMatrixView.qml",
    // Из glyph-rice (GPL-3.0): панель по центру, сетка кругов, точечные иконки.
    "glyph": "GlyphView.qml",
    // По мотивам Vitreus (MIT, код свой): стеклянная карточка, строки с описанием.
    "liquid": "LiquidView.qml",
    // Тот же Vitreus, но карточка вытекает из кнопки меню на баре (DrawerGeom), а не из верхней кромки.
    "liquid-bar": "LiquidView.qml",
    // По мотивам yami (MIT, код свой): графитовое окно с рамкой в пиксель, вкладки APPS / CLIPBOARD, пиксельный шрифт.
    "yami": "YamiView.qml",
    // По мотивам Rumda (облик, код свой): маленькое окно по центру, «Search...», одни названия, выбор акцентом.
    "rumda": "RumdaView.qml",
    // По мотивам rofi-лаунчера surface-dots (snes19xx, код свой): узкая панель слева внизу, шапка-обои с поиском, список.
    "surface": "SurfaceView.qml",
    // Широкий «Programs» из surface-dots (WideDrawer, код свой): сетка 6 столбцов, вкладки Apps / Shaders.
    "surface-wide": "SurfaceWideView.qml",
    // По мотивам rofi-лаунчера Cozytile (облик, код свой): карточка 400 px, шапка-обои с «Search», 5 строк.
    "cozytile": "CozytileView.qml",
    // По мотивам меню Unit-3 (samyns, MIT): бежевый лист NieR 780 × 540 с сеткой, колонкой слева, поиском и списком.
    "unit3": "Unit3View.qml",
    // По мотивам стиля Space (elifouts/Dotfiles, GPL-3.0): маленький терминал «~/run $» под баром.
    "space": "SpaceView.qml",
    // По мотивам стиля Retro (elifouts/Dotfiles, GPL-3.0): нумерованное «Program menu» в двойной рамке.
    "crt": "CrtView.qml",
    // По мотивам стиля Modern (elifouts/Dotfiles, GPL-3.0): карточка-стекло с циферблатом и вкладками Home / Apps / Commands / Keybinds.
    "modern": "ModernView.qml",
    // Райс Quest (свой): меню «ПРЕДМЕТЫ» ролевой игры — окна-диалоги, рука-курсор, значки пикселями.
    "quest": "QuestView.qml",
    // Райс Cozy Room (свой): записка в линейку на деревянной доске, выбранное — маркером цвета лампы.
    "room": "RoomView.qml",
    // Райс Handheld (свой): экран консоли «ИГРЫ» — строки со ▶, выбранная перевёрнута, значки в четыре тона.
    "handheld": "HhView.qml",
    // Райс Fantasy (свой): обозреватель картриджей фэнтези-консоли — сетка картриджей с наклейками цветами палитры.
    "fantasy": "FxView.qml",
    // Райс AngelOS (порт angelOS by MixaDoDs, MIT): его «Пуск» Win98 — окно с эмблемой-сердцем, поиском и строками.
    "angelos": "AngView.qml",
    // Райс Bruteon (Darkkal44, GPL-3.0): его поиск приложений — карточка-клавиша, поле с лупой, строки-клавиши.
    "bruteon": "BruteonView.qml",
    // Райс Mono (по мотивам agridyne/dotfiles-dt, своё): остров со стальными полосами, шапка HUD, выбранное — светлой вставкой.
    "mono": "MonoView.qml",
    // Райс Wired (по мотивам erdajt/hyprdots, своё): карточка «wired :: open a channel», vim-режимы insert / normal / visual.
    "wired": "WiredView.qml",
    // Райс HEX (свой): fzf — строка «$ exec», совпавшие буквы, справа предпросмотр .desktop.
    "hex": "HxView.qml",
    // Райс Nodes (по видео u/Sturdy_Individual, код свой): дерево — поле поиска и строки на стволе.
    "nodes": "NdView.qml",
    "drum": "DrumView.qml",
    "tarot": "TarotView.qml",
    "metro": "MetroView.qml",
    "orrery": "OrreryView.qml",
    "matrix": "MatrixView.qml",
    "bookshelf": "BookshelfView.qml",
    "lanterns": "LanternsView.qml",
    "aquarium": "AquariumView.qml",
    "sketchbook": "SketchbookView.qml",
    // Шторка DOT-MATRIX в отделке стилей Customizer: один файл, вариант — после «drawer-».
    "drawer-flat": "DrawerView.qml",
    "drawer-glass": "DrawerView.qml",
    "drawer-fluent": "DrawerView.qml",
    "drawer-paper": "DrawerView.qml",
    "drawer-neumorph": "DrawerView.qml",
    "drawer-brutal": "DrawerView.qml",
    "drawer-retro": "DrawerView.qml",
    "drawer-neon": "DrawerView.qml",
    // Minimal terminal-style twins: same file, drawn with variant "hack".
    "drum-hack": "DrumView.qml",
    "tarot-hack": "TarotView.qml",
    "metro-hack": "MetroView.qml",
    "orrery-hack": "OrreryView.qml",
    "matrix-hack": "MatrixView.qml",
    "bookshelf-hack": "BookshelfView.qml",
    "lanterns-hack": "LanternsView.qml",
    "aquarium-hack": "AquariumView.qml",
    // Same skin, recoloured with the Terminal palette: variant "term".
    "matrix-term": "MatrixView.qml"
  })

  function variantFor(name) {
    var n = String(name || "")
    if (/-hack$/.test(n)) return "hack"
    if (/-term$/.test(n)) return "term"
    // drawer-<стиль>: шторка DOT-MATRIX в отделке стиля Customizer (DrawerView.qml).
    if (/^drawer-/.test(n)) return n.slice(7)
    if (n === "liquid-bar") return "bar"
    return ""
  }
  readonly property var known: Object.keys(root.files).concat(["list"])

  function fileFor(name) {
    return root.files[name] || root.files["constellation"]
  }
  property string skin: "constellation"
  // How opaque the backdrop behind a skin is. Left tunable because how much
  // desktop should show through is taste, not a value worth guessing.
  property real backdrop: 0.94

  function apply(raw) {
    var value = "constellation"
    try {
      var parsed = JSON.parse(String(raw || "{}"))
      if (parsed && typeof parsed.skin === "string") value = parsed.skin.trim()
    } catch (e) {
      value = "constellation"
    }
    root.skin = root.known.indexOf(value) >= 0 ? value : "constellation"

    var backdrop = 0.94
    try {
      var config = JSON.parse(String(raw || "{}"))
      if (config && typeof config.backdrop === "number") backdrop = config.backdrop
    } catch (e) {
      backdrop = 0.94
    }
    root.backdrop = Math.max(0.2, Math.min(1, backdrop))
  }

  FileView {
    path: root.path
    watchChanges: true
    printErrors: false
    onLoaded: root.apply(text())
    onFileChanged: reload()
    onLoadFailed: root.skin = "constellation"
  }
}

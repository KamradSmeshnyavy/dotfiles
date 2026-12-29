import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "MenuModel.js" as MenuModel
import "Commands.js" as Commands
import "Modes.js" as Modes

Item {
  id: root

  // Injected by omarchy-shell when this plugin is summoned.
  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property var shell: null
  property var manifest: null

  // Plugin lifecycle hooks. The host calls open(payloadJson) after
  // `omarchy-shell shell summon omarchy.menu ...` and close() when hidden.
  property string pendingInitialMenu: "root"

  function open(payloadJson) {
    var payload = ({})
    try { payload = JSON.parse(payloadJson || "{}") } catch (e) { payload = ({}) }

    if (payload.fontFamily) root.fontFamily = payload.fontFamily
    // Customizer (p): skin — показать этим скином только сейчас, без записи в menu-skin.json;
    // returnTo — payload, с которым Customizer откроется снова, когда меню закроется.
    root.skinOverride = typeof payload.skin === "string" && skinConfig.known.indexOf(payload.skin) !== -1 ? payload.skin : ""
    root.programsFromApps = false
    root.returnTo = typeof payload.returnTo === "string" ? payload.returnTo : ""
    // from — откуда пришли: «centre» — из центра Nodes, поле поиска уже стоит на экране; wash — его притемнение стола
    root.cameFrom = { from: String(payload.from || ""), wash: Number(payload.wash) || 0 }

    if (payload.mode === "select" || payload.mode === "input") {
      root.openDmenu(payload)
    } else if (payload.browse === true && payload.menu) {
      // browse — открыть пункт как список (у «apps» есть и своё действие — стоковая сетка дока); так его
      // открывает широкий лаунчер surface-wide
      var bid = root.resolveRoute(payload.menu)
      root.pendingInitialMenu = bid
      root.openExistingMenu(bid)
    } else {
      root.openRoute(payload.initialMenu || payload.menu || "root")
      // filter — открыть с уже набранным текстом («:fire», «!g …»): так центр Nodes отдаёт сюда быстрые режимы
      if (typeof payload.filter === "string" && payload.filter !== "" && root.opened) root.setFilter(payload.filter)
    }
  }

  property var cameFrom: ({ from: "", wash: 0 })

  function close() {
    root.cancel()
  }

  // дописать в поиск набранное, пока меню открывалось (центр Nodes)
  function more(text) {
    if (root.opened) root.setFilter(root.filterText + text)
    return "ok"
  }

  function refresh() {
    defaultMenuFile.reload()
    userMenuFile.reload()
    return "ok"
  }

  function ping() { return "ok" }

  property string fontFamily: Style.font.menuFamily
  // JSONC menu definitions. The shell parses both at startup and merges
  // the user file on top of the defaults, so the keybind → IPC → visible
  // path doesn't have to shell out to bash + jq on every open.
  property string defaultMenuPath: omarchyPath + "/default/omarchy/omarchy-menu.jsonc"
  property string userMenuPath: Quickshell.env("HOME") + "/.config/omarchy/extensions/omarchy-menu.jsonc"
  property var defaultMenuItems: []
  property var userMenuItems: []
  property bool opened: false
  property string mode: "menu"
  readonly property bool dmenuActive: mode === "select" || mode === "input"
  property string dmenuPrompt: ""
  property var dmenuOptions: []
  property string selectionFile: ""
  property string doneFile: ""
  property int dmenuWidth: 300
  property int dmenuMaxHeight: 0
  property bool requestActive: false
  property bool rowsLoaded: false
  property string activeMenu: "root"
  property string filterText: ""
  // Команды лаунчера (">" в поиске, Commands.js): темы и скины бара читаются один раз за открытие.
  readonly property bool commandMode: !root.dmenuActive && root.filterText.trim().charAt(0) === ">"
  property var commandData: ({ themes: [], skins: [], wallpaperTheme: false, plugins: {}, home: Quickshell.env("HOME") })

  // Быстрые режимы (Modes.js): = калькулятор, : эмодзи/символы, @ окна, ! веб-поиск, ; буфер обмена.
  readonly property string quickMode: !root.dmenuActive && !root.commandMode ? Modes.modeOf(root.filterText.trim()) : ""
  property var charms: null
  property var calcState: ({ expr: "", result: "", busy: false })
  property var clips: []
  property bool clipsLoaded: false
  onQuickModeChanged: {
    if (quickMode === ":" && charms === null) charmsFile.path = Qt.resolvedUrl("charms.json")
    if (quickMode === ";" && !clipsLoaded && !clipProc.running) clipProc.running = true
    if (quickMode === "@") Hyprland.refreshToplevels()
  }
  FileView {
    id: charmsFile
    printErrors: false
    onLoaded: {
      try { root.charms = JSON.parse(text()) } catch (e) { root.charms = { emoji: [], kaomoji: [], symbols: [] } }
      if (root.quickMode === ":") root.rebuildDisplay()
    }
  }
  Process {
    id: clipProc
    command: ["bash", "-c", "cliphist list 2>/dev/null | head -300"]
    stdout: StdioCollector {
      onStreamFinished: {
        var out = []
        var lines = text.split("\n")
        for (var i = 0; i < lines.length; i++) {
          var tab = lines[i].indexOf("\t")
          if (tab < 0) continue
          out.push({ line: lines[i], text: lines[i].slice(tab + 1) })
        }
        root.clips = out
        root.clipsLoaded = true
        if (root.quickMode === ";") root.rebuildDisplay()
      }
    }
  }
  // Калькулятор: qalc с задержкой 150 мс после ввода; ответ, пришедший к старому выражению, отбрасывается.
  Timer {
    id: calcDebounce
    interval: 150
    onTriggered: {
      var expr = root.filterText.trim().slice(1).trim()
      if (expr === "") return
      calcProc.expr = expr
      calcProc.running = false
      calcProc.command = ["qalc", "-t", "--", expr]
      calcProc.running = true
    }
  }
  Process {
    id: calcProc
    property string expr: ""
    stdout: StdioCollector {
      onStreamFinished: {
        if (calcProc.expr !== root.filterText.trim().slice(1).trim()) return
        var res = text.trim().split("\n").pop() || ""
        root.calcState = { expr: calcProc.expr, result: /error|warning/i.test(res) ? "" : res, busy: false }
        root.rebuildDisplay()
      }
    }
  }
  function quickWindows() {
    var list = Hyprland.toplevels.values, out = []
    for (var i = 0; i < list.length; i++) {
      var ipc = list[i].lastIpcObject || {}
      if (!ipc.address) continue
      out.push({ address: String(ipc.address), cls: String(ipc["class"] || ""), title: String(ipc.title || ""),
                 ws: ipc.workspace ? String(ipc.workspace.name || ipc.workspace.id) : "" })
    }
    return out
  }
  property bool commandDataLoaded: false
  property string uiLang: ""
  FileView {
    path: Quickshell.env("HOME") + "/.config/omarchy/customizer.json"
    watchChanges: true
    printErrors: false
    onLoaded: { try { root.uiLang = String(JSON.parse(text() || "{}").lang || "") } catch (e) { root.uiLang = "" } }
    onFileChanged: reload()
  }
  Process {
    id: commandProbe
    command: ["bash", "-c",
      "shopt -s nullglob; " +
      "for d in \"$HOME\"/.config/omarchy/themes/*/ \"${OMARCHY_PATH:-$HOME/.local/share/omarchy}\"/themes/*/; do b=${d%/}; printf 'theme\\t%s\\n' \"${b##*/}\"; done | sort -u; " +
      "for f in \"$HOME\"/.config/omarchy/bar-skins/*.json; do printf 'uskin\\t%s\\n' \"$f\"; done; " +
      "for f in \"$HOME\"/.config/omarchy/plugins/kamradsmeshnyavy.bar/skins/*.json; do printf 'skin\\t%s\\n' \"$f\"; done; " +
      "command -v omarchy-rice-dynamic >/dev/null && echo wallpaper-theme; " +
      "for p in widgets customizer; do [ -f \"$HOME/.config/omarchy/plugins/kamradsmeshnyavy.$p/manifest.json\" ] && printf 'plugin\\t%s\\n' \"$p\"; done; true"]
    stdout: StdioCollector {
      onStreamFinished: {
        var data = { themes: [], skins: [], wallpaperTheme: false, plugins: {}, home: Quickshell.env("HOME") }
        var lines = text.split("\n")
        for (var i = 0; i < lines.length; i++) {
          var f = lines[i].split("\t")
          if (f[0] === "theme" && f[1]) data.themes.push(f[1])
          else if ((f[0] === "skin" || f[0] === "uskin") && f[1])
            data.skins.push({ name: f[1].replace(/^.*\//, "").replace(/\.json$/, ""), path: f[1], user: f[0] === "uskin" })
          else if (f[0] === "wallpaper-theme") data.wallpaperTheme = true
          else if (f[0] === "plugin" && f[1]) data.plugins[f[1]] = true
        }
        root.commandData = data
        root.commandDataLoaded = true
        if (root.commandMode) root.rebuildDisplay()
      }
    }
  }
  property int selectedIndex: 0
  property bool cursorActive: false
  property int requestSerial: 0
  property int applySerial: 0
  property var items: ({})
  property var itemOrder: []
  property var navStack: []
  property var providersLoaded: ({})
  property var providerQueue: []
  property int providerRevision: 0

  // Shared application engine (entries, hidden filters, icons, launch,
  // removal), owned by the shell and also used by the standalone launcher.
  readonly property var appLibrary: root.shell ? root.shell.appLibrary : null
  property bool deleteConfirmOpen: false
  property var deleteTarget: null
  onOpenedChanged: {
    if (opened) return
    deleteConfirmOpen = false
    deleteTarget = null
    // Открыто из Customizer (p): вернуть его на ту же строку.
    if (!root.returnTo) return
    var back = root.returnTo
    root.returnTo = ""
    // skinOverride не сбрасываем здесь — иначе скин сменится посреди анимации закрытия; его сбросит open().
    Quickshell.execDetached(["omarchy-shell", "shell", "summon", "kamradsmeshnyavy.customizer", back])
  }
  // Bound to the central [menu] section in shell.toml via Color.qml.
  // Each color already includes its alpha companion (composed in the
  // singleton), so consumers can drop them straight into a Rectangle.
  property color background: Commons.Color.menu.background
  property color foreground: Commons.Color.menu.text
  property color border: Commons.Color.menu.border
  property var borderSpec: Border.surfaceSpec("menu", "border", border, Math.max(1, Style.space(2)))
  property color scrim: Commons.Color.menu.scrim
  property color selectedBackground: Commons.Color.menu.selectedBackground
  property color selectedText: Commons.Color.menu.selectedText
  property color selectedBorder: Commons.Color.menu.selectedBorder
  property var selectedBorderSpec: Border.surfaceSpec("menu", "selected-border", selectedBorder, 0)
  readonly property real rowReservedBorderLeft: Border.left(selectedBorderSpec)
  readonly property real rowReservedBorderRight: Border.right(selectedBorderSpec)
  readonly property int cornerRadius: Style.cornerRadius
  property int contentMargin: Style.spacing.panelPadding
  property int headerHeight: Math.max(Style.space(34), Style.font.title + Style.spacing.controlPaddingY * 2)
  property int contentSpacing: Style.spacing.md
  property int baseRowHeight: Math.max(Style.space(50), Style.font.body + Style.spacing.rowPaddingX * 2)
  property int detailRowHeight: Math.max(Style.space(58), Style.font.body + Style.font.caption + Style.spacing.rowPaddingX * 2)
  // How much of the first hidden row stays visible at the fold — enough to
  // read as a cut-off row rather than a bottom border.
  property int rowPeek: Math.round(baseRowHeight * 0.55)
  property int rowSpacing: Style.spacing.xs
  property int dividerHeight: Style.space(17)
  property bool searchDivider: false
  property int layoutSerial: 0
  // The menu draws itself with a skin instead of the stock card list. Kept as
  // a switch rather than a rewrite so the packaged look stays one
  // `omarchy plugin enable omarchy.menu` away if none of them stick.
  // dmenu prompts (theme pickers, text input) keep the card: a select list is
  // the right shape for them.
  property string skinOverride: ""
  property bool programsFromApps: false
  property string returnTo: ""
  property string skin: root.skinOverride || skinConfig.skin
  readonly property bool skinActive: !root.dmenuActive && root.rowsLoaded && root.skin !== "list"
  readonly property bool constellationActive: root.skinActive && root.skin === "constellation"
  readonly property bool terminalActive: root.skinActive && root.skin === "terminal"
  // Skins that lay rows out in space take the arrows for themselves.
  readonly property bool spatialSkin: root.skinActive && !!skinLoader.item && typeof skinLoader.item.navigate === "function"
  // Ring skins take the arrows as "round the ring" and "next page".
  readonly property bool radialSkin: root.skinActive && !!skinLoader.item && skinLoader.item.radial === true
  readonly property bool pagedSkin: root.skinActive && !!skinLoader.item && skinLoader.item.pageSize > 0
  // A menu change earns the full entrance animation; a keystroke while
  // filtering only re-settles the rows that are already on screen.
  property bool burst: true
  readonly property string skinTitle: root.activeMenu === "root"
    ? "Omarchy"
    : (root.item(root.activeMenu) ? (root.item(root.activeMenu).title || root.item(root.activeMenu).label) : "Go")
  readonly property string skinSubtitle: root.activeMenu === "root" ? "" : root.pathFor(root.activeMenu)
  property int cardWidth: Math.min(root.dmenuActive ? Style.space(root.dmenuWidth) : ((root.activeMenu === "trigger.capture.screenrecord" || root.activeMenu === "style.font") ? Style.space(520) : Style.space(300)), panel.width - Style.gapsOut * 2)
  property int visibleRowsHeight: root.dmenuActive ? dmenuRowListHeight(layoutSerial, displayModel.count, filterText) : rowListHeight(layoutSerial, displayModel.count, filterText, searchDivider)
  property int cardHeight: root.dmenuActive
    ? Math.min(contentMargin * 2 + headerHeight + (mode === "input" ? 0 : contentSpacing + visibleRowsHeight), panel.height - Style.gapsOut * 2)
    : Math.min(contentMargin * 2 + headerHeight + contentSpacing + visibleRowsHeight, panel.height - Style.gapsOut * 2)

  function finishRequest(selection) {
    if (!root.requestActive || !root.doneFile) {
      root.opened = false
      return
    }

    var activeSelectionFile = root.selectionFile
    var activeDoneFile = root.doneFile
    root.requestActive = false
    root.selectionFile = ""
    root.doneFile = ""

    if (selection === null || selection === undefined) {
      resultProc.command = ["bash", "-c", ": > " + Util.shellQuote(activeDoneFile)]
    } else {
      resultProc.command = ["bash", "-c", "printf '%s\\n' " + Util.shellQuote(selection) + " > " + Util.shellQuote(activeSelectionFile) + "; : > " + Util.shellQuote(activeDoneFile)]
    }
    resultProc.running = true
  }

  function runAction(action) {
    var command = String(action || "")
    if (!command) return

    Util.execDetached(command)
  }

  // Menu rows only surface their detail while a search is narrowing them;
  // dmenu rows carry caller-supplied subtext that must always be visible.
  function rowHeightForDetail(detail) {
    return (root.filterText || root.dmenuActive) && detail ? root.detailRowHeight : root.baseRowHeight
  }

  // Height the card can devote to rows before running off the screen — or
  // past the frozen top edge once a search has pinned the card in place.
  // Uses panel.cardTop rather than effectiveCardTop: the centered top is
  // derived from the card height, which this value feeds.
  function availableRowsHeight() {
    var top = panel.cardTop >= 0 ? panel.cardTop : Style.gapsOut
    var available = panel.height - top - Style.gapsOut - root.contentMargin * 2 - root.headerHeight - root.contentSpacing
    // The starting menu sets the ceiling along with the offset: drilling into
    // a longer submenu scrolls behind the fold instead of growing the card.
    if (panel.maxRowsHeight >= 0) available = Math.min(available, panel.maxRowsHeight)
    // A card that swallows the whole screen reads as a page, not a menu.
    return Math.min(available, Math.round(panel.height * 0.7))
  }

  // When every row fits, the list gets its full height. When they don't,
  // the card must end mid-row: a clipped row is what tells the eye there is
  // more below the fold, so never come out even on a row boundary.
  function foldedListHeight(totals, available) {
    var count = totals.length
    if (count === 0) return root.baseRowHeight
    if (totals[count - 1] <= available) return totals[count - 1]

    var peek = root.rowPeek
    var full = 0
    while (full < count && totals[full] <= available) full++
    while (full > 1 && totals[full - 1] + root.rowSpacing + peek > available) full--
    if (full < 1) return Math.max(available, root.baseRowHeight)

    return totals[full - 1] + root.rowSpacing + peek
  }

  function rowListHeight(_serial, _count, _filter, _divider) {
    if (displayModel.count === 0) return root.baseRowHeight

    var totals = []
    var total = 0
    var previousSection = ""

    for (var i = 0; i < displayModel.count; i++) {
      var row = displayModel.get(i)
      if (i > 0) total += root.rowSpacing
      if (row.section === "drilldown" && previousSection !== "drilldown") total += root.dividerHeight
      total += root.rowHeightForDetail(row.detail)
      previousSection = row.section
      totals.push(total)
    }

    return foldedListHeight(totals, availableRowsHeight())
  }

  function dmenuRowListHeight(_serial, _count, _filter) {
    if (root.mode === "input") return 0
    if (displayModel.count === 0) return root.baseRowHeight

    var available = availableRowsHeight()
    if (root.dmenuMaxHeight > 0) available = Math.min(available, Style.space(root.dmenuMaxHeight))

    var totals = []
    var total = 0
    for (var i = 0; i < displayModel.count; i++) {
      if (i > 0) total += root.rowSpacing
      total += root.rowHeightForDetail(displayModel.get(i).detail)
      totals.push(total)
    }

    return foldedListHeight(totals, available)
  }

  function item(id) {
    return root.items[id] || null
  }

  // ------------------------------------------------------------------
  // JSONC → normalized item array. Mirrors the bash bin's jq pipeline so
  // the on-disk authoring format stays untouched.
  // ------------------------------------------------------------------

  function stripJsonc(raw) {
    return MenuModel.stripJsonc(raw)
  }

  function normalizeAliases(value) {
    return MenuModel.normalizeAliases(value)
  }

  function normalizeItem(id, raw) {
    return MenuModel.normalizeItem(id, raw)
  }

  function parseMenuJsonc(raw) {
    return MenuModel.parseMenuJsonc(raw)
  }

  // Merge defaults + user extension. Later entries override earlier ones
  // on a per-key basis (so the user can tweak label/icon/action without
  // re-declaring the whole row).
  function rebuildItemsFromSources() {
    var mergedMenu = MenuModel.mergeMenuSources(root.defaultMenuItems, root.userMenuItems)
    root.providerRevision += 1
    root.providersLoaded = ({})
    root.providerQueue = []
    root.items = mergedMenu.items
    root.itemOrder = mergedMenu.itemOrder
    root.rowsLoaded = true
    root.evaluateGuards()
    if (root.opened) {
      root.rebuildDisplay()
      if (!root.dmenuActive) {
        if (root.filterText.trim()) root.loadProvidersForSearch()
        else root.loadProviderForMenu(root.activeMenu)
      }
    }
  }

  // Each known provider is a tiny bash one-liner that enumerates a list and
  // emits one tab-delimited row per item: `label\tvalue\tcurrent`. The shell
  // turns those into menu items children of `menuId`. A `volatile` provider
  // re-runs every time its submenu is entered, so a font installed since the
  // shell started shows up without restarting it.
  readonly property var providers: ({
    // Все сочетания клавиш (omarchy-menu-keybindings --print: «КЛАВИШИ → описание»): строка — описание, подпись —
    // клавиши; поиск — по обоим. Шпаргалка: Enter только закрывает меню.
    "keybinds": {
      script: "omarchy-menu-keybindings --print 2>/dev/null | awk -F ' → ' 'NF>=2 { k=$1; sub(/[ \\t]+$/, \"\", k); printf \"%s\\t%s\\t\\n\", $2, k }'",
      icon: "\udb80\udf0c",
      volatile: true,
      describe: function(value) { return value },
      actionFor: function(value) { return "true" }
    },
    "fonts": {
      // omarchy-font-list keeps only spacing=100 fonts; dual-width ones (spacing=90,
      // e.g. Maple Mono NF CN with CJK glyphs) are monospace for Latin too, so list them.
      script: "current=$(omarchy-font-current 2>/dev/null); { omarchy-font-list 2>/dev/null; fc-list :spacing=90 -f '%{family[0]}\\n' 2>/dev/null; } | grep -v -i -E 'emoji|signwriting|omarchy' | sort -u | while read -r f; do [[ -z $f ]] && continue; printf '%s\\t%s\\t%s\\n' \"$f\" \"$f\" \"$current\"; done",
      icon: "",
      volatile: true,
      actionFor: function(value) { return "omarchy-font-set " + Util.shellQuote(value) }
    },
    "power-profiles": {
      script: "current=$(powerprofilesctl get 2>/dev/null); omarchy-powerprofiles-list 2>/dev/null | while read -r p; do [[ -z $p ]] && continue; printf '%s\\t%s\\t%s\\n' \"$p\" \"$p\" \"$current\"; done",
      icon: "\udb81\udc0b",
      actionFor: function(value) { return "omarchy-powerprofiles-set autodetect " + Util.shellQuote(value) }
    }
  })

  function slugify(value) {
    return MenuModel.slugify(value)
  }

  // A cloned plugin gets a scoped shell whose appLibrary is null, so the app
  // list falls back to reading desktop entries directly.
  function appEntries() {
    if (!root.appLibrary) return appSource.entries()

    var rows = root.appLibrary.sortedEntries("")
    var out = []
    for (var i = 0; i < rows.length; i++) out.push(rows[i].entry)
    return out
  }

  function appEntryName(entry) {
    return root.appLibrary ? root.appLibrary.entryName(entry) : String(entry.name || "")
  }

  function appEntrySubtext(entry) {
    return root.appLibrary ? root.appLibrary.entrySubtext(entry) : String(entry.genericName || entry.comment || "")
  }

  property var iconCache: ({})
  function appIconSource(icon) {
    var key = String(icon || "")
    var cached = root.iconCache[key]
    if (cached !== undefined) return cached
    var resolved = root.appLibrary ? root.appLibrary.iconSource(key) : appSource.iconFor(key)
    root.iconCache[key] = resolved
    return resolved
  }

  function launchApp(appId, label) {
    if (root.appLibrary) root.appLibrary.launch(appId, label)
    else appSource.launch(appId, label)
  }

  // The apps provider is QML-native: rows come from desktop entries instead of
  // a bash enumeration, so they carry image icons and launch support.
  function mergeAppRows() {
    var rows = root.appEntries()
    var appRows = []
    for (var j = 0; j < rows.length; j++) {
      var entry = rows[j]
      var appId = String(entry.id || "")
      if (!appId) continue
      var subtext = root.appEntrySubtext(entry)
      var aliases = subtext ? [subtext] : []
      try {
        if (entry.keywords && typeof entry.keywords.join === "function") aliases = aliases.concat(entry.keywords)
      } catch (e) { }
      appRows.push({
        id: "apps." + appId,
        parent: "apps",
        kind: "app",
        icon: "",
        appIcon: String(entry.icon || ""),
        appId: appId,
        label: root.appEntryName(entry),
        title: "",
        target: "",
        description: subtext,
        action: "",
        provider: "",
        aliases: aliases,
        when: "",
        checked: "",
        order: 0
      })
    }

    var merged = MenuModel.mergeAppRows(root.items, root.itemOrder, appRows)
    root.items = merged.items
    root.itemOrder = merged.itemOrder
    if (root.opened) root.rebuildDisplay()
  }

  function startProviderForMenu(id) {
    var entry = root.item(id)
    if (!entry || !entry.provider || root.providersLoaded[id]) return
    if (entry.provider === "apps") {
      root.providersLoaded[id] = true
      root.mergeAppRows()
      return
    }
    var spec = root.providers[entry.provider]
    if (!spec) return

    root.providersLoaded[id] = true
    providerProc.menuId = id
    providerProc.providerKey = entry.provider
    providerProc.revision = root.providerRevision
    providerProc.collected = ""
    providerProc.command = ["bash", "-lc", spec.script]
    providerProc.running = true
  }

  function mergeProviderRows(rows, menuId, providerKey) {
    var spec = root.providers[providerKey]
    if (!spec) return
    var lines = String(rows || "").split("\n")
    var providerRows = []
    var takenIds = ({})
    for (var i = 0; i < lines.length; i++) {
      var line = lines[i].trim()
      if (!line) continue
      var parts = line.split("\t")
      var label = parts[0] || ""
      var value = parts[1] || parts[0] || ""
      var current = parts[2] || ""
      if (!label) continue
      // Distinct values can slugify alike — Fira Code and Fira-Code both give
      // fira-code — and a repeated id is dropped, which would silently lose a
      // row from the list. Nudge it until it is the row's own.
      var rowId = menuId + "." + root.slugify(value)
      while (takenIds[rowId]) rowId += "-"
      takenIds[rowId] = true

      providerRows.push({
        id: rowId,
        parent: menuId,
        kind: "action",
        icon: (value === current) ? "✓" : (spec.icon || ""),
        label: label,
        title: "",
        target: "",
        description: spec.describe ? spec.describe(value) : "",
        action: spec.actionFor(value),
        provider: "",
        aliases: [],
        when: "",
        checked: "",
        order: 0
      })
    }
    var merged = MenuModel.swapProviderRows(root.items, root.itemOrder, menuId, providerRows)
    root.items = merged.items
    root.itemOrder = merged.itemOrder
    if (root.opened) root.rebuildDisplay()
  }

  function startNextProvider() {
    if (providerProc.running) return

    while (root.providerQueue.length > 0) {
      var id = root.providerQueue.shift()
      var entry = root.item(id)
      if (!entry || !entry.provider || root.providersLoaded[id]) continue

      root.startProviderForMenu(id)
      return
    }
  }

  // Entering a submenu is the one moment a volatile list is worth paying for
  // again: it may have been reshaped by the last pick from it. Search doesn't
  // invalidate, or every keystroke would restart the same enumeration.
  function invalidateVolatileProvider(id) {
    var entry = root.item(id)
    var spec = entry && entry.provider ? root.providers[entry.provider] : null
    if (spec && spec.volatile) root.providersLoaded[id] = false
  }

  function loadProviderForMenu(id) {
    var entry = root.item(id)
    if (!entry || !entry.provider || root.providersLoaded[id]) return

    // Native providers don't touch providerProc, so they never need to queue.
    if (entry.provider === "apps") {
      root.startProviderForMenu(id)
      return
    }

    if (providerProc.running) {
      if (root.providerQueue.indexOf(id) < 0) root.providerQueue = root.providerQueue.concat([id])
      return
    }

    root.startProviderForMenu(id)
  }

  function loadProvidersForSearch() {
    var active = root.item(root.activeMenu) ? root.activeMenu : "root"

    for (var i = 0; i < root.itemOrder.length; i++) {
      var entry = root.item(root.itemOrder[i])
      if (!entry || !entry.provider || root.providersLoaded[entry.id]) continue
      if (active !== "root" && entry.id !== active && !root.isDescendantOf(entry.id, active)) continue

      root.loadProviderForMenu(entry.id)
    }
  }

  function depthFor(id) {
    return MenuModel.depthFor(root.items, id)
  }

  function pathFor(id) {
    return MenuModel.pathFor(root.items, id)
  }

  function parentPathFor(id) {
    return MenuModel.parentPathFor(root.items, id)
  }

  function isDescendantOf(id, ancestorId) {
    return MenuModel.isDescendantOf(root.items, id, ancestorId)
  }

  function childCount(id) {
    return MenuModel.childCount(root.items, root.itemOrder, id)
  }

  // Guarded items are hidden when their `when:` evaluates false. Static
  // submenus are also hidden when none of their descendants are visible;
  // provider-backed menus stay visible because their rows load on demand.
  function isVisible(entry) {
    return MenuModel.isVisible(root.items, root.itemOrder, root.whenResults, entry)
  }

  // Label with the ✓ marker baked in when `checked:` evaluated truthy.
  function labelFor(entry) {
    return MenuModel.labelFor(entry, root.checkedResults)
  }

  function searchableToken(value) {
    return MenuModel.searchableToken(value)
  }

  function leafIdFor(id) {
    return MenuModel.leafIdFor(id)
  }

  function nameSearchText(entry) {
    return MenuModel.nameSearchText(entry)
  }

  function termInSearchWords(term, text) {
    return MenuModel.termInSearchWords(term, text)
  }

  function descriptionTextMatches(query, text) {
    return MenuModel.descriptionTextMatches(query, text)
  }

  function matchesQuery(entry, query) {
    return MenuModel.matchesQuery(entry, query, root.isVisible(entry))
  }

  function searchScore(entry, query) {
    return MenuModel.searchScore(root.items, entry, query)
  }

  function displayRow(entry, detail, score, section) {
    return MenuModel.displayRow(root.items, root.itemOrder, root.checkedResults, entry, detail, score, section)
  }

  function rebuildDmenuDisplay() {
    displayModel.clear()
    root.searchDivider = false

    if (root.mode === "input") {
      layoutSerial += 1
      return
    }

    var query = root.filterText.trim().toLowerCase()
    for (var i = 0; i < root.dmenuOptions.length; i++) {
      // An option is "<label>", "<glyph>\t<label>", or
      // "<glyph>\t<label>\t<subtext>". The glyph never comes back with the
      // selection; the subtext renders under the label, filters alongside it,
      // and returns with the selection as a stable key for same-named rows.
      var parts = String(root.dmenuOptions[i] || "").split("\t")
      var icon = parts.length > 1 ? parts.shift() : ""
      var label = parts.shift() || ""
      var detail = parts.join("\t")
      if (query && label.toLowerCase().indexOf(query) < 0
          && detail.toLowerCase().indexOf(query) < 0) continue
      displayModel.append({
        itemId: "dmenu." + i,
        kind: "dmenu",
        icon: icon,
        iconFont: "",
        appIcon: "",
        appId: "",
        label: label,
        target: "",
        detail: detail,
        path: "",
        childCount: 0,
        action: "",
        provider: "",
        score: i,
        section: ""
      })
    }

    layoutSerial += 1

    if (displayModel.count === 0) selectedIndex = 0
    else if (selectedIndex >= displayModel.count) selectedIndex = displayModel.count - 1
    else if (selectedIndex < 0) selectedIndex = 0

    Qt.callLater(function() {
      if (displayModel.count > 0) root.revealCursor()
    })
  }

  function rebuildDisplay() {
    if (root.dmenuActive) {
      root.rebuildDmenuDisplay()
      return
    }

    displayModel.clear()

    if (!root.rowsLoaded) return

    var active = root.item(root.activeMenu) ? root.activeMenu : "root"
    root.activeMenu = active
    var rows = []
    var query = root.filterText.trim()
    root.searchDivider = false

    if (root.quickMode) {
      rows = Modes.rows(root.quickMode, root.filterText.trim(), {
        charms: root.charms, windows: root.quickMode === "@" ? root.quickWindows() : [],
        calc: root.calcState, clips: root.clips, clipsLoaded: root.clipsLoaded
      }, root.uiLang === "ru")
    } else if (root.commandMode) {
      if (!root.commandDataLoaded && !commandProbe.running) commandProbe.running = true
      // filterText без trim: пробел после имени команды переключает на её аргументы.
      rows = Commands.rows(root.filterText.replace(/^\s+/, ""), root.commandData, root.uiLang === "ru")
    } else if (query) {
      var currentRows = []
      var drilldownRows = []

      for (var i = 0; i < root.itemOrder.length; i++) {
        var entry = root.item(root.itemOrder[i])
        if (!entry || entry.id === "root") continue
        if (!root.isDescendantOf(entry.id, active)) continue
        if (!root.matchesQuery(entry, query)) continue

        // хоткеи: в поиске под строкой — сами клавиши, а не путь раздела
        var detail = entry.parent === "keybinds" && entry.description ? entry.description : root.parentPathFor(entry.id)
        var row = root.displayRow(entry, detail, root.searchScore(entry, query))
        if (entry.parent === active) currentRows.push(row)
        else drilldownRows.push(row)
      }

      var searchSort = function(a, b) {
        if (a.score !== b.score) return a.score - b.score
        return a.path.localeCompare(b.path)
      }

      currentRows.sort(searchSort)
      drilldownRows.sort(searchSort)
      root.searchDivider = currentRows.length > 0 && drilldownRows.length > 0
      if (root.searchDivider) {
        for (var d = 0; d < drilldownRows.length; d++) drilldownRows[d].section = "drilldown"
      }
      rows = currentRows.concat(drilldownRows)
    } else {
      for (var j = 0; j < root.itemOrder.length; j++) {
        var child = root.item(root.itemOrder[j])
        if (!child || child.parent !== active) continue
        if (!root.isVisible(child)) continue
        rows.push(root.displayRow(child, child.description, child.order))
      }

      // DesktopEntries can reorder its values when an application starts.
      // Keep the Apps menu alphabetical independently of provider refreshes.
      if (active === "apps") {
        rows.sort(function(a, b) {
          var aLabel = String(a.label || "").toLowerCase()
          var bLabel = String(b.label || "").toLowerCase()
          if (aLabel < bLabel) return -1
          if (aLabel > bLabel) return 1
          var aId = String(a.itemId || "")
          var bId = String(b.itemId || "")
          if (aId < bId) return -1
          if (aId > bId) return 1
          return 0
        })
      }
    }

    for (var k = 0; k < rows.length; k++) displayModel.append(rows[k])
    layoutSerial += 1

    if (displayModel.count === 0) selectedIndex = 0
    else if (selectedIndex >= displayModel.count) selectedIndex = displayModel.count - 1
    else if (selectedIndex < 0) selectedIndex = 0

    Qt.callLater(function() {
      if (displayModel.count > 0) root.revealCursor()
    })
  }

  // Contain alone parks the cursor row flush with the viewport edge, hiding
  // the neighbor entirely and losing the fold affordance. Keep the next
  // hidden row peeking past the cursor in the direction of travel.
  function revealCursor() {
    if (displayModel.count === 0) return
    if (root.skinActive) return
    resultList.positionViewAtIndex(root.selectedIndex, ListView.Contain)

    var item = resultList.itemAtIndex(root.selectedIndex)
    if (!item) return

    var reach = root.rowPeek + root.rowSpacing
    if (root.selectedIndex < displayModel.count - 1) {
      var maxY = Math.max(resultList.originY, resultList.originY + resultList.contentHeight - resultList.height)
      var overhang = item.y + item.height + reach - (resultList.contentY + resultList.height)
      if (overhang > 0) resultList.contentY = Math.min(resultList.contentY + overhang, maxY)
    }
    if (root.selectedIndex > 0) {
      var underhang = resultList.contentY - (item.y - reach)
      if (underhang > 0) resultList.contentY = Math.max(resultList.contentY - underhang, resultList.originY)
    }
  }

  function select(delta) {
    if (displayModel.count === 0) return

    root.disarmPointer()
    if (!cursorActive) {
      cursorActive = true
      selectedIndex = delta < 0 ? displayModel.count - 1 : 0
    } else {
      selectedIndex = (selectedIndex + delta + displayModel.count) % displayModel.count
    }
    revealCursor()
  }

  function setFilter(nextFilter) {
    panel.freezeCardTop()
    root.burst = false
    root.filterText = nextFilter
    root.selectedIndex = 0
    root.cursorActive = root.mode !== "input"
    root.disarmPointer()
    if (!root.dmenuActive && root.filterText.trim() && !root.commandMode && !root.quickMode) root.loadProvidersForSearch()
    if (root.quickMode === "=") {
      var expr = root.filterText.trim().slice(1).trim()
      if (expr !== root.calcState.expr) root.calcState = { expr: expr, result: "", busy: expr !== "" }
      calcDebounce.restart()
    }
    root.rebuildDisplay()
  }

  function setActiveMenu(id, pushHistory, fromPointer) {
    panel.freezeCardTop()
    root.burst = true
    burstWindow.restart()
    if (!root.item(id)) id = "root"
    if (pushHistory && id !== root.activeMenu) root.navStack = root.navStack.concat([root.activeMenu])
    root.activeMenu = id
    root.filterText = ""
    root.selectedIndex = 0
    root.cursorActive = true
    if (fromPointer) pointerGate.allowInitialSample()
    else root.disarmPointer()
    root.rebuildDisplay()
    root.invalidateVolatileProvider(id)
    root.loadProviderForMenu(id)
  }

  function goBack() {
    if (root.activeMenu === "root") return false
    // назад из «Programs», открытых пунктом «Apps» у surface, — снова узкий список surface
    if (root.programsFromApps) { root.programsFromApps = false; root.skinOverride = "" }

    if (root.navStack.length > 0) {
      var previous = root.navStack[root.navStack.length - 1]
      root.navStack = root.navStack.slice(0, root.navStack.length - 1)
      root.setActiveMenu(previous, false)
      return true
    }

    var active = root.item(root.activeMenu)
    root.setActiveMenu((active && active.parent) ? active.parent : "root", false)
    return true
  }

  function activateIndex(index, fromPointer) {
    if (root.deleteConfirmOpen) return
    if (root.dmenuActive) {
      if (root.mode === "input") {
        root.applyDmenuSelection(root.filterText)
        return
      }
      if (index < 0 || index >= displayModel.count) return
      var picked = displayModel.get(index)
      root.applyDmenuSelection(picked.detail ? picked.label + "\t" + picked.detail : picked.label)
      return
    }

    if (index < 0 || index >= displayModel.count) return

    var row = displayModel.get(index)
    // райс surface: «Apps» открывает широкий лаунчер «Programs» (скин surface-wide) вместо списка / стоковой сетки дока
    if (root.skin === "surface" && (row.itemId === "apps" || row.target === "apps")) {
      root.skinOverride = "surface-wide"
      root.programsFromApps = true
      root.setActiveMenu("apps", true, fromPointer)
      return
    }
    // остальные скины (кроме стоковой карточки list): «Apps» — список программ в этом же скине, а не стоковая
    // сетка дока другого вида
    if (root.skin !== "list" && (row.itemId === "apps" || row.target === "apps")) {
      root.setActiveMenu("apps", true, fromPointer)
      return
    }
    if (row.kind === "menu" || row.kind === "link") {
      root.setActiveMenu(row.target || row.itemId, true, fromPointer)
    } else if (row.kind === "app") {
      var appId = row.appId
      var label = row.label
      applySerial = requestSerial
      opened = false
      filterText = ""
      root.launchApp(appId, label)
    } else if (row.provider === "cmd-complete") {
      // Команда с аргументами: дописать ">имя " в поиск, меню не закрывать.
      root.setFilter(row.action)
    } else {
      root.applySelected(row.itemId, row.action)
    }
  }

  // Skins may hold a launch for a beat to show it (a burst, a flash). Only
  // leaves get the delay: drilling into a submenu should never feel slow.
  function vimKey(key) {
    if (displayModel.count === 0) {
      if (key === Qt.Key_H) root.goBack()
      return
    }
    var view = root.skinActive ? skinLoader.item : null
    var along = key === Qt.Key_J ? 1 : (key === Qt.Key_K ? -1 : 0)
    var across = key === Qt.Key_L ? 1 : (key === Qt.Key_H ? -1 : 0)
    root.cursorActive = true
    if (along !== 0) {
      if (root.radialSkin) view.ringStep(along)
      else if (root.spatialSkin) view.navigate(0, along)
      else root.select(along)
      return
    }
    if (root.pagedSkin && view.pageStep(across)) return
    if (root.radialSkin) view.ringStep(across)
    else if (root.spatialSkin) view.navigate(across, 0)
    else if (across < 0) root.goBack()
    else if (root.dmenuActive) root.activateIndex(root.selectedIndex)
    else if (root.skinActive) root.activateFromSkin(root.selectedIndex)
    else root.activateIndex(root.selectedIndex)
  }

  function activateFromSkin(index) {
    if (launchHold.running) return
    var view = skinLoader.item
    var row = index >= 0 && index < displayModel.count ? displayModel.get(index) : null
    var leaf = row && row.kind !== "menu" && row.kind !== "link"
    var delay = view && leaf && view.launchDelay ? Number(view.launchDelay) : 0
    if (delay <= 0 || typeof view.playLaunch !== "function") {
      root.activateIndex(index, true)
      return
    }
    view.playLaunch(index)
    launchHold.index = index
    launchHold.serial = root.requestSerial
    launchHold.interval = Math.min(700, delay)
    launchHold.restart()
  }

  Timer {
    id: launchHold
    property int index: -1
    property int serial: -1
    onTriggered: {
      // The menu may have closed or moved on while the effect played.
      if (root.opened && serial === root.requestSerial) root.activateIndex(index, true)
    }
  }

  function requestDeleteSelected() {
    if (!root.cursorActive || root.selectedIndex < 0 || root.selectedIndex >= displayModel.count) return
    var row = displayModel.get(root.selectedIndex)
    if (!row || row.kind !== "app") return
    root.deleteTarget = { appId: row.appId, label: row.label }
    deleteConfirm.selectedIndex = 1
    root.deleteConfirmOpen = true
  }

  function cancelDelete() {
    root.deleteConfirmOpen = false
    root.deleteTarget = null
    deleteConfirm.selectedIndex = 1
    root.disarmPointer()
    Qt.callLater(function() { keyCatcher.forceActiveFocus() })
  }

  function confirmDelete() {
    var target = root.deleteTarget
    root.deleteConfirmOpen = false
    root.deleteTarget = null
    if (!target) return
    root.cancel()
    if (root.appLibrary) root.appLibrary.remove(target.appId, target.label)
  }

  function applyDmenuSelection(value) {
    applySerial = requestSerial
    opened = false
    filterText = ""
    root.finishRequest(value)
  }

  function applySelected(id, action) {
    if (!id) { cancel(); return }

    applySerial = requestSerial
    opened = false
    filterText = ""
    root.runAction(action)
  }

  function cancel() {
    if (root.dmenuActive) root.finishRequest(null)
    opened = false
    filterText = ""
  }

  function openExistingMenu(initialMenu) {
    requestSerial += 1
    root.burst = true
    burstWindow.restart()
    mode = "menu"
    requestActive = false
    selectionFile = ""
    doneFile = ""
    activeMenu = root.item(initialMenu) ? initialMenu : "root"
    navStack = []
    filterText = ""
    commandDataLoaded = false
    clipsLoaded = false
    selectedIndex = 0
    cursorActive = true
    root.disarmPointer()
    root.evaluateGuards()
    themePalette.reload()
    opened = true
    if (skinLoader.item) skinLoader.item.wake()
    rebuildDisplay()
    invalidateVolatileProvider(activeMenu)
    loadProviderForMenu(activeMenu)
    // The shell may start before first-install packages have finished placing
    // their icons. Refresh here even when the desktop entry list did not change.
    if (root.appLibrary) root.appLibrary.refreshIcons()

    Qt.callLater(function() { keyCatcher.forceActiveFocus() })
  }

  function openDmenu(payload) {
    requestSerial += 1
    mode = payload.mode === "input" ? "input" : "select"
    dmenuPrompt = String(payload.prompt || (mode === "input" ? "Input" : "Select"))
    dmenuOptions = Array.isArray(payload.options) ? payload.options : []
    selectionFile = String(payload.selectionFile || "")
    doneFile = String(payload.doneFile || "")
    requestActive = !!doneFile
    dmenuWidth = Math.max(1, Number(payload.width || 300))
    dmenuMaxHeight = Math.max(0, Number(payload.maxHeight || 0))
    activeMenu = "root"
    navStack = []
    filterText = ""
    selectedIndex = 0
    cursorActive = mode !== "input"
    root.disarmPointer()
    opened = true
    rebuildDisplay()

    Qt.callLater(function() { keyCatcher.forceActiveFocus() })
  }
  ListModel { id: displayModel }

  // Entrance animations belong to the navigation that started them, not to
  // whatever asynchronous load lands afterwards.
  Timer {
    id: burstWindow
    interval: 520
    onTriggered: root.burst = false
  }

  AppSource {
    id: appSource
    onAppsChanged: if (root.providersLoaded["apps"]) root.mergeAppRows()
  }

  SkinConfig { id: skinConfig }

  ThemePalette { id: themePalette }

  // ----------------------------------------------------------- route surface
  //
  // The menu is opened through the standard plugin lifecycle:
  // `omarchy-shell shell summon omarchy.menu '{"menu":"system"}'`.
  // Callers may pass a real id (`system`, `setup.power`) or an alias declared
  // in JSONC (`power`, `reminder-set`). Unknown strings fall through to the
  // id-as-route behavior so misspellings still attempt to open the literal id.
  function resolveRoute(input) {
    return MenuModel.resolveRoute(root.items, root.itemOrder, input)
  }

  function openRoute(initialMenu) {
    var id = root.resolveRoute(initialMenu)
    var entry = root.items[id]
    // If the resolved id is an action (i.e. the user invoked an alias for
    // a leaf, e.g. `omarchy menu summon screenrecord-stop`), run it directly
    // instead of opening an action with no children.
    if (entry && entry.kind === "action" && entry.action) {
      root.cancel()
      root.runAction(entry.action)
      return "ok"
    }
    // If it's a link (a redirect to another menu), follow the link.
    if (entry && entry.kind === "link" && entry.target) id = entry.target
    root.pendingInitialMenu = id
    root.openExistingMenu(id)
    return "ok"
  }

  function disarmPointer() {
    pointerGate.reset()
  }

  function selectFromPointer(index, item, mouse) {
    if (!pointerGate.moved(item, mouse)) return
    root.cursorActive = true
    root.selectedIndex = index
  }

  Process {
    id: providerProc
    property string menuId: ""
    property string providerKey: ""
    property string collected: ""
    property int revision: 0
    stdout: SplitParser {
      onRead: function(data) { providerProc.collected += data + "\n" }
    }
    onExited: {
      if (providerProc.revision === root.providerRevision) {
        root.mergeProviderRows(providerProc.collected, providerProc.menuId, providerProc.providerKey)
        if (root.filterText.trim()) root.loadProvidersForSearch()
      }
      root.startNextProvider()
    }
  }

  Process {
    id: resultProc
    onExited: {
      if (root.applySerial === root.requestSerial)
        root.opened = false
    }
  }

  PointerMoveGate {
    id: pointerGate
    referenceItem: card
  }

  Connections {
    target: root.appLibrary
    function onAppsChanged() {
      if (root.providersLoaded["apps"]) root.mergeAppRows()
    }
  }

  // The JSONC sources are watched so live edits to the default file (or the
  // user extension at ~/.config/omarchy/extensions/omarchy-menu.jsonc) take
  // effect without restarting the shell.
  FileView {
    id: defaultMenuFile
    path: root.defaultMenuPath
    watchChanges: true
    printErrors: false
    onLoaded: { root.defaultMenuItems = root.parseMenuJsonc(text()); root.rebuildItemsFromSources() }
    onFileChanged: reload()
  }

  FileView {
    id: userMenuFile
    path: root.userMenuPath
    watchChanges: true
    printErrors: false
    onLoaded: { root.userMenuItems = root.parseMenuJsonc(text()); root.rebuildItemsFromSources() }
    onLoadFailed: { root.userMenuItems = []; root.rebuildItemsFromSources() }
    onFileChanged: reload()
  }

  // ---------------------------------------------------------------- guards
  //
  // `when:` (visibility) and `checked:` (✓ marker) are bash expressions the
  // shell wasn't allowed to evaluate before the perf rewrite. Now the shell
  // batches them into one bash subprocess per (re)load so the open path
  // never has to wait on them.

  property var whenResults: ({})       // id → true|false (allow visibility)
  property var checkedResults: ({})    // id → true|false (show ✓)
  property bool guardsPending: false

  function evaluateGuards() {
    // Process ignores a command change while it is running, and `collected`
    // belongs to the run in flight, so a second evaluation cannot overwrite
    // the first: it would throw away the lines already read and never start.
    // The surviving tail then lands as the whole answer, and every id lost
    // with it goes back to showing, since a `when:` only hides on an explicit
    // false. Wait for the run in flight and evaluate once it lands instead.
    if (guardProc.running) {
      root.guardsPending = true
      return
    }
    root.guardsPending = false

    var script = MenuModel.guardScript(root.items)
    if (!script) {
      root.whenResults = ({})
      root.checkedResults = ({})
      return
    }
    guardProc.collected = ""
    guardProc.command = ["bash", "-lc", script]
    guardProc.running = true
  }

  Process {
    id: guardProc
    property string collected: ""
    stdout: SplitParser {
      onRead: function(data) { guardProc.collected += data + "\n" }
    }
    onExited: function(exitCode, exitStatus) {
      // A batch that was killed rather than finished has only told us about
      // the rows it reached, and a row whose `when:` went unanswered shows.
      // Keep the last complete set rather than let a half-read one through.
      // A signal leaves the exit code at 0, so the status is what tells us.
      if (exitCode !== 0 || exitStatus !== 0) {
        if (root.guardsPending) Qt.callLater(function() { root.evaluateGuards() })
        return
      }

      var nextWhen = ({})
      var nextChecked = ({})
      var lines = guardProc.collected.split("\n")
      for (var i = 0; i < lines.length; i++) {
        var line = lines[i].trim()
        if (!line) continue
        var colon = line.lastIndexOf(":")
        if (colon < 0) continue
        var value = line.substring(colon + 1) === "1"
        var rest = line.substring(0, colon)
        var tagAt = rest.lastIndexOf(":")
        if (tagAt < 0) continue
        var id = rest.substring(0, tagAt)
        var tag = rest.substring(tagAt + 1)
        if (tag === "w") nextWhen[id] = value
        else if (tag === "c") nextChecked[id] = value
      }
      // Rebuilding drops and recreates every row, so the skins replay their
      // entrance animation and the launcher looks like it blinked out and
      // came back. Guards almost always answer the same thing they answered
      // last open, so only pay for it when something actually moved.
      var changed = !MenuModel.sameGuardResults(root.whenResults, nextWhen)
        || !MenuModel.sameGuardResults(root.checkedResults, nextChecked)
      root.whenResults = nextWhen
      root.checkedResults = nextChecked
      if (root.opened && changed) root.rebuildDisplay()
      // Run the evaluation that had to stand aside. Deferred by a turn so the
      // process is settled before its command is set again.
      if (root.guardsPending) Qt.callLater(function() { root.evaluateGuards() })
    }
  }
  // скин может попросить подержать окно после закрытия — доиграть свою анимацию (LiquidView: капля втягивается в бар)
  readonly property bool skinHolding: root.skinActive && !!skinLoader.item && skinLoader.item.holding === true
  PanelWindow {
    id: panel
    visible: (root.opened || root.skinHolding) && root.rowsLoaded
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    WlrLayershell.namespace: "omarchy-menu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: root.opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    // пока скин доигрывает закрытие, клики проходят насквозь
    mask: root.opened ? null : emptyMask
    Region { id: emptyMask }

    // The card opens centered exactly as always. The first search keystroke
    // or submenu move freezes the top line where it currently sits — from
    // then on the card grows and shrinks downward instead of re-centering
    // on every resize, which made the menu jump around. The rows height is
    // frozen at the same moment, so the starting menu also caps how tall the
    // card may grow from there. Closing unfreezes both.
    property int cardTop: -1
    property int maxRowsHeight: -1
    readonly property int centeredTop: Math.max(Style.gapsOut, Math.round((height - root.cardHeight) / 2))
    readonly property int effectiveCardTop: cardTop >= 0 ? cardTop : centeredTop
    function freezeCardTop() {
      if (visible && cardTop < 0) {
        cardTop = effectiveCardTop
        maxRowsHeight = root.visibleRowsHeight
      }
    }
    onVisibleChanged: if (!visible) { cardTop = -1; maxRowsHeight = -1 }

    Rectangle {
      anchors.fill: parent
      // The constellation floats on this wash; every other skin paints its own
      // scene and reads the backdrop setting itself.
      color: root.skinActive ? (root.constellationActive ? Util.alpha(Commons.Color.background, skinConfig.backdrop) : "transparent") : root.scrim
      Behavior on color { ColorAnimation { duration: 180 } }
    }

    MouseArea {
      anchors.fill: parent
      onClicked: root.cancel()
    }

    BorderSurface {
      id: card
      visible: !root.skinActive
      width: root.cardWidth
      height: Math.min(root.cardHeight, panel.height - Style.gapsOut - panel.effectiveCardTop)
      radius: root.cornerRadius
      anchors.horizontalCenter: parent.horizontalCenter
      y: panel.effectiveCardTop
      color: root.background
      borderSpec: root.borderSpec
      padding: root.contentMargin

      MouseArea { anchors.fill: parent; onClicked: {} }

      Column {
        anchors.fill: parent
        anchors.topMargin: card.contentTopInset
        anchors.rightMargin: card.contentRightInset
        anchors.bottomMargin: card.contentBottomInset
        anchors.leftMargin: card.contentLeftInset
        spacing: root.contentSpacing

        Rectangle {
          width: parent.width
          height: root.headerHeight
          radius: root.cornerRadius
          color: "transparent"

          Text {
            textFormat: Text.PlainText
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: root.filterText || (root.dmenuActive ? (root.dmenuPrompt + "…") : ((root.item(root.activeMenu) ? (root.item(root.activeMenu).title || root.item(root.activeMenu).label) : "Go") + "…"))
            color: root.foreground
            opacity: root.filterText ? 1 : 0.58
            font.family: root.fontFamily
            font.pixelSize: Style.font.heading
            elide: Text.ElideRight
          }

        }

        Item {
          width: parent.width
          height: root.visibleRowsHeight

          ListView {
            id: resultList
            anchors.fill: parent
            // Detached while a skin draws: its rows would load app icons on
            // the image thread while the skin loads the same icons on the GUI
            // thread, and that race aborts Quickshell inside QIcon::pixmap.
            model: root.skinActive ? null : displayModel
            clip: true
            spacing: root.rowSpacing
            boundsBehavior: Flickable.StopAtBounds

            section.property: "section"
            section.criteria: ViewSection.FullString
            section.delegate: Item {
              required property string section

              width: ListView.view.width
              height: section === "drilldown" ? root.dividerHeight : 0
              visible: section === "drilldown"

              Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: Style.space(4)
                anchors.right: parent.right
                anchors.rightMargin: Style.space(4)
                anchors.verticalCenter: parent.verticalCenter
                height: Style.spacing.hairline
                color: Util.alpha(root.foreground, 0.2)
              }
            }

            delegate: BorderSurface {
              id: row
              required property int index
              required property string itemId
              required property string kind
              required property string icon
              required property string iconFont
              required property string appIcon
              required property string appId
              required property string label
              required property string target
              required property string detail
              required property string path
              required property string action
              required property int childCount

              readonly property bool hasCursor: root.cursorActive && row.index === root.selectedIndex
              readonly property bool isApp: row.kind === "app"
              readonly property bool hasIcon: row.icon.length > 0 || row.isApp

              width: ListView.view.width
              height: root.rowHeightForDetail(row.detail)
              radius: root.cornerRadius
              color: row.hasCursor ? root.selectedBackground : "transparent"
              borderSpec: row.hasCursor ? root.selectedBorderSpec : Border.none()

              Rectangle {
                visible: false
                width: Style.space(4)
                height: parent.height - Style.space(18)
                radius: Math.min(root.cornerRadius, Style.space(4))
                color: root.selectedBackground
                anchors.left: parent.left
                anchors.leftMargin: root.rowReservedBorderLeft + Style.space(8)
                anchors.verticalCenter: parent.verticalCenter
              }

              Text {
                id: iconText
                textFormat: Text.PlainText
                visible: row.hasIcon && !row.isApp
                text: row.icon
                color: row.hasCursor ? root.selectedText : root.foreground
                font.family: row.iconFont.length > 0 ? row.iconFont : root.fontFamily
                font.pixelSize: Style.font.iconLarge
                width: Style.space(36)
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                anchors.left: parent.left
                anchors.leftMargin: root.rowReservedBorderLeft + Style.space(8)
                y: contentColumn.y + labelText.y + (labelText.height - height) / 2
              }

              Image {
                id: appIconImage
                visible: row.isApp
                width: Style.font.iconLarge
                height: Style.font.iconLarge
                fillMode: Image.PreserveAspectFit
                // Decode at physical pixels — a logical-size decode leaves
                // PNG icons upscaled and blurry on HiDPI displays.
                sourceSize.width: width * Screen.devicePixelRatio
                sourceSize.height: height * Screen.devicePixelRatio
                source: row.isApp ? root.appIconSource(row.appIcon) : ""
                asynchronous: true
                anchors.left: parent.left
                anchors.leftMargin: root.rowReservedBorderLeft + Style.space(8) + (Style.space(36) - width) / 2
                y: contentColumn.y + labelText.y + (labelText.height - height) / 2
              }

              Column {
                id: contentColumn
                anchors.left: row.hasIcon ? iconText.right : parent.left
                anchors.leftMargin: row.hasIcon ? Style.space(6) : root.rowReservedBorderLeft + Style.space(18)
                anchors.right: trail.left
                anchors.rightMargin: Style.space(6)
                anchors.verticalCenter: parent.verticalCenter
                spacing: Style.space(3)

                Text {
                  id: labelText
                  textFormat: Text.PlainText
                  width: parent.width
                  text: row.label
                  color: row.hasCursor ? root.selectedText : root.foreground
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.heading
                  font.weight: Font.Medium
                  elide: Text.ElideRight
                }

                Text {
                  textFormat: Text.PlainText
                  width: parent.width
                  text: row.detail
                  visible: (root.filterText || row.kind === "dmenu") && row.detail.length > 0
                  color: root.foreground
                  opacity: 0.52
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.bodySmall
                  elide: Text.ElideRight
                }
              }

              Row {
                id: trail
                width: Style.space(14)
                anchors.right: parent.right
                anchors.rightMargin: root.rowReservedBorderRight + Style.space(8)
                y: contentColumn.y + labelText.y + (labelText.height - height) / 2
                spacing: 0

                Text {
                  textFormat: Text.PlainText
                  visible: false
                  text: row.childCount
                  color: root.foreground
                  opacity: 0.45
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.body
                  anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                  textFormat: Text.PlainText
                  text: row.kind === "menu" || row.kind === "link" ? "›" : ""
                  color: row.hasCursor ? root.selectedText : root.foreground
                  opacity: row.kind === "menu" || row.kind === "link" ? 0.36 : 0
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.heading
                  font.weight: Font.Normal
                  anchors.verticalCenter: parent.verticalCenter
                }
              }

              MouseArea {
                id: mouseArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: root.selectFromPointer(row.index, row, {
                  x: mouseArea.mouseX,
                  y: mouseArea.mouseY
                })
                onPositionChanged: function(mouse) {
                  root.selectFromPointer(row.index, row, mouse)
                }
                onClicked: {
                  root.cursorActive = true
                  root.selectedIndex = row.index
                  root.activateIndex(row.index, true)
                }
              }
            }
          }

          // Scroll scrims. The clipped row already marks the fold at rest;
          // these keep both edges honest once the list has been scrolled,
          // when content hides above the card top as well as below. Strength
          // tracks the distance still hidden past each edge rather than
          // animating on a clock, so a programmatic jump — wrapping from the
          // last row back to the first — lands with the fade already applied.
          Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: Math.min(Style.space(28), parent.height / 2)
            visible: opacity > 0
            opacity: resultList.contentHeight > resultList.height
              ? Math.max(0, Math.min(1, (resultList.contentY - resultList.originY) / height))
              : 0
            gradient: Gradient {
              GradientStop { position: 0; color: root.background }
              GradientStop { position: 1; color: Util.alpha(root.background, 0) }
            }
          }

          Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Math.min(Style.space(28), parent.height / 2)
            visible: opacity > 0
            opacity: resultList.contentHeight > resultList.height
              ? Math.max(0, Math.min(1, (resultList.originY + resultList.contentHeight - resultList.height - resultList.contentY) / height))
              : 0
            gradient: Gradient {
              GradientStop { position: 0; color: Util.alpha(root.background, 0) }
              GradientStop { position: 1; color: root.background }
            }
          }

          Column {
            anchors.centerIn: parent
            spacing: Style.space(8)
            visible: displayModel.count === 0 && root.mode !== "input"

            Text {
              text: "󰈉"
              color: root.selectedText
              opacity: 0.8
              font.family: root.fontFamily
              font.pixelSize: Style.font.displayLarge
              horizontalAlignment: Text.AlignHCenter
              width: Style.space(320)
            }

            Text {
              textFormat: Text.PlainText
              text: root.filterText ? "No matches for “" + root.filterText + "”" : "Nothing here yet"
              color: root.foreground
              opacity: 0.7
              font.family: root.fontFamily
              font.pixelSize: Style.font.title
              horizontalAlignment: Text.AlignHCenter
              width: Style.space(320)
            }
          }
        }

        Item {
          width: parent.width
          height: 0
        }
      }
    }

    // Only the active skin is instantiated. Keeping two alive meant two sets
    // of themed-icon loads racing on the image thread, which aborts Quickshell
    // inside QIcon::pixmap.
    Loader {
      id: skinLoader
      anchors.fill: parent
      active: root.skinActive
      source: root.skinActive ? skinConfig.fileFor(root.skin) : ""

      // Every skin extends SkinBase, so one wiring serves them all.
      onLoaded: {
        var view = skinLoader.item
        view.theme = themePalette
        view.variant = Qt.binding(function() { return skinConfig.variantFor(root.skin) })
        view.rowModel = displayModel
        view.iconResolver = function(icon) { return root.appIconSource(icon) }
        view.selectedIndex = Qt.binding(function() { return root.selectedIndex })
        view.cursorActive = Qt.binding(function() { return root.cursorActive })
        view.burst = Qt.binding(function() { return root.burst })
        view.title = Qt.binding(function() { return root.skinTitle })
        view.subtitle = Qt.binding(function() { return root.skinSubtitle })
        view.query = Qt.binding(function() { return root.filterText })
        view.backdrop = Qt.binding(function() { return skinConfig.backdrop })
        view.foreground = Qt.binding(function() { return root.foreground })
        view.accent = Qt.binding(function() { return Commons.Color.accent })
        view.background = Qt.binding(function() { return Commons.Color.background })
        view.fontFamily = Qt.binding(function() { return root.fontFamily })
        view.revision = Qt.binding(function() { return root.layoutSerial })
        if (view.cameFrom !== undefined) view.cameFrom = Qt.binding(function() { return root.cameFrom })
        view.live = Qt.binding(function() { return root.opened })
        if (typeof view.wired === "function") view.wired()
        view.selectRequested.connect(function(index) {
          root.cursorActive = true
          root.selectedIndex = index
        })
        view.activated.connect(function(index) {
          root.cursorActive = true
          root.selectedIndex = index
          root.activateFromSkin(index)
        })
        view.dismissRequested.connect(function() { root.cancel() })
        // вкладки скина (modern): открыть раздел, вписать префикс, выполнить команду
        if (view.menuRequested) view.menuRequested.connect(function(id) { root.setFilter(""); root.setActiveMenu(id, id !== "root") })
        if (view.filterRequested) view.filterRequested.connect(function(text) { root.setFilter(text) })
        if (view.runRequested) view.runRequested.connect(function(cmd) { root.cancel(); Quickshell.execDetached(cmd) })
        view.backRequested.connect(function() { if (!root.goBack()) root.cancel() })
      }
    }

    Item {
      id: keyCatcher
      anchors.fill: parent
      z: root.deleteConfirmOpen ? 20 : 0
      focus: true

      Keys.priority: Keys.BeforeItem
      Keys.onPressed: function(event) {
        if (root.deleteConfirmOpen) {
          if (deleteConfirm.handleKey(event)) event.accepted = true
          return
        }

        // скин со своими клавишами (wired — vim-режимы insert / normal / visual): keys(event) → true — клавиша его
        if (root.skinActive && skinLoader.item && typeof skinLoader.item.keys === "function" && skinLoader.item.keys(event)) {
          event.accepted = true
          return
        }

        if (event.key === Qt.Key_Delete) {
          root.requestDeleteSelected()
          event.accepted = true
        } else if (event.key === Qt.Key_Escape) {
          if (root.filterText) root.setFilter("")
          else root.cancel()
          event.accepted = true
        } else if (skinLoader.item && skinLoader.item.digitLaunch === true && !root.filterText
                   && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
                   && event.key >= Qt.Key_1 && event.key <= Qt.Key_9 && event.key - Qt.Key_1 < displayModel.count) {
          // скин «нумерованное меню» (crt): цифра при пустой строке — сразу запустить строку с этим номером
          root.cursorActive = true
          root.selectedIndex = event.key - Qt.Key_1
          root.activateFromSkin(event.key - Qt.Key_1)
          event.accepted = true
        } else if (Util.editsFilter(event, root.filterText)) {
          root.setFilter(Util.editedFilter(event, root.filterText))
          event.accepted = true
        } else if ((event.key === Qt.Key_Backspace || (event.key === Qt.Key_Left && !root.spatialSkin)) && !root.filterText) {
          root.goBack()
          event.accepted = true
        } else if (event.key === Qt.Key_Tab && skinLoader.item && skinLoader.item.tabCmd === true) {
          // скин с «режимами строки» (space: ~/run ↔ ~/cmd): Tab — включить / снять префикс команд «>»
          var ft = root.filterText.replace(/^\s+/, "")
          root.setFilter(ft.charAt(0) === ">" ? ft.slice(1) : ">" + ft)
          event.accepted = true
        } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
          root.select((event.modifiers & Qt.ShiftModifier) ? -1 : 1)
          event.accepted = true
        } else if ((event.modifiers & Qt.ControlModifier) && !(event.modifiers & (Qt.AltModifier | Qt.MetaModifier))
                   && (event.key === Qt.Key_H || event.key === Qt.Key_J || event.key === Qt.Key_K || event.key === Qt.Key_L)) {
          // Vim keys on Ctrl, so bare letters stay the search: J/K go along
          // (round the ring on radial skins), H/L go across (pages, or back
          // and into a submenu on plain lists).
          root.vimKey(event.key)
          event.accepted = true
        } else if (root.radialSkin && (event.key === Qt.Key_Up || event.key === Qt.Key_Down)) {
          root.cursorActive = true
          skinLoader.item.ringStep(event.key === Qt.Key_Up ? -1 : 1)
          event.accepted = true
        } else if (root.radialSkin && (event.key === Qt.Key_Left || event.key === Qt.Key_Right)) {
          root.cursorActive = true
          var across = event.key === Qt.Key_Left ? -1 : 1
          if (!skinLoader.item.pageStep(across)) skinLoader.item.ringStep(across)
          event.accepted = true
        } else if (root.pagedSkin && (event.key === Qt.Key_PageUp || event.key === Qt.Key_PageDown)) {
          root.cursorActive = true
          skinLoader.item.pageStep(event.key === Qt.Key_PageUp ? -1 : 1)
          event.accepted = true
        } else if ((event.key === Qt.Key_Home || event.key === Qt.Key_End) && displayModel.count > 0 && !root.dmenuActive) {
          root.cursorActive = true
          root.selectedIndex = event.key === Qt.Key_Home ? 0 : displayModel.count - 1
          root.revealCursor()
          event.accepted = true
        } else if (root.spatialSkin && (event.key === Qt.Key_Up || event.key === Qt.Key_Down || event.key === Qt.Key_Left || event.key === Qt.Key_Right)) {
          // There is no "row above" in a star field or a tile board, so arrows
          // travel by direction instead of by list order.
          root.cursorActive = true
          skinLoader.item.navigate(event.key === Qt.Key_Left ? -1 : (event.key === Qt.Key_Right ? 1 : 0),
                                     event.key === Qt.Key_Up ? -1 : (event.key === Qt.Key_Down ? 1 : 0))
          event.accepted = true
        } else if (event.key === Qt.Key_Up) {
          root.select(-1)
          event.accepted = true
        } else if (event.key === Qt.Key_Down) {
          root.select(1)
          event.accepted = true
        } else if (root.skinActive && (event.modifiers & Qt.AltModifier) && event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
          // Skins number their rows (the CRT's ordinals, the quickapps ring
          // slots), so the numbers may as well be live. Paged skins count
          // from the first row on screen.
          var slot = event.key - Qt.Key_1 + (skinLoader.item && skinLoader.item.pageStart ? skinLoader.item.pageStart : 0)
          if (slot < displayModel.count) {
            root.cursorActive = true
            root.selectedIndex = slot
            root.activateFromSkin(slot)
          }
          event.accepted = true
        } else if (event.key === Qt.Key_PageUp) {
          root.select(-6)
          event.accepted = true
        } else if (event.key === Qt.Key_PageDown) {
          root.select(6)
          event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Right) {
          if (root.skinActive && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
              && skinLoader.item && typeof skinLoader.item.handleEnter === "function"
              && skinLoader.item.handleEnter()) {
            event.accepted = true
            return
          }
          if (root.dmenuActive) {
            if (root.mode === "input") root.applyDmenuSelection(root.filterText)
            else if (displayModel.count > 0) root.activateIndex(root.cursorActive ? root.selectedIndex : 0)
          } else if (root.cursorActive) {
            if (root.skinActive) root.activateFromSkin(root.selectedIndex)
            else root.activateIndex(root.selectedIndex)
          } else if (displayModel.count > 0) root.cursorActive = true
          event.accepted = true
        } else if (event.text && event.text.length === 1 && event.text.charCodeAt(0) >= 32 && event.text.charCodeAt(0) !== 127 && (event.modifiers === Qt.NoModifier || event.modifiers === Qt.ShiftModifier)) {
          root.setFilter(root.filterText + event.text)
          event.accepted = true
        }
      }

      ConfirmDialog {
        id: deleteConfirm

        anchors.fill: parent
        opened: root.deleteConfirmOpen
        z: 10
        message: "Do you want to uninstall " + ((root.deleteTarget && root.deleteTarget.label) || "") + "?"
        confirmText: "Uninstall"
        background: root.background
        foreground: root.foreground
        scrim: root.scrim
        selectedBackground: root.selectedBackground
        selectedText: root.selectedText
        fontFamily: root.fontFamily
        cornerRadius: root.cornerRadius
        onCanceled: root.cancelDelete()
        onConfirmed: root.confirmDelete()
      }
    }
  }
}

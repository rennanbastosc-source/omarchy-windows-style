import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Windows-style Alt+Tab. Hyprland binds ALT+TAB / ALT+SHIFT+TAB to next() /
// prev() and the release of Alt to commit(). A quick tap switches straight to
// the previous window; holding Alt shows every window from every workspace,
// most recently used first.
Item {
  id: root

  property var shell: null
  property var manifest: null

  property bool active: false      // a switch is in progress (Alt held)
  property bool shown: false       // the overlay is visible
  property bool loading: false
  property bool commitPending: false
  property int pendingSteps: 0
  property int selectedIndex: 0
  property var windows: []

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  property color background: Commons.Color.menu.background
  property color foreground: Commons.Color.menu.text
  property color border: Commons.Color.menu.border
  property var borderSpec: Border.surfaceSpec("menu", "border", border, Math.max(1, Style.space(2)))
  property color selectedBackground: Commons.Color.menu.selectedBackground
  property color selectedText: Commons.Color.menu.selectedText
  property string fontFamily: Style.font.menuFamily

  readonly property int thumbWidth: Style.space(220)
  readonly property int thumbHeight: Style.space(138)
  readonly property int tilePadding: Style.space(10)
  readonly property int tileWidth: thumbWidth + tilePadding * 2
  readonly property int tileHeight: thumbHeight + tilePadding * 3 + Style.font.body * 2 + Style.space(6)

  // Tira emojis e símbolos do título (o ✳ e o ◐ que o Claude Code põe, um 🐍...).
  // Eles vêm da fonte de emoji, e com a Noto 3D a linha do Qt fica com uns 200px
  // de altura: a legenda saía do quadro e caía em cima da fileira de baixo.
  function cleanTitle(title, appClass) {
    var t = String(title || "").replace(/[\u2190-\u2BFF\uFE0F\u200D\u20E3]|[\uD83C-\uD83E][\uDC00-\uDFFF]/g, "").replace(/\s+/g, " ").trim()
    return (t || String(appClass || "")).slice(0, 300)
  }

  function normalizeAddress(address) {
    var a = String(address || "").trim().toLowerCase()
    if (a && a.indexOf("0x") !== 0) a = "0x" + a
    return a
  }

  function toplevelFor(address) {
    var wanted = normalizeAddress(address)
    var values = Hyprland.toplevels.values
    for (var i = 0; i < values.length; i++) {
      if (normalizeAddress(values[i].address) === wanted) return values[i]
    }
    return null
  }

  function iconFor(appClass) {
    var entry = DesktopEntries.heuristicLookup(appClass)
    var candidates = [entry ? entry.icon : "", appClass, String(appClass || "").toLowerCase()]
    for (var i = 0; i < candidates.length; i++) {
      if (!candidates[i]) continue
      var themed = Quickshell.iconPath(candidates[i], true)
      if (themed.length > 0) return themed
    }
    return Quickshell.iconPath("application-x-executable", true)
  }

  function step(delta) {
    if (!root.active) {
      root.active = true
      root.loading = true
      root.commitPending = false
      root.pendingSteps = delta
      root.windows = []
      clients.running = true
      showDelay.restart()
      return
    }
    if (root.loading) {
      root.pendingSteps += delta
      return
    }
    var count = root.windows.length
    if (count === 0) return
    root.selectedIndex = ((root.selectedIndex + delta) % count + count) % count
  }

  function applyClients(raw) {
    var list = []
    try { list = JSON.parse(raw) } catch (e) { list = [] }
    if (!Array.isArray(list)) list = []
    var out = []
    for (var i = 0; i < list.length && out.length < 64; i++) {
      var c = list[i]
      if (!c || !c.mapped || !c.address) continue
      var wsName = c.workspace && c.workspace.name ? String(c.workspace.name) : ""
      var minimized = wsName === "special:minimized"
      // Skip other scratchpads (special workspaces) other than minimized windows.
      if (wsName.indexOf("special:") === 0 && !minimized) continue
      out.push({
        address: normalizeAddress(c.address),
        appClass: String(c["class"] || c.initialClass || "").slice(0, 200),
        title: root.cleanTitle(c.title, c["class"]),
        workspace: wsName.slice(0, 40),
        workspaceId: c.workspace && typeof c.workspace.id === "number" ? c.workspace.id : -1,
        fullscreen: typeof c.fullscreen === "number" ? c.fullscreen : 0,
        minimized: minimized,
        history: typeof c.focusHistoryID === "number" ? c.focusHistoryID : 9999
      })
    }
    out.sort(function(a, b) { return a.history - b.history })
    root.windows = out
    root.loading = false

    var count = out.length
    if (count === 0) {
      root.finish()
      return
    }
    // Start on the current window, then apply the Tab presses so far.
    var steps = root.pendingSteps
    root.selectedIndex = count === 1 ? 0 : ((steps % count) + count) % count
    if (root.commitPending) root.commit()
  }

  function commit() {
    if (!root.active) return
    if (root.loading) {
      root.commitPending = true
      return
    }
    var target = root.windows[root.selectedIndex]
    var wasShown = root.shown
    root.finish()
    if (!target) return
    // Let the overlay give the keyboard back before moving focus.
    if (wasShown) {
      root.pendingFocus = target
      focusDelay.restart()
    } else {
      focusWindow(target)
    }
  }

  function cancel() {
    root.finish()
  }

  function finish() {
    showDelay.stop()
    root.active = false
    root.shown = false
    root.loading = false
    root.commitPending = false
    root.pendingSteps = 0
  }

  // Each window keeps the size and maximized state the user left it at. A
  // plain focus already lays the chosen window over a maximized one, but
  // Hyprland can hand the maximized state over on focus
  // (misc:on_focus_under_fullscreen), swapping sizes. So the states seen when
  // Alt+Tab opened are checked again right after the switch and put back.
  property var expectedStates: ({})   // address -> fullscreen mode
  property string lastTarget: ""

  function modeName(mode) { return mode === 2 ? "fullscreen" : "maximized" }

  function focusWindow(win) {
    if (!/^0x[0-9a-f]+$/.test(win.address)) return
    var target = "window = \"address:" + win.address + "\""
    if (win.minimized) {
      var monitor = Hyprland.focusedMonitor
      var workspaceId = monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : -1
      if (workspaceId >= 1)
        Hyprland.dispatch("hl.dsp.window.move({ workspace = \"" + workspaceId + "\", " + target + " })")
    }

    var states = {}
    for (var i = 0; i < root.windows.length; i++)
      states[root.windows[i].address] = root.windows[i].fullscreen
    root.expectedStates = states
    root.lastTarget = win.address

    Hyprland.dispatch("hl.dsp.focus({ " + target + " })")
    Hyprland.dispatch("hl.dsp.window.alter_zorder({ mode = \"top\", " + target + " })")
    verifyDelay.restart()
  }

  function restoreStates(raw) {
    var list = []
    try { list = JSON.parse(raw) } catch (e) { return }
    if (!Array.isArray(list)) return
    var changed = false
    for (var i = 0; i < list.length; i++) {
      var c = list[i]
      if (!c || !c.address) continue
      var address = normalizeAddress(c.address)
      if (!/^0x[0-9a-f]+$/.test(address)) continue
      // Minimized meanwhile (minimize-fullscreen.lua): leave it be.
      if (c.workspace && String(c.workspace.name).indexOf("special:") === 0) continue
      var want = root.expectedStates[address]
      var have = typeof c.fullscreen === "number" ? c.fullscreen : 0
      if (want === undefined || want === have) continue
      var w = "window = \"address:" + address + "\""
      if (have > 0)
        Hyprland.dispatch("hl.dsp.window.fullscreen({ mode = \"" + modeName(have) + "\", action = \"unset\", " + w + " })")
      if (want > 0)
        Hyprland.dispatch("hl.dsp.window.fullscreen({ mode = \"" + modeName(want) + "\", action = \"set\", " + w + " })")
      changed = true
    }
    if (changed && root.lastTarget) {
      var t = "window = \"address:" + root.lastTarget + "\""
      Hyprland.dispatch("hl.dsp.focus({ " + t + " })")
      Hyprland.dispatch("hl.dsp.window.alter_zorder({ mode = \"top\", " + t + " })")
    }
    root.expectedStates = ({})
  }

  property var pendingFocus: null

  Timer {
    id: focusDelay
    interval: 40
    repeat: false
    onTriggered: {
      if (root.pendingFocus) root.focusWindow(root.pendingFocus)
      root.pendingFocus = null
    }
  }

  Timer {
    id: verifyDelay
    interval: 120
    repeat: false
    onTriggered: verify.running = true
  }

  Process {
    id: verify
    command: ["hyprctl", "clients", "-j"]
    stdout: StdioCollector {
      onStreamFinished: root.restoreStates(text)
    }
  }

  // A quick tap never flashes the overlay.
  Timer {
    id: showDelay
    interval: 50
    repeat: false
    onTriggered: {
      if (!root.active) return
      Hyprland.refreshToplevels()
      root.shown = true
      Qt.callLater(function() { keyCatcher.forceActiveFocus() })
    }
  }

  Process {
    id: clients
    command: ["hyprctl", "clients", "-j"]
    stdout: StdioCollector {
      onStreamFinished: root.applyClients(text)
    }
    onExited: function(code) {
      if (code !== 0 && root.loading) root.finish()
    }
  }

  IpcHandler {
    target: "rennanbastosc.alttab"
    function next(): void { root.step(1) }
    function prev(): void { root.step(-1) }
    function commit(): void { root.commit() }
    function cancel(): void { root.cancel() }
  }

  // Atalhos globais: o Hyprland avisa o plugin direto, sem abrir um processo
  // omarchy-shell a cada tecla (~65 ms cada), e os avisos chegam na ordem.
  // hypr/alttab-bindings.lua liga Alt+Tab, Alt+Shift+Tab e o soltar do Alt a eles.
  GlobalShortcut {
    appid: "rennanbastosc-alttab"
    name: "next"
    description: "Alt+Tab: next window"
    onPressed: root.step(1)
  }

  GlobalShortcut {
    appid: "rennanbastosc-alttab"
    name: "prev"
    description: "Alt+Tab: previous window"
    onPressed: root.step(-1)
  }

  GlobalShortcut {
    appid: "rennanbastosc-alttab"
    name: "commit"
    description: "Alt+Tab: switch to the selected window"
    onPressed: root.commit()
  }

  OverlayWindow {
    id: panel
    shown: root.shown
    WlrLayershell.namespace: "rennanbastosc-alttab"

    MouseArea {
      anchors.fill: parent
      onClicked: root.cancel()
    }

    BorderSurface {
      id: card
      anchors.centerIn: parent
      radius: Style.cornerRadius
      color: root.background
      borderSpec: root.borderSpec
      padding: Style.spacing.panelPadding
      width: Math.min(panel.width - Style.gapsOut * 4,
                      Math.max(Style.space(320), flow.implicitWidth))
             + card.contentLeftInset + card.contentRightInset
      height: Math.min(panel.height - Style.gapsOut * 4,
                       (root.windows.length === 0 ? Style.space(80) : flow.implicitHeight))
              + card.contentTopInset + card.contentBottomInset

      MouseArea { anchors.fill: parent; onClicked: {} }

      Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true
        Keys.priority: Keys.BeforeItem
        Keys.onReleased: function(event) {
          if (event.key === Qt.Key_Alt || event.key === Qt.Key_Meta) {
            root.commit()
            event.accepted = true
          }
        }
        Keys.onPressed: function(event) {
          if (event.key === Qt.Key_Escape) { root.cancel(); event.accepted = true }
          else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) { root.commit(); event.accepted = true }
          else if (event.key === Qt.Key_Backtab) { root.step(-1); event.accepted = true }
          else if (event.key === Qt.Key_Tab) { root.step((event.modifiers & Qt.ShiftModifier) ? -1 : 1); event.accepted = true }
          else if (Util.readingKey(event) === Qt.Key_Left) { root.step(-1); event.accepted = true }
          else if (Util.readingKey(event) === Qt.Key_Right) { root.step(1); event.accepted = true }
        }
      }

      Text {
        anchors.centerIn: parent
        visible: !root.loading && root.windows.length === 0
        textFormat: Text.PlainText
        text: strings.t("empty")
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.title
      }

      Flickable {
        anchors.fill: parent
        anchors.topMargin: card.contentTopInset
        anchors.rightMargin: card.contentRightInset
        anchors.bottomMargin: card.contentBottomInset
        anchors.leftMargin: card.contentLeftInset
        contentHeight: flow.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Flow {
          id: flow
          readonly property int perRow: Math.max(1, Math.floor((panel.width - Style.gapsOut * 4 + spacing) / (root.tileWidth + spacing)))
          width: Math.min(root.windows.length, perRow) * (root.tileWidth + spacing) - spacing
          anchors.horizontalCenter: parent.horizontalCenter
          spacing: Style.space(8)

          Repeater {
            model: root.shown ? root.windows : []

            delegate: Rectangle {
              id: tile
              required property int index
              required property var modelData
              readonly property bool selected: index === root.selectedIndex
              readonly property var toplevel: root.toplevelFor(modelData.address)

              width: root.tileWidth
              height: root.tileHeight
              radius: Style.cornerRadius
              color: selected ? root.selectedBackground : "transparent"

              Item {
                id: thumb
                x: root.tilePadding
                y: root.tilePadding
                width: root.thumbWidth
                height: root.thumbHeight

                ScreencopyView {
                  id: preview
                  anchors.centerIn: parent
                  readonly property real ratio: sourceSize.height > 0 ? sourceSize.width / sourceSize.height : 16 / 10
                  width: Math.min(parent.width, parent.height * ratio)
                  height: width / ratio
                  captureSource: tile.toplevel && tile.toplevel.wayland ? tile.toplevel.wayland : null
                  live: false
                  paintCursor: false
                  visible: hasContent
                }

                Image {
                  anchors.centerIn: parent
                  visible: !preview.hasContent
                  source: root.iconFor(tile.modelData.appClass)
                  sourceSize.width: Style.space(64)
                  sourceSize.height: Style.space(64)
                  width: Style.space(64)
                  height: Style.space(64)
                  asynchronous: true
                }
              }

              Row {
                id: label
                x: root.tilePadding
                y: thumb.y + thumb.height + root.tilePadding
                width: root.thumbWidth
                spacing: Style.space(6)

                Image {
                  id: appIcon
                  source: root.iconFor(tile.modelData.appClass)
                  sourceSize.width: Style.font.body * 2
                  sourceSize.height: Style.font.body * 2
                  width: Style.font.body * 2
                  height: Style.font.body * 2
                  asynchronous: true
                }

                Column {
                  width: label.width - appIcon.width - label.spacing
                  // Altura fixa e corte: proteção caso algum emoji escape do
                  // cleanTitle() e faça a linha crescer (ver cleanTitle).
                  Text {
                    width: parent.width
                    height: Math.ceil(Style.font.body * 1.35)
                    clip: true
                    textFormat: Text.PlainText
                    text: tile.modelData.title
                    elide: Text.ElideRight
                    color: tile.selected ? root.selectedText : root.foreground
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.body
                  }
                  Text {
                    width: parent.width
                    textFormat: Text.PlainText
                    text: tile.modelData.minimized ? strings.t("minimized") : strings.t("workspace").arg(tile.modelData.workspace)
                    elide: Text.ElideRight
                    opacity: 0.6
                    color: tile.selected ? root.selectedText : root.foreground
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.body * 0.85
                  }
                }
              }

              MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                  root.selectedIndex = tile.index
                  root.commit()
                }
              }
            }
          }
        }
      }
    }
  }
}

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "../components"
import "../services"

PanelWindow {
  id: launcherWindow
    
  visible: true
  implicitWidth: 480
  implicitHeight: 540
    
  anchors {
    bottom: true
  }

  margins {
    bottom: -16
  }
    
  color: "transparent"
    
  exclusionMode: ExclusionMode.Ignore
  
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  // ── State ──────────────────────────────────────────────
  property var filteredApps: []
  property bool isShowing: false

  // "select" | "apps" | "sessions"
  property string currentMode: "select"
  // 0 = Apps highlighted, 1 = Sessions highlighted
  property int modeSelectIndex: 0

  property var sessionsList: []
  property int sessionIndex: 0

  signal requestClose()

  property int currentWorkspace: 1

  Process {
    id: getWorkspace
    command: ["bash", Quickshell.shellDir + "/scripts/wm.sh", "active-workspace"]
    running: false
    stdout: StdioCollector {
        waitForEnd: true
        onStreamFinished: {
            try {
                var ws = JSON.parse(text)
                launcherWindow.currentWorkspace = ws.id
            } catch(e) {
                console.log("workspace parse error:", e)
            }
        }
    }
}

  // ── Sessions JSON loader ───────────────────────────────
  FileView {
    id: sessionsFile
    path: Quickshell.shellDir + "/config/sessions.json"
    watchChanges: true
    onFileChanged: reload()
    onTextChanged: {
        var raw = sessionsFile.text()
        if (!raw) return
        var trimmed = raw.trim()
        if (!trimmed.startsWith("[") || !trimmed.endsWith("]")) return
        try {
            launcherWindow.sessionsList = JSON.parse(trimmed)
        } catch(e) {
            console.log("parse error:", e)
        }
    }
  }


  // ── Visibility / reset ─────────────────────────────────
  onVisibleChanged: {
    if (visible) {
        isShowing = true
        // Sessions need Hyprland; elsewhere skip the mode selector
        currentMode = Compositor.hasSessions ? "select" : "apps"
        modeSelectIndex = 0
        sessionIndex = 0
        searchInput.text = ""
        updateFilteredApps()

        if (!Compositor.hasSessions) Qt.callLater(function() { searchInput.forceActiveFocus() })
        getWorkspace.running = false  // reset dulu
        getWorkspace.running = true   // baru jalankan lagi
    }
}

  // ── App helpers ────────────────────────────────────────
  function updateFilteredApps() {
    var query = searchInput.text.toLowerCase()
    var source = DesktopEntries.applications.values

    // deduplicate by name+exec
    var seen = {}
    var unique = source.filter(function(app) {
      var key = (app.name || "") + "|" + (app.execString || "")
      if (seen[key]) return false
      seen[key] = true
      return true
    })

    if (query === "") {
        filteredApps = unique
    } else {
      filteredApps = unique.filter(function(app) {
        return app.name.toLowerCase().includes(query) ||
          (app.description && app.description.toLowerCase().includes(query)) ||
          (app.genericName && app.genericName.toLowerCase().includes(query))
      })
    }
    appListView.currentIndex = 0
  }

  function launchApp(entry) {
    entry.execute()
    requestClose()
  }

  // ── Session launcher ───────────────────────────────────
  function launchSession(session) {
    var ws = launcherWindow.currentWorkspace
    Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + ws + " })"])
    var layout = session.layout || "master"
    Quickshell.execDetached(["hyprctl", "eval", 'hl.config({ general = { layout = "' + layout + '" } })'])
    if (layout === "master") {
        Quickshell.execDetached(["hyprctl", "eval", 'hl.config({ master = { new_status = "slave" } })'])
    }
    var launchedAddresses = []
    launchNext(session.apps, 0, ws, session, launchedAddresses)
    requestClose()
  }

  function launchNext(apps, index, ws, session, launchedAddresses) {
    if (index >= apps.length) {
        if (session.mfact && (session.layout || "master") === "master") {
            var finishTimer = Qt.createQmlObject('import QtQuick; Timer {}', launcherWindow)
            finishTimer.interval = 100
            finishTimer.repeat = false
            finishTimer.triggered.connect(function() {
                finishTimer.destroy()
                Quickshell.execDetached([
                  "bash", "-c",
                  "hyprctl dispatch 'hl.dsp.focus({ window = \"address:0x" + launchedAddresses[0] + "\" })'" +
                  " && sleep 0.02" +
                  " && hyprctl dispatch 'hl.dsp.layout(\"mfact -0.05\")'" +
                  " && sleep 0.02" +
                  " && hyprctl dispatch 'hl.dsp.layout(\"mfact " + session.mfact + "\")'"
                ])
            })
            finishTimer.start()
        }
        return
    }
    var app = apps[index]
    var launchTimer = Qt.createQmlObject('import QtQuick; Timer {}', launcherWindow)
    launchTimer.interval = app.delay || 0
    launchTimer.repeat = false
    launchTimer.triggered.connect(function() {
      launchTimer.destroy()
      var snapClass = app["class"] || app.exec.split(" ")[0]
      var watcher = Qt.createQmlObject('
          import Quickshell.Io
          Process { running: false }', launcherWindow)
      watcher.command = ["bash", "-c",
          "socat -t 15 - UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock | " +
          "while IFS= read -r line; do " +
          "if [[ \"$line\" == openwindow* ]]; then " +
          "DATA=\"${line#openwindow>>}\"; " +
          "ADDR=$(echo $DATA | cut -d',' -f1); " +
          "CLASS=$(echo $DATA | cut -d',' -f3); " +
          "if [[ \"$CLASS\" == \"" + snapClass + "\" ]]; then echo $ADDR; pkill -P $$ socat; break; fi; " +
          "fi; done"
      ]
      var watchOut = Qt.createQmlObject('import Quickshell.Io; StdioCollector { waitForEnd: true }', watcher)
      watcher.stdout = watchOut
      watcher.exited.connect(function() {
          var newAddr = watchOut.text.trim()
          if (newAddr) launchedAddresses.push(newAddr)
          watcher.destroy()
          launchNext(apps, index + 1, ws, session, launchedAddresses)
      })
      watcher.running = true
      Quickshell.execDetached([
          "hyprctl", "dispatch",
          "hl.dsp.exec_cmd(\"[workspace " + ws + "] " + app.exec + "\")"
      ])
    })
    launchTimer.start()
  }

  Connections {
    target: DesktopEntries.applications
    function onValuesChanged() { updateFilteredApps() }
  }

  // ══════════════════════════════════════════════════════
  //  TAMPILAN
  // ══════════════════════════════════════════════════════
  function openMode(i) {
    modeSelectIndex = i
    currentMode = i === 0 ? "apps" : "sessions"
    if (currentMode === "apps") searchInput.forceActiveFocus()
    else                        sessionFocus.forceActiveFocus()
  }

  Item {
    id: launcherBackground
    anchors { bottom: parent.bottom; bottomMargin: 28; horizontalCenter: parent.horizontalCenter }
    width: 450
    height: {
      if (currentMode === "select")   return 178
      if (currentMode === "sessions") return 78 + Math.max(1, Math.min(sessionsList.length, 5)) * 62
      return 130 + Math.max(1, Math.min(filteredApps.length, 6)) * 53
    }
    Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

    opacity: launcherWindow.visible ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

    transform: Translate {
      y: isShowing ? 0 : 550
      Behavior on y { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
    }

    PanelSurface {}

    // Kepala panel, dipakai bersama oleh mode Apps dan Sessions
    Item {
      id: header
      anchors { left: parent.left; right: parent.right; top: parent.top; margins: 18 }
      height: 28
      visible: currentMode !== "select"
      readonly property int count: currentMode === "sessions" ? sessionsList.length : filteredApps.length
      readonly property string title: count + (currentMode === "sessions" ? " session" : " app") + (count === 1 ? "" : "s")

      function back() {
        if (Compositor.hasSessions) currentMode = "select"
        else requestClose()
      }
      SvgIcon {
        id: backIcon
        anchors.verticalCenter: parent.verticalCenter
        source: Icons.url("chevron-right")
        rotation: 180
        size: 20
        color: backArea.containsMouse ? DeskTheme.accent : DeskTheme.ink
      }
      MouseArea {
        id: backArea
        anchors { fill: backIcon; margins: -5 }
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: header.back()
      }
      PanelTitle { x: 30; width: 150; anchors.verticalCenter: parent.verticalCenter; text: header.title }
      Text {
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        text: "↑↓ Navigate  •  Enter Launch  •  Esc Back"
        color: DeskTheme.ink
        font.family: "Josefin Sans"; font.pixelSize: 12
      }
    }

    // ── PILIH MODE ──────────────────────────────────────
    Item {
      id: selectView
      anchors { fill: parent; margins: 20 }
      visible: currentMode === "select"
      focus: currentMode === "select"

      Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Escape) {
          requestClose(); event.accepted = true
        } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Right || event.key === Qt.Key_Tab) {
          modeSelectIndex = modeSelectIndex === 0 ? 1 : 0
          event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
          launcherWindow.openMode(modeSelectIndex)
          event.accepted = true
        }
      }

      PanelTitle { width: parent.width; text: "What are we doing today?" }

      Row {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 92
        spacing: 10

        Repeater {
          model: [
            { label: "Apps",     desc: "Launch any app" },
            { label: "Sessions", desc: "Start a workflow" }
          ]
          delegate: Item {
            id: modeItem
            required property var modelData
            required property int index
            readonly property bool selected: modeSelectIndex === index
            readonly property color fg: selected ? DeskTheme.onPaper : DeskTheme.ink
            width: (parent.width - 10) / 2
            height: parent.height

            Rectangle {
              anchors.fill: parent
              visible: !modeItem.selected
              color: DeskTheme.card
              border.color: DeskTheme.line
              border.width: 1
            }
            PaperStrip { visible: modeItem.selected }

            Column {
              x: 42
              anchors.verticalCenter: parent.verticalCenter
              spacing: 2
              Text { text: modeItem.modelData.label; color: modeItem.fg; font.family: "Playfair Display"; font.pixelSize: 21 }
              Text { text: modeItem.modelData.desc; color: Qt.alpha(modeItem.fg, 0.75); font.family: "Josefin Sans"; font.pixelSize: 13 }
            }

            MouseArea {
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onEntered: modeSelectIndex = modeItem.index
              onClicked: launcherWindow.openMode(modeItem.index)
            }
          }
        }
      }
    }

    // ── APPS ────────────────────────────────────────────
    Item {
      anchors { fill: parent; margins: 18 }
      visible: currentMode === "apps"

      ListView {
        id: appListView
        anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 36; bottom: searchBox.top; bottomMargin: 10 }
        clip: true
        spacing: 3
        model: ScriptModel { values: filteredApps }
        highlightMoveDuration: 100
        boundsBehavior: Flickable.StopAtBounds

        Text {
          anchors.centerIn: parent
          visible: appListView.count === 0
          text: "No apps found"
          color: DeskTheme.inkDim
          font.family: "Playfair Display"; font.pixelSize: 14
        }

        delegate: Item {
          id: appRow
          required property var modelData
          required property int index
          readonly property bool selected: appListView.currentIndex === index
          readonly property color fg: selected ? DeskTheme.onPaper : DeskTheme.ink
          width: appListView.width
          height: 50

          Rectangle {
            anchors.fill: parent
            color: appArea.containsMouse ? DeskTheme.raised : "transparent"
            visible: !appRow.selected
          }
          PaperStrip { visible: appRow.selected }

          Image {
            id: rowIcon
            x: 16
            anchors.verticalCenter: parent.verticalCenter
            width: 32; height: 32
            source: {
              if (!modelData.icon) return "image://icon/application-x-executable"
              if (modelData.icon.startsWith("/")) return Qt.resolvedUrl(modelData.icon)
              var path = Quickshell.iconPath(modelData.icon, true)
              if (!path) return Qt.resolvedUrl(Quickshell.shellDir + "/assets/error.png")
              return path
            }
            sourceSize: Qt.size(32, 32)
            fillMode: Image.PreserveAspectFit
            onStatusChanged: {
              if (status === Image.Error) source = "image://icon/application-x-executable"
            }
          }
          Column {
            anchors { left: rowIcon.right; leftMargin: 14; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
            spacing: 1
            Text {
              width: parent.width; elide: Text.ElideRight
              text: appRow.modelData.name || ""
              color: appRow.fg
              font.family: "Playfair Display"; font.pixelSize: 15
            }
            Text {
              width: parent.width; elide: Text.ElideRight
              visible: text !== ""
              text: appRow.modelData.comment || appRow.modelData.genericName || ""
              color: Qt.alpha(appRow.fg, 0.72)
              font.family: "Josefin Sans"; font.pixelSize: 12
            }
          }
          MouseArea {
            id: appArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: launcherWindow.launchApp(appRow.modelData)
          }
        }
      }

      Rectangle {
        id: searchBox
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 38
        color: DeskTheme.card
        Rectangle {
          anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
          height: 2
          color: searchInput.activeFocus ? DeskTheme.accent : DeskTheme.line
        }

        Text {
          id: searchIcon
          x: 12
          anchors.verticalCenter: parent.verticalCenter
          text: "󰍉"
          color: DeskTheme.ink
          font.pixelSize: 19
        }

        TextInput {
          id: searchInput
          anchors { left: searchIcon.right; leftMargin: 12; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
          clip: true
          font.pixelSize: 16
          font.family: "Playfair Display"
          color: DeskTheme.ink
          selectionColor: DeskTheme.accent
          selectedTextColor: DeskTheme.onPaper

          onTextChanged: updateFilteredApps()

          Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Escape) {
              if (text !== "") {
                text = ""           // first Esc clears search
              } else {
                if (Compositor.hasSessions) currentMode = "select"  // second Esc goes back to mode select
                else requestClose()
              }
              event.accepted = true
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
              if (filteredApps.length > 0)
                launcherWindow.launchApp(filteredApps[appListView.currentIndex])
              event.accepted = true
            } else if (event.key === Qt.Key_Down) {
              if (appListView.currentIndex < filteredApps.length - 1) {
                appListView.currentIndex++
                appListView.positionViewAtIndex(appListView.currentIndex, ListView.Contain)
              }
              event.accepted = true
            } else if (event.key === Qt.Key_Up) {
              if (appListView.currentIndex > 0) {
                appListView.currentIndex--
                appListView.positionViewAtIndex(appListView.currentIndex, ListView.Contain)
              }
              event.accepted = true
            }
          }

          Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: searchInput.text === ""
            text: "Search apps..."
            color: DeskTheme.inkDim
            font: searchInput.font
          }
        }
      }
    }

    // ── SESSIONS ────────────────────────────────────────
    Item {
      anchors { fill: parent; margins: 18 }
      visible: currentMode === "sessions"

      Item {
        id: sessionFocus
        focus: currentMode === "sessions"

        Keys.onPressed: (event) => {
          if (event.key === Qt.Key_Escape) {
            currentMode = "select"; event.accepted = true
          } else if (event.key === Qt.Key_Down) {
            if (sessionIndex < sessionsList.length - 1) sessionIndex++
            sessionListView.positionViewAtIndex(sessionIndex, ListView.Contain)
            event.accepted = true
          } else if (event.key === Qt.Key_Up) {
            if (sessionIndex > 0) sessionIndex--
            sessionListView.positionViewAtIndex(sessionIndex, ListView.Contain)
            event.accepted = true
          } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (sessionsList.length > 0)
              launcherWindow.launchSession(sessionsList[sessionIndex])
            event.accepted = true
          }
        }
      }

      ListView {
        id: sessionListView
        anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 36; bottom: parent.bottom }
        clip: true
        spacing: 4
        currentIndex: sessionIndex
        model: ScriptModel { values: sessionsList }
        highlightMoveDuration: 100
        boundsBehavior: Flickable.StopAtBounds

        delegate: Item {
          id: sessionRow
          required property var modelData
          required property int index
          readonly property bool selected: sessionIndex === index
          readonly property color fg: selected ? DeskTheme.onPaper : DeskTheme.ink
          width: sessionListView.width
          height: 58

          Rectangle { anchors.fill: parent; visible: !sessionRow.selected; color: DeskTheme.card }
          PaperStrip { visible: sessionRow.selected }

          Text {
            id: sessionIcon
            x: 18
            width: 28
            anchors.verticalCenter: parent.verticalCenter
            text: sessionRow.modelData.icon || "󰘚"
            color: sessionRow.fg
            font.pixelSize: 23
          }
          Column {
            anchors { left: sessionIcon.right; leftMargin: 12; right: wsLabel.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
            spacing: 2
            Text {
              width: parent.width; elide: Text.ElideRight
              text: sessionRow.modelData.name || ""
              color: sessionRow.fg
              font.family: "Playfair Display"; font.pixelSize: 15
            }
            Text {
              width: parent.width; elide: Text.ElideRight
              text: (sessionRow.modelData.apps || []).map(a => (a.exec || "").split(" ")[0]).join("  •  ")
              color: Qt.alpha(sessionRow.fg, 0.72)
              font.family: "Josefin Sans"; font.pixelSize: 12
            }
          }
          Text {
            id: wsLabel
            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            text: "Workspace " + launcherWindow.currentWorkspace
            color: Qt.alpha(sessionRow.fg, 0.8)
            font.family: "Josefin Sans"; font.pixelSize: 12
          }

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
              sessionIndex = index
              sessionFocus.forceActiveFocus()
            }
            onDoubleClicked: launcherWindow.launchSession(sessionsList[index])
          }
        }
      }
    }
  }
}

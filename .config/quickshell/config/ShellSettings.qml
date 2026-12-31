import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import QtQuick.Controls
import "../services"
import "../components"

FloatingWindow {
  id: root

  implicitWidth: 720
  implicitHeight: 600
  minimumSize: Qt.size(560, 420)

  property bool isShowing: false
  property string activeTab: "Appearance"

  color: "transparent"

  signal requestClose()

  onVisibleChanged: {
    if (visible) {
      isShowing = false
      showTimer.start()
    } else {
      isShowing = false
    }
  }

  Timer {
    id: showTimer
    interval: 16
    onTriggered: root.isShowing = true
  }

  Rectangle {
    id: panel
    Keys.onEscapePressed: root.requestClose()
    anchors.fill: parent
    color: "transparent"

    PanelSurface {}

    opacity: root.isShowing ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

    RowLayout {
      anchors { fill: parent; margins: 7 }
      spacing: 0

      // SIDEBAR
      Rectangle {
        Layout.preferredWidth: 190
        Layout.fillHeight: true
        color: Qt.alpha(DeskTheme.shade, 0.55)

        Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: DeskTheme.line }

        ColumnLayout {
          anchors.fill: parent
          spacing: 0

          // Header sidebar
          Item {
            Layout.fillWidth: true
            implicitHeight: 58
            PanelTitle { x: 16; width: 160; anchors.verticalCenter: parent.verticalCenter; text: "Settings" }
          }

          // Tab buttons
          ColumnLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 8
            Layout.rightMargin: 8
            spacing: 4

            Repeater {
              model: [
                { label: "Appearance", icon: "palette" },
                { label: "Behavior",   icon: "settings" },
                { label: "Themes",     icon: "paintbrush" },
                { label: "About",      icon: "info" }
              ]

              delegate: Item {
                id: tabItem
                required property var modelData
                readonly property bool selected: root.activeTab === modelData.label
                readonly property color fg: selected ? DeskTheme.onPaper : DeskTheme.ink
                Layout.fillWidth: true
                implicitHeight: 40

                Rectangle {
                  anchors.fill: parent
                  visible: !tabItem.selected
                  color: tabHover.containsMouse ? DeskTheme.raised : "transparent"
                  Behavior on color { ColorAnimation { duration: 120 } }
                }
                PaperStrip { visible: tabItem.selected }

                SvgIcon {
                  id: tabIcon
                  x: 14
                  anchors.verticalCenter: parent.verticalCenter
                  source: Icons.url(tabItem.modelData.icon)
                  size: 18
                  color: tabItem.fg
                }
                Text {
                  anchors { left: tabIcon.right; leftMargin: 11; verticalCenter: parent.verticalCenter }
                  text: tabItem.modelData.label
                  color: tabItem.fg
                  font.family: "Playfair Display"
                  font.pixelSize: 15
                }

                MouseArea {
                  id: tabHover
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.activeTab = tabItem.modelData.label
                }
              }
            }
          }

          Item { Layout.fillHeight: true }
        }
      }

      // Content
      ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 0

        // Header Content
        Item {
          Layout.fillWidth: true
          implicitHeight: 58

          PanelTitle { x: 20; width: parent.width - 80; anchors.verticalCenter: parent.verticalCenter; text: root.activeTab }

          Rectangle {
            anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
            width: 26; height: 26
            color: closeHover.containsMouse ? DeskTheme.raised : "transparent"

            SvgIcon {
              anchors.centerIn: parent
              source: Icons.url("x")
              size: 17
              color: DeskTheme.ink
            }

            MouseArea {
              id: closeHover
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: root.requestClose()
            }
          }
        }



        // Appearance
        ColumnLayout {
          visible: root.activeTab === "Appearance"
          Layout.fillWidth: true
          Layout.fillHeight: true
          Layout.topMargin: 10
          Layout.rightMargin: 16
          Layout.leftMargin: 20
          spacing: 10

          RowLayout {
            Layout.fillWidth: true

            ColumnLayout {
              spacing: 2
              Layout.fillWidth: true
              Text { text: "Color Engine"; color: DeskTheme.ink; font.family: "Playfair Display"; font.pixelSize: 15 }
              Text { text: "Wallpaper color extraction engine"; color: DeskTheme.inkDim; font.family: "Josefin Sans"; font.pixelSize: 13 }
            }

            Item { Layout.fillWidth: true }

            Rectangle {
              id: engineDropdown
              width: 124; height: 30
              color: dropdownHover.containsMouse ? DeskTheme.raised : DeskTheme.card
              border.color: DeskTheme.line
              border.width: 1

              RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 6
                spacing: 4

                Text {
                  text: StateGlobals.colorEngine
                  color: DeskTheme.ink
                  font.family: "Josefin Sans"; font.pixelSize: 13
                  Layout.fillWidth: true
                  Layout.alignment: Qt.AlignVCenter
                }

                SvgIcon {
                  source: Icons.url("chevron-down")
                  size: 12
                  color: DeskTheme.ink
                  rotation: enginePopup.visible ? 180 : 0
                  Behavior on rotation { NumberAnimation { duration: 150 } }
                  Layout.alignment: Qt.AlignVCenter
                }
              }

              MouseArea {
                id: dropdownHover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: enginePopup.visible ? enginePopup.close() : enginePopup.open()
              }

              Popup {
                id: enginePopup
                y: parent.height + 4
                width: parent.width
                padding: 4
                background: Rectangle {
                  color: Qt.alpha(DeskTheme.panel, 1)
                  border.color: DeskTheme.line
                  border.width: 1
                }

                ColumnLayout {
                  width: parent.width
                  spacing: 2

                  Repeater {
                    model: ["warnaza", "m3wal"]
                    delegate: MiniButton {
                      required property string modelData
                      Layout.fillWidth: true
                      text: modelData
                      selected: StateGlobals.colorEngine === modelData
                      onClicked: {
                        StateGlobals.colorEngine = modelData
                        applyEngineProcess.running = false
                        applyEngineProcess.command = ["bash", Quickshell.shellDir + "/scripts/set_engine.sh", modelData]
                        applyEngineProcess.running = true
                        enginePopup.close()
                      }
                    }
                  }
                }
              }
            }
          }

          PanelLine { Layout.fillWidth: true }

          RowLayout {
            Layout.fillWidth: true
            visible: StateGlobals.colorEngine === "m3wal"
            Layout.preferredHeight: StateGlobals.colorEngine === "m3wal" ? implicitHeight : 0

            ColumnLayout {
              spacing: 2 
              Layout.fillWidth: true

              // read variants
              Component.onCompleted: {
                readVariantProcess.running = true
              }

              Process {
                id: readVariantProcess
                command: ["bash", "-c", "grep '^variant = ' " + Quickshell.env("HOME") + "/.config/m3-colors/m3-colors.conf | awk '{print toupper($3)}'"]
                running: false
                stdout: SplitParser {
                  onRead: (data) => { variantGrid.currentVariant = data.trim() }
                }
              }

              Text {
                text: "Color Variant"
                color: DeskTheme.ink
                font.family: "Playfair Display"; font.pixelSize: 15
              }
              Text {
                text: "Material You color scheme variant"
                color: DeskTheme.inkDim
                font.family: "Josefin Sans"; font.pixelSize: 13
              }
            }
          }

          // Grid variant
          GridLayout {
            id: variantGrid
            visible: StateGlobals.colorEngine === "m3wal"
            Layout.preferredHeight: StateGlobals.colorEngine === "m3wal" ? implicitHeight : 0
            Layout.fillWidth: true
            columns: 4
            columnSpacing: 6
            rowSpacing: 6

            property string currentVariant: "CONTENT"

            Repeater {
              model: ["AUTO", "CONTENT", "VIBRANT", "EXPRESSIVE", "NEUTRAL", "TONALSPOT", "FIDELITY", "MONOCHROME"]

              delegate: MiniButton {
                required property string modelData
                Layout.fillWidth: true
                implicitHeight: 32
                text: modelData
                selected: variantGrid.currentVariant === modelData
                onClicked: {
                  variantGrid.currentVariant = modelData
                  variantProcess.command = ["bash", Quickshell.shellDir + "/scripts/set_variant.sh", modelData]
                  variantProcess.running = true
                }
              }
            }
          }

          Process { id: variantProcess; running: false }

          Process { id: applyEngineProcess; running: false } 

          Item { Layout.fillHeight: true }
        }

        // Behavior
        ColumnLayout {
          visible: root.activeTab === "Behavior"
          Layout.fillWidth: true
          Layout.fillHeight: true
          spacing: 0

          Process { id: modeProcess; running: false }
          Process { id: brightnessProcess; running: false }
          Process { id: binSizeProcess; running: false }
          Process { id: deltaMinProcess; running: false }

          Process {
            id: readBehaviorProcess
            running: false
            stdout: SplitParser {
              onRead: data => {
                var parts = data.trim().split("=")
                if (parts.length < 2) return
                var key = parts[0].trim()
                var val = parts[1].trim()
                if (key === "mode") modeRow.currentMode = val
                if (key === "brightness_threshold") brightnessSlider.value = parseInt(val)
                if (key === "bin_size") binSizeSlider.value = parseInt(val)
                if (key === "delta_min") deltaMinSlider.value = parseFloat(val)
              }
            }
          }

          Component.onCompleted: {
            readBehaviorProcess.command = ["bash", "-c",
              "grep -E '^(mode|brightness_threshold|bin_size|delta_min) = ' " + StateGlobals.configPath]
            readBehaviorProcess.running = true
          }

          Connections {
            target: StateGlobals
            function onConfigPathChanged() {
              readBehaviorProcess.running = false
              readBehaviorProcess.command = ["bash", "-c",
                "grep -E '^(mode|brightness_threshold|bin_size|delta_min) = ' " + StateGlobals.configPath]
              readBehaviorProcess.running = true
            }
          }

          ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            clip: true

            ScrollBar.vertical: ScrollBar {
              visible: size < 1.0
              anchors.right: parent.right  // paksa ke kanan
              anchors.rightMargin: 16
              anchors.top: parent.top
              anchors.bottom: parent.bottom
              policy: ScrollBar.AsNeeded
              width: 3
              contentItem: Rectangle {
                implicitWidth: 2
                implicitHeight: 2
                radius: 2
                color: DeskTheme.accent
                opacity: parent.pressed ? 1.0 : parent.hovered ? 0.8 : 0.5
              }
              background: Rectangle {
                implicitWidth: 2
                radius: 2
                color: DeskTheme.line
                opacity: 0.5
              }
            }

            ColumnLayout {
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.leftMargin: 20
              anchors.rightMargin: 16
              spacing: 16

              Item { height: 4 }

              // Mode
              RowLayout {
                id: modeRow
                Layout.fillWidth: true
                property string currentMode: "auto"

                ColumnLayout {
                  spacing: 2
                  Layout.fillWidth: true
                  Text { text: "Mode"; color: DeskTheme.ink; font.family: "Playfair Display"; font.pixelSize: 15 }
                  Text { text: "Color scheme mode"; color: DeskTheme.inkDim; font.family: "Josefin Sans"; font.pixelSize: 13 }
                }

                Item { Layout.fillWidth: true }

                RowLayout {
                  spacing: 4
                  Repeater {
                    model: ["light", "dark", "auto"]
                    delegate: MiniButton {
                      required property string modelData
                      text: modelData
                      selected: modeRow.currentMode === modelData
                      onClicked: {
                        modeRow.currentMode = modelData
                        modeProcess.command = ["bash", "-c",
                          "sed -i 's/^mode = .*/mode = " + modelData + "/' " + StateGlobals.configPath]
                        modeProcess.running = true
                      }
                    }
                  }
                }
              }

              PanelLine { Layout.fillWidth: true }

              // Brightness Threshold
              RowLayout {
                Layout.fillWidth: true

                ColumnLayout {
                  spacing: 2
                  Layout.fillWidth: true
                  Text { text: "Brightness Threshold"; color: DeskTheme.ink; font.family: "Playfair Display"; font.pixelSize: 15 }
                  Text { text: "Threshold for light/dark detection"; color: DeskTheme.inkDim; font.family: "Josefin Sans"; font.pixelSize: 13 }
                }

                Item { Layout.fillWidth: true }

                Text {
                  text: brightnessSlider.value.toString()
                  color: DeskTheme.ink
                  font.family: "Josefin Sans"; font.pixelSize: 14
                  Layout.alignment: Qt.AlignVCenter
                }
              }

              DeskSlider {
                id: brightnessSlider
                Layout.fillWidth: true
                from: 0; to: 255; stepSize: 1
                value: 120
                onPressedChanged: {
                  if (!pressed) {
                    brightnessProcess.command = ["bash", "-c",
                      "sed -i 's/^brightness_threshold = .*/brightness_threshold = " + Math.round(value) + "/' " + StateGlobals.configPath]
                    brightnessProcess.running = true
                  }
                }
              }

              PanelLine { Layout.fillWidth: true }

              // Warnaza only — Bin Size
              RowLayout {
                Layout.fillWidth: true
                visible: StateGlobals.colorEngine === "warnaza"
                Layout.preferredHeight: StateGlobals.colorEngine === "warnaza" ? implicitHeight : 0

                ColumnLayout {
                  spacing: 2
                  Layout.fillWidth: true
                  Text { text: "Bin Size"; color: DeskTheme.ink; font.family: "Playfair Display"; font.pixelSize: 15 }
                  Text { text: "Color quantization bin size"; color: DeskTheme.inkDim; font.family: "Josefin Sans"; font.pixelSize: 13 }
                }

                Item { Layout.fillWidth: true }

                Text {
                  text: binSizeSlider.value.toString()
                  color: DeskTheme.ink
                  font.family: "Josefin Sans"; font.pixelSize: 14
                  Layout.alignment: Qt.AlignVCenter
                }
              }

              DeskSlider {
                id: binSizeSlider
                Layout.fillWidth: true
                visible: StateGlobals.colorEngine === "warnaza"
                Layout.preferredHeight: StateGlobals.colorEngine === "warnaza" ? implicitHeight : 0
                from: 1; to: 16; stepSize: 1
                value: 4
                onPressedChanged: {
                  if (!pressed) {
                    binSizeProcess.command = ["bash", "-c",
                      "sed -i 's/^bin_size = .*/bin_size = " + Math.round(value) + "/' " + StateGlobals.configPath]
                    binSizeProcess.running = true
                  }
                }
              }

              PanelLine { Layout.fillWidth: true; visible: StateGlobals.colorEngine === "warnaza" }

              // Warnaza only — Delta Min
              RowLayout {
                Layout.fillWidth: true
                visible: StateGlobals.colorEngine === "warnaza"
                Layout.preferredHeight: StateGlobals.colorEngine === "warnaza" ? implicitHeight : 0

                ColumnLayout {
                  spacing: 2
                  Layout.fillWidth: true
                  Text { text: "Delta Min"; color: DeskTheme.ink; font.family: "Playfair Display"; font.pixelSize: 15 }
                  Text { text: "Minimum color distance"; color: DeskTheme.inkDim; font.family: "Josefin Sans"; font.pixelSize: 13 }
                }

                Item { Layout.fillWidth: true }

                Text {
                  text: deltaMinSlider.value.toFixed(1)
                  color: DeskTheme.ink
                  font.family: "Josefin Sans"; font.pixelSize: 14
                  Layout.alignment: Qt.AlignVCenter
                }
              }

              DeskSlider {
                id: deltaMinSlider
                Layout.fillWidth: true
                visible: StateGlobals.colorEngine === "warnaza"
                Layout.preferredHeight: StateGlobals.colorEngine === "warnaza" ? implicitHeight : 0
                from: 0; to: 20; stepSize: 0.5
                value: 5.0
                onPressedChanged: {
                  if (!pressed) {
                    deltaMinProcess.command = ["bash", "-c",
                      "sed -i 's/^delta_min = .*/delta_min = " + value.toFixed(1) + "/' " + StateGlobals.configPath]
                    deltaMinProcess.running = true
                  }
                }
              }

              PanelLine { Layout.fillWidth: true; visible: StateGlobals.colorEngine === "warnaza" }

              Item { height: 4 }
            }
          }
        }

        // Themes
        ColumnLayout {
          id: themesTab
          visible: root.activeTab === "Themes"
          Layout.fillWidth: true
          Layout.fillHeight: true
          Layout.topMargin: 10
          Layout.rightMargin: 16
          Layout.leftMargin: 20
          spacing: 10

          property string fetchStatusText: "Memuat catalog…"
          property string currentThemeName: ""
          property var pendingChecks: []
          readonly property string scriptsDir: Quickshell.shellDir + "/scripts"
          readonly property string catalogCacheFile: Quickshell.env("HOME") + "/.cache/quickshell/themes-catalog.json"
          readonly property string currentThemeFile: Quickshell.env("HOME") + "/.cache/quickshell/current-theme"

          function refreshCatalog() {
            fetchStatusText = "Mengambil catalog…"
            fetchCatalogProcess.running = false
            fetchCatalogProcess.running = true
          }

          function checkAllStatuses() {
            var arr = []
            for (var i = 0; i < themesModel.count; i++) arr.push(i)
            pendingChecks = arr
            runNextStatusCheck()
          }

          function runNextStatusCheck() {
            if (pendingChecks.length === 0 || statusCheckProcess.running) return
            var idx = pendingChecks.shift()
            var item = themesModel.get(idx)
            statusCheckProcess.targetIndex = idx
            statusCheckProcess.command = ["bash", scriptsDir + "/theme_status.sh", item.name, item.repo, item.branch]
            statusCheckProcess.running = true
          }

          function installTheme(index) {
            var item = themesModel.get(index)
            themesModel.setProperty(index, "status", "installing")
            installProcess.targetIndex = index
            installProcess.command = ["bash", scriptsDir + "/theme_install.sh", item.name, item.repo, item.branch]
            installProcess.running = true
          }

          function switchTheme(name) {
            switchProcess.command = ["bash", scriptsDir + "/theme_switch.sh", name]
            switchProcess.running = true
          }

          onVisibleChanged: {
            if (visible) {
              currentThemeReadProcess.running = true
              refreshCatalog()
            }
          }

          ListModel { id: themesModel }

          Process {
            id: currentThemeReadProcess
            running: false
            command: ["bash", "-c", "cat '" + themesTab.currentThemeFile + "' 2>/dev/null"]
            stdout: StdioCollector {
              onStreamFinished: themesTab.currentThemeName = this.text.trim()
            }
          }

          Process {
            id: fetchCatalogProcess
            running: false
            command: ["bash", themesTab.scriptsDir + "/theme_fetch_catalog.sh"]
            stdout: StdioCollector {
              onStreamFinished: {
                var result = this.text.trim()
                if (result === "OK") {
                  themesTab.fetchStatusText = "Catalog terbaru"
                  catalogFile.reload()
                } else if (result === "STALE") {
                  themesTab.fetchStatusText = "Gagal update, pakai cache lama"
                  catalogFile.reload()
                } else {
                  themesTab.fetchStatusText = "Gagal ambil catalog & belum ada cache"
                }
              }
            }
          }

          Process {
            id: statusCheckProcess
            property int targetIndex: -1
            running: false
            stdout: StdioCollector {
              onStreamFinished: {
                if (statusCheckProcess.targetIndex >= 0) {
                  themesModel.setProperty(statusCheckProcess.targetIndex, "status", this.text.trim())
                }
              }
            }
            onExited: themesTab.runNextStatusCheck()
          }

          Process {
            id: installProcess
            property int targetIndex: -1
            running: false
            stdout: StdioCollector {
              onStreamFinished: {
                var result = this.text.trim()
                themesModel.setProperty(installProcess.targetIndex, "status",
                  result === "DONE" ? "installed" : "error")
              }
            }
          }

          Process {
            id: switchProcess
            running: false
            stdout: StdioCollector {
              onStreamFinished: {
                if (this.text.trim() === "SWITCHED") currentThemeReadProcess.running = true
              }
            }
          }

          FileView {
            id: catalogFile
            path: themesTab.catalogCacheFile
            printErrors: false
            onLoaded: {
              try {
                var data = JSON.parse(text())
                themesModel.clear()
                for (var i = 0; i < data.length; i++) {
                  var t = data[i]
                  themesModel.append({
                    name: t.name || "",
                    display_name: t.display_name || t.name || "",
                    description: t.description || "",
                    repo: t.repo || "",
                    branch: t.branch || "main",
                    preview: t.preview || "",
                    status: "checking"
                  })
                }
                themesTab.checkAllStatuses()
              } catch (e) {
                themesTab.fetchStatusText = "Format catalog.json tidak valid"
              }
            }
          }

          // Header
          RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
              spacing: 2
              Layout.fillWidth: true
              Text { text: "Ricing Catalog"; color: DeskTheme.ink; font.family: "Playfair Display"; font.pixelSize: 15 }
              Text { text: themesTab.fetchStatusText; color: DeskTheme.inkDim; font.family: "Josefin Sans"; font.pixelSize: 13 }
            }
            Item { Layout.fillWidth: true }
            MiniButton {
              text: "Refresh"
              onClicked: themesTab.refreshCatalog()
            }
          }

          PanelLine { Layout.fillWidth: true }

          ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            clip: true

            ColumnLayout {
              width: parent.width
              spacing: 8

              Repeater {
                model: themesModel
                delegate: Rectangle {
                  id: themeCard
                  required property string name
                  required property string display_name
                  required property string description
                  required property string preview
                  required property string status
                  required property int index

                  Layout.fillWidth: true
                  Layout.preferredHeight: 96
                  color: themesTab.currentThemeName === name ? DeskTheme.raised : DeskTheme.card
                  border.color: themesTab.currentThemeName === name ? DeskTheme.accent : DeskTheme.line
                  border.width: 1

                  RowLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 10

                    Rectangle {
                      width: 76; height: 76
                      color: DeskTheme.card
                      clip: true
                      Image {
                        anchors.fill: parent
                        source: themeCard.preview
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                      }
                    }

                    ColumnLayout {
                      Layout.fillWidth: true
                      spacing: 2

                      RowLayout {
                        spacing: 6
                        Text { text: themeCard.display_name; color: DeskTheme.ink; font.family: "Playfair Display"; font.pixelSize: 15 }
                        Text {
                          visible: themesTab.currentThemeName === themeCard.name
                          text: "• Active"
                          color: DeskTheme.accent
                          font.family: "Josefin Sans"; font.pixelSize: 12
                        }
                      }
                      Text {
                        text: themeCard.description
                        color: DeskTheme.inkDim
                        font.family: "Josefin Sans"; font.pixelSize: 13
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                        maximumLineCount: 2
                        elide: Text.ElideRight
                      }
                      Text {
                        text: themeCard.status === "not_installed" ? "Belum diinstall"
                          : themeCard.status === "installed" ? "Terinstall"
                          : themeCard.status === "update_available" ? "Ada update"
                          : themeCard.status === "installing" ? "Menginstall…"
                          : themeCard.status === "checking" ? "Mengecek…"
                          : "Gagal, coba refresh"
                        color: themeCard.status === "update_available" ? DeskTheme.accent : DeskTheme.ink
                        font.family: "Josefin Sans"; font.pixelSize: 12
                      }
                    }

                    ColumnLayout {
                      spacing: 4
                      Layout.alignment: Qt.AlignVCenter

                      MiniButton {
                        implicitWidth: 90
                        visible: themeCard.status === "not_installed" || themeCard.status === "update_available" || themeCard.status === "error"
                        text: themeCard.status === "update_available" ? "Update" : "Install"
                        onClicked: themesTab.installTheme(themeCard.index)
                      }

                      MiniButton {
                        implicitWidth: 90
                        visible: themeCard.status === "installed" || themeCard.status === "update_available"
                        selected: themesTab.currentThemeName === themeCard.name
                        text: selected ? "Aktif" : "Switch"
                        onClicked: if (!selected) themesTab.switchTheme(themeCard.name)
                      }
                    }
                  }
                }
              }
            }
          }
        }

        // About
        ColumnLayout {
          visible: root.activeTab === "About"
          Layout.fillWidth: true
          Layout.fillHeight: true
          Layout.topMargin: 10
          Layout.rightMargin: 16
          Layout.leftMargin: 20
          spacing: 10

          ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter
            spacing: 4

            Text {
              text: "Bagja Shell"
              color: DeskTheme.ink
              font.family: "Playfair Display"; font.pixelSize: 26
              Layout.alignment: Qt.AlignHCenter
            }

            Text {
              text: "One shell, every workflow"
              color: DeskTheme.ink
              font.family: "Josefin Sans"; font.pixelSize: 14
              Layout.alignment: Qt.AlignHCenter
            }
          }

          PanelLine { Layout.fillWidth: true }

          ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
              text: "Description"
              color: DeskTheme.ink
              font.family: "Playfair Display"; font.pixelSize: 15
              Layout.fillWidth: true
            }

            Text {
              text: `In Sundanese, "bagja" means happy. The idea is simple: your desktop should make you happy, and it should feel like yours.`
              color: DeskTheme.ink
              font.family: "Josefin Sans"; font.pixelSize: 14
              Layout.fillWidth: true
              wrapMode: Text.WordWrap
            }

            Text {
              text: `Bagja is one shell that hosts many complete desktop ricings. Each ricing has its own look, layout and compositor setup, and you can switch between them, or download new ones, from the Themes tab.`
              color: DeskTheme.ink
              font.family: "Josefin Sans"; font.pixelSize: 14
              Layout.fillWidth: true
              wrapMode: Text.WordWrap
            }

            Text {
              text: `It is built around one belief: the best workflow is the one that fits you today. Some days that is fast keyboard navigation, other days a fully clickable interface, and energy and memory change from day to day. Bagja supports both.`
              color: DeskTheme.ink
              font.family: "Josefin Sans"; font.pixelSize: 14
              Layout.fillWidth: true
              wrapMode: Text.WordWrap
            }

            Repeater {
              model: [
                "Many ricings, one hub: Switch the whole desktop (shell, compositor config and colors) in one click, and pick up new ricings from the online catalog.",
                "Your compositor, your choice: Runs on Hyprland and niri, and adapts to whichever one you log in to.",
                "Nothing to memorize: Forgot a shortcut? The launcher, menus and panels give a clickable way to do everything the keybinds do.",
                "Made to be extended: Every ricing is a plain repository listed in the catalog, so adding a new one is a one-line change."
              ]

              RowLayout {
                required property string modelData
                Layout.fillWidth: true
                spacing: 6
                Layout.alignment: Qt.AlignTop

                Text {
                  text: "•"
                  color: DeskTheme.ink
                  font.family: "Josefin Sans"; font.pixelSize: 14
                  Layout.alignment: Qt.AlignTop
                }

                Text {
                  text: modelData
                  color: DeskTheme.ink
                  font.family: "Josefin Sans"; font.pixelSize: 14
                  Layout.fillWidth: true
                  wrapMode: Text.WordWrap
                }
              }
            }
          }

          PanelLine { Layout.fillWidth: true }

          RowLayout {
            Layout.fillWidth: true
            Text { text: "Version"; color: DeskTheme.ink; font.family: "Josefin Sans"; font.pixelSize: 14; Layout.fillWidth: true }
            Text { text: "1.0.0"; color: DeskTheme.ink; font.family: "Josefin Sans"; font.pixelSize: 14 }
          }

          RowLayout {
            Layout.fillWidth: true
            Text { text: "Compositor"; color: DeskTheme.ink; font.family: "Josefin Sans"; font.pixelSize: 14; Layout.fillWidth: true }
            Text { text: Compositor.name; color: DeskTheme.ink; font.family: "Josefin Sans"; font.pixelSize: 14 }
          }

          RowLayout {
            Layout.fillWidth: true
            Text { text: "Built with"; color: DeskTheme.ink; font.family: "Josefin Sans"; font.pixelSize: 14; Layout.fillWidth: true }
            Text { text: "Quickshell + QML"; color: DeskTheme.ink; font.family: "Josefin Sans"; font.pixelSize: 14 }
          }

          Item { Layout.fillHeight: true }
        }
      }
    }
  }
}

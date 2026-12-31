import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../components"
import "../services"

PanelWindow {
  id: root

  implicitWidth: 348
  implicitHeight: 420

  property bool isShowing: false
  property var clipItems: []

  onVisibleChanged: {
    if (visible) {
      isShowing = false
      showTimer.start()
      listProcess.running = true
      clipList.forceActiveFocus()
      clipList.currentIndex = 0
    } else {
      isShowing = false
    }
  }

  Timer {
    id: showTimer
    interval: 16
    onTriggered: root.isShowing = true
  }

  Timer {
    id: autoReloadTimer
    interval: 2000
    repeat: true
    running: root.visible
    onTriggered: listProcess.running = true
  }

  Process {
    id: listProcess
    command: [Quickshell.shellDir + "/scripts/clipboard.sh", "list"]
    stdout: StdioCollector {
      onStreamFinished: {
        var lines = text.trim().split("\n")
        var result = []
        for (var i = 0; i < lines.length; i++) {
          if (lines[i].trim() === "") continue
          var tab = lines[i].indexOf("\t")
          if (tab === -1) continue
          var id = lines[i].substring(0, tab)
          var preview = lines[i].substring(tab + 1)
          result.push({ id: id, preview: preview })
        }
        root.clipItems = result
      }
    }
  }

  Process {
    id: copyProcess
    property string itemId: ""
    property string itemText: ""
    property bool shouldClose: false
    command: [Quickshell.shellDir + "/scripts/clipboard.sh", "decode", itemId, itemText]
    onRunningChanged: {
      if (!running && shouldClose) {
        shouldClose = false
        root.requestClose()
      }
    }
  }

  Process {
    id: deleteProcess
    property string itemId: ""
    property string itemText: ""
    command: [Quickshell.shellDir + "/scripts/clipboard.sh", "delete", itemId, itemText]
    onRunningChanged: {
      if (!running) listProcess.running = true
    }
  }

  Process {
    id: wipeProcess
    command: [Quickshell.shellDir + "/scripts/clipboard.sh", "wipe"]
    onRunningChanged: {
      if (!running) {
        root.clipItems = []
        reloadAfterWipeTimer.start()
      }
    }
  }

  Timer {
    id: reloadAfterWipeTimer
    interval: 500
    onTriggered: listProcess.running = true
  }

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }

  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

  signal requestClose()

  MouseArea {
    anchors.fill: parent
    onClicked: root.requestClose()
  }

  Rectangle {
    id: mainRect
    width: root.implicitWidth
    height: root.implicitHeight
    anchors.top: parent.top
    anchors.right: parent.right
    anchors.topMargin: 70
    anchors.rightMargin: 12
    color: "transparent"

    opacity: root.isShowing ? 1 : 0
    Behavior on opacity {
      NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
    }

    transform: Translate {
      y: root.isShowing ? 0 : -(root.implicitHeight + 50)
      Behavior on y {
        NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
      }
    }

    Rectangle {
      anchors.fill: parent
      anchors.leftMargin: 12
      anchors.bottomMargin: 12
      color: "transparent"

      PanelSurface {}

      MouseArea {             
        anchors.fill: parent
        onClicked: {}
      }

      ColumnLayout {
        anchors.fill: parent
        anchors.margins: 19
        spacing: 10

        // Header
        RowLayout {
          Layout.fillWidth: true

          PanelTitle {
            text: "Clipboard"
            Layout.fillWidth: true
          }

          // Clear all
          Rectangle {
            width: 20; height: 20
            color: clearArea.containsMouse
              ? DeskTheme.raised
              : "transparent"
            radius: 2

            Text {
              anchors.centerIn: parent
              text: "󰃢"
              color: DeskTheme.ink
              font.pixelSize: 13
              font.family: "JetBrainsMono Nerd Font"
            }

            MouseArea {
              id: clearArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: wipeProcess.running = true
            }
          }

          // Close
          Rectangle {
            width: 20; height: 20
            color: closeArea.containsMouse
              ? DeskTheme.raised
              : "transparent"
            radius: 2

            Text {
              anchors.centerIn: parent
              text: "✕"
              color: DeskTheme.ink
              font.pixelSize: 12
            }

            MouseArea {
              id: closeArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: root.requestClose()
            }
          }
        }

        // Divider
        PanelLine { Layout.fillWidth: true }

        // List
        ListView {
          id: clipList
          focus: true
          currentIndex: 0
          Layout.fillWidth: true
          Layout.fillHeight: true
          clip: true
          spacing: 6
          model: root.clipItems

          Keys.onUpPressed: currentIndex = Math.max(0, currentIndex - 1)
          Keys.onDownPressed: currentIndex = Math.min(count - 1, currentIndex + 1)
          Keys.onReturnPressed: {
            var item = root.clipItems[currentIndex]
            if (item) {
              copyProcess.shouldClose = true
              copyProcess.itemId = item.id
              copyProcess.itemText = item.preview
              copyProcess.running = true
            }
          }
          Keys.onEscapePressed: root.requestClose()

          Text {
            anchors.centerIn: parent
            text: listProcess.running ? "Loading..." : "Clipboard kosong"
            color: DeskTheme.ink
            font.pixelSize: 13
            font.family: "Playfair Display"
            visible: clipList.count === 0
          }

          delegate: Rectangle {
            id: clipItem
            required property var modelData
            required property int index

            width: clipList.width
            height: 44
            color: (itemArea.containsMouse || clipList.currentIndex === clipItem.index) ? DeskTheme.raised : DeskTheme.card
            radius: 2

            Behavior on color { ColorAnimation { duration: 100 } }

            MouseArea {
              id: itemArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: (mouse) => {
                if (mouse.x > (width - 36)) {
                  deleteProcess.itemId = clipItem.modelData.id
                  deleteProcess.itemText = clipItem.modelData.preview
                  deleteProcess.running = true
                } else {
                  copyProcess.shouldClose = true
                  copyProcess.itemId = clipItem.modelData.id
                  copyProcess.itemText = clipItem.modelData.preview
                  copyProcess.running = true
                }
              }
            }

            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: 10
              anchors.rightMargin: 10
              spacing: 8

              Text {
                text: clipItem.modelData.preview
                color: DeskTheme.ink
                font.pixelSize: 13
                font.family: "Playfair Display"
                elide: Text.ElideRight
                Layout.fillWidth: true
              }

              // Copy icon
              Rectangle {
                width: 26; height: 20
                radius: 2
                property bool isHovered: itemArea.containsMouse &&
                  itemArea.mouseX <= (clipItem.width - 36)
                color: isHovered ? DeskTheme.accent : "transparent"
                Behavior on color { ColorAnimation { duration: 100 } }

                Text {
                  anchors.centerIn: parent
                  text: "󰆏"
                  color: parent.isHovered ? DeskTheme.onPaper : DeskTheme.ink
                  font.pixelSize: 12
                  font.family: "JetBrainsMono Nerd Font"
                }
              }

              // Delete button
              Rectangle {
                id: deleteRect
                width: 20; height: 20
                radius: 2
                property bool isHovered: itemArea.containsMouse &&
                  itemArea.mouseX > (clipItem.width - 36)
                color: isHovered ? DeskTheme.danger : "transparent"
                Behavior on color { ColorAnimation { duration: 100 } }

                Text {
                  anchors.centerIn: parent
                  text: "󰅖"
                  color: deleteRect.isHovered ? DeskTheme.onPaper : DeskTheme.ink
                  font.pixelSize: 11
                  font.family: "JetBrainsMono Nerd Font"
                }
              }
            }
          }
        }
      }
    }
  }
}

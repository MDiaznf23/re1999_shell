import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../components"
import "../services"

PanelWindow {
  id: snapshotWindow
  property bool isShowing: false
  signal requestClose()

  anchors { top: true; left: true; right: true; bottom: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
  WlrLayershell.namespace: "snapshotsession"

  property string currentLayout: "dwindle"

  Process {
      id: getLayout
      command: ["bash", "-c", "hyprctl getoption general.layout | grep 'str:' | awk '{print $2}'"]
      running: false
      stdout: StdioCollector {
          waitForEnd: true
          onStreamFinished: currentLayout = text.trim()
      }
  }

  onVisibleChanged: {
    if (visible) {
      getLayout.running = false
      getLayout.running = true
      isShowing = true
      sessionNameInput.text = ""
      sessionIconInput.text = ""
      sessionNameInput.forceActiveFocus()
    }
  }

  MouseArea {
    anchors.fill: parent
    onClicked: snapshotWindow.requestClose()
  }

  Rectangle {
    id: panel
    anchors.centerIn: parent
    width: 400
    height: contentCol.implicitHeight + 46
    color: "transparent"

    PanelSurface {}

    opacity: isShowing ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

    MouseArea { anchors.fill: parent }

    ColumnLayout {
      id: contentCol
      anchors.centerIn: parent
      width: parent.width - 46
      spacing: 14

      PanelTitle { Layout.fillWidth: true; text: "Snapshot Session" }

      Text {
          text: "Stay on current workspace while saving"
          font.pixelSize: 13
          font.family: "Josefin Sans"
          color: DeskTheme.inkDim
      }

      // Session Name input
      Rectangle {
        Layout.fillWidth: true
        height: 40
        color: DeskTheme.card
        border.color: sessionNameInput.activeFocus ? DeskTheme.accent : DeskTheme.line
        border.width: 1
        Behavior on border.color { ColorAnimation { duration: 150 } }

        RowLayout {
          anchors.fill: parent
          anchors.leftMargin: 12
          anchors.rightMargin: 12

          Text {
            text: "󰑕"
            font.pixelSize: 16
            color: DeskTheme.ink
          }

          TextInput {
            id: sessionNameInput
            Layout.fillWidth: true
            font.pixelSize: 15
            font.family: "Playfair Display"
            color: DeskTheme.ink
            selectionColor: DeskTheme.accent
            selectedTextColor: DeskTheme.onPaper

            Keys.onPressed: (event) => {
              if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                sessionIconInput.forceActiveFocus()
                event.accepted = true
              } else if (event.key === Qt.Key_Escape) {
                snapshotWindow.requestClose()
                event.accepted = true
              }
            }

            Text {
              visible: parent.text === ""
              text: "Session name..."
              color: DeskTheme.inkDim
              font: parent.font
            }
          }
        }
      }

      // Session Icon input
      Rectangle {
        Layout.fillWidth: true
        height: 40
        color: DeskTheme.card
        border.color: sessionIconInput.activeFocus ? DeskTheme.accent : DeskTheme.line
        border.width: 1
        Behavior on border.color { ColorAnimation { duration: 150 } }

        RowLayout {
          anchors.fill: parent
          anchors.leftMargin: 12
          anchors.rightMargin: 12

          Text {
            text: "󰀻"
            font.pixelSize: 16
            color: DeskTheme.ink
          }

          TextInput {
            id: sessionIconInput
            Layout.fillWidth: true
            font.pixelSize: 15
            font.family: "Playfair Display"
            color: DeskTheme.ink
            selectionColor: DeskTheme.accent
            selectedTextColor: DeskTheme.onPaper

            Keys.onPressed: (event) => {
              if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                doSnapshot()
                event.accepted = true
              } else if (event.key === Qt.Key_Escape) {
                snapshotWindow.requestClose()
                event.accepted = true
              }
            }

            Text {
              visible: parent.text === ""
              text: "Icon (default: 󰘚 )"
              color: DeskTheme.inkDim
              font: parent.font
            }
          }
        }
      }

      Rectangle {
        Layout.fillWidth: true
        implicitHeight: warningRow.implicitHeight + 16
        color: currentLayout === "dwindle"
          ? Qt.alpha(DeskTheme.accent, 0.14)
          : DeskTheme.card
        border.color: currentLayout === "dwindle"
            ? Qt.alpha(DeskTheme.accent, 0.5)
            : DeskTheme.line
        border.width: 1

        RowLayout {
          id: warningRow
          anchors.fill: parent
          anchors.leftMargin: 10
          anchors.rightMargin: 10
          anchors.topMargin: 8
          anchors.bottomMargin: 8

          Text {
            id: warningText
            Layout.fillWidth: true
            text: currentLayout === "dwindle"
                ? "Current layout is Dwindle — all windows will be snapshotted with equal size. Switch to Master (Super+Shift+M) for custom sizing."
                : "Current layout is Master — window sizes will be snapshotted as arranged."
            font.pixelSize: 13
            font.family: "Josefin Sans"
            color: DeskTheme.ink
            wrapMode: Text.WordWrap
          }
        }
      }
      // Save button
      Item {
        Layout.fillWidth: true
        implicitHeight: 44

        PaperStrip { opacity: saveHover.containsMouse ? 0.85 : 1 }
        Text {
          anchors.centerIn: parent
          text: "Save Session"
          color: DeskTheme.onPaper
          font.family: "Playfair Display"
          font.pixelSize: 16
        }

        MouseArea {
          id: saveHover
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: doSnapshot()
        }
      }
    }
  }

  Process {
      id: snapshotProc
      running: false
      command: []
      onExited: {
          Quickshell.execDetached([
              "notify-send",
              "Session Saved",
              "Session '" + sessionNameInput.text + "' has been saved",
              "--icon=folder-saved-search",
              "--urgency=normal"
          ])
      }
  }

  function doSnapshot() {
    var name = sessionNameInput.text.trim()
    if (name === "") return

    var icon = sessionIconInput.text.trim() || "󰘚"

    snapshotProc.command = [
      "bash", Quickshell.shellDir + "/scripts/snapshot_session_gui.sh",
      name, icon
    ]
    snapshotProc.running = true
    snapshotWindow.requestClose()
  }
}

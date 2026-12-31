import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import "../services"
import "../components"

PanelWindow {
  id: powerMenu
  property bool isShowing: false
  property int selectedIndex: 0
  signal requestClose()

  anchors { top: true; left: true; right: true; bottom: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
  WlrLayershell.namespace: "powermenu"

  onVisibleChanged: {
    if (visible) {
      isShowing = true
      selectedIndex = 0
      keyboardFocusItem.forceActiveFocus()
    }
  }

  property var actions: [
    { label: "Lock",     icon: "lock", command: "qs ipc call lockscreen lock" },
    { label: "Logout",   icon: "log-out", command: "bash " + Quickshell.shellDir + "/scripts/wm.sh logout" },
    { label: "Sleep",    icon: "moon", command: "systemctl suspend" },
    { label: "Reboot",   icon: "rotate-cw", command: "systemctl reboot" },
    { label: "Shutdown", icon: "power", command: "systemctl poweroff" },
  ]

  Process { id: actionProc; running: false; command: [] }

  function executeSelected() {
    actionProc.command = ["bash", "-c", actions[selectedIndex].command]
    actionProc.running = true
    powerMenu.requestClose()
  }

  Item {
    id: keyboardFocusItem
    focus: true
    
    property bool keyboardActive: false

    Keys.onPressed: (event) => {
      keyboardActive = true  
      if (event.key === Qt.Key_Left || event.key === Qt.Key_H) {
          selectedIndex = (selectedIndex - 1 + actions.length) % actions.length
      } else if (event.key === Qt.Key_Right || event.key === Qt.Key_L) {
          selectedIndex = (selectedIndex + 1) % actions.length
      } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Space) {
          executeSelected()
      } else if (event.key === Qt.Key_Escape) {
          powerMenu.requestClose()
      }
      event.accepted = true
    }
  }

  MouseArea {
    anchors.fill: parent
    onClicked: powerMenu.requestClose()
  }

  Rectangle {
    anchors.fill: parent
    color: DeskTheme.shade
    opacity: isShowing ? 0.72 : 0
    Behavior on opacity {
      NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    }
  }

  Item {
    id: panel
    anchors.centerIn: parent
    width: actionRow.width + 56
    height: actionRow.height + 56

    opacity: isShowing ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

    PanelSurface {}
    MouseArea { anchors.fill: parent }

    Row {
      id: actionRow
      anchors.centerIn: parent
      spacing: 12

      Repeater {
        model: powerMenu.actions

        Item {
          id: actionItem
          required property int index
          required property var modelData
          readonly property bool isSelected: index === powerMenu.selectedIndex
          readonly property color fg: isSelected ? DeskTheme.onPaper : DeskTheme.ink
          width: 104
          height: 116

          Rectangle {
            anchors.fill: parent
            visible: !actionItem.isSelected
            color: DeskTheme.card
            border.color: DeskTheme.line
            border.width: 1
          }
          PaperStrip { visible: actionItem.isSelected }

          SvgIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 26
            source: Icons.url(actionItem.modelData.icon)
            size: 34
            color: actionItem.fg
          }
          Text {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 16 }
            text: actionItem.modelData.label
            color: actionItem.fg
            font.family: "Playfair Display"
            font.pixelSize: 16
          }

          MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: {
              keyboardFocusItem.keyboardActive = false
              powerMenu.selectedIndex = actionItem.index
            }
            onClicked: powerMenu.executeSelected()
          }
        }
      }
    }
  }
}

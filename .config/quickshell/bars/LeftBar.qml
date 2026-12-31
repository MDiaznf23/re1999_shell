import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Qt5Compat.GraphicalEffects
import "../panels"
import "../services"
import "../components"

PanelWindow {
  id: leftBar
  anchors { top: true; bottom: true; left: true }
  implicitWidth: 72
  color: "transparent"

  property string activePopup: ""
  signal requestPowerMenu()
  signal menuClicked()
  signal toggleShellHidden()
  property bool shellHidden: false

  function togglePopup(name) {
    activePopup = (activePopup === name) ? "" : name
  }

  // ─── Bar body ─────────────────────────────────────────────────────────────
  Rectangle {
    anchors {
      top: parent.top
      bottom: parent.bottom
      left: parent.left
      topMargin: 12
      bottomMargin: 12
    }
    width: 72
    radius: 14
    color: "transparent"
    border.color: "transparent"
    border.width: 1.5

    ColumnLayout {
      anchors {
        top: parent.top
        bottom: parent.bottom
        horizontalCenter: parent.horizontalCenter
      }

      Item { Layout.fillHeight: true }

      BarButton {
        visible: !leftBar.shellHidden
        iconSource: "../assets/nav-power.svg"
        label: "Power"
        active: false
        onClicked: {
          activePopup = ""
          leftBar.requestPowerMenu()
        }
      }

      Process {
        id: fileManagerProcess
        command: ["dolphin"]
      }

      BarButton {
        visible: !leftBar.shellHidden
        iconSource: "../assets/nav-folder.svg"
        label: "Files"
        active: false
        onClicked: fileManagerProcess.running = true
      }

      BarButton {
        visible: !leftBar.shellHidden
        iconSource: "../assets/nav-music.svg"
        label: "Media"
        active: leftBar.activePopup === "media"
        onClicked: leftBar.togglePopup("media")
      }

      BarButton {
        visible: !leftBar.shellHidden
        iconSource: "../assets/nav-menu.svg"
        label: "Menu"
        active: false
        onClicked: {
          activePopup = ""
          leftBar.menuClicked()
        }
      }

      Item { Layout.fillHeight: true }

      // ─── Eye toggle ───────────────────────────────────────────────────────
      Item {
        Layout.alignment: Qt.AlignHCenter
        width: 48
        height: 48

        SvgIcon {
          anchors.centerIn: parent
          source: leftBar.shellHidden
                  ? "../assets/nav-eye-on.svg"
                  : "../assets/nav-eye-off.svg"
          size: 48
          color: leftBar.shellHidden ? DeskTheme.accent : DeskTheme.ink
          Behavior on color { ColorAnimation { duration: 120 } }
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: leftBar.toggleShellHidden()
        }
      }
    }
  }

  // ─── Media Popup ──────────────────────────────────────────────────────────
  PopupWindow {
    id: mediaPopup
    visible: leftBar.activePopup === "media"
    color: "transparent"

    property real screenW: leftBar.screen ? leftBar.screen.width : Quickshell.screens[0].width
    property real screenH: leftBar.screen ? leftBar.screen.height : Quickshell.screens[0].height
    property real barWidth: leftBar.implicitWidth

    implicitWidth: screenW - barWidth
    implicitHeight: screenH

    anchor {
      window: leftBar
      edges: Edges.Top | Edges.Left
      rect: Qt.rect(barWidth, 0, screenW - barWidth, screenH)
    }

    MouseArea {
      anchors.fill: parent
      hoverEnabled: false
      onClicked: leftBar.activePopup = ""
    }

    Item {
      id: mediaBox
      readonly property real anchorRegionHeight: 980
      x: 12
      y: (anchorRegionHeight - height) / 2
      width: mediaContent.implicitWidth + 44
      height: mediaContent.implicitHeight + 44

      opacity: mediaPopup.visible ? 1 : 0
      Behavior on opacity {
        NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
      }

      transform: Translate {
        x: mediaPopup.visible ? 0 : -24
        Behavior on x {
          NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }
      }

      Item {
        anchors.fill: parent

        PanelSurface {}

        MouseArea {
          anchors.fill: parent
          onClicked: {}
        }

        Media {
          id: mediaContent
          anchors.centerIn: parent
        }
      }
    }
  }

  // ─── Placeholder Popup ────────────────────────────────────────────────────
  PopupWindow {
    id: placeholderPopup
    visible: leftBar.activePopup !== "" && leftBar.activePopup !== "media"
    implicitWidth: 220
    implicitHeight: 80
    color: "transparent"

    anchor {
      window: leftBar
      edges: Edges.Right
      rect: Qt.rect(
        -2,
        (leftBar.height - implicitHeight) / 2,
        leftBar.implicitWidth,
        implicitHeight
      )
    }
  }
}

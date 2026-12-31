import QtQuick
import Quickshell
import Quickshell.Wayland
import "../services"

// Bayangan di tepi layar: di atas wallpaper, di bawah semua window.
// Tidak memakan tempat dan tidak menangkap klik.
PanelWindow {
  id: root
  property bool shellHidden: false

  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  mask: Region {}
  WlrLayershell.layer: WlrLayer.Bottom
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  WlrLayershell.namespace: "edgescrim"

  Item {
    anchors.fill: parent
    opacity: root.shellHidden ? 0 : DeskTheme.scrimStrength
    Behavior on opacity { NumberAnimation { duration: 200 } }

    // Kiri: di belakang LeftBar
    Rectangle {
      anchors { top: parent.top; bottom: parent.bottom; left: parent.left }
      width: 330
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0.0;  color: Qt.alpha(DeskTheme.shade, 0.88) }
        GradientStop { position: 0.35; color: Qt.alpha(DeskTheme.shade, 0.52) }
        GradientStop { position: 1.0;  color: Qt.alpha(DeskTheme.shade, 0.0) }
      }
    }

    // Atas: di belakang TopBar
    Rectangle {
      anchors { top: parent.top; left: parent.left; right: parent.right }
      height: 190
      gradient: Gradient {
        GradientStop { position: 0.0;  color: Qt.alpha(DeskTheme.shade, 0.85) }
        GradientStop { position: 0.36; color: Qt.alpha(DeskTheme.shade, 0.68) }
        GradientStop { position: 1.0;  color: Qt.alpha(DeskTheme.shade, 0.0) }
      }
    }

    // Bawah: penyeimbang, lebih tipis
    Rectangle {
      anchors { bottom: parent.bottom; left: parent.left; right: parent.right }
      height: 200
      gradient: Gradient {
        GradientStop { position: 0.0; color: Qt.alpha(DeskTheme.shade, 0.0) }
        GradientStop { position: 1.0; color: Qt.alpha(DeskTheme.shade, 0.65) }
      }
    }
  }
}

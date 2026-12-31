import QtQuick
import "../services"

// Garis pemisah dengan belah ketupat kecil di ujung kiri.
Item {
  implicitHeight: 7
  Rectangle { width: 5; height: 5; rotation: 45; color: DeskTheme.accent; anchors.verticalCenter: parent.verticalCenter; x: 1 }
  Rectangle { x: 12; width: parent.width - 12; height: 1; color: DeskTheme.line; anchors.verticalCenter: parent.verticalCenter }
}

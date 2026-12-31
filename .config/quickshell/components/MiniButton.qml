import QtQuick
import "../services"

// Tombol kecil / pilihan. selected = kertas.
Rectangle {
  id: root
  property string text: ""
  property bool selected: false
  signal clicked()

  implicitWidth: Math.max(56, label.implicitWidth + 24)
  implicitHeight: 28
  color: selected ? DeskTheme.ink : area.containsMouse ? DeskTheme.raised : DeskTheme.card
  border.color: selected ? DeskTheme.ink : DeskTheme.line
  border.width: 1
  Behavior on color { ColorAnimation { duration: 120 } }

  Rectangle { visible: root.selected; width: 4; height: parent.height; color: DeskTheme.accent }
  Text {
    id: label
    anchors.centerIn: parent
    text: root.text
    color: root.selected ? DeskTheme.onPaper : DeskTheme.ink
    font.family: "Josefin Sans"
    font.pixelSize: 12
  }
  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}

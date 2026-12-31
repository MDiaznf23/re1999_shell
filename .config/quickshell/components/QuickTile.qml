import QtQuick
import "../services"

// Tombol cepat di panel Control. Aktif = kertas, tidak aktif = gelap.
Item {
  id: root
  property url icon
  property string label: ""
  property string status: ""
  property bool active: false
  signal clicked()

  implicitHeight: 52
  readonly property color fg: active ? DeskTheme.onPaper : DeskTheme.ink

  Rectangle {
    anchors.fill: parent
    visible: !root.active
    color: area.containsMouse ? DeskTheme.raised : DeskTheme.card
    border.color: DeskTheme.line
    border.width: 1
    Behavior on color { ColorAnimation { duration: 120 } }
  }
  PaperStrip { visible: root.active; opacity: area.containsMouse ? 0.88 : 1 }

  SvgIcon {
    id: ic
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    source: root.icon
    size: 21
    color: root.fg
  }
  Column {
    anchors { left: ic.right; leftMargin: 11; right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter }
    Text {
      width: parent.width; elide: Text.ElideRight
      text: root.label; color: root.fg
      font.family: "Playfair Display"; font.pixelSize: 14
    }
    Text {
      width: parent.width; elide: Text.ElideRight
      text: root.status; color: Qt.alpha(root.fg, 0.72)
      font.family: "Josefin Sans"; font.pixelSize: 12
    }
  }
  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}

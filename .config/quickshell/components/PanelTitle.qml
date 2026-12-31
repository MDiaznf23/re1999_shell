import QtQuick
import "../services"

// Judul panel: huruf serif dengan sapuan aksen di bawahnya.
Item {
  id: root
  property string text: ""
  property int size: 19
  implicitWidth: label.implicitWidth
  implicitHeight: label.implicitHeight

  Rectangle {
    x: -3
    y: label.baselineOffset - 2
    width: Math.min(label.contentWidth * 0.75, 90)
    height: 6
    color: Qt.alpha(DeskTheme.accent, 0.5)
  }
  Text {
    id: label
    width: root.width
    text: root.text
    color: DeskTheme.ink
    elide: Text.ElideRight
    font.family: "Playfair Display"
    font.pixelSize: root.size
  }
}

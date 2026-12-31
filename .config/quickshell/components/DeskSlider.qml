import QtQuick
import QtQuick.Controls
import "../services"

Slider {
  id: root
  implicitHeight: 30
  implicitWidth: 120

  background: Item {
    x: root.leftPadding
    y: root.topPadding + root.availableHeight / 2 - height / 2
    width: root.availableWidth
    height: 8
    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 2; color: DeskTheme.line }
    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: root.visualPosition * parent.width; height: 4; color: DeskTheme.accent }
  }
  handle: Rectangle {
    x: root.leftPadding + root.visualPosition * root.availableWidth - width / 2
    y: root.topPadding + root.availableHeight / 2 - height / 2
    width: 13; height: 13
    rotation: 45
    antialiasing: true
    color: root.pressed ? DeskTheme.accent : DeskTheme.ink
    border.color: DeskTheme.accent
    border.width: 2
  }
}

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import "../components"
import "../services"

PanelWindow {
  id: root

  implicitWidth: 348
  implicitHeight: Math.min(contentColumn.implicitHeight + 50, 560)

  property bool isShowing: false

  Timer {
    id: showTimer
    interval: 16
    onTriggered: root.isShowing = true
  }

  onVisibleChanged: {
    if (visible) {
      isShowing = false
      showTimer.start()
    } else {
      isShowing = false
    }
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
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

  PwObjectTracker {
    id: tracker
    objects: Pipewire.nodes.values
  }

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
      id: innerRect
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
        id: contentColumn
        anchors.fill: parent
        anchors.margins: 19
        spacing: 8

        // Header
        RowLayout {
          Layout.fillWidth: true
          PanelTitle {
            text: "Audio Devices"
            Layout.fillWidth: true
          }
          Rectangle {
            width: 20; height: 20
            color: closeArea.containsMouse ? DeskTheme.raised : "transparent"
            radius: 2
            Text { anchors.centerIn: parent; text: "✕"; color: DeskTheme.ink; font.pixelSize: 12 }
            MouseArea {
              id: closeArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: root.requestClose()
            }
          }
        }

        PanelLine { Layout.fillWidth: true }

        // Output Label
        Text {
          text: "Output"
          color: DeskTheme.ink
          font.pixelSize: 13
          font.family: "Playfair Display"
        }

        ScriptModel {
          id: outputModel
          values: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream)
        }

        // Output List
        ListView {
          id: outputList
          Layout.fillWidth: true
          Layout.preferredHeight: outputModel.values.length * 48
          clip: true
          spacing: 4
          model: outputModel

          ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
            width: 3
            contentItem: Rectangle {
              implicitWidth: 2; implicitHeight: 2; radius: 2
              color: DeskTheme.accent
              opacity: parent.pressed ? 1.0 : parent.hovered ? 0.8 : 0.5
            }
            background: Rectangle {
              implicitWidth: 2; radius: 2
              color: Qt.alpha(DeskTheme.ink, 0.14)
              opacity: 0.5
            }
          }

          delegate: Rectangle {
            required property var modelData
            readonly property bool isDefault: Pipewire.defaultAudioSink !== null
                                              && modelData.id === Pipewire.defaultAudioSink.id

            width: ListView.view.width
            height: 44
            radius: 2
            color: isDefault ? "transparent" : DeskTheme.card

            PaperStrip { visible: isDefault }

            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: 10
              anchors.rightMargin: 10
              spacing: 8

              Text {
                text: "󰕾"
                color: isDefault ? DeskTheme.onPaper : DeskTheme.ink
                font.pixelSize: 16
              }

              Text {
                text: modelData.description || modelData.name || ""
                color: isDefault ? DeskTheme.onPaper : DeskTheme.ink
                font.pixelSize: 13
                font.family: "Playfair Display"
                elide: Text.ElideRight
                Layout.fillWidth: true
              }

              Rectangle {
                width: 40; height: 22
                radius: 2
                color: isDefault ? DeskTheme.accent : Qt.alpha(DeskTheme.ink, 0.14)
                Behavior on color { ColorAnimation { duration: 150 } }

                Text {
                  anchors.centerIn: parent
                  text: isDefault ? "✓" : "Set"
                  color: isDefault ? DeskTheme.onPaper : DeskTheme.ink
                  font.pixelSize: 12
                  font.family: "Josefin Sans"
                }

                MouseArea {
                  anchors.fill: parent
                  onClicked: Pipewire.preferredDefaultAudioSink = modelData
                }
              }
            }
          }
        }

        PanelLine { Layout.fillWidth: true }

        // Input Label
        Text {
          text: "Input"
          color: DeskTheme.ink
          font.pixelSize: 13
          font.family: "Playfair Display"
        }

        ScriptModel {
          id: inputModel
          values: Pipewire.nodes.values.filter(n => !n.isSink && !n.isStream && n.audio !== null)
        }

        // Input List
        ListView {
          id: inputList
          Layout.fillWidth: true
          Layout.preferredHeight: inputModel.values.length * 48
          clip: true
          spacing: 4
          model: inputModel

          ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
            width: 3
            contentItem: Rectangle {
              implicitWidth: 2; implicitHeight: 2; radius: 2
              color: DeskTheme.accent
              opacity: parent.pressed ? 1.0 : parent.hovered ? 0.8 : 0.5
            }
            background: Rectangle {
              implicitWidth: 2; radius: 2
              color: Qt.alpha(DeskTheme.ink, 0.14)
              opacity: 0.5
            }
          }

          delegate: Rectangle {
            required property var modelData
            readonly property bool isDefault: Pipewire.defaultAudioSource !== null
                                              && modelData.id === Pipewire.defaultAudioSource.id

            width: ListView.view.width
            height: 44
            radius: 2
            color: isDefault ? "transparent" : DeskTheme.card

            PaperStrip { visible: isDefault }

            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: 10
              anchors.rightMargin: 10
              spacing: 8

              Text {
                text: "󰍬"
                color: isDefault ? DeskTheme.onPaper : DeskTheme.ink
                font.pixelSize: 16
              }

              Text {
                text: modelData.description || modelData.name || ""
                color: isDefault ? DeskTheme.onPaper : DeskTheme.ink
                font.pixelSize: 13
                font.family: "Playfair Display"
                elide: Text.ElideRight
                Layout.fillWidth: true
              }

              Rectangle {
                width: 40; height: 22
                radius: 2
                color: isDefault ? DeskTheme.accent : Qt.alpha(DeskTheme.ink, 0.14)
                Behavior on color { ColorAnimation { duration: 150 } }

                Text {
                  anchors.centerIn: parent
                  text: isDefault ? "✓" : "Set"
                  color: isDefault ? DeskTheme.onPaper : DeskTheme.ink
                  font.pixelSize: 12
                  font.family: "Josefin Sans"
                }

                MouseArea {
                  anchors.fill: parent
                  onClicked: Pipewire.preferredDefaultAudioSource = modelData
                }
              }
            }
          }
        }

        // Bottom padding
        Item { Layout.fillWidth: true; height: 4 }
      }
    }
  }
}

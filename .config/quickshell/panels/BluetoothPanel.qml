import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Qt5Compat.GraphicalEffects
import Quickshell.Bluetooth
import "../components"
import "../services"

PanelWindow {
  id: root

  implicitWidth: 348
  implicitHeight: 420

  property bool isShowing: false
  property string toastMsg: ""
  property bool isToastError: false
  property bool showToast: false

  function displayToast(msg, isError) {
    root.toastMsg = msg
    root.isToastError = isError
    root.showToast = true
    toastTimer.restart()
  }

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
        anchors.fill: parent
        anchors.margins: 19
        spacing: 10

        RowLayout {
          Layout.fillWidth: true

          PanelTitle {
            text: "Bluetooth"
            Layout.fillWidth: true
          }

          Rectangle {
            width: 32; height: 16
            radius: 2
            color: BluetoothService.enabled ? DeskTheme.accent : Qt.alpha(DeskTheme.ink, 0.14)

            Behavior on color {
              ColorAnimation { duration: 150 }
            }

            Rectangle {
              width: 12; height: 12
              radius: 2
              color: DeskTheme.ink
              anchors.verticalCenter: parent.verticalCenter
              x: BluetoothService.enabled ? 18 : 3

              Behavior on x {
                NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
              }
            }

            MouseArea {
              anchors.fill: parent
              onClicked: BluetoothService.toggle()
            }
          }

          Rectangle {
            width: 20; height: 20
            color: closeArea.containsMouse ? DeskTheme.raised : "transparent"
            radius: 2
            Text {
              anchors.centerIn: parent
              text: "✕"
              color: DeskTheme.ink
              font.pixelSize: 12
            }
            MouseArea {
              id: closeArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: root.requestClose()
            }
          }
        }

        PanelLine { Layout.fillWidth: true }

        Text {
          visible: !BluetoothService.available
          text: "No adapter Bluetooth"
          color: DeskTheme.ink
          font.pixelSize: 13
          font.family: "Playfair Display"
          Layout.alignment: Qt.AlignHCenter
        }

        Text {
          visible: BluetoothService.available && !BluetoothService.enabled
          text: "Bluetooth is off"
          color: DeskTheme.ink
          font.pixelSize: 13
          font.family: "Playfair Display"
          Layout.alignment: Qt.AlignHCenter
        }

        ListView {
          id: deviceList
          Layout.fillWidth: true
          Layout.fillHeight: true
          clip: true
          spacing: 6
          visible: BluetoothService.enabled
          model: BluetoothService.allDevices

          Text {
            anchors.centerIn: parent
            text: "No devices"
            color: DeskTheme.ink
            font.pixelSize: 13
            font.family: "Playfair Display"
            visible: deviceList.count === 0
          }

          delegate: Rectangle {
            id: deviceItem
            required property var modelData

            readonly property string deviceAddress: modelData.address
            readonly property bool isConnected: modelData.connected

            readonly property bool isProcessing: BluetoothService.connectingAddress === deviceAddress

            onIsConnectedChanged: {
                BluetoothService.clearConnecting(deviceAddress)
            }

            width: deviceList.width
            height: 55
            color: isConnected ? "transparent" : deviceArea.containsMouse ? DeskTheme.raised : DeskTheme.card
            radius: 2

            PaperStrip { visible: deviceItem.isConnected }

            Behavior on color { ColorAnimation { duration: 100 } }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                Text {
                    Layout.alignment: Qt.AlignVCenter
                    topPadding: -2
                    text: {
                        var ic = deviceItem.modelData.icon
                        if (ic.includes("headset") || ic.includes("headphone") || ic.includes("audio")) return "󰋋"
                        if (ic.includes("phone"))    return "󰄜"
                        if (ic.includes("keyboard")) return "󰌌"
                        if (ic.includes("mouse"))    return "󰍽"
                        if (ic.includes("computer")) return "󰇄"
                        return "󰂯"
                    }
                    color: deviceItem.isConnected ? DeskTheme.onPaper : DeskTheme.ink
                    font.pixelSize: 32
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: deviceItem.modelData.name
                        color: deviceItem.isConnected ? DeskTheme.onPaper : DeskTheme.ink
                        font.pixelSize: 13
                        font.family: "Playfair Display"
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    Text {
                        visible: deviceItem.isProcessing || deviceItem.isConnected || deviceItem.modelData.paired
                        text: {
                            if (deviceItem.isProcessing) return deviceItem.isConnected ? "Disconnecting..." : "Connecting..."
                            if (deviceItem.isConnected) return "Connected"
                            if (deviceItem.modelData.paired) return "Paired"
                            return ""
                        }
                        color: deviceItem.isProcessing
                            ? (deviceItem.isConnected ? DeskTheme.onPaper : DeskTheme.accent)
                            : deviceItem.isConnected
                                ? Qt.alpha(DeskTheme.onPaper, 0.75)
                                : DeskTheme.inkDim
                        font.pixelSize: 12
                        font.family: "Josefin Sans"
                    }
                }

                Rectangle {
                    width: 40; height: 22
                    radius: 2
                    color: deviceItem.isProcessing
                        ? DeskTheme.accent
                        : deviceItem.isConnected
                            ? DeskTheme.accent
                            : Qt.alpha(DeskTheme.ink, 0.14)
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Text {
                        anchors.centerIn: parent
                        text: deviceItem.isProcessing ? "..." : (deviceItem.isConnected ? "On" : "Off")
                        color: deviceItem.isProcessing
                            ? DeskTheme.onPaper
                            : deviceItem.isConnected
                                ? DeskTheme.onPaper
                                : DeskTheme.ink
                        font.pixelSize: 12
                        font.family: "Josefin Sans"
                    }
                }
            }

            MouseArea {
                id: deviceArea
                anchors.fill: parent
                hoverEnabled: true

                enabled: BluetoothService.connectingAddress === "" || BluetoothService.connectingAddress === deviceItem.deviceAddress

                onClicked: {
                    BluetoothService.connectDevice(deviceItem.deviceAddress)

                    var actionMsg = deviceItem.isConnected
                        ? "Disconnecting from " + deviceItem.modelData.name + "..."
                        : "Connecting to " + deviceItem.modelData.name + "..."
                    root.displayToast(actionMsg, false)
                }
            }
        }
        }

        Item {
          Layout.fillHeight: true
          visible: !BluetoothService.enabled
        } 
      }

      Rectangle {
        id: toastContainer
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(toastLabel.implicitWidth + 32, parent.width - 48)
        height: 32
        radius: 2
        
        color: DeskTheme.ink
        border.color: root.isToastError ? "#FF5252" : DeskTheme.accent
        border.width: 1
        
        opacity: root.showToast ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

        Text {
          id: toastLabel
          anchors.centerIn: parent
          width: Math.min(implicitWidth, parent.width - 32)
          elide: Text.ElideRight
          text: root.toastMsg
          color: DeskTheme.onPaper
          font.pixelSize: 13
          font.family: "Playfair Display"
        }

        Timer {
          id: toastTimer
          interval: 3500
          onTriggered: root.showToast = false
        }
      }   
    }  
  }
}

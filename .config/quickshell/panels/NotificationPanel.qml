import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../components"
import "../services"

PanelWindow {
  id: root

  implicitWidth: 348
  implicitHeight: 420

  property bool isShowing: false
  property var notifServer
  property string activeTab: "Recent"

  property var groupedList: {
    if (!notifServer || !notifServer.history) return []
    var now = Date.now()
    var oneHour = 60 * 60 * 1000
    var groups = {}
    var order = []

    for (var i = 0; i < notifServer.history.length; i++) {
      var item = notifServer.history[i]
      var app = item.appName || "Unknown"
      if (!groups[app]) {
        groups[app] = { appName: app, items: [], latestTimestamp: 0 }
        order.push(app)
      }
      groups[app].items.push({ originalIndex: i, data: item })
      if ((item.timestamp || 0) > groups[app].latestTimestamp)
        groups[app].latestTimestamp = item.timestamp || 0
    }

    var result = []
    for (var j = 0; j < order.length; j++) {
      var g = groups[order[j]]
      var isRecent = (now - g.latestTimestamp) < oneHour
      result.push({
        type: "group",
        appName: g.appName,
        items: g.items,
        section: isRecent ? "Recent" : "Earlier",
        count: g.items.length
      })
    }
    return result
  }

  property var filteredList: root.groupedList.filter(g => g.section === root.activeTab)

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
        spacing: 8

        // Header
        RowLayout {
          Layout.fillWidth: true

          PanelTitle {
            text: "Notifications"
            Layout.fillWidth: true
          }

          Rectangle {
            width: 20; height: 20
            color: clearArea.containsMouse ? DeskTheme.raised : "transparent"
            radius: 2
            Text {
              anchors.centerIn: parent
              text: "󰃢"
              color: DeskTheme.ink
              font.pixelSize: 14
            }
            MouseArea {
              id: clearArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: notifServer.clearHistory()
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

        // Tab buttons
        RowLayout {
          Layout.fillWidth: true
          spacing: 4

          Repeater {
            model: ["Recent", "Earlier"]
            delegate: Rectangle {
              required property string modelData
              Layout.fillWidth: true
              height: 28
              radius: 2
              color: root.activeTab === modelData
                ? DeskTheme.ink : DeskTheme.card

              Behavior on color { ColorAnimation { duration: 150 } }

              Text {
                anchors.centerIn: parent
                text: modelData
                font.pixelSize: 13
                font.family: "Playfair Display"
                font.bold: root.activeTab === modelData
                color: root.activeTab === modelData
                  ? DeskTheme.onPaper : DeskTheme.ink
              }

              MouseArea {
                anchors.fill: parent
                onClicked: root.activeTab = modelData
              }
            }
          }
        }

        // List
        ListView {
          id: groupList
          Layout.fillWidth: true
          Layout.fillHeight: true
          clip: true
          spacing: 4
          model: root.filteredList

          Text {
            anchors.centerIn: parent
            text: "No Notifications"
            color: DeskTheme.ink
            font.pixelSize: 13
            font.family: "Playfair Display"
            visible: groupList.count === 0
          }

          delegate: Item {
            id: groupDelegate
            required property int index
            required property var modelData

            width: groupList.width
            height: groupColumn.implicitHeight

            Column {
              id: groupColumn
              width: parent.width
              spacing: 3

              // App header 
              Rectangle {
                width: parent.width
                height: 24
                color: "transparent"
                visible: groupDelegate.modelData.count > 1

                RowLayout {
                  anchors.fill: parent
                  anchors.leftMargin: 8
                  anchors.rightMargin: 8

                  Rectangle {
                    width: 6; height: 6
                    radius: 3
                    color: DeskTheme.accent
                    Layout.alignment: Qt.AlignVCenter
                  }

                  Text {
                    text: groupDelegate.modelData.appName
                    color: DeskTheme.ink
                    font.pixelSize: 12
                    font.family: "Playfair Display"
                    Layout.fillWidth: true
                  }

                  Text {
                    text: groupDelegate.modelData.count + " notifications"
                    color: DeskTheme.inkDim
                    font.pixelSize: 12
                    font.family: "Playfair Display"
                  }
                }
              }

              // Notif items in group
              Repeater {
                model: groupDelegate.modelData.items

                delegate: Rectangle {
                  id: notifItem
                  required property var modelData

                  width: groupColumn.width
                  height: itemContent.implicitHeight + 16
                  color: notifArea.containsMouse ? DeskTheme.raised : DeskTheme.card

                  radius: 2

                  Behavior on color {
                    ColorAnimation { duration: 100 }
                  }

                  // Dismiss button 
                  Rectangle {
                    width: 16; height: 16
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.topMargin: 5
                    anchors.rightMargin: 5
                    color: dismissArea.containsMouse ? DeskTheme.raised : "transparent"
                    radius: 3
                    z: 2

                    Text {
                      anchors.centerIn: parent
                      text: "✕"
                      color: DeskTheme.ink
                      font.pixelSize: 9
                    }

                    MouseArea {
                      id: dismissArea
                      anchors.fill: parent
                      hoverEnabled: true
                      onClicked: notifServer.removeFromHistory(notifItem.modelData.originalIndex)
                    }
                  }

                  RowLayout {
                    id: itemContent
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.leftMargin: 10
                    anchors.rightMargin: 26
                    anchors.topMargin: 8
                    spacing: 8

                    // App icon 
                    Rectangle {
                      visible: groupDelegate.modelData.count === 1
                      width: 42; height: 42
                      radius: 2
                      color: Qt.alpha(DeskTheme.ink, 0.14)
                      Layout.alignment: Qt.AlignVCenter

                      Text {
                        anchors.centerIn: parent
                        text: "󰂚"
                        color: DeskTheme.ink
                        font.pixelSize: 16
                      }
                    }

                    ColumnLayout {
                      Layout.fillWidth: true
                      spacing: 1

                      // App name + time 
                      RowLayout {
                        Layout.fillWidth: true
                        visible: groupDelegate.modelData.count === 1

                        Text {
                          text: notifItem.modelData.data.appName
                          color: DeskTheme.accent
                          font.pixelSize: 12
                          font.family: "Playfair Display"
                          Layout.fillWidth: true
                          elide: Text.ElideRight
                        }

                        Text {
                          text: notifItem.modelData.data.time
                          color: DeskTheme.inkDim
                          font.pixelSize: 12
                          font.family: "Playfair Display"
                        }
                      }

                      // Time 
                      Text {
                        visible: groupDelegate.modelData.count > 1
                        text: notifItem.modelData.data.time
                        color: DeskTheme.inkDim
                        font.pixelSize: 12
                        font.family: "Playfair Display"
                      }

                      Text {
                        text: notifItem.modelData.data.summary
                        color: DeskTheme.ink
                        font.pixelSize: 13
                        font.family: "Playfair Display"
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                      }

                      Text {
                        text: notifItem.modelData.data.body
                        color: DeskTheme.inkDim
                        font.pixelSize: 12
                        font.family: "Playfair Display"
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                        visible: text !== ""
                      }
                    }
                  }

                  MouseArea {
                    id: notifArea
                    anchors.fill: parent
                    hoverEnabled: true
                    propagateComposedEvents: true
                    onClicked: (mouse) => { mouse.accepted = false }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}

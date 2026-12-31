import QtQuick
import QtQuick.Layouts

import "../services"

Rectangle {
  id: notifItem
  
  required property var notification
  
  signal dismissClicked()
  
  height: contentLayout.height + 20
  
  color: DeskTheme.card

  Rectangle { width: 3; height: parent.height; color: DeskTheme.accent }
  
  ColumnLayout {
    id: contentLayout
    anchors {
      left: parent.left
      right: parent.right
      top: parent.top
      margins: 10
      leftMargin: 14
    }
    spacing: 5
    
    RowLayout {
      Layout.fillWidth: true
      
      Text {
        text: notification.appName || "Notification"
        color: DeskTheme.accent
        font.pixelSize: 13
        font.family: "Playfair Display"
        Layout.fillWidth: true
      }
      
      // Close button
      Rectangle {
        width: 20
        height: 20
        color: closeArea.containsMouse ? DeskTheme.raised : "transparent"
        radius: 2
        
        Text {
          anchors.centerIn: parent
          text: "×"
          color: DeskTheme.ink
          font.pixelSize: 16
          font.bold: true
        }
        
        MouseArea {
          id: closeArea
          anchors.fill: parent
          hoverEnabled: true
          onClicked: notifItem.dismissClicked()
        }
      }
    }
    
    Text {
      text: notification.summary || ""
      color: DeskTheme.ink
      font.pixelSize: 14
      font.family: "Playfair Display"
      wrapMode: Text.WordWrap
      Layout.fillWidth: true
    }
    
    Text {
      text: notification.body || ""
      color: DeskTheme.inkDim
      font.pixelSize: 13
      font.family: "Playfair Display"
      wrapMode: Text.WordWrap
      Layout.fillWidth: true
      visible: notification.body !== ""
    }

    Flow {
      Layout.fillWidth: true
      spacing: 8
      visible: notification.actions && notification.actions.length > 0
      
      Repeater {
        model: notification.actions || []
        
        onItemAdded: function(index, item) {
          item.actionTriggered.connect(function(actionObj) {
            actionObj.invoke()             
            notifItem.dismissClicked()     
          })
        }
        
        delegate: Rectangle {
          id: actionBtn
          
          signal actionTriggered(var actionObj)
          
          visible: modelData.text !== "" && modelData.id !== "default"
          width: actionText.implicitWidth + 24
          height: 28
          radius: 2
          color: actionArea.containsMouse ? DeskTheme.accent : Qt.alpha(DeskTheme.ink, 0.14)
          
          Behavior on color { ColorAnimation { duration: 150 } }

          Text {
            id: actionText
            anchors.centerIn: parent
            text: modelData.text || "Action"
            color: actionArea.containsMouse
            ? DeskTheme.onPaper
            : DeskTheme.ink
            font.pixelSize: 13
            font.family: "Playfair Display"
          }
          
          MouseArea {
            id: actionArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
              actionBtn.actionTriggered(modelData)
            }
          }
        }
      }
    }
  }
}

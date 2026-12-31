import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../components"
import "../services"

PanelWindow {
  id: notifWindow
  
  required property var notificationServer
  property real totalContentHeight: contentColumn.implicitHeight + 20
  
  property bool shouldAnimate: false
  property bool isHiding: false
  property bool isHovering: false
  property bool dndActive: false 

  anchors {
    top: true
    bottom: false
    right: false
  }
  
  margins {
    top: 0
  }
  
  visible: (notificationServer.notifications.length > 0 || isHiding) && !dndActive
  
  implicitWidth: 400
  implicitHeight: Math.max(122, contentColumn.implicitHeight + 46)
  
  color: "transparent"
  
  exclusionMode: ExclusionMode.Ignore
  
  WlrLayershell.layer: WlrLayer.Top

  onVisibleChanged: {
    if (visible && notificationServer.notifications.length > 0) {
      isHiding = false
      shouldAnimate = false
      showTimer.start()
      autoDismissTimer.restart()
    } else if (!visible) {
      autoDismissTimer.stop()
      isHiding = false
      shouldAnimate = false
      isHovering = false
    }
  }
  
  Timer {
    id: showTimer
    interval: 50
    onTriggered: {
      shouldAnimate = true
    }
  }
  
  Timer {
    id: autoDismissTimer
    interval: 3000
    running: false
    onTriggered: {
      if (notificationServer.notifications.length > 0) {
        isHiding = true
        shouldAnimate = false
        clearTimer.start()
      }
    }
  }
  
  Timer {
    id: clearTimer
    interval: 350
    onTriggered: {
      notificationServer.clearAll()
      isHiding = false
    }
  }
  
  Connections {
    target: notificationServer
    function onNotificationsChanged() {
      if (notificationServer.notifications.length > 0) {
        if (isHiding) {
          clearTimer.stop()
          isHiding = false
          shouldAnimate = true
        }
        if (!isHovering) {
          autoDismissTimer.restart()
        }
      } else {
        isHiding = false
      }
    }
  }

  HoverHandler {
    id: hoverHandler
    onHoveredChanged: {
      notifWindow.isHovering = hovered
      if (hovered) {
        autoDismissTimer.stop()
      } else {
        if (notificationServer.notifications.length > 0 && !notifWindow.isHiding) {
          autoDismissTimer.restart()
        }
      }
    }
  }
  
  Rectangle {
    id: mainRect
    x: (notifWindow.width - width) / 2
    y: shouldAnimate ? 12 : -mainRect.height
    width: 340
    height: contentColumn.implicitHeight + 32
    color: "transparent"

    PanelSurface {}
    
    opacity: shouldAnimate ? 1 : 0
    
    Behavior on y {
      enabled: notifWindow.shouldAnimate
      NumberAnimation { duration: 200; easing.type: Easing.InOutCubic }
    }
    
    Behavior on opacity {
      NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    }
    
    Behavior on height {
      NumberAnimation { duration: 200 }
    }
    
    Column {
      id: contentColumn
      anchors {
        left: parent.left
        right: parent.right
        top: parent.top
        leftMargin: 16
        rightMargin: 16
        topMargin: 16
      }

      spacing: 10
      
      Repeater {
        model: Math.min(notificationServer.notifications.length, 3)
        
        delegate: NotificationItem {
          id: delegateItem
          required property int index
          
          width: contentColumn.width 
          
          property var rawNotif: (index < notificationServer.notifications.length) ? notificationServer.notifications[index] : null
          notification: (rawNotif && rawNotif.appName !== undefined) ? rawNotif : null
          
          visible: notification !== null
          opacity: notification ? 1 : 0

          onDismissClicked: {
            notification.dismiss()
          }
        }
      }
    }
  }
}

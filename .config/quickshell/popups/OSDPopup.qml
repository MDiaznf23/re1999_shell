import QtQuick
import QtQuick.Controls 
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../components"
import "../services"

PanelWindow {
  id: osdPopup
  
  anchors {
    bottom: true
    right: true
  }
  
  margins {
    bottom: 4
    right: 2
  }
    
  implicitWidth: 130
  implicitHeight: 275
    
  color: "transparent"
  
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  
  exclusionMode: ExclusionMode.Ignore
  property bool isShowing: false
  
  signal requestClose()  
    
  Timer {
    id: hideTimer
    interval: 3000
    onTriggered: {
      isShowing = false
      closeDelayTimer.start()
    }  
  }

  Timer {
    id: closeDelayTimer
    interval: 300
    onTriggered: requestClose()
  }
    
  Process {
    id: getVolumeProc
    command: ["bash", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf \"%.0f\", $2 * 100}'"]
    running: false
    
    stdout: StdioCollector {
      onStreamFinished: {
        let vol = parseInt(this.text.trim())
        if (!isNaN(vol)) {
            volumeSlider.value = vol
        }
      }
    }
  }
    
  Process {
    id: getBrightnessProc
    command: ["bash", "-c", "brightnessctl get | awk -v max=$(brightnessctl max) '{print int($1*100/max)}'"]
    running: false
    
    stdout: StdioCollector {
      onStreamFinished: {
        let bright = parseInt(this.text.trim())
        if (!isNaN(bright)) {
          brightnessSlider.value = bright
        }
      }
    }
  }
    
  Rectangle {
    anchors.centerIn: parent
    width: 110
    height: 260
    color: "transparent"

    PanelSurface {}

    transform: Translate {
      y: isShowing ? 0 : 300
      Behavior on y {
        NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
      }
    }
      
    RowLayout {
      anchors.fill: parent
      anchors.rightMargin: 12
      anchors.topMargin: 12
      anchors.bottomMargin: 12 
      anchors.leftMargin: 12
      spacing: 0
      
      // --- VOLUME SLIDER ---
      ColumnLayout {
        Layout.fillHeight: true
        Layout.fillWidth: true
        spacing: 10
        
        Rectangle {
          Layout.alignment: Qt.AlignHCenter
          width: 36
          height: 36
          color: "transparent"

          SvgIcon { anchors.centerIn: parent; source: Icons.volume(volumeSlider.value, StateGlobals.volMuted); size: 21; color: DeskTheme.ink }
        }
          
        Slider {
          id: volumeSlider
          Layout.fillHeight: true
          Layout.preferredWidth: 40
          Layout.alignment: Qt.AlignHCenter
          orientation: Qt.Vertical
              
          from: 0
          to: 100
          value: 50
          
          onMoved: {
            let vol = value / 100.0
            setVolumeProcess.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", vol.toFixed(2)]
            setVolumeProcess.running = true
            hideTimer.restart()
          }
                  
          background: Item {
            x: volumeSlider.leftPadding + volumeSlider.availableWidth / 2 - width / 2
            y: volumeSlider.topPadding
            width: 4
            height: volumeSlider.availableHeight
            Rectangle { x: 1; width: 2; height: parent.height; color: DeskTheme.line }
            Rectangle {
              y: parent.height * (1 - volumeSlider.position)
              width: 4
              height: parent.height * volumeSlider.position
              color: DeskTheme.accent
            }
          }

          handle: Rectangle {
            x: volumeSlider.leftPadding + volumeSlider.availableWidth / 2 - width / 2
            y: volumeSlider.topPadding + volumeSlider.availableHeight * (1 - volumeSlider.position) - height / 2
            width: 13; height: 13
            rotation: 45
            antialiasing: true
            color: DeskTheme.ink
            border.color: DeskTheme.accent
            border.width: 2
          }
        }
              
        Text {
          text: Math.round(volumeSlider.value) + "%"
          font.pixelSize: 13
          font.family: "Playfair Display"
          color: DeskTheme.ink
          Layout.alignment: Qt.AlignHCenter
        }
      }
          

      ColumnLayout {
        Layout.fillHeight: true
        Layout.fillWidth: true
        spacing: 10
              
        Rectangle {
          Layout.alignment: Qt.AlignHCenter
          width: 36
          height: 36
          color: "transparent"

          SvgIcon { anchors.centerIn: parent; source: Icons.brightness(brightnessSlider.value); size: 21; color: DeskTheme.ink }
        }
              
        Slider {
          id: brightnessSlider
          Layout.fillHeight: true
          Layout.preferredWidth: 40
          Layout.alignment: Qt.AlignHCenter
          orientation: Qt.Vertical
              
          from: 0
          to: 100
          value: 50
            
          onMoved: {
            setBrightnessProcess.command = ["brightnessctl", "s", Math.round(value) + "%"]
            setBrightnessProcess.running = true
            hideTimer.restart()
          }
                  
          background: Item {
            x: brightnessSlider.leftPadding + brightnessSlider.availableWidth / 2 - width / 2
            y: brightnessSlider.topPadding
            width: 4
            height: brightnessSlider.availableHeight
            Rectangle { x: 1; width: 2; height: parent.height; color: DeskTheme.line }
            Rectangle {
              y: parent.height * (1 - brightnessSlider.position)
              width: 4
              height: parent.height * brightnessSlider.position
              color: DeskTheme.accent
            }
          }

          handle: Rectangle {
            x: brightnessSlider.leftPadding + brightnessSlider.availableWidth / 2 - width / 2
            y: brightnessSlider.topPadding + brightnessSlider.availableHeight * (1 - brightnessSlider.position) - height / 2
            width: 13; height: 13
            rotation: 45
            antialiasing: true
            color: DeskTheme.ink
            border.color: DeskTheme.accent
            border.width: 2
          }
        }
              
        Text {
          text: Math.round(brightnessSlider.value) + "%"
          font.pixelSize: 13
          font.family: "Playfair Display"
          color: DeskTheme.ink 
          Layout.alignment: Qt.AlignHCenter
        }
      }
    }
  }

  Process {
    id: setVolumeProcess
    running: false
  }
    
  Process {
    id: setBrightnessProcess
    running: false
  }

  function restartTimer() {
    hideTimer.restart()
    getVolumeProc.running = true
    getBrightnessProc.running = true
  }
  
  onVisibleChanged: {
    if (visible) {
      isShowing = true
      getVolumeProc.running = true
      getBrightnessProc.running = true
      hideTimer.restart()
    }
  }
} 

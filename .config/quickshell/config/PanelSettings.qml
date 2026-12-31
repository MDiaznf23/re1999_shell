import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "../components"
import "../services"

PanelWindow {
  id: root

  readonly property int panelWidth: 336
  readonly property int panelHeight: Math.min(560, height - 24)

  property bool wifiEnabled: false
  property bool dndActive: false 
  signal dndToggled()
  
  Process {
    id: wifiStatusCheck
    command: ["bash", "-c", "nmcli radio wifi"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        root.wifiEnabled = text.trim() === "enabled"
      }
    }
  }

  Process {
    id: audioEventWatcher
    command: ["bash", "-c", "pactl subscribe | grep --line-buffered \"Event 'change' on sink\""]
    running: true
    stdout: SplitParser {
      onRead: data => {
        panelGetVolume.running = true
      }
    }
  }

  Timer {
    interval: 3000
    repeat: true
    running: true
    onTriggered: wifiStatusCheck.running = true
  }

  signal openBluetooth()
  signal openWifi()
  signal openAudio()
  signal openNotifications()
  signal requestClose()

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }

  margins {
    top: 70
  }

  color: "transparent"

  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  property var notifHistory: []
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

  Process {
    id: panelGetVolume
    command: ["bash", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf \"%.0f\", $2 * 100}'"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        let vol = parseInt(text.trim())
        if (!isNaN(vol)) panelVolumeSlider.value = vol
      }
    }
  }

  Process {
    id: panelGetBrightness
    command: ["bash", "-c", "brightnessctl get | awk -v max=$(brightnessctl max) '{print int($1*100/max)}'"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        let bright = parseInt(text.trim())
        if (!isNaN(bright)) panelBrightnessSlider.value = bright
      }
    }
  }

  Process { id: panelSetVolume; running: false }
  Process { id: panelSetBrightness; running: false }

  property bool nightModeOn: false

  MouseArea {
    anchors.fill: parent
    onClicked: root.requestClose()
  }

  Item {
    id: mainRect
    width: root.panelWidth
    height: root.panelHeight
    anchors { top: parent.top; right: parent.right; rightMargin: 12 }

    opacity: root.isShowing ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

    transform: Translate {
      x: root.isShowing ? 0 : 40
      Behavior on x { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
    }

    PanelSurface {}
    MouseArea { anchors.fill: parent; onClicked: {} }

    ColumnLayout {
      anchors { fill: parent; margins: 20 }
      spacing: 10

      PanelTitle { Layout.fillWidth: true; text: "Control" }

      // ── Tombol cepat ──────────────────────────────────────────────────────
      GridLayout {
        Layout.fillWidth: true
        columns: 2
        columnSpacing: 8
        rowSpacing: 8
        uniformCellWidths: true

        QuickTile {
          Layout.fillWidth: true
          icon: Icons.url(root.wifiEnabled ? "wifi" : "wifi-off")
          label: "Wifi"
          status: !root.wifiEnabled ? "Off" : (StateGlobals.wifiSSID || "Not connected")
          active: root.wifiEnabled
          onClicked: root.openWifi()
        }
        QuickTile {
          Layout.fillWidth: true
          icon: Icons.url(BluetoothService.enabled ? "bluetooth" : "bluetooth-off")
          label: "Bluetooth"
          status: !BluetoothService.enabled ? "Off" : BluetoothService.hasConnected ? BluetoothService.connectedDevices[0].name : "No device"
          active: BluetoothService.enabled
          onClicked: root.openBluetooth()
        }
        QuickTile {
          Layout.fillWidth: true
          icon: Icons.url("moon")
          label: "Night Mode"
          status: root.nightModeOn ? "On" : "Off"
          active: root.nightModeOn
          onClicked: {
            root.nightModeOn = !root.nightModeOn
            Quickshell.execDetached(["/bin/bash", Quickshell.shellDir + "/scripts/toggle_night_mode.sh"])
          }
        }
        QuickTile {
          Layout.fillWidth: true
          icon: Icons.url("bell-off")
          label: "DND"
          status: root.dndActive ? "On" : "Off"
          active: root.dndActive
          onClicked: root.dndToggled()
        }
        QuickTile {
          Layout.fillWidth: true
          icon: Icons.url("pipette")
          label: "Color Picker"
          status: "Pick a color"
          onClicked: Quickshell.execDetached(["hyprpicker", "-a"])
        }
        QuickTile {
          Layout.fillWidth: true
          icon: Icons.url("speaker")
          label: "Audio"
          status: "Choose device"
          onClicked: root.openAudio()
        }
      }

      PanelLine { Layout.fillWidth: true }

      // ── Kecerahan & volume ────────────────────────────────────────────────
      GridLayout {
        Layout.fillWidth: true
        columns: 3
        columnSpacing: 12
        rowSpacing: 0

        SvgIcon { source: Icons.brightness(panelBrightnessSlider.value); size: 20; color: DeskTheme.ink }
        DeskSlider {
          id: panelBrightnessSlider
          Layout.fillWidth: true
          from: 1; to: 100; value: 50
          onMoved: {
            panelSetBrightness.command = ["brightnessctl", "s", Math.round(value) + "%"]
            panelSetBrightness.running = true
          }
        }
        Text {
          Layout.preferredWidth: 28
          horizontalAlignment: Text.AlignRight
          text: Math.round(panelBrightnessSlider.value)
          color: DeskTheme.ink
          font.family: "Josefin Sans"; font.pixelSize: 15
        }

        SvgIcon { source: Icons.volume(panelVolumeSlider.value, StateGlobals.volMuted); size: 20; color: DeskTheme.ink }
        DeskSlider {
          id: panelVolumeSlider
          Layout.fillWidth: true
          from: 0; to: 100; value: 50
          onMoved: {
            let vol = value / 100.0
            panelSetVolume.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", vol.toFixed(2)]
            panelSetVolume.running = true
          }
        }
        Text {
          Layout.preferredWidth: 28
          horizontalAlignment: Text.AlignRight
          text: Math.round(panelVolumeSlider.value)
          color: DeskTheme.ink
          font.family: "Josefin Sans"; font.pixelSize: 15
        }
      }

      PanelLine { Layout.fillWidth: true }

      // ── Notifikasi ────────────────────────────────────────────────────────
      MouseArea {
        id: notifHeader
        Layout.fillWidth: true
        implicitHeight: 24
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.openNotifications()

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: "Notifications"
          color: DeskTheme.ink
          font.family: "Playfair Display"; font.pixelSize: 16
        }
        SvgIcon {
          anchors { right: parent.right; verticalCenter: parent.verticalCenter }
          source: Icons.url("chevron-right")
          size: 18
          color: notifHeader.containsMouse ? DeskTheme.accent : DeskTheme.ink
        }
      }

      ListView {
        id: notifList
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 6
        model: root.notifHistory
        boundsBehavior: Flickable.StopAtBounds

        Text {
          anchors.centerIn: parent
          visible: notifList.count === 0
          text: "No new notifications"
          color: DeskTheme.inkDim
          font.family: "Playfair Display"; font.pixelSize: 14
        }

        delegate: Rectangle {
          required property var modelData
          width: ListView.view.width
          height: 52
          color: DeskTheme.card

          Rectangle { width: 2; height: parent.height; color: DeskTheme.accent }
          Text {
            id: notifTime
            anchors { right: parent.right; rightMargin: 10; top: parent.top; topMargin: 9 }
            text: modelData.time
            color: DeskTheme.inkDim
            font.family: "Josefin Sans"; font.pixelSize: 12
          }
          Text {
            anchors { left: parent.left; leftMargin: 12; right: notifTime.left; rightMargin: 8; top: parent.top; topMargin: 9 }
            text: modelData.appName
            color: DeskTheme.accent
            elide: Text.ElideRight
            font.family: "Josefin Sans"; font.pixelSize: 12
          }
          Text {
            anchors { left: parent.left; leftMargin: 12; right: parent.right; rightMargin: 10; bottom: parent.bottom; bottomMargin: 7 }
            text: modelData.summary
            color: DeskTheme.ink
            elide: Text.ElideRight
            font.family: "Playfair Display"; font.pixelSize: 14
          }
        }
      }
    }
  }
}

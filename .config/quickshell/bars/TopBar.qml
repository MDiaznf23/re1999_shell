import QtQuick
import Quickshell.Io
import QtQuick.Layouts 
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import "../services"
import ".."
import "../components"

PanelWindow {
  id: topBar
  signal menuClicked()
  signal panelClicked()
  signal clipboardClicked()
  property bool isOpen: false
  property bool isMenuOpen: false
  property bool anyPanelOpen: false
  property bool shellHidden: false
  signal requestShellSettings()
  anchors { top: true; left: true; right: true }
  implicitHeight: 100

  color: "transparent"
  property int borderHeight: 2

  Timer {
    id: batteryHideTimer
    interval: 200
    onTriggered: batteryPopup.visible = false
  }

  Timer {
    id: btHideTimer
    interval: 200
    onTriggered: btPopup.visible = false
  }

  Timer {
    id: wifiHideTimer
    interval: 200
    onTriggered: wifiPopup.visible = false
  }

  // Background 
  Rectangle {
    id: topPanel
    anchors.fill: parent
    antialiasing: true
    layer.enabled: true
    color: "transparent"
        
    RowLayout {
      anchors.fill: parent
      anchors.leftMargin: 15 
      anchors.rightMargin: 15
      spacing: 11
      transform: Translate { y: -1 }
      visible: !topBar.shellHidden
      opacity: topBar.shellHidden ? 0 : 1
      Behavior on opacity { NumberAnimation { duration: 200 } }

      Item {
        width: 80
        height: parent.height

        ColumnLayout {
          anchors.centerIn: parent
          spacing: -9

          Item {
            width: 80
            height: 80
            Layout.alignment: Qt.AlignHCenter

            // Oval, titik halftone, garis miring, dan orbit yang terputus.
            // Digambar sekali, lalu hanya digambar ulang kalau warnanya berubah.
            Canvas {
              id: orbitArt
              anchors.centerIn: parent
              width: 100
              height: 80
              property color tone: DeskTheme.accent
              property color ink: DeskTheme.ink
              onToneChanged: requestPaint()
              onInkChanged: requestPaint()

              onPaint: {
                var c = getContext("2d"), cx = 50, cy = 40, x, y, i
                c.reset()

                function oval(rx, ry, deg, from, to) {
                  var r = deg * Math.PI / 180
                  c.beginPath()
                  for (var a = from; a <= to; a += 2) {
                    var t = a * Math.PI / 180, ex = rx * Math.cos(t), ey = ry * Math.sin(t)
                    var px = cx + ex * Math.cos(r) - ey * Math.sin(r)
                    var py = cy + ex * Math.sin(r) + ey * Math.cos(r)
                    if (a === from) c.moveTo(px, py); else c.lineTo(px, py)
                  }
                }

                oval(40, 18, -20, 0, 360)
                c.closePath()
                c.fillStyle = Qt.alpha(tone, 0.18)
                c.fill()

                for (y = -7; y <= 7; y++) for (x = -10; x <= 10; x++) {
                  var dx = x * 3 + (Math.abs(y) % 2) * 1.5, dy = y * 2.2
                  var f = 1 - Math.sqrt(dx * dx / 676 + dy * dy / 256)
                  if (f <= 0.05) continue
                  c.fillStyle = Qt.alpha(tone, 0.1 + 0.6 * f)
                  c.beginPath()
                  c.arc(cx + dx, cy + dy, 1.05 * Math.pow(f, 0.6), 0, Math.PI * 2)
                  c.fill()
                }

                c.strokeStyle = tone
                c.lineWidth = 1.2
                var parts = [[-108, 200], [206, 226], [232, 246]]
                for (i = 0; i < parts.length; i++) { oval(40, 20, 25, parts[i][0], parts[i][1]); c.stroke() }

                c.strokeStyle = Qt.alpha(ink, 0.7)
                c.lineWidth = 1
                var ticks = [[2, 45, 18, 37], [23, 34.5, 27, 32.5], [74, 27, 86, 20], [30, 63, 42, 56.5], [72, 49, 89, 40], [66, 52.2, 69.5, 50.3]]
                for (i = 0; i < ticks.length; i++) {
                  c.beginPath(); c.moveTo(ticks[i][0], ticks[i][1]); c.lineTo(ticks[i][2], ticks[i][3]); c.stroke()
                }
              }
            }

            // Penanda yang berjalan di orbit
            Rectangle {
              id: orbitBall
              width: 6.5
              height: 6.5
              rotation: 45
              antialiasing: true
              color: DeskTheme.ink

              property real angleDeg: 0
              readonly property real ex: 40 * Math.cos(angleDeg * Math.PI / 180)
              readonly property real ey: 20 * Math.sin(angleDeg * Math.PI / 180)
              readonly property real tilt: 25 * Math.PI / 180
              x: 40 + ex * Math.cos(tilt) - ey * Math.sin(tilt) - width / 2
              y: 40 + ex * Math.sin(tilt) + ey * Math.cos(tilt) - height / 2

              NumberAnimation on angleDeg {
                from: 0
                to: 360
                duration: 4000
                loops: Animation.Infinite
                running: true
              }
            }

            // Hari berjalan: kosong jam 00:00, penuh jam 24:00
            Rectangle {
              x: 4
              y: 68
              width: 72
              height: 2
              color: Qt.alpha(DeskTheme.ink, 0.18)

              Rectangle {
                readonly property var now: StateGlobals.clockDateMin
                width: parent.width * (now.getHours() * 60 + now.getMinutes()) / 1440
                height: parent.height
                color: DeskTheme.accent
              }
            }

            // Ikon di tengah
            Item {
              width: 20
              height: 20
              anchors.centerIn: parent

              SvgIcon {
                anchors.fill: parent
                source: Qt.resolvedUrl(Quickshell.shellDir + "/assets/CachyOS-flat.svg")
                size: 20
                color: DeskTheme.ink
              }

              MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: requestShellSettings()
              }
            }
          }

          Column {
            Layout.alignment: Qt.AlignHCenter
            spacing: -2

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(StateGlobals.clockDate, "hh:mm")
                color: DeskTheme.ink
                font.pixelSize: 14
                font.family: "Josefin Sans"
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDate(StateGlobals.clockDate, "ddd, dd MMM")
                color: DeskTheme.ink
                font.pixelSize: 12
                font.family: "Playfair Display"
            }
          }
        }
      }

      RowLayout {
        spacing: 4

        Rectangle {
          id: workspaceRect
          Layout.alignment: Qt.AlignVCenter
          Layout.preferredWidth: workspaceLayout.width + 10 
          height: 80
          color: "transparent"
          
          property var workspaceList: []


          Process {
            id: workProc
            running: true
            command: ["bash", Quickshell.shellDir + "/scripts/get-workspaces.sh"]
            
            stdout: SplitParser {
              onRead: function(data) {
                try {
                  if (data.trim() !== "") {
                    var newList = JSON.parse(data).sort((a, b) => a.id - b.id)
                    if (JSON.stringify(newList) !== JSON.stringify(workspaceRect.workspaceList)) {
                      workspaceRect.workspaceList = newList
                    }
                  }
                } 
                catch(e) {
                  console.log("JSON Error: " + e)
                }
              }
            } 
          }

          // Latar strip: garis tipis atas-bawah dan kotak catur yang memudar
          Canvas {
            x: -6
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width + 11 + iconText.width + 26
            height: 46
            property color line: DeskTheme.accent
            property color body: DeskTheme.ink
            onLineChanged: requestPaint()
            onBodyChanged: requestPaint()

            onPaint: {
              var c = getContext("2d"), w = width, h = height, g
              c.reset()

              g = c.createLinearGradient(0, 0, w, 0)
              g.addColorStop(0, Qt.alpha(body, 0))
              g.addColorStop(0.3, Qt.alpha(body, 0.07))
              g.addColorStop(0.75, Qt.alpha(body, 0.11))
              g.addColorStop(1, Qt.alpha(body, 0))
              c.fillStyle = g
              c.fillRect(0, 2, w, h - 4)

              // [tepi y, mulai, selesai]: dua garis yang sengaja tidak sejajar
              var lines = [[1.5, 0.1, 0.78], [h - 1.5, 0.02, 0.9]]
              for (var i = 0; i < 2; i++) {
                var l = lines[i]
                g = c.createLinearGradient(w * l[1], 0, w * l[2], 0)
                g.addColorStop(0, Qt.alpha(line, 0))
                g.addColorStop(0.55, Qt.alpha(line, 0.85))
                g.addColorStop(0.95, Qt.alpha(line, 0.5))
                g.addColorStop(1, Qt.alpha(line, 0))
                c.fillStyle = g
                c.fillRect(w * l[1], l[0] - 0.5, w * (l[2] - l[1]), 1)
              }

              var q = 7, cols = 6
              for (var x = 0; x < cols; x++) for (var y = 0; y < 4; y++) {
                if ((x + y) % 2) continue
                c.fillStyle = Qt.alpha(body, 0.2 * (1 - y / 4) * (0.35 + 0.65 * x / cols))
                c.fillRect(w - q * (cols - x), 4 + y * q, q, q)
              }
            }
          }

          RowLayout {
            id: workspaceLayout
            anchors.centerIn: parent
            spacing: 7 

            Repeater {
              id: workspaceRepeater
              model: workspaceRect.workspaceList

              Item {
                id: workspaceItem
                width: hasApp ? (appRow.width+6) : (modelData.focused ? 32 : 24)
                height: 14

                property var workspaceData: modelData 
                property bool isFocused: modelData.focused
                property bool hasApp: modelData.apps && modelData.apps.length > 0

                property int offset: 0
                property int maxVisible: 3
                property var visibleApps: {
                  var all = workspaceData.apps
                  if (!all || all.length <= maxVisible) return all ?? []
                  var result = []
                  for (var i = 0; i < maxVisible; i++) {
                      result.push(all[(offset + i) % all.length])
                  }
                  return result
                }

                Timer {
                  interval: 5000
                  running: workspaceItem.workspaceData.apps && workspaceItem.workspaceData.apps.length > workspaceItem.maxVisible
                  repeat: true
                  onTriggered: workspaceItem.offset = (workspaceItem.offset + 1) % workspaceItem.workspaceData.apps.length
                }

                Canvas {
                  // Cincin di belakang ikon: aktif = aksen + kilau, lainnya tipis
                  anchors { fill: appRow; margins: -8 }
                  visible: parent.hasApp
                  property bool on: workspaceItem.isFocused
                  property color tone: on ? DeskTheme.accent : DeskTheme.ink
                  onOnChanged: requestPaint()
                  onToneChanged: requestPaint()

                  onPaint: {
                    var c = getContext("2d"), m = 4, w = width - m * 2, h = height - m * 2, r = h / 2
                    c.reset()
                    c.beginPath()
                    c.arc(m + r, m + r, r, Math.PI / 2, Math.PI * 1.5, false)
                    c.lineTo(m + w - r, m)
                    c.arc(m + w - r, m + r, r, -Math.PI / 2, Math.PI / 2, false)
                    c.closePath()
                    c.fillStyle = Qt.alpha(tone, on ? 0.2 : 0.05)
                    c.fill()
                    c.lineWidth = on ? 1.6 : 1
                    c.strokeStyle = Qt.alpha(tone, on ? 0.95 : 0.4)
                    c.setLineDash([h * 1.1, 4, 5, 4])
                    c.stroke()
                    if (!on) return
                    var stars = [[m + 3, m + 7, 4], [m + w - 3, m + h - 7, 4]]
                    c.fillStyle = DeskTheme.ink
                    for (var i = 0; i < stars.length; i++) {
                      var sx = stars[i][0], sy = stars[i][1], a = stars[i][2], b = a * 0.25
                      c.beginPath()
                      c.moveTo(sx, sy - a); c.lineTo(sx + b, sy - b); c.lineTo(sx + a, sy); c.lineTo(sx + b, sy + b)
                      c.lineTo(sx, sy + a); c.lineTo(sx - b, sy + b); c.lineTo(sx - a, sy); c.lineTo(sx - b, sy - b)
                      c.closePath(); c.fill()
                    }
                  }
                }

                Row {
                  id: appRow
                  anchors.centerIn: parent
                  spacing: 3 
                  visible: parent.hasApp

                  Repeater {
                    model: workspaceItem.visibleApps

                    Image {
                      width: 32
                      height: 32
                      fillMode: Image.PreserveAspectFit
                      smooth: true
                      sourceSize: Qt.size(31, 32)
                      source: {
                        var cls = modelData.class.toLowerCase()

                        var entry = DesktopEntries.heuristicLookup(cls)

                        if (!entry) {
                          var all = DesktopEntries.applications.values
                          for (var i = 0; i < all.length; i++) {
                            if (all[i].name.toLowerCase() === cls || all[i].id.toLowerCase() === cls) {
                              entry = all[i]
                              break
                            }
                          }
                        }

                        if (!entry || !entry.icon) {
                          var steamMatch = cls.match(/^steam_app_(\d+)$/)
                          if (steamMatch) {
                            var appId = steamMatch[1]
                            var all2 = DesktopEntries.applications.values
                            for (var j = 0; j < all2.length; j++) {
                              if (all2[j].execString && all2[j].execString.indexOf("rungameid/" + appId) !== -1) {
                                entry = all2[j]
                                break
                              }
                            }
                          }
                        }

                        if (entry && entry.icon) {
                          if (entry.icon.charAt(0) === "/") {
                            return "file://" + entry.icon
                          }
                          var path = Quickshell.iconPath(entry.icon, true)
                          if (path) return path
                        }

                        var path2 = Quickshell.iconPath(cls, true)
                        if (path2) return path2

                        return Qt.resolvedUrl(Quickshell.shellDir + "/assets/error.png")
                      }
                      opacity: workspaceItem.isFocused ? 1.0 : 0.5
                      Behavior on opacity { NumberAnimation { duration: 300 } }
                    }          
                  }
                }

                Canvas {
                  // Workspace kosong: aktif = aksen + kilau, lainnya tipis
                  anchors.centerIn: parent
                  width: workspaceItem.isFocused ? 32 : 24
                  height: width
                  visible: !parent.hasApp
                  property bool on: workspaceItem.isFocused
                  property color tone: on ? DeskTheme.accent : DeskTheme.ink
                  onOnChanged: requestPaint()
                  onToneChanged: requestPaint()

                  onPaint: {
                    var c = getContext("2d"), m = 2, w = width - m * 2, h = height - m * 2, r = h / 2
                    c.reset()
                    c.beginPath()
                    c.arc(m + r, m + r, r, Math.PI / 2, Math.PI * 1.5, false)
                    c.lineTo(m + w - r, m)
                    c.arc(m + w - r, m + r, r, -Math.PI / 2, Math.PI / 2, false)
                    c.closePath()
                    c.fillStyle = Qt.alpha(tone, on ? 0.2 : 0.05)
                    c.fill()
                    c.lineWidth = on ? 1.6 : 1
                    c.strokeStyle = Qt.alpha(tone, on ? 0.95 : 0.4)
                    // cincin polos
                    c.stroke()
                    if (!on) return
                    var stars = [[width / 2, height / 2, 6]]
                    c.fillStyle = DeskTheme.ink
                    for (var i = 0; i < stars.length; i++) {
                      var sx = stars[i][0], sy = stars[i][1], a = stars[i][2], b = a * 0.25
                      c.beginPath()
                      c.moveTo(sx, sy - a); c.lineTo(sx + b, sy - b); c.lineTo(sx + a, sy); c.lineTo(sx + b, sy + b)
                      c.lineTo(sx, sy + a); c.lineTo(sx - b, sy + b); c.lineTo(sx - a, sy); c.lineTo(sx - b, sy - b)
                      c.closePath(); c.fill()
                    }
                  }
                }

                MouseArea {
                  anchors.fill: parent
                  hoverEnabled: true
                  onClicked: {
                    Compositor.focusWorkspace(modelData.id)
                  }
                }
              } 
            }
          }
        }
      }

      SvgIcon {
        id: iconText
        source: StateGlobals.weatherIconSource
        size: 40
        color: DeskTheme.ink
      }

      // Spacer
      Item { 
        Layout.fillWidth: true 
      } 

      Item {
        id: statusBox
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: statusRow.width + 26
        implicitHeight: 40

        // Garis tipis di bawah ikon: terputus-putus, lalu siku di ujung kanan
        readonly property color lineColor: Qt.alpha(DeskTheme.ink, 0.45)
        readonly property real lineY: height + 1

        Rectangle { x: 9; y: statusBox.lineY - 7; width: 1; height: 7; color: statusBox.lineColor }
        Rectangle { x: 9; y: statusBox.lineY; width: 34; height: 1; color: statusBox.lineColor }
        Rectangle { x: 61; y: statusBox.lineY; width: statusBox.width - 61 - 66; height: 1; color: statusBox.lineColor }
        Rectangle { x: statusBox.width - 63; y: statusBox.lineY; width: 9; height: 1; color: statusBox.lineColor }
        Rectangle { x: statusBox.width - 46; y: statusBox.lineY; width: 46; height: 1; color: statusBox.lineColor }
        Rectangle { x: statusBox.width - 1; y: statusBox.lineY - 22; width: 1; height: 22; color: statusBox.lineColor }
        Rectangle { x: statusBox.width - 11; y: statusBox.lineY - 22; width: 11; height: 1; color: statusBox.lineColor }

        Row {
          id: statusRow
          anchors.verticalCenter: parent.verticalCenter
          spacing: 20

          Repeater {
            model: [
              { icon: Icons.url("wifi"), label: StateGlobals.wifiSSID,
                font: "Playfair Display", size: 36, dy: -5, sp: -28, w: 40, lm: 36, adj: 16 },
              { icon: StateGlobals.batIconSource, label: StateGlobals.batDesc,
                font: "Josefin Sans", size: 50, dy: -2, sp: -32, w: 48, lm: 40, adj: 0 },
              { icon: BluetoothService.iconSource,
    label: BluetoothService.hasConnected ? BluetoothService.connectedDevices[0].name : "No device",
    font: "Playfair Display", size: 32, dy: -3, sp: -36, w: 48, lm: 40, adj: 26 }
            ]

            delegate: Rectangle {
              width: lay.width - modelData.adj
              height: 32
              color: "transparent"
              radius: 15

              RowLayout {
                id: lay
                anchors.centerIn: parent
                spacing: modelData.sp

                SvgIcon {
                  source: modelData.icon
                  size: modelData.size
                  color: DeskTheme.ink
                  transform: Translate { y: modelData.dy }
                  z: 1
                }

                Rectangle {
                  color: Qt.alpha(DeskTheme.shade, 0.35)
                  radius: 2
                  implicitWidth: txt.implicitWidth + modelData.w
                  implicitHeight: 24
                  Text {
                    id: txt
                    anchors.left: parent.left
                    anchors.leftMargin: modelData.lm
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.label
                    color: DeskTheme.ink
                    font.family: modelData.font
                    font.pixelSize: 16
                  }
                }
              }
            }
          }
        }
      }

      // Tombol pembuka panel Control
      Item {
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: 40
        implicitHeight: 40

        SvgIcon {
          anchors.centerIn: parent
          source: Qt.resolvedUrl(Quickshell.shellDir + "/assets/panel-list.svg")
          size: 28
          color: panelArea.containsMouse ? DeskTheme.accent : DeskTheme.ink
        }
        MouseArea {
          id: panelArea
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: topBar.panelClicked()
        }
      }
    } 
  }   
}

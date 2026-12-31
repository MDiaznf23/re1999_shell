import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "../services"

Item {
  id: root
  implicitWidth: mediaRow.width
  implicitHeight: mediaRow.height

  property bool showDropdown: false

  // Palet ikut wallpaper lewat DeskTheme
  readonly property color r99_ink: Qt.alpha(DeskTheme.shade, 1)
  readonly property color r99_paper: DeskTheme.ink
  readonly property color r99_paper_dim: DeskTheme.inkDim
  readonly property color r99_accent: DeskTheme.accent
  readonly property color r99_accent_dim: DeskTheme.line
  readonly property color r99_gold: DeskTheme.accent
  readonly property color r99_gold_dim: DeskTheme.inkDim

  function formatTime(us) {
    var s = Math.floor((us || 0) / 1000000)
    var m = Math.floor(s / 60)
    return m + ":" + String(s % 60).padStart(2, "0")
  }

  Row {
    id: mediaRow
    spacing: 18

    // --- COVER ART, vignette ---
    Item {
      id: coverFrame
      width: 156
      height: 156
      anchors.verticalCenter: parent.verticalCenter

      Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.width: 1
        border.color: DeskTheme.line
      }

      Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        color: root.r99_ink
        z: 0
      }

      ClippingWrapperRectangle {
        anchors.fill: parent
        color: "transparent"
        anchors.margins: 2
        z: 1

        Item {
          anchors.fill: parent

          Image {
            id: coverImage
            anchors.fill: parent
            source: MediaState.mediaData.cover ? "file://" + MediaState.mediaData.cover : ""
            visible: MediaState.mediaData.cover !== undefined && MediaState.mediaData.cover !== ""
            fillMode: Image.PreserveAspectCrop
            smooth: true
            opacity: visible && status === Image.Ready ? 1 : 0
            Behavior on opacity {
              NumberAnimation { duration: 300; easing.type: Easing.InOutQuad }
            }
          }

          Rectangle {
            anchors.fill: parent
            gradient: Gradient {
              orientation: Gradient.Vertical
              GradientStop { position: 0.0; color: "#33000000" }
              GradientStop { position: 0.6; color: "#00000000" }
              GradientStop { position: 1.0; color: "#66000000" }
            }
          }
        }
      }

      Text {
        text: "✦"
        color: root.r99_gold
        font.pixelSize: 12
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 4
        anchors.rightMargin: 4
        opacity: 0.85
        z: 2
      }
    }

    // --- info, player selector, progress, controls ---
    Column {
      spacing: 6
      anchors.verticalCenter: parent.verticalCenter
      width: 270

      // player selector
      Item {
        width: parent.width
        height: 20

        MouseArea {
          id: dropdownToggle
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: root.showDropdown = !root.showDropdown

          Row {
            spacing: 4
            Text {
              text: "♫ " + (MediaState.mediaData.player || "No Player")
              color: root.r99_paper_dim
              font.family: "Josefin Sans"
              font.letterSpacing: 0.5
              font.pixelSize: 13
              anchors.verticalCenter: parent.verticalCenter
            }
            Text {
              text: root.showDropdown ? "▲" : "▼"
              color: root.r99_gold_dim
              font.pixelSize: 7
              anchors.verticalCenter: parent.verticalCenter
            }
          }
        }
      }

      // label card: title / divider / artist / status
      Item {
        id: labelCard
        width: parent.width
        height: titleColumn.height + 12

        Canvas {
          anchors.fill: parent
          antialiasing: true
          property color line: DeskTheme.line
          onLineChanged: requestPaint()
          onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.strokeStyle = line
            ctx.lineWidth = 1
            var notch = 10
            ctx.beginPath()
            ctx.moveTo(0, 6)
            ctx.lineTo(0, height - 6)
            ctx.lineTo(6, height)
            ctx.lineTo(width - notch, height)
            ctx.lineTo(width, height - notch)
            ctx.lineTo(width, 6)
            ctx.lineTo(width - 6, 0)
            ctx.lineTo(6, 0)
            ctx.closePath()
            ctx.stroke()
          }
        }

        Column {
          id: titleColumn
          spacing: 3
          width: parent.width - 16
          anchors.centerIn: parent

          Text {
            text: MediaState.mediaData.title || "No Song Playing"
            color: root.r99_paper
            font.family: "Playfair Display"
            font.weight: Font.DemiBold
            font.pixelSize: 18
            width: parent.width
            elide: Text.ElideRight
          }

          Row {
            spacing: 3
            Repeater {
              model: 20
              Rectangle {
                width: 2; height: 1
                color: root.r99_gold_dim
                opacity: 0.6
              }
            }
          }

          Row {
            width: parent.width
            spacing: 8

            Text {
              width: Math.min(implicitWidth, parent.width - 70)
              text: MediaState.mediaData.artist || "Unknown Artist"
              color: root.r99_paper_dim
              font.family: "Josefin Sans"
              font.letterSpacing: 0.4
              font.pixelSize: 13
              elide: Text.ElideRight
            }

            Text {
              text: MediaState.mediaData.status || ""
              color: MediaState.mediaData.status === "Playing"
                ? root.r99_accent
                : root.r99_paper_dim
              font.family: "Josefin Sans"
              font.pixelSize: 12
              font.capitalization: Font.AllUppercase
              font.letterSpacing: 1
            }
          }
        }
      }

      // progress bar + timer
      Row {
        spacing: 6
        width: parent.width

        Text {
          text: root.formatTime(MediaState.mediaData.position)
          color: root.r99_gold_dim
          font.family: "Josefin Sans"
          font.pixelSize: 12
          anchors.verticalCenter: parent.verticalCenter
        }

        Item {
          id: progressWrapper
          width: parent.width - 92
          height: 16
          anchors.verticalCenter: parent.verticalCenter

          Rectangle {
            id: remainingBar
            x: waveCanvas.currentW
            width: parent.width - x
            height: 2
            radius: 1
            anchors.verticalCenter: parent.verticalCenter
            color: root.r99_accent_dim
            opacity: 0.4
          }

          Canvas {
            id: waveCanvas
            anchors.fill: parent
            antialiasing: true

            property color tone: DeskTheme.accent
            onToneChanged: requestPaint()
            property int marginLeft: 4
            property real currentW: Math.max(marginLeft, width * progress)
            property real phase: 0
            property bool isPlaying: MediaState.mediaData.status === "Playing"

            property real rawProgress: (MediaState.mediaData.length > 0)
              ? Math.min((MediaState.mediaData.position / MediaState.mediaData.length), 1.0)
              : 0

            property real progress: rawProgress
            Behavior on progress {
              NumberAnimation { duration: 1000; easing.type: Easing.Linear }
            }

            NumberAnimation on phase {
              from: 0; to: Math.PI * 2
              duration: 3000
              loops: Animation.Infinite
              running: waveCanvas.isPlaying
            }

            onPhaseChanged: requestPaint()
            onProgressChanged: requestPaint()
            onIsPlayingChanged: requestPaint()

            onPaint: {
              var ctx = getContext("2d");
              ctx.reset();

              var w = currentW;
              var h = height / 2;
              var amplitude = isPlaying ? 3 : 0;
              var frequency = 0.2;


              ctx.beginPath();
              ctx.lineWidth = 2.5;
              ctx.lineCap = "round";
              ctx.strokeStyle = tone;
              ctx.moveTo(0, h);

              for (var x = 0; x <= w; x++) {
                var fadeIn = (x < 15) ? x / 15 : 1;
                var fadeOut = (w - x < 10) ? (w - x) / 10 : 1;
                var y = h + Math.sin(x * frequency - phase) * (amplitude * fadeIn * fadeOut);
                ctx.lineTo(x, y);
              }

              ctx.stroke();
            }
          }

          Rectangle {
            width: 11
            height: 11
            rotation: 45
            antialiasing: true
            x: waveCanvas.currentW - (width / 2)
            anchors.verticalCenter: parent.verticalCenter
            color: root.r99_paper
            border.width: 2
            border.color: root.r99_gold
          }
        }

        Text {
          text: root.formatTime(MediaState.mediaData.length)
          color: root.r99_gold_dim
          font.family: "Josefin Sans"
          font.pixelSize: 12
          anchors.verticalCenter: parent.verticalCenter
        }
      }

      // control
      Row {
        spacing: 18
        height: 42

        Item {
          width: 28; height: 28
          anchors.verticalCenter: parent.verticalCenter
          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: MediaState.executePlayerctl("previous")
            Text {
              anchors.centerIn: parent
              text: "󰒮"
              color: root.r99_paper
              font.pixelSize: 18
            }
          }
        }

        Item {
          width: 40; height: 40
          anchors.verticalCenter: parent.verticalCenter
          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: MediaState.executePlayerctl("play-pause")

            Rectangle {
              anchors.fill: parent
              rotation: 45
              scale: 0.8
              antialiasing: true
              color: DeskTheme.ink
              border.width: 2
              border.color: DeskTheme.accent
            }

            Text {
              anchors.centerIn: parent
              text: MediaState.mediaData.status === "Playing" ? "󰏤" : "󰐊"
              color: DeskTheme.onPaper
              font.pixelSize: 18
            }
          }
        }

        Item {
          width: 28; height: 28
          anchors.verticalCenter: parent.verticalCenter
          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: MediaState.executePlayerctl("next")
            Text {
              anchors.centerIn: parent
              text: "󰒭"
              color: root.r99_paper
              font.pixelSize: 18
            }
          }
        }
      }
    }
  }

  // --- DROPDOWN PLAYER LIST ---
  Rectangle {
    visible: root.showDropdown && MediaState.playerList.length > 0
    width: 150
    height: MediaState.playerList.length * 26
    color: root.r99_ink
    z: 9999
    border.color: root.r99_gold_dim
    border.width: 1
    anchors.top: mediaRow.top
    anchors.left: mediaRow.left
    anchors.leftMargin: 174
    anchors.topMargin: 24

    Column {
      anchors.fill: parent
      anchors.margins: 2

      Repeater {
        model: MediaState.playerList

        MouseArea {
          width: 146
          height: 26
          cursorShape: Qt.PointingHandCursor
          hoverEnabled: true

          onClicked: {
            MediaState.selectedPlayer = modelData.player
            root.showDropdown = false
          }

          Rectangle {
            anchors.fill: parent
            color: parent.containsMouse ? DeskTheme.raised : "transparent"
          }

          Row {
            anchors.centerIn: parent
            spacing: 6
            Text {
              text: modelData.player
              color: MediaState.selectedPlayer === modelData.player
                ? root.r99_accent
                : root.r99_paper_dim
              font.family: "Josefin Sans"
              font.pixelSize: 13
              anchors.verticalCenter: parent.verticalCenter
            }
            Text {
              text: "●"
              color: modelData.status === "Playing"
                ? root.r99_accent
                : root.r99_paper_dim
              font.pixelSize: 8
              anchors.verticalCenter: parent.verticalCenter
            }
          }
        }
      }
    }
  }
}

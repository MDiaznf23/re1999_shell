import QtQuick
import "../services"

// Sobekan kertas untuk item yang sedang aktif/terpilih.
Canvas {
  id: root
  property color paper: DeskTheme.ink
  property color accent: DeskTheme.accent
  property int band: 5          // lebar pita aksen di kiri

  anchors.fill: parent
  onPaperChanged: requestPaint()
  onAccentChanged: requestPaint()

  function jag(i, k, a) { var v = Math.sin(i * 12.9898 + k * 78.233) * 43758.5453; return (v - Math.floor(v)) * a }

  onPaint: {
    var c = getContext("2d"), w = width, h = height, i
    c.reset()
    c.beginPath(); c.moveTo(0, jag(1, 1, 2))
    for (i = 17; i < w - 6; i += 17) c.lineTo(i, jag(i, 1, 1.8))
    c.lineTo(w - jag(2, 1, 4), 0)
    for (i = 5; i < h; i += 5) c.lineTo(w - jag(i, 2, 5), i)
    c.lineTo(w - jag(3, 1, 4), h)
    for (i = w - 17; i > 6; i -= 17) c.lineTo(i, h - jag(i, 3, 1.8))
    c.lineTo(0, h - jag(4, 1, 2)); c.closePath()
    c.fillStyle = paper; c.fill()
    c.clip()
    c.fillStyle = accent; c.fillRect(0, 0, band, h)
    for (var y = 0; y * 4 < h + 4; y++) for (var x = 0; x < 7; x++) {
      var t = 1 - x / 7
      c.globalAlpha = 0.75 * t
      c.beginPath(); c.arc(band + x * 4 + (y % 2) * 2, y * 4, 1.8 * t, 0, Math.PI * 2); c.fill()
    }
  }
}

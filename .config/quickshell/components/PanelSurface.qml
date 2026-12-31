import QtQuick
import "../services"

// Badan semua panel: bidang gelap dengan tepi sedikit tidak rata, garis tipis di
// dalam, dan titik-titik halftone di pojok kanan atas. Digambar sekali saja,
// lalu digambar ulang hanya kalau ukuran atau warna wallpaper berubah.
Canvas {
  id: root
  property color fill: DeskTheme.panel
  property color line: DeskTheme.line
  property color dots: DeskTheme.accent
  property bool halftone: true
  property int inset: 6

  anchors.fill: parent
  onFillChanged: requestPaint()
  onLineChanged: requestPaint()
  onDotsChanged: requestPaint()

  function jag(i, k) { var v = Math.sin(i * 12.9898 + k * 78.233) * 43758.5453; return (v - Math.floor(v)) * 2.2 }

  onPaint: {
    var c = getContext("2d"), w = width, h = height, st = 26, i
    c.reset()
    c.beginPath(); c.moveTo(jag(0, 1), jag(0, 2))
    for (i = st; i < w; i += st) c.lineTo(i, jag(i, 1))
    c.lineTo(w - jag(1, 3), jag(2, 3))
    for (i = st; i < h; i += st) c.lineTo(w - jag(i, 2), i)
    c.lineTo(w - jag(3, 3), h - jag(4, 3))
    for (i = w - st; i > 0; i -= st) c.lineTo(i, h - jag(i, 4))
    c.lineTo(jag(5, 3), h - jag(6, 3))
    for (i = h - st; i > 0; i -= st) c.lineTo(jag(i, 5), i)
    c.closePath(); c.fillStyle = fill; c.fill()

    if (halftone) {
      var R = Math.min(130, w * 0.5), g = 6
      c.fillStyle = dots
      for (var y = 0; y * g < R; y++) for (var x = 0; x * g < R; x++) {
        var px = x * g + (y % 2) * g / 2, py = y * g, t = 1 - Math.sqrt(px * px + py * py) / R
        if (t <= 0.05) continue
        c.globalAlpha = 0.42 * t
        c.beginPath(); c.arc(w - 5 - px, 5 + py, 2.1 * t, 0, Math.PI * 2); c.fill()
      }
      c.globalAlpha = 1
    }

    c.strokeStyle = line; c.lineWidth = 1
    c.strokeRect(inset + 0.5, inset + 0.5, w - inset * 2 - 1, h - inset * 2 - 1)
  }
}

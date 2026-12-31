pragma Singleton
import QtQuick
import Quickshell
import ".."

// Resep warna desktop: RONA (hue) diambil dari wallpaper lewat Colors.qml,
// tapi terang/gelapnya dikunci. Jadi warnanya selalu ikut wallpaper, sementara
// susunannya tetap sama: tepi gelap, teks krem, satu aksen.
// Sengaja tidak mengikuti mode light/dark, karena teks selalu di atas EdgeScrim.
Singleton {
  id: root

  // ── Yang boleh kamu utak-atik ─────────────────────────────────────────────
  property real scrimStrength: 1.0            // 0 = tanpa bayangan tepi, 1 = penuh
  property real inkTint: 0.25                 // 0 = krem murni, 1 = teks penuh rona wallpaper
  readonly property color paper: "#ece4d4"    // krem dasar teks
  readonly property color fallback: "#d9703a" // dipakai kalau wallpaper hampir abu-abu

  // ── Turunan ───────────────────────────────────────────────────────────────
  readonly property color seed: Colors.text_variant2
  readonly property bool isGray: seed.hslHue < 0 || seed.hslSaturation < 0.08
  readonly property real hue: isGray ? fallback.hslHue : seed.hslHue
  readonly property real sat: isGray ? fallback.hslSaturation : seed.hslSaturation

  readonly property color shade:  Qt.hsla(hue, 0.22, 0.045, 1)
  readonly property color accent: Qt.hsla(hue, Math.max(0.45, Math.min(0.68, sat)), 0.62, 1)
  readonly property color ink:    mix(paper, Qt.hsla(hue, 0.45, 0.86, 1), inkTint)

  // ── Untuk menu & panel ────────────────────────────────────────────────────
  readonly property color panel:   Qt.hsla(hue, 0.13, 0.095, 0.97)  // badan panel
  readonly property color card:    Qt.alpha(ink, 0.06)              // item biasa
  readonly property color raised:  Qt.alpha(ink, 0.14)              // item saat di-hover
  readonly property color line:    Qt.alpha(ink, 0.22)              // garis tipis
  readonly property color inkDim:  Qt.alpha(ink, 0.68)              // teks sekunder
  readonly property color onPaper: Qt.hsla(hue, 0.25, 0.12, 1)      // teks di atas kertas/aksen
  readonly property color danger:  "#d9614c"

  function mix(a, b, t) {
    return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1)
  }
}

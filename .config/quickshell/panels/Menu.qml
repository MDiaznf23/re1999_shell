import QtQuick
import Quickshell
import QtQuick.Controls
import Quickshell.Wayland
import Quickshell.Io
import "../components"
import "../services"

PanelWindow {
  id: root
  anchors {
    left: true
    top: true
    right: true
    bottom: true
  }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

  signal requestClose()

  property var categoryApps: ({})
  property var categories: []
  property int currentCategoryIndex: 0
  property bool isShowing: false
  property bool isLoading: false
  signal requestPowerMenu()

  Timer {
    id: showTimer
    interval: 16
    onTriggered: root.isShowing = true
  }

  onVisibleChanged: {
    if (visible) {
      isShowing = false
      showTimer.start()
    }
  }

  Connections {
    target: DesktopEntries.applications
    function onValuesChanged() {
      reloadTimer.restart()
    }
  }

  Component.onCompleted: {
    if (DesktopEntries.applications.values.length > 0) {
      loadApplications()
    } else {
      console.log("Waiting for desktop entries to load...")
      delayTimer.start()
    }
  }

  Timer {
    id: reloadTimer
    interval: 200
    repeat: false
    onTriggered: loadApplications()
  }

  Timer {
    id: delayTimer
    interval: 100
    repeat: true
    triggeredOnStart: false

    onTriggered: {
      console.log("Checking desktop entries... Count:", DesktopEntries.applications.values.length)
      if (DesktopEntries.applications.values.length > 0) {
        loadApplications()
        delayTimer.stop()
      }
    }
  }

  function loadApplications() {
    if (root.isLoading) return
    root.isLoading = true

    var appsByCategory = {}
    var seenIds = {}  // ← filter duplikat by id

    for (var i = 0; i < DesktopEntries.applications.values.length; i++) {
        var app = DesktopEntries.applications.values[i]

        if (!app || !app.name) continue

        // Skip kalau id sudah pernah diproses
        var appId = app.id || app.name
        if (seenIds[appId]) continue
        seenIds[appId] = true

        var mainCategories = ["AudioVideo", "Audio", "Video", "Development", "Education",
            "Game", "Graphics", "Network", "Office", "Science", "Settings", "System", "Utility"]

        var category = "Other"
        if (app.categories && app.categories.length > 0) {
            if (app.categories.indexOf("X-WayDroid-App") !== -1) {
                category = "WayDroid"
            } else {
                for (var c = 0; c < app.categories.length; c++) {
                    if (mainCategories.indexOf(app.categories[c]) !== -1) {
                        category = app.categories[c]
                        break
                    }
                }
            }
        }

        var categoryMapping = {
            "AudioVideo": "Multimedia",
            "Audio": "Multimedia",
            "Video": "Multimedia",
            "Development": "Development",
            "Game": "Games",
            "Graphics": "Graphics",
            "Network": "Internet",
            "Office": "Office",
            "Settings": "Settings",
            "System": "System",
            "Utility": "Accessories"
        }

        if (categoryMapping[category]) {
            category = categoryMapping[category]
        }

        if (!appsByCategory[category]) {
            appsByCategory[category] = []
        }

        appsByCategory[category].push(app)
    }

    root.categoryApps = appsByCategory
    root.categories = Object.keys(appsByCategory).sort()

    if (root.currentCategoryIndex >= root.categories.length) {
        root.currentCategoryIndex = 0
    }

    categoryModel.clear()
    for (var j = 0; j < root.categories.length; j++) {
        categoryModel.append({ categoryName: root.categories[j] })
    }

    if (root.categories.length > 0) {
        updateAppList()
    }

    root.isLoading = false
  }

  ListModel {
    id: categoryModel
  }

  ListModel {
    id: appListModel
  }

  function updateAppList() {
    appListModel.clear()
    var catName = root.categories[currentCategoryIndex]
    var apps = root.categoryApps[catName] || []

    for (var i = 0; i < apps.length; i++) {
      appListModel.append({
        name: apps[i].name,
        icon: apps[i].icon,
        comment: apps[i].comment,
        desktopEntry: apps[i]
      })
    }
  }

  MouseArea {
    anchors.fill: parent
    propagateComposedEvents: true
    onClicked: (mouse) => {
      if (!mainRect.contains(mapToItem(mainRect, mouse.x, mouse.y))) {
        root.requestClose()
        mouse.accepted = true
      } else {
        mouse.accepted = false
      }
    }
  }

  Item {
    id: mainRect
    width: 560
    height: 500
    x: 84
    y: 168

    opacity: root.isShowing ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

    transform: Translate {
      x: root.isShowing ? 0 : -40
      Behavior on x { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
    }

    PanelSurface {}

    // Kolom kategori sedikit lebih gelap dari kolom aplikasi
    Rectangle {
      x: 7; y: 7
      width: 191; height: parent.height - 14
      color: Qt.alpha(DeskTheme.shade, 0.55)
    }
    Rectangle { x: 198; y: 7; width: 1; height: parent.height - 14; color: DeskTheme.line }

    // ── Kategori ────────────────────────────────────────────────────────────
    PanelTitle { id: catTitle; x: 22; y: 20; width: 160; text: "Categories" }

    ListView {
      id: catList
      anchors { left: parent.left; leftMargin: 14; top: catTitle.bottom; topMargin: 14; bottom: parent.bottom; bottomMargin: 16 }
      width: 178
      clip: true
      spacing: 3
      model: categoryModel
      currentIndex: root.currentCategoryIndex
      boundsBehavior: Flickable.StopAtBounds

      delegate: MouseArea {
        id: catItem
        required property int index
        required property string categoryName
        readonly property bool selected: root.currentCategoryIndex === index
        width: ListView.view.width
        height: 36
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        Rectangle {
          anchors.fill: parent
          visible: !catItem.selected
          color: catItem.containsMouse ? DeskTheme.raised : "transparent"
          Behavior on color { ColorAnimation { duration: 120 } }
        }
        PaperStrip { visible: catItem.selected }

        Text {
          anchors { left: parent.left; right: catCount.left; leftMargin: catItem.selected ? 22 : 10; rightMargin: 8; verticalCenter: parent.verticalCenter }
          text: catItem.categoryName
          color: catItem.selected ? DeskTheme.onPaper : DeskTheme.ink
          elide: Text.ElideRight
          font.family: "Playfair Display"
          font.pixelSize: 15
          Behavior on anchors.leftMargin { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        }
        Text {
          id: catCount
          anchors { right: parent.right; rightMargin: 13; verticalCenter: parent.verticalCenter }
          text: (root.categoryApps[catItem.categoryName] || []).length
          color: catItem.selected ? DeskTheme.onPaper : DeskTheme.inkDim
          font.family: "Playfair Display"
          font.pixelSize: 14
        }

        onClicked: {
          root.currentCategoryIndex = index
          root.updateAppList()
          appList.positionViewAtBeginning()
        }
      }
    }

    // ── Aplikasi ────────────────────────────────────────────────────────────
    PanelTitle {
      id: appTitle
      x: 216; y: 20; width: 240
      text: root.categories[root.currentCategoryIndex] || "Applications"
    }
    Text {
      anchors { right: parent.right; rightMargin: 22; baseline: appTitle.bottom; baselineOffset: -7 }
      text: appListModel.count + (appListModel.count === 1 ? " app" : " apps")
      color: DeskTheme.ink
      font.family: "Josefin Sans"
      font.pixelSize: 13
    }

    ListView {
      id: appList
      anchors { left: parent.left; leftMargin: 208; right: parent.right; rightMargin: 14; top: appTitle.bottom; topMargin: 14; bottom: parent.bottom; bottomMargin: 16 }
      clip: true
      spacing: 3
      model: appListModel
      boundsBehavior: Flickable.StopAtBounds

      ScrollBar.vertical: ScrollBar {
        policy: ScrollBar.AsNeeded
        width: 4
        contentItem: Rectangle { implicitWidth: 3; color: DeskTheme.accent; opacity: parent.pressed ? 1.0 : 0.6 }
        background: Item {}
      }

      delegate: MouseArea {
        id: appItem
        width: ListView.view.width - 8
        height: 50
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: {
          model.desktopEntry.execute()
          root.requestClose()
        }

        Rectangle {
          anchors.fill: parent
          color: appItem.containsMouse ? DeskTheme.raised : "transparent"
          Behavior on color { ColorAnimation { duration: 120 } }
        }
        Rectangle {
          width: 3; height: appItem.containsMouse ? parent.height : 0
          anchors.verticalCenter: parent.verticalCenter
          color: DeskTheme.accent
          Behavior on height { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        }

        Image {
          id: appIcon
          x: 12
          anchors.verticalCenter: parent.verticalCenter
          width: 32; height: 32
          source: {
            if (!model.icon) return "image://icon/application-x-executable"
            if (model.icon.startsWith("/")) return Qt.resolvedUrl(model.icon)
            var path = Quickshell.iconPath(model.icon, true)
            if (!path) return Qt.resolvedUrl(Quickshell.shellDir + "/assets/error.png")
            return path
          }
          sourceSize: Qt.size(32, 32)
          fillMode: Image.PreserveAspectFit
          onStatusChanged: {
            if (status === Image.Error)
              source = "image://icon/application-x-executable"
          }
        }

        Column {
          anchors { left: appIcon.right; leftMargin: 13; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
          spacing: 1
          Text {
            width: parent.width
            text: model.name
            color: DeskTheme.ink
            elide: Text.ElideRight
            font.family: "Playfair Display"
            font.pixelSize: 15
          }
          Text {
            width: parent.width
            visible: text !== ""
            text: model.comment || ""
            color: DeskTheme.inkDim
            elide: Text.ElideRight
            font.family: "Josefin Sans"
            font.pixelSize: 12
          }
        }
      }
    }
  }
}

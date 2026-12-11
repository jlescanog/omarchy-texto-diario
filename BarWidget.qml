import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Model.js" as Model

BarWidget {
  id: root
  moduleName: "jhair.texto-diario"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property bool popupOpen: false
  property string loadedDay: ""
  property string requestedDay: ""
  property var daily: null
  property bool failed: false

  function close() { popupOpen = false }

  // Solo usa la red al abrir la tarjeta, y una vez por día.
  function load() {
    var now = new Date()
    var day = now.getFullYear() + "/" + (now.getMonth() + 1) + "/" + now.getDate()
    if (day === loadedDay || fetcher.running) return
    daily = null
    failed = false
    requestedDay = day
    fetcher.running = true
  }

  onPopupOpenChanged: if (popupOpen) load()

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Process {
    id: fetcher
    command: ["curl", "-fsS", "--proto", "=https", "--max-time", "15", "--max-filesize", "1000000",
      "-H", "Accept: application/json", "https://wol.jw.org/wol/dt/r4/lp-s/" + root.requestedDay]
    stdout: StdioCollector {
      onStreamFinished: {
        root.daily = Model.parse(text)
        root.failed = !root.daily
        root.loadedDay = root.daily ? root.requestedDay : ""
      }
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰗚"
    tooltipText: strings.t("tooltip")
    onPressed: root.popupOpen = !root.popupOpen
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(440))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Flickable {
      anchors.fill: parent
      contentWidth: width
      contentHeight: column.implicitHeight
      clip: true
      boundsBehavior: Flickable.StopAtBounds

      Column {
        id: column
        width: parent.width
        spacing: Style.space(10)

        Item {
          width: parent.width
          height: Math.max(heading.implicitHeight, logo.height)

          Line {
            id: heading
            anchors.left: parent.left
            anchors.right: logo.left
            anchors.rightMargin: Style.space(10)
            anchors.verticalCenter: parent.verticalCenter
            text: root.daily ? root.daily.title : root.failed ? strings.t("error") : strings.t("loading")
            font.pixelSize: root.daily ? Style.font.subtitle : Style.font.body
            font.bold: !!root.daily
          }

          // Logo en video inverso, como texto resaltado en una terminal.
          Rectangle {
            id: logo
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: logoText.implicitWidth + Style.space(10)
            height: logoText.implicitHeight + Style.space(6)
            color: logoMouse.containsMouse ? Commons.Color.accent : Commons.Color.popups.text
            opacity: logoMouse.pressed ? 0.7 : 1

            Text {
              id: logoText
              anchors.centerIn: parent
              textFormat: Text.PlainText
              text: "JW.ORG"
              color: Commons.Color.popups.background
              font.family: Style.font.family
              font.pixelSize: Style.font.body
              font.bold: true
            }
            MouseArea {
              id: logoMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: {
                root.close()
                root.bar.run("omarchy-launch-or-focus-webapp chrome-wol.jw.org__ https://wol.jw.org/")
              }
            }
          }
        }
        Line {
          visible: !!root.daily
          text: root.daily ? root.daily.verse : ""
          font.italic: true
        }
        Line {
          visible: !!root.daily
          text: root.daily ? root.daily.body : ""
          lineHeight: 1.25
        }
      }
    }
  }

  component Line: Text {
    width: parent ? parent.width : 0
    textFormat: Text.PlainText
    wrapMode: Text.WordWrap
    color: Commons.Color.popups.text
    font.family: Style.font.family
    font.pixelSize: Style.font.body
  }
}

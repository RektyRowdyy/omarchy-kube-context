import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// The card a click on the badge opens: the current context's details, then
// every context to switch to.
PopupCard {
  id: card

  property var strings: null
  property bool production: false
  property string contextName: ""
  property string clusterName: ""
  property string namespaceName: ""
  property string userName: ""
  property var contexts: []
  signal switchRequested(string name)

  contentWidth: card.fittedContentWidth(Style.space(340))
  contentHeight: card.fittedContentHeight(column.implicitHeight)

  component Caption: Text {
    textFormat: Text.PlainText
    color: Commons.Color.popups.text
    opacity: 0.6
    font.family: Style.font.family
    font.pixelSize: Style.font.caption
  }

  Column {
    id: column
    width: parent.width
    spacing: Style.space(6)

    Text {
      textFormat: Text.PlainText
      text: card.strings ? (card.production ? card.strings.t("production") : card.strings.t("title")) : ""
      color: card.production ? Commons.Color.urgent : Commons.Color.popups.text
      font.family: Style.font.family
      font.pixelSize: Style.font.subtitle
      font.bold: true
    }

    Repeater {
      model: [
        { key: "context", value: card.contextName },
        { key: "cluster", value: card.clusterName },
        { key: "namespace", value: card.namespaceName },
        { key: "user", value: card.userName }
      ]

      Column {
        required property var modelData
        width: column.width
        spacing: Style.space(1)

        Caption { text: card.strings ? card.strings.t(modelData.key) : "" }
        Text {
          width: parent.width
          textFormat: Text.PlainText
          text: modelData.value
          elide: Text.ElideMiddle
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.body
        }
      }
    }

    PanelSeparator { width: column.width }

    Caption { text: card.strings ? card.strings.t("switch") : "" }

    ContextList {
      width: column.width
      contexts: card.contexts
      current: card.contextName
      onChosen: function(name) { card.switchRequested(name) }
    }
  }
}

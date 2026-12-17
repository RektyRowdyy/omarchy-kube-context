import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Model.js" as Model

// The card a click on the badge opens: the current context's details as icon
// rows, then every context to switch to. It looks the same for every
// environment; only the glyph in the title changes.
PopupCard {
  id: card

  property var strings: null
  property string contextName: ""
  property string clusterName: ""
  property string namespaceName: ""
  property string userName: ""
  property var contexts: []
  signal switchRequested(string name)

  contentWidth: card.fittedContentWidth(Style.space(340))
  contentHeight: card.fittedContentHeight(column.implicitHeight)

  Column {
    id: column
    width: parent.width
    spacing: Style.space(8)

    Row {
      spacing: Style.space(8)

      Text {
        textFormat: Text.PlainText
        text: Model.icon(card.contextName)
        color: Commons.Color.accent
        font.family: Style.font.family
        font.pixelSize: Style.font.subtitle
      }
      Text {
        textFormat: Text.PlainText
        text: card.strings ? card.strings.t("title") : ""
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }
    }

    Repeater {
      model: [
        { key: "context", value: card.contextName, bold: true },
        { key: "cluster", value: card.clusterName, bold: false },
        { key: "namespace", value: card.namespaceName, bold: false },
        { key: "user", value: card.userName, bold: false }
      ]

      DetailRow {
        required property var modelData
        width: column.width
        glyph: Model.detailIcon(modelData.key)
        label: card.strings ? card.strings.t(modelData.key) : ""
        value: modelData.value
        bold: modelData.bold
      }
    }

    PanelSeparator { width: column.width }

    Text {
      textFormat: Text.PlainText
      text: card.strings ? card.strings.t("switch") : ""
      color: Commons.Color.popups.text
      opacity: 0.6
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
    }

    ContextList {
      width: column.width
      contexts: card.contexts
      current: card.contextName
      onChosen: function(name) { card.switchRequested(name) }
    }
  }
}

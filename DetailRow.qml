import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// One detail of the current context: a glyph standing in for its label, then
// the value, cut off in the middle when long. The label shows as a tooltip.
Item {
  id: row

  property string glyph: ""
  property string label: ""
  property string value: ""
  property bool bold: false

  implicitHeight: valueText.implicitHeight

  Text {
    id: glyphText
    anchors.verticalCenter: parent.verticalCenter
    width: Style.font.body * 1.5
    textFormat: Text.PlainText
    text: row.glyph
    color: Commons.Color.popups.text
    opacity: 0.6
    font.family: Style.font.family
    font.pixelSize: Style.font.body
  }

  Text {
    id: valueText
    anchors.left: glyphText.right
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    textFormat: Text.PlainText
    text: row.value
    elide: Text.ElideMiddle
    color: Commons.Color.popups.text
    font.family: Style.font.family
    font.pixelSize: Style.font.body
    font.bold: row.bold
  }

  HoverHandler { id: hover }

  PanelToolTip {
    visible: hover.hovered && row.label !== ""
    text: row.label
  }
}

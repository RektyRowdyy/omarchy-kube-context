import QtQuick
import qs.Ui
import "Model.js" as Model

// Every context in the kubeconfig as a menu row, the current one checked.
// Emits chosen(name) when a different context is clicked.
Column {
  id: list

  property var contexts: []
  property string current: ""
  signal chosen(string name)

  Repeater {
    model: list.contexts

    PopupMenuRow {
      required property string modelData
      width: list.width
      text: Model.icon(modelData) + "  " + modelData
      checked: modelData === list.current
      highlighted: checked
      onTriggered: if (modelData !== list.current) list.chosen(modelData)
    }
  }
}

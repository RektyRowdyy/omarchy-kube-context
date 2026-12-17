import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui
import "Model.js" as Model

BarWidget {
  id: root
  moduleName: "rekty.kube-context"

  // Current context as kubectl reports it; empty when there is none.
  property string contextName: ""
  property string clusterName: ""
  property string namespaceName: ""
  property string userName: ""
  property var contexts: []
  property bool popupOpen: false
  property bool refreshPending: false

  readonly property bool production: Model.isProduction(contextName)
  readonly property string kubeconfig: Model.kubeconfigPath(Quickshell.env("KUBECONFIG"), Quickshell.env("HOME"))

  function close() { popupOpen = false }

  function refresh() {
    if (viewProc.running) { refreshPending = true; return }
    viewProc.running = true
  }

  function apply(info) {
    contextName = info ? info.context : ""
    clusterName = info ? info.cluster : ""
    namespaceName = info ? info.namespace : ""
    userName = info ? info.user : ""
    contexts = info ? info.contexts : []
    if (!info) popupOpen = false
  }

  // Arguments go to kubectl directly, never through a shell. The file watch
  // picks up the rewritten kubeconfig; the refresh on exit covers a path
  // the watch can't see (another file in $KUBECONFIG).
  function switchTo(name) {
    popupOpen = false
    if (useProc.running) return
    useProc.command = ["kubectl", "config", "use-context", name]
    useProc.running = true
  }

  visible: contextName !== ""
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  // Re-read whenever kubectl rewrites the file (use-context, set-context).
  WatchedFile {
    path: root.kubeconfig
    onTextChanged: root.refresh()
  }

  Component.onCompleted: refresh()

  // Local, read-only: resolves the merged kubeconfig without contacting a cluster.
  Process {
    id: viewProc
    command: ["kubectl", "config", "view", "-o", "json"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.apply(Model.parse(text))
    }
    onExited: function(exitCode) {
      if (exitCode !== 0) root.apply(null)
      if (root.refreshPending) {
        root.refreshPending = false
        Qt.callLater(root.refresh)
      }
    }
  }

  Process {
    id: useProc
    onExited: root.refresh()
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: Model.icon(root.contextName)
    active: root.production
    tooltipText: strings.t("tooltip").arg(root.contextName)
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.LeftButton) root.popupOpen = !root.popupOpen
    }
  }

  ContextCard {
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    strings: strings
    production: root.production
    contextName: root.contextName
    clusterName: root.clusterName
    namespaceName: root.namespaceName
    userName: root.userName
    contexts: root.contexts
    onSwitchRequested: function(name) { root.switchTo(name) }
  }
}

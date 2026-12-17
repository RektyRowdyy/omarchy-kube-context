.pragma library

// Pure helpers for the kube context widget: no QML, no I/O.

const MAX_FIELD = 128
const MAX_CONTEXTS = 50

const ICONS = {
  dev: "\u{F0093}",    // md-flask
  stage: "\u{F0668}",  // md-test_tube
  prod: "\u{F0238}",   // md-fire
  other: "\u{F10FE}"   // md-kubernetes
}

const DETAIL_ICONS = {
  context: "\u{F01A7}",   // md-cube_outline
  cluster: "\u{F048B}",   // md-server
  namespace: "\u{F09FE}", // md-layers_outline
  user: "\u{F0013}"       // md-account_outline
}

function clean(value) {
  return String(value === undefined || value === null ? "" : value).slice(0, MAX_FIELD)
}

// Output of `kubectl config view -o json` → the current context's details
// plus every context name, or null when there is no current context.
function parse(text) {
  let doc
  try { doc = JSON.parse(text || "{}") } catch (e) { return null }
  const name = clean(doc["current-context"])
  if (!name) return null
  const all = (Array.isArray(doc.contexts) ? doc.contexts : []).filter(c => c && c.name).slice(0, MAX_CONTEXTS)
  const entry = all.find(c => c.name === name)
  const ctx = (entry && entry.context) || {}
  return {
    context: name,
    cluster: clean(ctx.cluster),
    namespace: clean(ctx.namespace) || "default",
    user: clean(ctx.user),
    contexts: all.map(c => clean(c.name))
  }
}

function environment(name) {
  if (/prod/i.test(name)) return "prod"
  if (/stag/i.test(name)) return "stage"
  if (/dev/i.test(name)) return "dev"
  return "other"
}

function icon(name) {
  return ICONS[environment(name)]
}

// Glyph that stands in for a detail row's label (context, cluster, namespace, user).
function detailIcon(key) {
  return DETAIL_ICONS[key] || ""
}

// First path of $KUBECONFIG, which is the file kubectl writes the current context to.
function kubeconfigPath(envValue, home) {
  const first = String(envValue || "").split(":").filter(p => p !== "")[0]
  return first || (home + "/.kube/config")
}

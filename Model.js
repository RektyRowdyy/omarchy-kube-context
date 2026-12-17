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

function isProduction(name) {
  return environment(name) === "prod"
}

function icon(name) {
  return ICONS[environment(name)]
}

// First path of $KUBECONFIG, which is the file kubectl writes the current context to.
function kubeconfigPath(envValue, home) {
  const first = String(envValue || "").split(":").filter(p => p !== "")[0]
  return first || (home + "/.kube/config")
}

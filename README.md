# Kube Context

Omarchy bar widget that shows your current `kubectl` context as an icon in the
bar. Click it for the context's details and a list of every context to switch
to.

## What it shows

The icon depends on the context's name:

| Name contains | Icon |
|---|---|
| `prod` | fire 󰈸 |
| `stag` | test tube 󰙨 |
| `dev` | flask 󰂓 |
| anything else | Kubernetes logo 󱃾 |

A production context lights the button in the active color, and the card's
title becomes a **Production** heading in the urgent color, so you know before you run
something there.

Left-click opens a card with:
- the current context, cluster, namespace (`default` when none is set) and user;
- every context in your kubeconfig, the current one checked. Click another one
  to switch to it.

The widget hides itself when there is no current context, or when `kubectl`
isn't installed.

## Requirements

- Omarchy with the plugin shell.
- `kubectl` on your `PATH`.
- A Nerd Font with the Material Design icons, which Omarchy ships by default.

## Installation

```bash
omarchy plugin add https://github.com/RektyRowdyy/omarchy-kube-context.git --enable
```

This clones the plugin, validates it, and prompts for a bar section,
defaulting to `right`.

## How it works

- **Reading.** It runs `kubectl config view -o json`, which merges your
  kubeconfig files locally. It never contacts a cluster.
- **Staying current.** It watches the first file in `$KUBECONFIG` (or
  `~/.kube/config`), so a `kubectl config use-context` from a terminal shows up
  in the bar straight away.
- **Switching.** Clicking a context runs
  `kubectl config use-context <name>`. The name goes to `kubectl` as a single
  argument, never through a shell.

## Permissions

Omarchy plugins run **unsandboxed inside the long-lived `omarchy-shell`
process**, with your own user's permissions. This one only runs the two
`kubectl config` commands above. It doesn't make network requests, and the
only file it changes is your kubeconfig, through `kubectl` itself, when you
switch context. Credentials in the kubeconfig are never read or displayed.
Only context, cluster, namespace and user names are shown.

## Removal

```bash
omarchy plugin remove rekty.kube-context
```

## License

MIT. See [LICENSE](LICENSE).

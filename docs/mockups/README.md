# Read the screens and replay the design checks

For the interactive version, [start the terminal player](../../README.md#play-all-three-endings).
The files in this directory preserve the original hand-authored study for comparison.

These are synthetic review artifacts for [the greeting study](../chat-design.md).
The [YAML](chat.tui.yaml) contains eight rendered snapshots. The
[SCXML](chat.scxml) describes one recorded cloud request. The
[check](check.mjs) exercises eleven event sequences and two example prices.
There is no Ollama dependency, terminal application, key, database or live prompt.

| Name | What to inspect |
| --- | --- |
| `draft`, `review` | A daemon can forward a request. Can the reader name the destination before approving? |
| `streaming`, `stopped`, `incomplete` | The same three letters have different meanings. Which outcome is safe to reuse? |
| `complete` | The last fragment appears once. Price the sample and compare it with the amount charged for replay. |
| `compact` | The incomplete case at 40 × 12, including a way out. |
| `local` | A separate local-only example. Neither local hardware cost nor account credit is inferred. |

## Optional reproduction

Read the PNGs directly or use a disposable directory with Git, npm and Node.js
22.12 or newer. Run from the repository root in Bash. Only setup needs the
network. The script below downloads the pinned
[TUI Studio revision](https://github.com/marcus/tui-studio/tree/001147d099c9cede141bc9468d344c679a4ffe71)
and [SCXML interpreter](https://www.npmjs.com/package/@tinyactors/scxmljs/v/0.6.0).
It leaves the checkout unchanged. The npm install resolves the interpreter's
transitive packages at setup time. This is a review tool outside the build.

```sh
work=$(mktemp -d)
cp docs/mockups/{chat.tui.yaml,chat.scxml,check.mjs} "$work/"
(
  set -eu
  cd "$work"
  git init -q studio
  git -C studio fetch --depth 1 https://github.com/marcus/tui-studio.git 001147d099c9cede141bc9468d344c679a4ffe71
  git -C studio checkout -q --detach FETCH_HEAD
  (cd studio && npm ci --no-fund --no-audit --ignore-scripts && npm run build)
  npm install --no-fund --no-audit --ignore-scripts --no-save @tinyactors/scxmljs@0.6.0
  node check.mjs
)
```

After setup, the optional argument prints a single terminal snapshot.
Use the same shell so `$work` still names the tools directory.

```sh
node "$work/check.mjs" review
node "$work/check.mjs" incomplete
node "$work/check.mjs" compact --mono
node "$work/check.mjs" complete
```

To reproduce the checked-in pictures with the same theme and dimensions,
use TUI Studio's SVG export and `gdk-pixbuf-thumbnailer`. The PNG appearance
depends on local fonts and the renderer. Check the character grid for meaning.

```sh
for name in complete incomplete review; do
  width=880
  if [ "$name" = complete ]; then width=1452; fi
  "$work/studio/bin/tui.js" screenshot "$work/chat.tui.yaml" --state "$name" -o "$work/$name.svg"
  gdk-pixbuf-thumbnailer -s "$width" "$work/$name.svg" "$work/$name.png"
done
```

## What the chart can establish

The [SCXML](https://www.w3.org/TR/scxml/) events are semantic. `review` enters
the consent screen. `back` and `changed` invalidate it. `play` includes the
first synthetic fragment. `last` carries the rest of the answer. `escape`
requests a stop. A reader acknowledgment ends it as `stopped`. A terminal
record may win the race first. EOF without a terminal record is `incomplete`.
`restore` returns to the draft with no new attempt. Only another explicit
review and play can start again.

The chart covers a single active stream. It assumes the adapter has already
rejected stale attempt IDs. It omits network dispatch, failure variants beyond
EOF, user text editing and the later local and direct-cloud routes. `stopping`
is a transient state without its own screenshot. The wide view is a post-turn
example. The narrow view is another projection of `incomplete`. The local view
is a visual comparison. The check verifies text survives removal of styling.
It cannot establish terminal compatibility, privacy, billing or usability.

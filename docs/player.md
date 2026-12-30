# A playable recording before Brick

[Issue #4](https://github.com/black-belt-badger/ollama-brick-demo/issues/4) · [Play](../README.md#play-all-three-endings) · [Key guide](generated/guide.md)

This experiment asks whether one Haskell description can drive a terminal
walkthrough, its interaction rules and the help a reader actually sees.
The starting point was the [handwritten study](mockups/README.md). Nothing
in the player connects to a server, opens a conversation database or sends
a prompt. Even the direct Cloud example is a recording.

## Read the model

Start with [Model.hs](../design/Model.hs). The fixture, routes, usage
counts, rates and keys live there. The type of a page determines which
actions it accepts. For example, `End Incomplete` belongs to the reading
phase. An approval action cannot accidentally be bound on the draft page.
The route and page together identify a scene.

| Input | Derived artifact | What runs it |
| --- | --- | --- |
| [Studio.hs](../design/Studio.hs) and the model | [TUI Studio YAML](generated/chat.tui.yaml) | TUI Studio paints the selected layout and its key hints. |
| [Interaction.hs](../design/Interaction.hs) and the model | [SCXML](generated/chat.scxml) | The interpreter owns the active scene, reply, attempts and endings tried. |
| The same bindings and hints | [Key guide](generated/guide.md) | `./play --help` works before installation. |
| [Bindings.hs](../design/Bindings.hs) and [Manifest.hs](https://github.com/black-belt-badger/tui-mockup-kit/blob/1c19135e98397b96183c9980aaa2c3d830add3e8/src/TUI/Mockup/Manifest.hs) | [Binding manifest](generated/bindings.json) | The common player maps keys, chooses a view and fills its slots. |

Seventeen reachable scenes each have three layouts. Local play skips the
review screen. A player key is decoded once and offered to the active
chart. Only the chart changes the route, accepts a transition, appends the
terminal fragment or increments the attempt count. The three completion
flags count distinct endings even when a reader repeats the same case.

[The shared player](https://github.com/black-belt-badger/tui-mockup-kit/blob/1c19135e98397b96183c9980aaa2c3d830add3e8/player/preview.mjs) selects the first fitting layout in
[manifest order](binding-manifest.md). It fills the reply, progress and
checklist at named YAML nodes from the SCXML snapshot. Plain Studio
shows the corresponding first-visit examples without a player.
[The terminal driver](https://github.com/black-belt-badger/tui-mockup-kit/blob/1c19135e98397b96183c9980aaa2c3d830add3e8/player/terminal.mjs) handles key decoding, applies
the replay's paste policy, coalesces redraws and restores terminal settings on exit.
Below 40 × 12 input is suspended except for Ctrl+C.

## Try it as a reader

1. At the default draft press Enter. Which machine would process this
   request? Cancel with Esc and confirm that the draft is still there.
2. Press Enter twice. At `Hel` choose Enter, Esc or `x`. Compare the reply,
   final status and usage. Try the other two endings in any order.
3. At a result press Enter to reset. At the draft press Tab once for local
   execution or twice for direct Cloud. Inspect the change in destination
   and approval. Resize during a pause and check the same choice survives.
4. At 132 × 20 the inspector marks each ending tried with `+`. The count is
   visible at every size. Quit and reopen to confirm it was session-only.

The user chooses the recorded ending. Esc at the pause includes the simulated
reader acknowledgment. It makes no claim about provider cancellation. The
original [chart](mockups/chat.scxml) also separates the stop request from
its acknowledgment to explore a race. That timing exercise remains in the
original checks. `x` represents EOF without a terminal record. Neither
partial reply is eligible for the next context. The three routes have no
actual external effect and the price examples use [fictional rates](evidence-and-cost.md).
There is no editor, model selector, live streaming, account refresh or
durable storage. This is separate from the proposed full keyboard contract.

## Change and check

Run `bash mockup/setup.sh` once from the repository root. It builds
[TUI Studio at the pinned revision](https://github.com/marcus/tui-studio/tree/001147d099c9cede141bc9468d344c679a4ffe71)
and installs `@tinyactors/scxmljs` 0.6.0 with the local lockfile.
Play uses the committed outputs. Regeneration needs Stack and the pinned
GHC toolchain. The generator uses `base` and the pinned `tui-mockup-kit` library.

```sh
make build
bash design/check.sh
(cd mockup && npm test)
bash mockup/terminal-test.sh
bash mockup/terminal-test.sh --mono
```

The first command overwrites four generated text files. The check regenerates
in a private directory, rebinds drop to `z` and verifies the live chart,
bindings, guide and all pause layouts. It also checks duplicate bindings and a deliberate
type error. The Node tests compare the rendered cells to the Studio snapshots
and exercise all nine route and outcome combinations. The final two commands
use private tmux sockets for real terminal input, resize, paste and exit checks.

To refresh the README picture after a visual change, use Studio's SVG export
and `gdk-pixbuf-thumbnailer`. Font rendering can vary between machines.

```sh
work=$(mktemp -d)
mockup/.studio/bin/tui.js screenshot docs/generated/chat.tui.yaml --state DaemonPauseWide -o "$work/pause.svg"
gdk-pixbuf-thumbnailer -s 1452 "$work/pause.svg" docs/generated/pause.png
```

## Build and verification handoff

The replay generator takes one output-directory argument. Its four owned paths under `docs/generated/` are `chat.tui.yaml`, `chat.scxml`, `guide.md` and `bindings.json`. The adjacent `pause.png` is a reviewed illustration. Today the Makefile stages the four text files and CI copies the reviewed directory, updates it and compares the two versions.

Common tooling #48 should take over fresh staging, exact inventory checks and updating the four files. The demo keeps `make build` and declares `ollama-brick-demo-generate` as its generator. CI should use the read-only check once the tool is delivered. In a disposable copy, the current CI detected a stale guide after rewriting it and accepted an unexpected fifth generator output. [Generation issue #48](https://github.com/black-belt-badger/haskell-verification-tools/issues/48)

For #49, give the verifier the actual source archive from `stack sdist` and the same four paths. It should compare the original archive members with fresh output from the generator built inside the extracted package. We verified this positive case locally. The current workflow creates the archive but does not run that comparison. [Archive verification issue #49](https://github.com/black-belt-badger/haskell-verification-tools/issues/49)

Ollama keeps the `x` to `z` rebinding trial, duplicate-key and wrong-mode failures, route approval, cost evidence, ending counters and tmux assertions. The kit owns its reusable contract tests. The kit now owns setup and cross-demo staging. See the [launcher follow-up](binding-manifest.md#ownership-of-setup-and-terminal-playback). [Cross-demo evidence and adoption sequence](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/6139f1be5276e81ad108271e3f97fb05231ce49a/docs/build-verification-handoff.md)

### The design check after a key change

In `design/check.sh` the demo changes the Haskell drop shortcut from `x` to `z` in a private copy. It specifies nine Pause layouts, the old and new screen and guide wording, and the daemon route through Review and Pause. Pressing `x` must leave the session paused, then `z` must reach Incomplete. The kit compiles the board, checks those strings and drives the trace against the regenerated manifest and chart. The duplicate shortcut and wrong-mode Reset checks stay here with their expected diagnostics. [Kit rebinding check](https://github.com/black-belt-badger/tui-mockup-kit/blob/3ef29ce22acf6d35a020efa37a320236b1d5c146/README.md#checking-a-regenerated-key-binding)

The unmodified four-file comparison at the start of the script is the adoption point for #48's read-only generation check. The temporary rebound bundle has its own expectations. #49 applies later to the original archive members and the output of the packaged generator built offline. Both commands are pending in Common tooling. [Generator runner #48](https://github.com/black-belt-badger/haskell-verification-tools/issues/48) · [Source archive verification #49](https://github.com/black-belt-badger/haskell-verification-tools/issues/49)

### Makefile and CI adoption points

Keep `make build` as the updating entry point. After `stack build`, #48 update can replace Makefile lines 4–9 using the command `stack exec ollama-brick-demo-generate -- "$stage"` and the four declared files above. In CI, #48 check replaces the snapshot, updating build and diff on lines 6–8. Keep the starter executable check on lines 9–23, including its out-of-tree invocation, expected title and usage, and the stdout, stderr and failure assertions for `--invalid`.

For #49, copy the new archive into a fresh directory with `stack sdist --tar-dir "$archive_dir"` and verify that exact file. The tested recipe builds the generator inside a clean extraction and compares a separate output directory against the four original members. Both consumers exercised a missing manifest, a changed archived guide and a broken packaged generator. The working recipe, acceptance matrix and example failure cases are in the [cross-demo handoff](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/e3a04cc4d64475a8dddb9be0e2a992e291c119bc/docs/build-verification-handoff.md#makefile-and-ci-adoption-points).

### GitHub Actions ownership

Keep this demo’s `CI` caller, `pull_request` and push-to-`main` triggers, read-only contents permission, required-check settings and toolchain choices here. The proposed Common tooling job checks out this demo, provisions Ubuntu 24.04 with the requested GHC and Stack versions, runs `bash ci/verify.sh`, then checks tracked Cabal and Stack lock files for drift. Ollama continues to define its starter and replay expectations and which suites run on CI. Tooling issues #48 and #49 supply commands the local script can adopt independently.

Both current workflow files are byte-identical. Use a full landed SHA for the shared job when the pilot demonstrates success and failure propagation and establishes the emitted check name. The current successful main run reports `offline`. The cross-demo decision includes the proposed caller YAML and acceptance cases. [Decision and caller example](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/25124b45c1ed016c995a00c4cf1a191831b54c68/docs/build-verification-handoff.md#github-actions-ownership) · [Common tooling #51](https://github.com/black-belt-badger/haskell-verification-tools/issues/51) · [Ollama baseline run](https://github.com/black-belt-badger/ollama-brick-demo/actions/runs/52615209621)

### Package and Stack ownership

Ollama keeps its package metadata, starter and generator components, dependencies, and 36 explicit source-distribution entries in `package.yaml`. The two executable stanzas match SEC/EDGAR after renaming, but only 23 source paths overlap. Replay-specific members include `docs/evidence-and-cost.md` and the Complete, Incomplete and Review screenshots. The Hpack-generated Cabal file stays with the package.

The seven-line `stack.yaml` and its generated lock currently match SEC/EDGAR byte-for-byte. Ollama owns the snapshot, compiler, required Stack version and kit upgrade for its own checkout. Keep the Stack and npm kit revisions aligned inside that checkout. A temporary replay checkout with independently consistent but different Stack and npm pins passed the current CI and an offline npm install. Common tooling #52 proposes checking the repository and full commit across both declarations and locks. [Full comparison and verified gap](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/8e9a47611f3378ff1d0394df0b70d378399c33a8/docs/build-verification-handoff.md#package-and-stack-ownership) · [Common tooling #52](https://github.com/black-belt-badger/haskell-verification-tools/issues/52)

### npm manifest and lockfile ownership

Keep `mockup/package.json` and its generated lockfile with the replay demo. Ollama owns the `ollama-design-preview` identity, dependency upgrades and its test command: run the installed kit’s launcher check, run the contract against `docs/generated`, then run the eleven local replay tests. SEC/EDGAR also exercises its original board. Both manifests use private ES modules, Node `>=22.12`, the pinned kit tarball and `file:.studio`.

Only the two root-name fields differ between the committed lockfiles. The resolved package records can evolve independently. npm handles installation and integrity, and the kit’s setup script pins and builds the local Studio renderer. Common tooling #52 covers the remaining check that this demo’s Stack and npm declarations and locks select the same kit repository and full commit. [Field comparison and install evidence](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/b41bd93f8eabcf02ff54b5c30ece8c2660c2537f/docs/build-verification-handoff.md#npm-manifest-and-lockfile-ownership) · [Common tooling #52](https://github.com/black-belt-badger/haskell-verification-tools/issues/52)

### Starter executable ownership

Keep `app/Main.hs` and its CLI smoke test in this demo. The compiled `ollama-brick-demo` prints the same four-line overview for no arguments and exactly `--help`; other argument lists print its usage on stderr and exit 1. Ollama owns the executable name, the recorded-workflow and interrupted-stream description, and the link to the current workflow CLI. The interactive replay runs through `./play`.

The SEC/EDGAR starter shares the argument dispatch and formatting. Moving those few lines into the kit would give both base-only starter components an extra dependency. A shared bundle operation in future Haskell entry points would justify another look. Both compiled starters passed seven argument cases each from an empty working directory. [Ollama implementation](https://github.com/black-belt-badger/ollama-brick-demo/blob/cd0c2a6a8ebc7473cac066e6a5eaac5712a1fc94/app/Main.hs) · [SEC/EDGAR implementation](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/b41bd93f8eabcf02ff54b5c30ece8c2660c2537f/app/Main.hs)

### Generator validation and artifact writing

Ollama’s `design/Generate.hs` validates each route/page’s event-name uniqueness and lowercase letter shortcuts. It checks the prompt, prefix, last delta and assembled reply against the replay fixture’s permitted characters and 38-character limit. These choices and the wrong-mode and duplicate-key tests belong to the demo. SEC/EDGAR has a different rule: multiple physical keys can send one chart event with distinct payloads.

The kit owns emitters and player preflight for portable keys, events, slots and views. Ollama supplies the contents of `chat.tui.yaml`, `chat.scxml`, `guide.md` and `bindings.json`, and writes them into the directory passed to its generator. Common tooling #48 should run the generator in a fresh stage, verify the exact inventory, check for drift and install a successful bundle on request. A failed third write left the first two files in a disposable stage. That failure must preserve the reviewed bundle and `pause.png`. [Replay generator](https://github.com/black-belt-badger/ollama-brick-demo/blob/527682895c3dc508db097a5a8243cd7592222dc1/design/Generate.hs) · [Common tooling #48](https://github.com/black-belt-badger/haskell-verification-tools/issues/48)

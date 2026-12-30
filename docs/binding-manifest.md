# One terminal player for two Haskell designs

**Current integration.** The shared implementation now lives in [tui-mockup-kit](https://github.com/black-belt-badger/tui-mockup-kit). Run `make build` to regenerate the bundle. The measurements and vendoring discussion below describe the original experiment.

**30 December 2026 · [SEC/EDGAR #13](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/13) · [Ollama #6](https://github.com/black-belt-badger/ollama-brick-demo/issues/6)**

**The fourth file works.** The player can run either walkthrough from a
directory containing four files. The only application-specific input it
needs at startup is the path to [`bindings.json`](generated/bindings.json).
Switching applications requires no JavaScript changes, plugin or build.

## Audit against the original replay mockup

The original directory is a design study with a standalone checker. Its board illustrates eight moments and its chart models one daemon-to-cloud attempt. The generated directory is a playable bundle for daemon, local and direct-cloud routes. Compare the original `streaming` view with generated `DaemonPause`, the wide `complete` view with `DaemonCompleteWide`, and the narrow `compact` view with `DaemonIncompleteCompact`. The original `local` is a completed local example. The PNGs illustrate individual moments and the generated `pause.png` illustrates a different one. [Study and reproduction instructions](mockups/README.md) · [Playable scope decision](player.md#try-it-as-a-reader)

| Artifact | Preserved or deliberately changed | Difference a reviewer should retain |
| --- | --- | --- |
| [Studio YAML](mockups/chat.tui.yaml) → [generated](generated/chat.tui.yaml) | Tokyo Night, the fixed greeting, partial `Hel`, complete `Hello!` and the two fictional estimates survive. Eight examples become 51 layouts for 17 scenes at three sizes. The playable controls offer route choice, finish/stop/drop, reset and quit. The original’s action palette, scrolling, history and next-message composer illustrate the broader design. | The generated wide Complete view keeps the token counts, $0.001460 estimate and zero replay charge. The wide cloud inspector again labels the account balance as unchecked. Compact Incomplete shows “No retry.” beside its unknown-usage and partial-reply evidence. Wide Complete now shows generation speed beside the reply (10 output tokens in 200 ms gives 50 tokens per second). The cloud completion pane itemizes the estimate for uncached input, cached input and output. The inspector keeps all three ending indicators visible at 132×20. |
| [SCXML](mockups/chat.scxml) → [generated](generated/chat.scxml) | Original semantic events distinguish requesting a stop, receiving acknowledgment, receiving the last record and EOF. The generated fixed recording lets the reader choose the outcome at Pause, adds route selection and distinct-ending progress, and lets every result reset on the same route. Each chart appends the terminal delta once and keeps partial replies for stopped or incomplete attempts. | Original `review → changed` invalidates approval, and a final record can beat the acknowledgment in `stopping`. The generated immutable prompt and single-step stop deliberately abstract these cases. Keep the original traces for asynchronous adapter work. The original Complete state has no outgoing transition, while the generated result supports reset and quit. |
| [Generated manifest](generated/bindings.json) | **Added for playback.** There is no original `bindings.json`. Key captions on the original screens and semantic events in its checker are the available comparisons. The generated manifest binds physical keys and selects layouts for all three routes. | The original directory cannot be passed directly to the common player. A pictured shortcut such as Ctrl+P was never a tested original key binding. |
| [Generated guide](generated/guide.md) | **Added for readers.** There is no original `guide.md`. The study README explains how to inspect pictures, run the checker and reason about races. The generated guide teaches the five control groups and three endings through `./play --help`. | The guide summarizes stop and drop. The historical README remains the reference for stale-attempt assumptions, acknowledgment and ordering. |

The original checker rejects the text `$0` on its illustrated partial outcomes. The generated wide partial-result inspector can show both “Usage unknown” and “Replay charge $0”. Its test rejects the completed usage estimate on a partial reply. The price of running the recording is known, while usage for the interrupted request is unknown.

### Pre-Brick baseline

Use the generated bundle as the reference for the offline Brick replay. Keep the fixed prompt, three routes and keyboard choices at Pause. Enter finishes, Esc stops and `x` drops the connection. A reset on the same route lets a reader try another ending and keep track of the distinct endings seen. Preserve the generated manifest and launcher guide for these controls. The original palette of actions, scrollback and next-message composer remain sketches for a larger application.

Keep the generated placement of the completion evidence. At 132×20 the reader can see the reply, 50 tokens per second, the cloud estimate’s three line items and the entire endings checklist in one frame. At 40×12 a dropped connection still shows “No retry.” Preserve the distinction between an unchecked balance, a known $0 replay charge and unknown usage after a partial reply. [Cost design](evidence-and-cost.md) · [Layout source](../design/Studio.hs)

For any future live adapter, retain the original chart’s approval invalidation and stop-acknowledgment race as separate acceptance cases. In particular, a final record arriving after a stop request but before acknowledgment can still complete the reply. The offline player resolves Esc immediately and has an immutable prompt. Its three deterministic endings exercise a narrower contract. [Archived event checker](mockups/check.mjs)

**Verification at [044e709](https://github.com/black-belt-badger/ollama-brick-demo/commit/044e70987f671dcc539c9dd9d112a34cedebf172).** The unmodified original checker passed eight screens, eleven event traces and both fictional estimates ($0.002300 at review and $0.001460 at completion). Comparing the rendered archived and generated cloud examples confirmed all three cost amounts, throughput, unchecked balance and compact no-retry cue. The generated player passed all nine combinations of route and ending at 40×12, 80×16 and 132×20. [Original checker instructions](mockups/README.md#optional-reproduction) · [Player assertions](../mockup/test.mjs)

After running the original checker, reproduce the generated checks from this checkout.

```sh
bash ci/verify.sh && bash design/check.sh
npm --prefix mockup test && ./play --generated --check
bash mockup/terminal-test.sh --generated
bash mockup/terminal-test.sh --generated --mono
```

All four text artifacts regenerated byte for byte. Real-terminal playback passed in color and monochrome, including route changes, all endings, resize, exit and terminal restoration.

### First native Brick replay

The [tested Brick slice](https://github.com/black-belt-badger/ollama-brick-demo/commit/df7fc4142c8dca9e99c500b2c5de58ffab93e204) uses the same typed bindings and action destinations as the generated chart. The pure session tests followed all three routes through Complete, Stopped and Incomplete, then repeated Complete. Cloud review left the attempt count unchanged, starting playback incremented it once, and reset preserved the route and distinct endings.

In tmux, all nine combinations matched the generated player at 40×12, 80×16 and 132×20, in color and with `NO_COLOR=1`. The comparison checked the visible phrases after each key, including their multiplicity and the pairing of completed cloud usage items with their prices. At Pause, Enter produced `Hello!` once. Esc and `x` left `Hel` visible with separate explanations of the missing usage. Bracketed paste, undersized input, resize, quit and Ctrl+C also passed. All four generated artifacts reproduced byte for byte. In a temporary copy of the model, rebinding drop from `x` to `z` changed the generated controls and the native handler together. [Reproduction commands](../README.md#verify-the-native-replay)

Brick owns widget placement and terminal color conversion. The generated mockup remains the reader-facing reference. The archived chart still covers a stop racing the last record for any future live adapter.

## Try both with one installation

With the two checkouts side by side, run these commands from their parent.
Setup needs Git, Node.js 22.12+, npm and network access. The checked-in
examples then play offline without GHC, Brick, credentials or services.

```sh
cd sec-edgar-brick-demo
bash mockup/setup.sh
./play --generated
./play --manifest ../ollama-brick-demo/docs/generated/bindings.json
```

* **EDGAR.** Press Down, type `/q`, then Enter. Shrink the window to
  40 × 10. The failed query and the original accession stay visible.
  Esc returns to the same filing. Type `/8-k` and press Enter to jump
  to the filing with an unavailable document. Press `q` to exit.
* **Ollama.** Press Enter twice to reach `Hel`. Finish with Enter,
  stop with Esc or simulate a lost connection with `x`. After each result,
  press Enter to reset and repeat. At 132 × 20 the inspector shows which
  endings you have tried. Press `q` to exit.

The reverse works too. From a configured Ollama checkout, run
`./play --manifest ../sec-edgar-brick-demo/docs/generated/bindings.json`.
The path is relative to the caller. The board, chart and help live beside
the manifest. Add `--mono` for plain cells, `--check` to preflight without a
TTY or `--help` to read the adjacent guide without installing the player.

`./play --generated` always uses the local generated bundle. Plain `./play`
keeps the existing defaults. Ollama opens the generated replay. SEC opens
the original hand-authored board and chart with a frozen copy of their
bindings under `docs/mockups/`. The generator never reads or updates that
control. Both paths use the same runtime.

## Where a decision belongs

Edit the Haskell [model](../design/Model.hs) and its interpreters.
[Generate.hs](../design/Generate.hs) produces the following files together.

| Artifact | Owner | Question it answers |
| --- | --- | --- |
| `*.tui.yaml` | [Studio.hs](../design/Studio.hs) | Which cells, labels, styles, node IDs and viewport sizes exist? |
| `*.scxml` | [Interaction.hs](../design/Interaction.hs) | Which transitions and guards apply? What data survives a key or a reset? |
| [`guide.md`](generated/guide.md) | The same commands and hints | Which controls and effects should the reader expect? |
| [`bindings.json`](generated/bindings.json) | [Bindings.hs](../design/Bindings.hs) and the shared [Manifest.hs](https://github.com/black-belt-badger/tui-mockup-kit/blob/1c19135e98397b96183c9980aaa2c3d830add3e8/src/TUI/Mockup/Manifest.hs) | How does this key reach that chart, and where does its snapshot appear? |

Take the physical **Esc** key. Both terminals decode it as `escape`.
In EDGAR Find, the manifest sends `escape`. The chart restores shallow
history and clears the query. In Ollama the manifest sends `esc`. The
chart returns to the draft during review or records a stopped reader
during the pause. The player has no branch for any of these meanings.

Two actual key entries illustrate the other important difference.

```json
[
  {"key": "text", "event": "char", "sendKey": true},
  {"key": "x", "event": "letter_x"}
]
```

The first comes from EDGAR editing, the second from Ollama's pause.
A typed `x` in Find carries a string payload. The pause receives a named
event without a payload. Both Haskell producers reuse the event names
from their own chart compiler. No transition target appears in the manifest.

## Applying the binding contract

The generated replay manifest joins `chat.scxml` to `chat.tui.yaml`. Daemon and Direct each have a draft, review, pause and three result scenes. Local skips review, giving 17 playable scenes in total. All 17 ignore bracketed paste and omit `sendKey`. Typed shortcuts dispatch named events without character payloads. [Generated manifest](generated/bindings.json) · [Version 1 player contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/829d9bf86bad03f7c4f011607817a4f0bac8b0da/README.md#binding-manifest-v1)

**Follow a dropped reply.** In `DaemonPause`, typing x sends `letter_x`. Pasting x leaves the paused session alone. The chart chooses `DaemonIncomplete`, keeps the partial reply, sets `triedIncomplete` and updates `progress`. Esc in the same scene sends `esc` and reaches the stopped ending instead. What counts as a stop or a lost connection belongs to the replay design. [Replay chart](generated/chat.scxml)

**Read that result at two sizes.** In the wide view, `right` fills the counter from `progress`, `text` fills the response from `reply`, and three `flag` slots select the authored checked labels for the endings tried. At 40×12 the compact view shows the counter and reply. Resizing reuses the same session and keeps the ending flags. Each scene names its own wide, standard and compact templates, giving 51 entries and 51 distinct names. Cost and usage explanations are authored in the board. The player projects the five named data fields and has no billing rule. [Studio board](generated/chat.tui.yaml)

The demo owns route choices, ending semantics, progress assignments, fixture costs and which evidence appears at each size. From this checkout, `./play --generated --check` preflights the generated bundle and `npm --prefix mockup test` exercises all nine route/ending combinations. [Haskell projection](../design/Bindings.hs) · [Replay tests](../mockup/test.mjs)

## How the generated replay chart runs

`chat.scxml` starts in `DaemonDraft` and uses 17 flat, playable states. The state ID carries both route and phase. Tab cycles Daemon, Local and Direct from their drafts. Daemon and Direct go through Review before starting playback. Local enters Pause directly. Each route has three result states. They accept Enter to start over on the same route. Only `closed`, reached via `letter_q`, is final. [Generated replay chart](generated/chat.scxml) · [Manifest](generated/bindings.json)

| Keys from startup | Active leaf | What happens in the chart |
| --- | --- | --- |
| Tab, Enter | `LocalPause` | Starting playback sets `reply` to `Hel` and increments `attempts` to 1. |
| x | `LocalIncomplete` | `letter_x` keeps the partial reply, sets `triedIncomplete` to 1, then computes `progress` as `Tried 1/3`. |
| Enter | `LocalDraft` | Reset clears the reply. The attempt count and ending flags survive. |
| Enter, Enter | `LocalComplete` | The second attempt appends the terminal delta once, giving `Hello!`. The complete flag is set before summing the flags, giving two attempts and `Tried 2/3`. |

Pause handles named events without payloads or guards. Enter completes, Esc stops, and x drops the recording. Both Stopped and Incomplete preserve `Hel` but set different flags. Counting flags makes repeated endings idempotent for progress while every new playback increments `attempts`. A fresh session initializes the reply, attempt count, progress label and three flags. Which route needs review, what qualifies as an ending, and which data survives reset are all replay rules. Changing the terminal delta to `XX` in a temporary copy still passed player preflight and produced `HelXX`. [Chart generator](../design/Interaction.hs) · [Replay acceptance tests](../mockup/test.mjs)

## Reading the generated replay board

The board contains 51 named layouts. Each of the 17 route/page scenes has three complete templates with explicit viewports. For example, the YAML lists `DaemonPause`, `DaemonPauseWide` and `DaemonPauseCompact`. The manifest tries wide, standard and compact in that order. The three-column board with a gap of 48 arranges examples in Studio. The ordering of those examples does not set terminal priority. [Generated board](generated/chat.tui.yaml) · [Manifest](generated/bindings.json)

| Viewport | What the reader sees | What the player fills |
| --- | --- | --- |
| 132×20 wide | The conversation and a fixed 48-column inspector with the simulated destination, evidence for this phase and a checklist of endings. | The `counter` bar, reply text where present, and three ending flags. Each flag node carries both its regular text and its checked label. |
| 80×16 standard | The conversation, a phase-specific explanation and a single shortcut bar. | Progress in the bar and reply text on pages displaying a reply. |
| 40×12 compact | A short transcript, the route, progress and two footer bars for the available controls. | Progress at the top and the reply in the compact body. |

Replay’s board has no top-level `player` fragment map. Its Haskell generator places evidence, example costs, route labels and both versions of each checklist label directly in the applicable templates. Manifest slots address nodes in the selected layout and read `reply`, `progress` and the ending flags from the chart. At 132×15 an incomplete daemon replay still uses compact, at 132×19 it uses standard, and at 132×20 it adds the inspector. The partial reply `Hel` and progress `Tried 1/3` survive all three projections. The demo owns the evidence and controls that remain visible at each size. [Layout generator](../design/Studio.hs) · [Slot declarations](../design/Bindings.hs) · [Rendered replay tests](../mockup/test.mjs)

## Reading the generated replay guide

Run `./play --help` or `./play --generated --help` to read *One reply, three endings*. Both select `docs/generated/guide.md` in this repository. The 40×12 minimum in the guide applies to playing the recording. Help also works as ordinary redirected output before player setup. [Generated guide](generated/guide.md)

The guide reduces 17 playable states to five rows that answer what the reader can do next. Cloud draft and Local draft get separate rows because Enter opens Review on a cloud route and starts playback on Local. All three result pages share the same reset and quit keys. Between them, the Review and Choose an ending rows explain how to start once and how to finish, stop or drop.

The prose gives those shortcuts meaning. The recording pauses at `Hel`. Finishing appends `lo!` once, stopping models an acknowledged reader stop, and dropping models EOF after HTTP 200 without a final record. Reset preserves the route and the number of distinct endings tried. `Interaction.manual` chooses the representative pages and explains the outcomes using the fixture fragments. The model supplies the ordered bindings. The kit formats the Markdown and the launcher prints it. [Guide generator](../design/Interaction.hs) · [Rebinding check](../design/check.sh)

## Reproduce the checks

Run in either checkout after setup. Stack is needed for generation and
tmux for the terminal checks. The first command intentionally refreshes
the four text artifacts. The second uses temporary copies.

```sh
make build
bash design/check.sh
./play --generated --check
npm --prefix mockup test
bash mockup/terminal-test.sh --generated
bash mockup/terminal-test.sh --generated --mono
```

From SEC run `bash mockup/check-shared.sh ../ollama-brick-demo`. From Ollama
run `bash mockup/check-shared.sh ../sec-edgar-brick-demo`. The
[cross-check](../mockup/check-shared.sh) stages the other demo's four files and runs its terminal acceptance test using this installation of the pinned shared player.

[Contract tests](https://github.com/black-belt-badger/tui-mockup-kit/blob/0deeeaf97ef59f77166b5af741c8118294be55ed/test/contract.mjs) change a physical key in JSON
alone and reject broken bundles. The separate Haskell mutation tests
change `/` to `?` or `x` to `z` and play the regenerated files, including
the old key as a negative check. The independent [scenario tests](../mockup/test.mjs)
check task outcomes. Generating expectations from the model would miss an
incorrect decision shared by all four outputs.

## Result and cost

| Generated design | Playable leaves | Ordered view references | Key entries | Slots |
| --- | ---: | ---: | ---: | ---: |
| SEC/EDGAR | 6 | 18 | 34 | 37 |
| Ollama | 17 | 51 | 45 | 143 |

EDGAR reuses eight Studio templates across those 18 references. Ollama
has 51 distinct templates. A separate comparison against the archived
[SEC](https://github.com/black-belt-badger/sec-edgar-brick-demo/tree/35afd3850c8622cc16a24c4c78931dd46cc77857)
and [Ollama](https://github.com/black-belt-badger/ollama-brick-demo/tree/655bf3052daf0658527a3a1598ee200ff9e87442)
players matched 431 keystrokes over 15 sessions, 446 chart checkpoints,
3,951 frames including plain cells and ANSI, and 878 too-small probes.
That one-time comparison included the original SEC control.

The earlier extraction left two JavaScript adapters. This version removes
both from playback and adds validation. Counting physical lines in
`design/*.hs` and `mockup/{preview,terminal}.mjs`, with common code counted
once, the two originals had 832 Haskell and 311 JavaScript lines. This
experiment has 995 and 323. That is **175 more lines overall**. Application
authors now own 928 lines between them, down from 1,143. The common
implementation owns 67 Haskell and 323 JavaScript lines. Generated files,
tests, setup, launchers and documentation are excluded.

The main benefit is that a new design using this vocabulary can travel as
four inspectable files. Keep the vocabulary small. Try a third task before
publishing a library or adding a general expression language. This remains
an offline pre-Brick experiment with fixed examples, a Node runtime and
no persistence or service calls.

## Ownership of the manifest and guide

The replay model owns its key and action types, legal route/page combinations, named chart events and disabled paste. It selects the templates and slot sources for each of 17 scenes. The guide groups these into five reader-facing screen rows and gives each row a compact list of shortcuts. The explanation of finish, acknowledged stop, lost connection and reset comes from this demo.

The kit supplies the typed binding pair, physical key spelling, manifest JSON serializer, and Markdown code-span and table rendering. The generator produces each artifact directly from the Haskell design. [Comparison and shared API](https://github.com/black-belt-badger/tui-mockup-kit/blob/554c0eacfb41bcc8f5cadf63bf68789414eb31b8/README.md#generating-binding-manifests-and-user-guides)

### What the replay model checks at compile time

In [Model.hs](../design/Model.hs), `Page m` and `Action m` share a phase index. The signature `bindings :: Route -> Page m -> [Binding m]` ties the returned actions to the supplied page through `Binding m = BindingOf Key (Action m)`. Matching `Review` fixes the phase to `Reviewing`, so Esc can bind `Back` there and GHC rejects `Reset`, which requires `Finished`. The Pause page binds Enter, Esc and x to `End Complete`, `End Stopped` and `End Incomplete`. All three results share the Finished phase. The polymorphic `Quit :: Action m` lets every page append the same q binding.

`Scene :: Route -> Page m -> Scene` hides the phase so one list can contain pages of different phases. Route is an ordinary value. `Scene Local Review` type-checks, but `scenes` omits it, and local Draft binds Enter to `StartLocal` while cloud Draft binds Enter to `Inspect`. The model authors those choices. [Interaction.hs](../design/Interaction.hs) assigns targets and effects to the actions. The phase index alone cannot establish that a target is reachable or that a key is unique. [The design checks](../design/check.sh) demonstrate the distinction by trying both a wrong-phase action and a duplicate shortcut.

Keep pages, actions, routes, endings, synthetic usage and cost rules here. SEC/EDGAR needs separate Browse and Find command tables with row-dependent availability. Its `Quit` is legal only in Browse. Both demos can reuse the kit’s ordinary `BindingOf` pair without agreeing on a state type or a keyboard vocabulary. This demo translates its own `Key` to the kit’s `PhysicalKey` at the projection boundary. [Filing model](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/d2cd7000f8f1b129d56c458cd312033efd51e96d/design/Model.hs)

### From replay bindings to scenes

`bindingsJSON` maps over the model’s `Scene route page` values. Daemon and Direct each have six playable scenes; Local has five because it skips cloud review. For each of the 17 scenes, the model supplies available keys and its chart name. `Interaction.physical` adapts the closed replay key type to the kit’s `PhysicalKey`, and the local `eventName` supplies the chart event. [Replay projection](../design/Bindings.hs) · [Scene and action model](../design/Model.hs) · [Chart mapping](../design/Interaction.hs)

On Daemon Pause, the physical key `escape` sends `esc` and `x` sends `letter_x`. The chart selects Stopped or Incomplete. The replay manifest sends no key payloads and ignores paste in every scene. Filing Find uses that same physical Esc spelling with a different event, and accepts text input.

`Studio.views` supplies the ordered wide, standard and compact views. All 51 entries have scene-and-size-specific template names. Each binds progress, the compact view always binds reply text, and the wide view binds a flag for each ending. Standard and wide views bind reply text on pages with a nonempty modeled reply. These slots and the available route/page combinations belong to Ollama. [View projection](../design/Studio.hs) · [Generated manifest](generated/bindings.json)

Keep the small traversal in this demo. The kit already serializes the scene and slot vocabulary, normalizes physical keys and constructs key entries with `bindEvent`. The demo chooses events, payloads, paste and presentation.

### From replay actions to the chart and guide

`Interaction.chart` starts in `DaemonDraft` and emits a flat state for each of the 17 route/page combinations. For each binding, `target` picks the next state and `effects` supplies ordered assignments for an external transition. Local Enter starts a reply immediately. Cloud Enter opens Review first; approval starts the reply. Starting sets the prefix and increments attempts. Complete appends the final delta, while Stopped and Incomplete retain the prefix. Each ending marks its flag before recalculating distinct-ending progress. Reset clears the reply and returns to Draft on the same route, preserving the attempts and flags.

The guide projects the same `bindings route page` through `keyName` and `hint` into five reader-facing groups: cloud draft, local draft, review, choosing an ending and any result. Each row joins the ordered key/hint pairs in one cell. The Pause row offers `x drop`; the chart maps that key to the Incomplete result, and the guide explains EOF after HTTP 200 without a final record. The demo chooses those representative pages and explains the replay evidence. [Compiler](../design/Interaction.hs) · [Generated chart](generated/chat.scxml) · [Generated guide](generated/guide.md)

Keep route selection, reply assembly, progress and reader wording here. The kit’s SCXML serializer already handles transition and assignment syntax, and its guide helpers render ordered bindings and Markdown tables. The inline prefix and delta in the guide prose could also use the existing `Guide.codeSpan` if fixture text needs backtick-aware formatting.

### From replay scenes to Studio layouts

`Studio.board` traverses the model’s 17 route/page scenes and emits three templates per scene. `viewName` gives the board and manifest the same identifiers. The board presents standard, wide and compact variants in that order. `views` gives the player wide-first priority so each terminal gets the largest authored variant that fits. [Layout generator](../design/Studio.hs) · [Generated board](generated/chat.tui.yaml)

| Authored viewport | What the reader sees |
| --- | --- |
| Standard, 80×16 | Route and offline bars, conversation, a pane of page-specific notes and a progress bar with key hints. |
| Wide, 132×20 | The standard composition gains a 48-column inspector. Its contents depend on the scene: route and sample rates at review, stream evidence at pause, final counters or unknown usage at a result, and flags for endings tried. |
| Compact, 40×12 | Short notes accompany the prompt, reply and page heading in one pane. Two footer bars keep choices readable with the offline status visible. |

Studio renders fixture examples. Manifest slots update the progress bar in every variant, the reply in compact or reply-bearing views, and the ending flags in wide views. Route labels, colors, offline wording, estimated costs and the distinction between Stopped and Incomplete belong to Ollama. A filing comparison pane would require a different layout and slot policy. [Replay manifest](generated/bindings.json)

## Ownership of setup and terminal playback

Run `bash mockup/setup.sh` once. The demo installs its locked npm dependencies and delegates the pinned Studio build to the installed kit. Run `./play` to open the Haskell-generated replay. Help works before setup, and playback works offline after setup.

The kit maintains the flags, help selection and player launch in `cli/play`. This repo checks in the kit's standalone launcher at `./play` so a fresh clone can read its guides immediately. When upgrading the kit, copy `mockup/node_modules/@black-belt-badger/tui-mockup-kit/cli/play` to `play` and preserve its executable bit. The npm suite checks the two files for equality.

The local `mockup/check-shared.sh` calls the kit's cross-demo harness with this installation and the peer checkout. The kit stages the peer's four files and runs the peer's terminal scenario. This demo owns its dependency pins, default bundle, guides, fixtures and route, cost and ending assertions in `mockup/terminal-test.sh`. [Kit launcher contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/f8c5a5f71c65f8cdf321ab867b47a29734cd0e25/README.md#installing-and-launching-a-demo)

The terminal test sources `test/tmux.sh` from the installed kit. The kit starts a private tmux server, drives keys and bracketed paste, resizes the window, captures cells and records tty settings around each player run. This demo chooses the routes, prices, three endings and Ctrl+C path. It requires the replay marker in the same frame as the expected text on ordinary screens, and checks monochrome cells, exit codes and tty restoration.

## JavaScript player tests

The kit checks viewport selection across authored boundaries, projection without session changes, unmapped input and independent sessions. Its test helpers load the board named by the manifest, check exact viewport and monochrome cells, and compare projections with independently compiled Studio snapshots. The replay tests select the routes and endings, compare the visited screens with their Studio references and check replies, costs, ignored shortcuts and progress across attempts. Run both layers with `npm --prefix mockup test` after setup.

### Paste throughout replay

All 17 replay scenes declare `paste: "ignore"`. The native adapter returns
the current replay for every `Paste` input. It never interprets the bytes as
a route change, approval, ending, reset or quit. The route tests paste `qx`
one character at a time in each reachable scene and compare the chart data
and active leaf. The terminal checks paste `x`, `q`, Tab, Return and a literal
Ctrl+C during Pause. The next real key still chooses the ending, with its
usual reply, usage evidence and attempt count.

Run `npm --prefix mockup test`, `bash mockup/terminal-test.sh --generated`
and `node mockup/brick-replay.mjs`. The shared tests cover the manifest
dispatcher and delivery of a Vty paste to the native callback.
[Kit paste contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/e981da42e769e226e9c8b5475718761ef61f322b/README.md#bracketed-paste-from-the-terminal-to-the-app)

### Resizing a paused replay

The resize scenario starts on the second Daemon attempt. Complete is already
recorded. Pause shows the partial reply `Hel` and `Tried 1/3`. At 39×12 and
40×11, typing `x` or Enter would normally choose an ending. Both terminals
discard those keys. Restoring 40×12 shows the same route, partial reply,
choice of endings and progress. A real Escape then chooses Stopped, bringing
progress to `Tried 2/3`.

The [generated-player scenario](../mockup/terminal-test.sh) checks those
visible outcomes. The [native scenario](../mockup/brick-replay.mjs) compares
the recovered screen with the generated reference and checks the reference’s
attempt counter. The kit owns the shared dimension and input checks.
[Kit resize contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/f1ed3f9e1baa3d1e4ce82a14c38f0e0450dbe249/README.md#resizing-below-the-minimum)

Reproduce with `bash mockup/terminal-test.sh --generated` and
`node mockup/brick-replay.mjs` after setup and build.

### Quitting the replay

Every route and page binds `q` to `Quit`. Its destination is `Nothing` in
Brick and the chart’s final `closed` state in the generated player. This
exits with status 0, including mid-reply. Escape has page-specific behavior.
It returns from cloud Review to Draft and chooses Stopped at Pause. Stopped
is a playable result page. Physical Ctrl+C exits with status 130 at Pause
and below the minimum terminal size.

The local chart and reducer suites exercise quit in all 17 playable scenes.
The chart checks that quitting preserves the attempt and ending data. Terminal
scenarios send `q` and Ctrl+C from Pause and verify the resulting status and
shell terminal modes through the kit. Run `npm --prefix mockup test`,
`stack test`, `bash mockup/terminal-test.sh --generated` and
`node mockup/brick-replay.mjs` after setup and build.
[Shared exit contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/d4a2288c28020c07b56f4d01985ff9046a3f3bba/README.md#normal-quit-and-ctrlc)

### Starting the offline replay

The native executable prints its overview with no arguments or with
`--help`. Only `--replay` enters Brick. An unknown option prints usage to stderr and exits 1.
`./play --generated` opens the reviewed mockup and `--check` validates the bundle headlessly.

The initial scene is Daemon Draft. Before any keypress the prompt is already visible, the reply is empty, the attempt count is zero and the checklist reads `Tried 0/3`. The destination is the simulated cloud route via the daemon. The player test starts at 40×11 and grows the terminal to show the first Draft. The native trace checks the initial state against the same generated reference at all three supported layouts.

These launch options and first-screen assertions belong to this demo. The kit
tests terminal eligibility, mode changes, first-frame failure and restoration.
Run `bash ci/verify.sh`, `bash mockup/terminal-test.sh --generated` and
`node mockup/brick-replay.mjs` after setup.
[Shared startup contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/bd2e66e9aafc9ada47c3aaccacbdcaab84e0d20a/README.md#startup-and-the-first-frame)

### Incomplete replay and runtime exceptions

A simulated connection drop leaves an Incomplete result on screen. The reply is still `Hel`, usage is unknown, and the checklist records the ending. Enter resets to Draft and preserves progress. Escape at Pause selects Stopped. Both are ordinary outcomes of the offline model. The replay scenarios own these assertions across the three routes.

Exceptions escaping terminal input handling or rendering follow the kit’s
fatal-error path. Its neutral tests check a diagnostic, exit status 1 and
restoration after a successful frame and keypress. The local terminal suite
runs the installed player fault tests. The native fault probe lives in the kit.
Run `bash mockup/terminal-test.sh --generated` and
`node mockup/brick-replay.mjs` after setup and build.
[Shared runtime failure contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/4e5cdecd4ffa869c5d84ecc5e2e4207171f9672c/README.md#input-and-redraw-failures-after-startup)

## Losing the terminal

The player and Brick runner inherit the kit's EOF, SIGHUP and SIGTERM handling.
With a live terminal both signals restore the shell. On disconnect the parent can
observe exit 129. Replay route, pause and ending assertions remain in this demo.
The installed player runtime suite and the kit's native probe exercise the terminal lifecycle.
On Linux the PTY fixture uses Ruby's standard library, `stty` and `ps`.
[Shared terminal-loss contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/b77d4a4c2db93de774e3359473cc75c32cf9a2a8/README.md#eof-sighup-and-sigterm-after-takeover)

Verified with `bash ci/verify.sh`, `npm --prefix mockup test`, the generated
terminal suite and `node mockup/brick-replay.mjs`. All nine route/ending
combinations passed at three sizes in color and monochrome. Both attached
signals also passed through `./play --generated` and the installed `--replay`
executable with the expected exit status and restored tmux pane.

## Suspend and resume

Pause a local replay on attempt two after completing the first ending. The same
scenario runs against the generated player and the native executable. Ctrl+Z
returns the tty to the shell. Resize there and run `fg`. Repeat with an
external SIGTSTP. At 40 and 132 columns the local route, partial reply `Hel` and\n`Tried 1/3` survive. A pasted `x` is ignored, and Esc selects Stopped\nand advances the checklist to `Tried 2/3`.

The kit owns the tty, stop status, paste mode and redraw checks. The demo owns
the session assertions in `mockup/terminal-test.sh`. Its native comparison
suite calls the same scenario. [Shared job-control contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/7b3c00b8926af0d9991aa49134db56ebab50f79b/README.md#suspending-a-foreground-job-and-resuming-it)

Verified with `bash ci/verify.sh`, `npm --prefix mockup test`, the generated
terminal suite and `node mockup/brick-replay.mjs`. All nine route/ending combinations
passed on Brick at three sizes in color and monochrome. The peer installation
also ran this demo's generated terminal scenario in monochrome.

## Physical disconnect of the installed executable

With the earlier kit pin `17e8d90`, the installed demo exited normally with
129 on physical disconnect, but Vty printed `setTerminalAttributes` to an
independent stderr. The native executable was verified with Stack and npm pinned to
`af96140c418d65ef7f5721746e0ba38722c654a1`. The shared Linux runner checks for a hung-up
input when Vty’s resume callback gets `EIO` reapplying terminal attributes.
The kit tests that the same error still reports on a live PTY.
[Trace and shared regression](https://github.com/black-belt-badger/tui-mockup-kit/blob/af96140c418d65ef7f5721746e0ba38722c654a1/README.md#vty-diagnostics-on-a-disconnected-input)

A Linux supervisor ran the installed `ollama-brick-demo --replay` in a fresh
132×20 PTY. It selected the local route and waited for `Choose an ending`, verified the child
owned the foreground process group and controlling session, then closed the last
PTY master. In 100 of 100 runs, the parent observed `WIFEXITED` with
`WEXITSTATUS == 129` (raw status 33024). Captured stderr totaled zero bytes.

`bash ci/verify.sh` regenerated the Studio YAML, SCXML, bindings and guide
byte-for-byte. `npm --prefix mockup test` and the generated-player terminal
suite passed. `node mockup/brick-replay.mjs` passed all nine route/ending combinations
at three sizes, both in color and with `NO_COLOR=1`.

## Input-only disconnect of the generated player

The input-only check used `tui-mockup-kit` at
`e8dac973343ac55e92c4040e063b471c739e42d3`. The JavaScript player briefly
rechecks a Linux stdin `read EIO` when the descriptor still appears attached.
The kernel can wake the reader before the tty check detects the hangup.
[Shared fix, regression and 100 ms confirmation window](https://github.com/black-belt-badger/tui-mockup-kit/blob/e8dac973343ac55e92c4040e063b471c739e42d3/README.md#player-read-eio-on-input-only-disconnect)

On Linux 6.12 with Node 24.22.3, a supervisor started `./play --generated`
at 132×20 with separate input and output PTYs and independently captured stderr.
It selected Local and waited for `Choose an ending`, verified that the player had no
controlling tty, then closed only the input master. In 100 of 100 trials the
parent saw `WIFEXITED` with `WEXITSTATUS == 129` (raw status 33024). Stderr
was empty and the surviving display received all three reset sequences for
the main screen, visible cursor and ordinary paste.

Three further trials used the kit’s read-error fixture through the same
launcher to deliver `EIO` just before the input master closed. All exited
normally with 129 and empty stderr. Keeping the input attached in three
control trials produced exit 1 and the original read-error diagnostic.

`bash ci/verify.sh` regenerated the four artifacts byte-for-byte, ran the
Haskell tests and built the source distribution. `npm --prefix mockup test`
and `bash mockup/terminal-test.sh --generated` passed. The native comparison
suite (`node mockup/brick-replay.mjs`) passed all nine route/ending combinations
at three sizes in both color and `NO_COLOR=1` runs.

## Output-only disconnect in both runners

The output-only tests used Stack and npm pins at `f8190e34b64edb1acbe6e7e59c22268653787937`.
The Linux supervisor launched `./play --generated` and the installed
`ollama-brick-demo --replay` at 132×20 with separate input and
output PTYs. It disabled echo on stdin, saved `stty -g`, checked that
takeover changed those settings, and selected Local and waited for `Choose an ending`.

| Output master closed | Generated player | Brick executable |
|---|---:|---:|
| Idle, with no controlling tty | 25/25 | 25/25 |
| Idle, with stdout as the foreground controlling tty | 25/25 | 25/25 |
| During a redraw, with no controlling tty | 25/25 | 25/25 |

Each pass required a normal exit of 129 (`waitpid` raw status 33024), empty
stderr and an exact match to the original stdin settings after exit. The
supervisor kept the input master open throughout. In the redraw trials only,
a temporary write wrapper paused the next display write after
Enter selected the Complete ending. The supervisor closed the output master and released the
writer to make its real system call. The idle trials used the ordinary launchers.
[Shared output-loss regression](https://github.com/black-belt-badger/tui-mockup-kit/blob/f8190e34b64edb1acbe6e7e59c22268653787937/README.md#output-only-disconnect-after-takeover)

`bash ci/verify.sh` regenerated the four artifacts byte-for-byte, ran the Haskell
tests and built the source distribution. `npm --prefix mockup test` and
`bash mockup/terminal-test.sh --generated` passed. `node mockup/brick-replay.mjs`
passed all nine route/ending combinations at three sizes in color and with `NO_COLOR=1`.

## Disconnecting two separate PTYs

The split-PTY tests used `tui-mockup-kit` at `c51473e643732e832d795714db8f04072021fff5`.
On Linux 6.12.122, a supervisor launched `./play --generated` and the installed
`ollama-brick-demo --replay` at 132×20 with separate input and output PTYs.
It selected Local and waited for `Choose an ending` before closing the masters.
Each row covers 25 launches apiece with stdin controlling, stdout controlling,
and no controlling tty. The supervisor checked the controlling device and
foreground group in `/proc`. For concurrent closure, two workers held one
final master reference each and a pipe barrier released them together.

| Close order | Generated player, normal exit 129 | Brick, normal exit 129 |
|---|---:|---:|
| Stdin first | 75/75 | 74/75 |
| Stdout first | 75/75 | 75/75 |
| Concurrent release | 75/75 | 75/75 |

Every child finished within the eight-second exit deadline and stderr was empty.
The supervisor distinguished normal exit 129 (raw wait status 33024) from
termination by SIGHUP (raw status 1). The Brick matrix recorded one SIGHUP, with stdin closing first and stdout controlling.
In a further 500 native launches with stdout controlling, closing stdin and
then stdout back-to-back produced 497 normal exits of 129 and three SIGHUP
terminations.
[Shared runner regression](https://github.com/black-belt-badger/tui-mockup-kit/blob/c51473e643732e832d795714db8f04072021fff5/README.md#closing-both-separate-ptys)

`bash ci/verify.sh` regenerated the four artifacts byte-for-byte, passed the
Haskell tests and built the source distribution. `npm --prefix mockup test`
and `bash mockup/terminal-test.sh --generated` passed. Running
`node mockup/brick-replay.mjs` in color and with `NO_COLOR=1` passed all
nine route/ending combinations at three terminal sizes (54 comparisons).

## Controlling stdout closes during cleanup

The controlling-stdout tests used `tui-mockup-kit` at `fcf1a0170876b86a11935b7e3cf4c887dc4d11a8`.
On Linux 6.12.122, a supervisor launched the installed `ollama-brick-demo --replay`
with two 132×20 PTYs. It selected Local and waited for `Choose an ending`. It verified that the
child was the foreground session leader on the stdout PTY, then closed stdin's master.

To force the late close, a temporary `LD_PRELOAD` wrapper paused cleanup
immediately after the real `sigaction(SIGHUP, …)` installed the final disposition.
The supervisor checked that disposition in `/proc`, closed stdout's master,
and released the fixed executable. With the old pin, all three control runs
died by SIGHUP after restoring `SIG_DFL`. With the new pin, all 100 forced
runs installed `SIG_IGN` and exited normally with code 129. A separate syscall
trace showed `exit_group(129)` and `wait4` reporting `WIFEXITED`.

The ordinary executable also exited normally with 129 in 500/500 back-to-back
stdin-first closes. In both sets of fixed trials the raw wait status was
33024, stderr was empty, and each child exited within eight seconds.
[Kit fix and regression](https://github.com/black-belt-badger/tui-mockup-kit/blob/fcf1a0170876b86a11935b7e3cf4c887dc4d11a8/README.md#controlling-stdout-closes-after-brick-teardown)

`bash ci/verify.sh` regenerated the four artifacts byte-for-byte, passed the
Haskell tests and built the source distribution. `npm --prefix mockup test`
and `bash mockup/terminal-test.sh --generated` passed. `node mockup/brick-replay.mjs`
passed all nine route/ending combinations at three sizes in color and with `NO_COLOR=1`
(54 comparisons against the generated reference).

## Controlling stdin closes during cleanup

The controlling-stdin tests used `tui-mockup-kit` at `63dd7a98b7f0e843f1772045d34398ed155f023f`,
which adds the symmetric regression for the existing Brick runner.
On Linux 6.12.122, the installed `ollama-brick-demo --replay` reached
paused Local replay (`Choose an ending`) on two separate 132×20 PTYs. The supervisor verified in
`/proc` that stdin was the child's foreground controlling terminal and closed
stdout's master first.

The temporary timing wrapper paused the executable after the real
`sigaction` installed the cleanup disposition. The supervisor confirmed
`SIG_IGN` for SIGHUP, closed stdin's master, then released the executable.
All 100 forced runs exited normally with 129. A syscall trace confirmed
`exit_group(129)` and the parent's `WIFEXITED`. As a negative control,
the pre-fix executable built with `c51473e` died by SIGHUP in 3/3 forced runs.

Without the wrapper, 500/500 back-to-back stdout-first disconnects also
exited normally with 129. In both tests at the new pin, stderr was empty
and every child exited within the eight-second deadline.
[Kit regression](https://github.com/black-belt-badger/tui-mockup-kit/blob/63dd7a98b7f0e843f1772045d34398ed155f023f/test/terminal-loss.rb)

`bash ci/verify.sh` regenerated the four artifacts byte-for-byte, passed the
Haskell tests and built the source distribution. `npm --prefix mockup test`
and `bash mockup/terminal-test.sh --generated` passed. `node mockup/brick-replay.mjs`
passed all nine route/ending combinations at three sizes in color and with `NO_COLOR=1`
(54 comparisons against the generated reference).

## Inherited SIGHUP in both PTY close orders

The inherited-policy tests used `tui-mockup-kit` at `ea7f8b930bbd451b8073a481943fb0fefa7ebade`.
On Linux 6.12.122, the installed `ollama-brick-demo --replay`
entered paused Local replay (`Choose an ending`) on separate 132×20 input and output PTYs.
GNU `env` set the child's SIGHUP policy before exec. The parent tested stdin-first
and stdout-first disconnects with either PTY as the foreground controlling terminal.

| SIGHUP at exec | Controlling PTY closed first | Controlling PTY closed second | Normal exits with 129 |
|---|---|---|---:|
| Blocked, default handler | Default | Ignore | 160/160 |
| Unblocked, ignored | Ignore | Ignore | 160/160 |
| Blocked and ignored | Ignore | Ignore | 160/160 |

The middle columns give the handler observed during executable cleanup. In half
the runs, a timing hook paused the process before main to verify its inherited
mask and handler in `/proc`, then again after the real cleanup `sigaction`.
The parent verified the installed handler, closed the second master and released
the child. In the other half it closed both masters back-to-back with the
executable running normally. Each combination ran 20 times. All 480 children
exited within eight seconds with empty stderr. The parent observed raw wait
status 33024 (`WIFEXITED` true, `WEXITSTATUS` 129) every time.
With the previous `63dd7a9` executable, the same handler check detected a return
to default when SIGHUP started ignored and controlling stdin closed first.
[Shared lifecycle contract and regression](https://github.com/black-belt-badger/tui-mockup-kit/blob/ea7f8b930bbd451b8073a481943fb0fefa7ebade/README.md#inherited-sighup-on-brick-disconnect)

`bash ci/verify.sh` regenerated the layout, SCXML, bindings and guide byte-for-byte,
passed the Haskell tests and built the source distribution. `npm --prefix mockup test`
and `bash mockup/terminal-test.sh --generated` passed. Against the generated
reference, `node mockup/brick-replay.mjs` passed in color and with `NO_COLOR=1`
for all three endings on Daemon, Local and Direct at 40×12, 80×16 and 132×20 (54 comparisons).

## Caller-installed SIGHUP handler

The custom-handler tests used `tui-mockup-kit` at `bd38204140ed5aed6ef30bae5689ca4ecffbab18`.
On Linux 6.12.122, the PTY supervisor drove `ollama-brick-demo --replay`
to paused Local replay (`Choose an ending`) before disconnecting separate 132×20 input and output PTYs.

A caught signal handler resets on exec. For the custom-handler trials, a
temporary threaded build used the kit's `observeCustomCaller` around this demo's
`Main.main` in the same process (`-main-is Caller.main`). It used the real CLI
argument, application code and pinned Brick runner. The caller installed its
Haskell `Catch` before terminal takeover. A separate socket let the supervisor
close the second master while the caller was in its outer `finally`.
[Kit caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/bd38204140ed5aed6ef30bae5689ca4ecffbab18/brick/test/PasteProbe.hs) · [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/bd38204140ed5aed6ef30bae5689ca4ecffbab18/test/terminal-loss.rb)

| First master closed | Observed delivery | Normal exit 129 |
|---|---|---:|
| Controlling PTY | Brick consumed the kernel HUP. A fresh HUP in caller cleanup reached the restored callback exactly once. | 80/80 |
| Other PTY | Closing the controlling master during caller cleanup delivered the kernel HUP to the callback exactly once. A blocked HUP stayed pending until the caller unblocked it. | 80/80 |

Each row covers stdin or stdout as the controlling terminal, SIGHUP blocked
or unblocked, and 20 repetitions per combination. The caller's full signal
mask matched before takeover, on entry to cleanup and after the second close.
SIGUSR2 stayed blocked as a check on an unrelated mask bit. The parent
confirmed `WIFEXITED` and code 129 in all 160 trials. The installed binary
also passed 80 back-to-back disconnects with its ordinary signal policy, in
both close orders with either controlling terminal. Every wait finished within
the eight-second deadline.

`bash ci/verify.sh` regenerated the layout, SCXML, binding manifest and user
guide byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
`node mockup/brick-replay.mjs` and its `NO_COLOR=1` run compared
all three endings on Daemon, Local and Direct at 40×12, 80×16 and 132×20 with
the generated reference. All 54 comparisons passed.

## One-shot SIGHUP on disconnect

The one-shot handler tests used `tui-mockup-kit` at `7e747c9a40747e1bc1033530d033c5aec3db9cb0`.
On Linux 6.12.122, the supervisor drove `ollama-brick-demo --replay` to
paused Local replay (`Choose an ending`) on separate 132×20 input and output PTYs. A temporary threaded
test build called `observeCustomCaller CatchOnce Demo.main` in-process so the
Haskell handler was installed before the demo took over the terminal. GNU
`env` set the starting signal mask. The parent checked the callback marker,
the kernel disposition and the child's wait status independently.
[Pinned caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/7e747c9a40747e1bc1033530d033c5aec3db9cb0/brick/test/PasteProbe.hs) · [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/7e747c9a40747e1bc1033530d033c5aec3db9cb0/test/terminal-loss.rb)

| First master closed | Signal that fired the caller's handler | One callback and normal exit 129 |
|---|---|---:|
| Controlling PTY | Brick consumed the kernel HUP. A fresh HUP in caller cleanup fired the restored handler. | 80/80 |
| Other PTY | Closing the controlling master during caller cleanup supplied the kernel HUP. With HUP blocked it stayed pending until the caller unblocked it. | 80/80 |

Each row covers both choices of controlling terminal and both starting HUP
masks, repeated 20 times. After the callback, the supervisor confirmed the
default SIGHUP disposition, the original mask and no pending HUP. All 160
children exited normally with code 129 within the eight-second wait deadline.

In 80 separate controls, a second unblocked HUP after the callback terminated
the child by SIGHUP. The parent saw exactly one callback marker in each case.
The stock executable, run with its ordinary signal policy, also exited
normally with 129 in all 80 back-to-back disconnects.

`bash ci/verify.sh` regenerated the layout, SCXML, binding manifest and user
guide byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
All three endings on Daemon, Local and Direct passed at 40×12, 80×16 and 132×20 in color and with
`NO_COLOR=1` (54 comparisons against the generated reference using
`node mockup/brick-replay.mjs`).

## CatchInfo on terminal disconnect

The CatchInfo tests used `tui-mockup-kit` at `21e8613586d23241ab49d9b5c98f353d72849f0e`.
On Linux 6.12.122 the supervisor drove `ollama-brick-demo --replay` to paused Local replay (`Choose an ending`) on separate 132×20 PTYs.
A temporary threaded test build installed the kit's `CatchInfo` handler around
the demo's `Main.main` before Brick took over. The parent waited for each
callback to finish before sending another SIGHUP, so ordinary signals could
not coalesce in the comparison.
[Kit probe and callback](https://github.com/black-belt-badger/tui-mockup-kit/blob/21e8613586d23241ab49d9b5c98f353d72849f0e/brick/test/PasteProbe.hs) · [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/21e8613586d23241ab49d9b5c98f353d72849f0e/test/terminal-loss.rb)

| First master closed | Deliveries to the restored caller | Normal exit 129 |
|---|---|---:|
| Controlling PTY | Brick consumed the kernel HUP. The caller received two supervisor-sent HUPs during cleanup. | 80/80 |
| Other PTY | The same callback received the kernel HUP when the controlling PTY closed, then a supervisor-sent HUP. | 80/80 |

Every callback reported `siginfoSignal=1`, `siginfoError=0` and
`siginfoSpecific=NoSignalSpecificInfo` with GHC 9.10.3 and `unix-2.8.7.0`.
Four additional `strace -f` runs covered both close orders with either PTY
controlling. They showed `SI_KERNEL` for the terminal hangup and `SI_USER`
with the supervisor's PID for each explicit send. This version of Haskell's
`SignalInfo` omits the native `si_code` field.

Each row covers both controlling endpoints and both starting HUP masks,
repeated 20 times. The parent checked the restored mask and disposition and
saw a normal exit of 129 in all 160 trials within the eight-second wait
deadline. The stock executable also exited normally with 129 in all 80
back-to-back disconnects under its ordinary signal policy.

`bash ci/verify.sh` regenerated the layout, SCXML, binding manifest and user
guide byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
All three endings on Daemon, Local and Direct passed at 40×12, 80×16 and 132×20
in color and with `NO_COLOR=1` (54 comparisons against the generated reference
using `node mockup/brick-replay.mjs`).

## CatchInfoOnce on terminal disconnect

The CatchInfoOnce tests used `tui-mockup-kit` at `0dd068915dc6d319e62dbfd3889754a925ba9733`.
On Linux 6.12.122 the supervisor opened paused Local replay (`Choose an ending`) through `ollama-brick-demo --replay` on separate
132×20 PTYs. A temporary threaded build installed the kit's `CatchInfoOnce`
fixture around the demo's `Main.main`. Each child recorded one callback. The
two close orders provided independent samples of kernel and user-sent SIGHUP.

| First master closed | Delivery to the restored caller | Normal exit 129 |
|---|---|---:|
| Controlling PTY | Brick consumed the kernel HUP. A fresh supervisor-sent HUP fired the restored handler. | 80/80 |
| Other PTY | The controlling master closed in caller cleanup. Its kernel HUP fired the restored handler. | 80/80 |

Both sources yielded `siginfoSignal=1`, `siginfoError=0` and
`siginfoSpecific=NoSignalSpecificInfo` with GHC 9.10.3 and `unix-2.8.7.0`.
Four additional `strace -f` runs verified the native `SI_KERNEL` and
`SI_USER` codes, the callback record and normal process exit.

Each row covers both choices of controlling terminal and both starting HUP
masks, repeated 20 times. After delivery the parent observed the default HUP
disposition, the original mask and no pending HUP. In 80 separate controls
a second unblocked HUP terminated the child by signal with just one payload
on record. The stock executable also exited normally with 129 in all 80
back-to-back disconnects under its ordinary signal policy.
[Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/0dd068915dc6d319e62dbfd3889754a925ba9733/brick/test/PasteProbe.hs) · [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/0dd068915dc6d319e62dbfd3889754a925ba9733/test/terminal-loss.rb)

`bash ci/verify.sh` regenerated the layout, SCXML, binding manifest and user
guide byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
All three endings on Daemon, Local and Direct passed at 40×12, 80×16 and 132×20
in color and with `NO_COLOR=1` (54 comparisons against the generated reference
using `node mockup/brick-replay.mjs`).

## SIGHUP handler and effective action mask

At this check Stack and npm pinned `tui-mockup-kit` at `9bc544965deffc816a11a2b93d86343e67011984`.
On Linux 6.12.122, the PTY supervisor drove `ollama-brick-demo --replay` to paused Local replay (`Choose an ending`) on separate 132×20 PTYs.
A temporary threaded build wrapped the demo's `Main.main` in the kit's
`observeMaskedCaller` fixture. It installed a Haskell `Catch` callback with
`Just {SIGUSR1, SIGTERM}` as the requested action mask.

The effective native `sa_mask` was empty immediately after installation.
The pinned `unix-2.8.7.0` implementation ignores the mask argument. The
read-only `sigaction` probe compared every member of that effective mask
before takeover, on entry to caller cleanup and after callback delivery.
Four additional syscall traces confirmed the empty mask in both close orders
with either terminal controlling. The supervisor independently checked the
caller thread's blocked-signal mask, including an unrelated blocked SIGUSR2.
[Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/9bc544965deffc816a11a2b93d86343e67011984/brick/test/PasteProbe.hs) · [Native mask probe](https://github.com/black-belt-badger/tui-mockup-kit/blob/9bc544965deffc816a11a2b93d86343e67011984/brick/test/hup-action-mask.c) · [Versioned unix source](https://hackage-content.haskell.org/package/unix-2.8.7.0/src/System/Posix/Signals.hsc)

| First master closed | Delivery to the restored caller | Normal exit 129 |
|---|---|---:|
| Controlling PTY | Brick consumed the kernel HUP. A fresh supervisor-sent HUP invoked the original callback. | 80/80 |
| Other PTY | Closing the controlling master during caller cleanup delivered the kernel HUP to the callback. With HUP blocked, delivery waited for the caller to unblock it. | 80/80 |

Each row covers both controlling endpoints and both initial HUP masks,
repeated 20 times. The stock executable also exited normally with 129 in
all 80 back-to-back disconnects under its ordinary signal policy.

`bash ci/verify.sh` regenerated the layout, SCXML, binding manifest and user
guide byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
All three endings on Daemon, Local and Direct passed at 40×12, 80×16 and 132×20
in color and with `NO_COLOR=1` (54 comparisons against the generated reference
using `node mockup/brick-replay.mjs`).

## Native SIGHUP handler and non-empty action mask

For this check Stack and npm pinned `tui-mockup-kit` to `c91d267f4b375767ca8ffe4c0eccc48d6f8758ac`. On Linux 6.12.122
the supervisor drove paused Local replay in `--replay` (confirmed by `Choose an ending`) at 132×20 before closing either PTY.

| Process under test | What was varied | Normal exit 129 |
|---|---|---:|
| Installed Brick executable | Stdin or stdout closed first, either endpoint controlling | 80/80 |
| Demo’s `Main.main` called by a native-handler fixture | Same four cases, with SIGHUP initially blocked or unblocked | 160/160 |

Each combination ran 20 times. The stock executable received back-to-back
master closes. For the restoration check a temporary threaded executable ran
the same demo entry point inside the kit’s `observeNativeCaller`. The caller
installed a C function with `sigaction` before entering Brick. The supervisor
closed the second master during caller cleanup and required normal process
exit within eight seconds. [Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/c91d267f4b375767ca8ffe4c0eccc48d6f8758ac/brick/test/PasteProbe.hs) · [PTY supervisor](https://github.com/black-belt-badger/tui-mockup-kit/blob/c91d267f4b375767ca8ffe4c0eccc48d6f8758ac/test/terminal-loss.rb)

The fixture checked the original function pointer, `SA_RESTART`, and exactly
`{SIGUSR1, SIGTERM}` in `sa_mask` before takeover, on return to caller cleanup,
and after delivery. The native handler ran once and observed both signals
blocked while executing. With the controlling PTY closed first, Brick consumed
the kernel HUP and the fixture received a fresh supervisor-sent HUP. With the
peer closed first, the controlling close delivered the kernel HUP to the
restored handler. The caller thread also recovered its original blocked-signal
mask, including SIGUSR2. [Native mask and callback checks](https://github.com/black-belt-badger/tui-mockup-kit/blob/c91d267f4b375767ca8ffe4c0eccc48d6f8758ac/brick/test/hup-action-mask.c)

`bash ci/verify.sh` regenerated the four artifacts byte-for-byte, passed the
Haskell tests and built the source distribution. `npm --prefix mockup test`
and `bash mockup/terminal-test.sh --generated` passed. All three endings on Daemon, Local and Direct passed at 40×12, 80×16 and 132×20 (54 comparisons)
using `node mockup/brick-replay.mjs` in color and with `NO_COLOR=1`.

## Native SA_SIGINFO on PTY disconnect

For this check Stack and npm pinned `tui-mockup-kit` to `00f2caa1c380d17da678934009a447ee168f8329`. The Linux
PTY supervisor drove paused Local replay (`--replay`, then Tab and Enter) at 132×20.
A temporary threaded executable ran the demo’s `Main.main` inside the kit’s
`observeNativeInfoCaller` so the C handler was installed in the same process
before Brick took over. [Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/00f2caa1c380d17da678934009a447ee168f8329/brick/test/PasteProbe.hs)

| First master closed | What the restored handler read from `siginfo_t` | Normal exit 129 |
|---|---|---:|
| Controlling PTY | Brick consumed the physical hangup. The supervisor’s fresh SIGHUP produced `SI_USER`. | 80/80 |
| Other PTY | The controlling close during caller cleanup produced `SI_KERNEL`. After the first callback, a supervisor-sent SIGHUP produced `SI_USER` in the same handler. | 80/80 |

Each row covers both controlling endpoints and SIGHUP initially blocked or
unblocked, with 20 repetitions per combination. The fixture checked the original
`sa_sigaction` pointer, `SA_SIGINFO | SA_RESTART`, and exactly `{SIGUSR1, SIGTERM}`
in `sa_mask` before takeover, on return to caller cleanup, and after delivery.
On every call the handler observed both signals blocked. Every `SI_USER` delivery
identified the supervisor by PID and real UID. The supervisor also verified the
caller thread’s restored signal mask, including an unrelated blocked SIGUSR2.
[Native callback](https://github.com/black-belt-badger/tui-mockup-kit/blob/00f2caa1c380d17da678934009a447ee168f8329/brick/test/hup-action-mask.c) · [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/00f2caa1c380d17da678934009a447ee168f8329/test/terminal-loss.rb)

The stock executable exited normally with 129 in all 80 back-to-back disconnects,
covering stdin-first and stdout-first closure with either terminal controlling.
The supervisor checked the child’s wait status and enforced an eight-second exit timeout.

`bash ci/verify.sh` regenerated the layout, SCXML, binding manifest and user
guide byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
All three endings on Daemon, Local and Direct passed at 40×12, 80×16 and
132×20, in color and with `NO_COLOR=1` (54 Brick-to-reference comparisons
with `node mockup/brick-replay.mjs`).

## One-shot native SIGHUP on PTY disconnect

For this check Stack and npm pinned `tui-mockup-kit` to `d833140002bd1d6b8a1c7da39e7edf438b28a168`. On Linux 6.12.122
the supervisor drove paused Local replay (`--replay`, then Tab and Enter) at 132×20 with separate input and
output PTYs. A temporary threaded executable ran the demo’s `Main.main`
inside the kit’s `observeNativeInfoOnceCaller` so Brick inherited the native
handler in the same process. [Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/d833140002bd1d6b8a1c7da39e7edf438b28a168/brick/test/PasteProbe.hs)

| First master closed | Single delivery to the restored caller | Normal exit 129 |
|---|---|---:|
| Controlling PTY | Brick consumed the physical hangup. The supervisor’s fresh SIGHUP produced `SI_USER`, with its PID and real UID. | 80/80 |
| Other PTY | Closing the controlling terminal in caller cleanup produced `SI_KERNEL`. An initially blocked SIGHUP stayed pending until the caller unblocked it. | 80/80 |

Each row covers stdin or stdout as controlling terminal and SIGHUP initially
blocked or unblocked, with 20 repetitions per combination. Before takeover and
at caller cleanup, the fixture checked the original `sa_sigaction` pointer,
`SA_SIGINFO | SA_RESETHAND`, and the exact `sa_mask` of `{SIGUSR1, SIGTERM}`.
Both signals remained blocked inside the callback. A read-only `sigaction`
query saw `SIG_DFL` on callback entry and another confirmed it after delivery.
[Native callback](https://github.com/black-belt-badger/tui-mockup-kit/blob/d833140002bd1d6b8a1c7da39e7edf438b28a168/brick/test/hup-action-mask.c)

The stock executable exited normally with 129 in all 80 back-to-back disconnects
across both close orders and controlling endpoints. In 80 separate controls
the supervisor sent a second unblocked SIGHUP after the reset. All 80 children
terminated by SIGHUP with exactly one callback recorded. The supervisor checked
the actual child wait status in both sets of runs. [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/d833140002bd1d6b8a1c7da39e7edf438b28a168/test/terminal-loss.rb)

`bash ci/verify.sh` regenerated the layout, SCXML, binding manifest and user
guide byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
All three endings on Daemon, Local and Direct passed at 40×12, 80×16 and
132×20 in color and with `NO_COLOR=1` (54 comparisons with `node mockup/brick-replay.mjs`).

On the first pass, one controlling-stdin-first run stopped at the checkpoint
after the second master closed and before callback delivery. The supervisor
read a caller thread mask of 2050 (SIGUSR2 and SIGINT) in `/proc`. Its
baseline was 2048 (SIGUSR2 alone). The complete matrix above passed on an
unchanged rerun. Another 100 normal trials and 100 second-HUP controls repeated
that close order with HUP initially unblocked and sampled the mask 100 times
per trial at the held checkpoint. Those runs did not reproduce the mismatch.

## SIGINT at the second-master-closed checkpoint

With this demo at `7cbd28b` and the kit pinned to `d833140`, the unmodified
supervisor failed on trial 176. The supervisor had driven paused Local replay
at 132×20, closed controlling stdin first, then closed stdout in caller cleanup.
SIGHUP was initially unblocked and SIGUSR2 blocked. The failure occurred
before the supervisor sent its first user SIGHUP in the second-signal control.

A second run recorded `sigprocmask` arguments, timestamps and return addresses
on the process leader. The failure returned on trial 436. Both call sites
resolved to GHC 9.10.3’s `GarbageCollect`. Disassembly showed calls to
`blockUserSignals` and `unblockUserSignals`. Times below are relative to the
first mask change on Linux 6.12.122.

| Time | Observation |
|---|---|
| 0 µs | GC added SIGINT to the thread’s existing SIGUSR2 mask (`0x800` → `0x802`). |
| 3–60 µs | The supervisor read `/proc/<pid>/status` and saw `0x802`. The child was waiting at the checkpoint. |
| 474 µs | GC restored `0x800`. Ten further samples at the held checkpoint saw `0x800`. |

The fix belongs to the kit’s test probe and supervisor. The caller now
snapshots its full thread mask before announcing the checkpoint. The supervisor
compares that snapshot to the pre-takeover value and independently checks
disposition, pending HUP, callback output and child wait status.
[Kit fix and regression](https://github.com/black-belt-badger/tui-mockup-kit/blob/876786822792e3c78f12333573c7dbf2f30b1445/README.md#observing-the-caller-threads-signal-mask)

Using the corrected test harness with this demo’s pinned runner, all 240
normal exits and 80 second-HUP controls passed. All 1,200 additional repeats
of the original second-HUP case passed too. One concurrent diagnostic read
still saw `0x802` while the caller snapshot was `0x800`. A negative control
that blocked SIGINT before taking the snapshot failed with the expected
`2050` versus `2048` mismatch.

## Caller mask at PTY disconnect

For this check Stack and npm pinned `tui-mockup-kit` to `876786822792e3c78f12333573c7dbf2f30b1445`. The supervisor drove
paused Local replay (`--replay`, then Tab and Enter) at 132×20 on separate input and output PTYs.
For the caller tests, a temporary threaded executable ran the demo’s `Main.main`
inside the pinned kit’s native one-shot SIGHUP fixture. At each checkpoint the
caller reported its full thread mask before waiting for acknowledgement.
[Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/876786822792e3c78f12333573c7dbf2f30b1445/brick/test/PasteProbe.hs) · [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/876786822792e3c78f12333573c7dbf2f30b1445/test/terminal-loss.rb)

| Check | Result on Linux 6.12.122 |
|---|---|
| Installed executable, stdin-first and stdout-first, either endpoint controlling | 80/80 normal exits with status 129 |
| Caller-installed one-shot handler, both orders and controlling endpoints, HUP initially blocked or unblocked | 160/160 normal exits with status 129 |
| Second unblocked SIGHUP after the one-shot reset | 80/80 children terminated by SIGHUP with exactly one callback recorded |

Each combination ran 20 times. When the controlling master closed first, the
restored callback reported `SI_USER` for the supervisor’s fresh HUP. When it
closed second, the callback reported `SI_KERNEL` for the physical hangup.
Both SIGUSR1 and SIGTERM were blocked in the callback, and its disposition
had already reset to `SIG_DFL`. [Native callback checks](https://github.com/black-belt-badger/tui-mockup-kit/blob/876786822792e3c78f12333573c7dbf2f30b1445/brick/test/hup-action-mask.c)

With controlling stdin closed first, the supervisor also recorded the
caller snapshot and sampled `/proc/<pid>/status` at the second-master-closed
checkpoint. All 1,200 repeats of the original second-HUP case reported the
pre-takeover mask of `0x800` (SIGUSR2 only). The live samples were `0x800` in 1,200 trials.
In 20 additional controls the kit fixture deliberately blocked SIGINT after
the snapshot and held it through acknowledgement. All 20 reported `0x800`
at the checkpoint, showed `0x802` in the live read, and exited normally with 129.

`bash ci/verify.sh` regenerated the TUI Studio layout, SCXML, binding manifest
and user guide byte-for-byte, passed the Haskell tests and built the source
distribution. `npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
All three endings on Daemon, Local and Direct passed at 40×12, 80×16 and
132×20 in color and with `NO_COLOR=1` (54 comparisons with `node mockup/brick-replay.mjs`).

## PTY disconnect with SIGINT already blocked

For this check Stack and npm pinned `tui-mockup-kit` to `5124f1599d682b499b60bd89be515a7800a1e6c0`. On Linux
6.12.122 with GHC 9.10.3, the PTY supervisor entered the paused Local replay (`--replay`, then Tab and Enter)
at 132×20. GNU `env` blocked SIGINT and SIGUSR2 before exec. We ran each
combination of close order (stdin first or stdout first), controlling endpoint
(stdin or stdout), and initial SIGHUP mask (blocked or unblocked) 20 times.

The installed executable exited normally with status 129 in all 160 trials.
For the checkpoint checks, a temporary executable wrapped the same demo
`Main.main` with the kit’s native one-shot SIGHUP caller. After the first PTY
closed, the supervisor waited for caller cleanup before closing the second.
All 160 caller trials also exited normally with 129. The supervisor compared
the complete mask reported by the caller thread at all 800 checkpoints.
[Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/5124f1599d682b499b60bd89be515a7800a1e6c0/brick/test/PasteProbe.hs) · [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/5124f1599d682b499b60bd89be515a7800a1e6c0/test/terminal-loss.rb)

| Checkpoint | SIGHUP initially unblocked | SIGHUP initially blocked |
|---|---:|---:|
| Before takeover | `0x802` | `0x803` |
| Caller cleanup after first close | `0x802` | `0x803` |
| Second master closed | `0x802` | `0x803` |
| Caller enables SIGHUP delivery | `0x802` | `0x802` |
| Callback completed | `0x802` | `0x803` |

The caller temporarily unblocked SIGHUP during delivery and restored its
original mask afterward. SIGINT and SIGUSR2 stayed blocked at every checkpoint.

`bash ci/verify.sh` regenerated the four artifacts byte-for-byte, passed the
Haskell tests and built the source distribution. `npm --prefix mockup test`
and `bash mockup/terminal-test.sh --generated` passed. `node mockup/brick-replay.mjs`
compared Brick with the generated player. Complete, Stopped and Incomplete passed on Daemon, Local and Direct at
40×12, 80×16 and 132×20 in color and with `NO_COLOR=1` (54 Brick-to-player comparisons).

## PTY disconnect with SIGINT already blocked and pending

For this check Stack and npm pinned `tui-mockup-kit` to `bb53283f4f7866db499c0d52a70e805552b1f91b`.
On Linux 6.12.122 with GHC 9.10.3, the launcher blocked SIGINT and SIGUSR2,
sent one SIGINT to its own PID, and exec'd the demo. The supervisor entered
the paused Local replay (`--replay`, then Tab and Enter) at 132×20. With the installed executable live,
the SIGINT bit was set in both `SigBlk` and `ShdPnd` before the first close.

The supervisor closed stdin first or stdout first, with either PTY controlling
and SIGHUP initially blocked or unblocked. Each of the eight combinations ran
20 times. The parent recorded 160 normal exits with status 129 for the installed
executable. A second set of 160 trials wrapped the demo’s `Main.main` in the
kit’s native one-shot SIGHUP fixture, closed the second PTY during caller
cleanup, and also exited normally with 129 in every case.
[PTY supervisor](https://github.com/black-belt-badger/tui-mockup-kit/blob/bb53283f4f7866db499c0d52a70e805552b1f91b/test/terminal-loss.rb) · [Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/bb53283f4f7866db499c0d52a70e805552b1f91b/brick/test/PasteProbe.hs)

The caller sampled its complete signal mask and pending SIGINT before
waiting at each checkpoint for the supervisor’s acknowledgement. All 800 samples matched.

| Checkpoint | SIGHUP initially unblocked | SIGHUP initially blocked | SIGINT |
|---|---:|---:|---|
| Before takeover | `0x802` | `0x803` | Pending |
| Caller cleanup after first close | `0x802` | `0x803` | Pending |
| Second master closed | `0x802` | `0x803` | Pending |
| Caller enables SIGHUP delivery | `0x802` | `0x802` | Pending |
| Callback completed | `0x802` | `0x803` | Pending |

The caller temporarily cleared only the SIGHUP mask bit to allow delivery.
SIGINT remained blocked and pending even after the callback completed.

`bash ci/verify.sh` regenerated the layout, SCXML, bindings and guide
byte-for-byte, ran the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
The Brick comparisons used the generated player in color and with `NO_COLOR=1`.
Complete, Stopped and Incomplete passed on Daemon, Local and Direct at 40×12,
80×16 and 132×20 (54 comparisons with `node mockup/brick-replay.mjs`).

## PTY disconnect with SIGINT pending on the caller thread

Stack and npm pin `tui-mockup-kit` to `81463a64288412545d6070285c04537e13c10de5`. On Linux
6.12.122 with GHC 9.10.3, the supervisor entered the paused Local replay (`--replay`, then Tab and Enter)
at 132×20. A single-threaded launcher inherited blocked SIGINT and SIGUSR2,
called `raise(SIGINT)` and exec'd the installed executable. On the live screen
SIGINT was blocked and pending on the leader thread alone. Closing stdin
first or stdout first produced 160 normal exits with status 129 across both
choices of controlling PTY and both initial SIGHUP masks (20 trials each).

For the checkpoint checks, the kit probe raised SIGINT once on a bound OS
thread before calling the demo’s `Main.main` inside the native one-shot SIGHUP
fixture. The supervisor closed the second master during caller cleanup. These
160 runs also exited normally with 129. All five checkpoints in each run
reported the same caller TID. In all 800 samples, the caller reported SIGINT
pending, its private `SigPnd` bit was set, the process-wide `ShdPnd` bit
was clear, and no other live thread inspected had SIGINT pending.
[Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/81463a64288412545d6070285c04537e13c10de5/brick/test/PasteProbe.hs) · [Queue and exit checks](https://github.com/black-belt-badger/tui-mockup-kit/blob/81463a64288412545d6070285c04537e13c10de5/test/terminal-loss.rb)

| Checkpoint | Full mask with SIGHUP initially unblocked | Full mask with SIGHUP initially blocked |
|---|---:|---:|
| Before takeover | `0x802` | `0x803` |
| Caller cleanup after first close | `0x802` | `0x803` |
| Second master closed | `0x802` | `0x803` |
| Caller enables SIGHUP delivery | `0x802` | `0x802` |
| Callback completed | `0x802` | `0x803` |

`bash ci/verify.sh` regenerated the layout, SCXML, bindings and guide
byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
Complete, Stopped and Incomplete passed on Daemon, Local and Direct at 40×12,
80×16 and 132×20 in color and with `NO_COLOR=1` (54 comparisons with
`node mockup/brick-replay.mjs`).

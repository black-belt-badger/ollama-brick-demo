# Ollama Brick demo

## Parked on 31 December 2026

[Resume the cloud replay comparison (Ollama #70)](https://github.com/black-belt-badger/ollama-brick-demo/issues/70)

We integrated the native offline replay in [PR #67](https://github.com/black-belt-badger/ollama-brick-demo/pull/67). Three routes each support Complete, Stopped and Incomplete. All nine combinations matched the generated mockup at three terminal sizes in colour and monochrome, for 54 comparisons.

The fixed recording made small differences repeatable. Comparing the wide Complete view with the original mockup recovered the line-item cost breakdown and tokens per second. Checking compact views exposed a missing no-retry cue. The walkthrough demonstrates how the interface communicates illustrative costs and uncertain outcomes. Live inference, billing and SQLite history remain design ideas.

**When we resume**, run the native replay below and `./play --generated`. Try the same cloud route twice, once to completion and once with an incomplete reply. Ask a reader to explain what happened, whether a retry occurred and what the displayed cost establishes. Use their answers to choose the next change. The nine route and ending combinations in [the replay checks](mockup/brick-replay.mjs) are the comparison baseline.

Build the demo and regenerate its four design artifacts with `make build`. The generator and terminal player use the same pinned revision of [tui-mockup-kit](https://github.com/black-belt-badger/tui-mockup-kit). Each demo owns its Haskell design and acceptance tests. Playback uses the checked-in bundle.
The [shared generator comparison](https://github.com/black-belt-badger/tui-mockup-kit/blob/ab6fd38219fd9ff272871708d57ed805bea7ee96/README.md#comparison-at-extraction) records which Studio and SCXML rules the kit owns. Route review, reply fragments and ending progress live in this demo.

Try a recorded conversation in your terminal. Choose how it ends and
compare what the client can know in each case. The mockup runs offline
with a fixed prompt. It needs no model, credentials or Ollama installation.

## Run the Brick replay

From the repository root:

```sh
stack build
stack exec ollama-brick-demo -- --replay
```

You start on **Cloud via daemon**. Press **Tab** to select **Local only** or
press it again for **Cloud direct**. Cloud routes show the destination and an
estimate before you approve playback. Local playback starts immediately.
All three routes use a fixed recording. Set `NO_COLOR=1` for monochrome.

The [Haskell design](design/Model.hs) supplies each page’s keys, action
destinations, reply fragments and sample prices. The [native session](app/Replay.hs)
uses that design to advance, count attempts and remember distinct endings.
The [Brick adapter](app/ReplayApp.hs) uses the decoded keys and draws the
conversation. The [generated mockup](docs/binding-manifest.md#pre-brick-baseline)
remains the reference for what readers see and can do.

Replay passes its route and page bindings to the kit’s ordered lookup, using typed key equality. An unbound key keeps the session open. The local reducer applies the destination, counts attempts, records distinct endings and handles quit. [Binding lookup contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/b9624a18b18f6ca3f2fe2a6e24b1cdf166b8c64b/README.md#applying-typed-bindings-in-a-native-reducer)

The adapter translates decoded Enter, Escape, Tab and literal characters into replay keys. Tab switches routes only in Draft. Navigation keys and bracketed paste leave the replay alone. [Vty decoding contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/4c6e73dfd3a37134e71ccf23f7fc35e33bbba227/README.md#from-vty-input-to-a-physical-key)

The shared Brick runner handles resize, monochrome mode, bracketed paste setup and exit. Replay sets its 40×12 minimum, ignores paste and maps physical keys to route and ending actions. The reply, cost evidence, checklist and responsive panes belong to this demo. [Adapter comparison](https://github.com/black-belt-badger/tui-mockup-kit/blob/7021dde5b549722432a84b0e24463a9b2a2a9ade/README.md#native-brick-adapters)

## Play all three endings

```sh
bash mockup/setup.sh    # once per checkout, needs Git, Node.js 22.12+, npm and network
./play                 # Haskell-generated screens and behavior
./play --check         # validate all scenes without opening a terminal
# If both checkouts are siblings, the same installation can play EDGAR
./play --manifest ../sec-edgar-brick-demo/docs/generated/bindings.json
```

Press **Enter twice** to review and start the default cloud simulation.
The reply pauses at `Hel`. There is no timer.

| At `Hel` | What you will see |
| --- | --- |
| **Enter** | The last fragment arrives. The answer is `Hello!` and the sample usage can be priced. |
| **Esc** | You stopped the reader. The partial answer is kept out of context. |
| **x** | The connection ended after HTTP 200. No final record arrived. Usage is unknown. |

After each result, **Enter** restores the draft. The counter remembers
distinct endings until you quit with **q**. At the draft **Tab** cycles
through Cloud via daemon, local-only and direct Cloud. The local recording
needs just one Enter to reach `Hel`. Esc backs out of cloud review.

![The player paused at Hel, with a choice of outcomes and a session checklist](docs/generated/pause.png)

Use `./play --mono` for plain text and `./play --help` for the
[generated guide](docs/generated/guide.md). `./play --generated` is also
accepted. Try 132 × 20 for the inspector, 80 × 16 for a single column or
40 × 12 for a compact view. Resize at any time. Ctrl+C always exits.

[How the Haskell model drives the player](docs/player.md) explains the
generated TUI Studio YAML and SCXML. The [fourth artifact](docs/binding-manifest.md)
maps keys and live data to the right scene. Both demos now use the same
JavaScript player. It runs independently of the native executable.

[What can we share with EDGAR?](docs/shared-player.md) follows one key
through both the Haskell description and the terminal driver. It records
the measured extraction and the checks a replacement must pass.

Use the [existing workflow CLI](https://github.com/black-belt-badger/ollama-demo)
for the current release. This project has no scheduled release.

## Design study

[One reply, three endings](docs/chat-design.md) follows the same short
answer through completion, a deliberate stop and a lost connection. See
how the conversation, destination, next prompt and cost change.

![Wide offline replay of a greeting with an itemized sample cost](docs/mockups/complete.png)

[What a conversation can prove](docs/evidence-and-cost.md) maps the published
Haskell packages to local and cloud routes, cost estimates, account usage,
SQLite recovery, event sourcing, CQRS and polyglot persistence.

[Inspect the original study](docs/mockups/README.md) to reproduce eight Studio
screens and eleven SCXML traces. This optional design check uses synthetic
data. It runs separately from the starter and never calls Ollama.

## Verify the native replay

The shared test harness opens an isolated tmux terminal and sends the same keys to
the native executable and its generated reference. This demo chooses the three routes and endings, compares every visible phrase and each cost line, and checks reset, paste and interrupt behavior.
[Harness contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/b40d28ed6c94613c47485731fedc9d01a746d56b/README.md#comparing-native-brick-to-a-generated-bundle)

Use Stack 3.11.1 with LTS 24.67 and GHC 9.10.3. The first build may download
the toolchain. With no arguments or with `--help`, the executable prints usage.

```sh
bash ci/verify.sh             # build, regenerate, check CLI, test native state, package
bash mockup/setup.sh          # once for the reference player
node mockup/brick-replay.mjs  # compare Brick with the generated player using tmux
npm --prefix mockup test      # reference player and snapshot tests
bash design/check.sh          # reproduce artifacts and test a key change in both implementations
```

The [pure tests](test/Routes.hs) check approval, reply, attempt count, ignored
keys, reset and distinct progress for every route and ending. The
[terminal comparison](mockup/brick-replay.mjs) sends the same keys to Brick
and the generated player, then compares the visible text at 40×12, 80×16
and 132×20. It allows each renderer to place its own borders and spacing.
The stop is an acknowledged stop in a recording. The original study’s
late-final-record race remains a separate test for any future live adapter.

The pure suite keeps its own `step` because `Nothing` is a failure while advancing and the expected outcome when quitting. Its `check` compares the typed scene, reply, attempts and distinct endings across resets. `foldM` already handles the shared work of sequencing keys. [Pure test comparison](https://github.com/black-belt-badger/tui-mockup-kit/blob/b7672056bef724439911a272bf77e6bde03a5163/README.md#pure-haskell-reducer-tests)

The [build and verification handoff](docs/player.md#build-and-verification-handoff) records which parts of this replay's build Common tooling should take over.

[Setup and terminal playback ownership](docs/binding-manifest.md#ownership-of-setup-and-terminal-playback) covers the shared launcher, local defaults and cross-demo test command.

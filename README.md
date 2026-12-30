# Ollama Brick demo

Build the demo and regenerate its four design artifacts with `make build`. The generator and terminal player use the same pinned revision of [tui-mockup-kit](https://github.com/black-belt-badger/tui-mockup-kit). Each demo owns its Haskell design and acceptance tests. Playback uses the checked-in bundle.
The [shared generator comparison](https://github.com/black-belt-badger/tui-mockup-kit/blob/ab6fd38219fd9ff272871708d57ed805bea7ee96/README.md#comparison-at-extraction) records which Studio and SCXML rules the kit owns. Route review, reply fragments and ending progress live in this demo.

Try a recorded conversation in your terminal. Choose how it ends and
compare what the client can know in each case. The mockup runs offline
with a fixed prompt. It needs no model, credentials or Ollama installation.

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
JavaScript player. It runs independently of the
Haskell starter. No Brick application has been implemented.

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

## Run the Haskell starter

Use Stack 3.11.1 with LTS 24.67 and GHC 9.10.3. The first build may download
the toolchain. The executable only prints a short introduction and usage.

```sh
stack build
stack exec ollama-brick-demo -- --help
bash ci/verify.sh
```

The check runs the installed executable from an empty directory, compares the
default and help output, checks rejection of an unknown argument and builds
a source distribution. Edit `package.yaml` and commit the regenerated Cabal
file and Stack lock alongside it.

The [build and verification handoff](docs/player.md#build-and-verification-handoff) records which parts of this replay's build Common tooling should take over.

[Setup and terminal playback ownership](docs/binding-manifest.md#ownership-of-setup-and-terminal-playback) covers the shared launcher, local defaults and cross-demo test command.

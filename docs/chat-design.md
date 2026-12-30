# One reply, three endings

**Ollama Brick design · 30 December 2026 · [Issue #3](https://github.com/black-belt-badger/ollama-brick-demo/issues/3) · [Ollama board](https://github.com/orgs/black-belt-badger/projects/12)**

**Playable follow-up.** [Run the generated terminal replay](../README.md#play-all-three-endings)
to choose these three outcomes yourself. [The player notes](player.md)
explain which parts of this wider design the recording exercises.

Give a reader one prompt, **Greet me in one word.** Let them watch the
same three letters arrive three times. One reply finishes, one stops when
they ask, and one loses its connection. Can they tell what happened, what
a follow-up will contain and whether they know the cost?

That is the free, open-source blog demonstration I would build first.
It needs no model download, GPU, account, credential or inference. These are
[reviewable layouts and a state machine](mockups/README.md). The executable
is still the offline starter. [Implementation #2](https://github.com/black-belt-badger/ollama-brick-demo/issues/2)
remains parked. The [existing workflow CLI](https://github.com/black-belt-badger/ollama-demo)
keeps its own interface.

![Wide offline replay with a finished greeting, token counts, sample cost and unchecked balance](mockups/complete.png)

The **OFFLINE REPLAY** label describes what is actually running. **CLOUD via
daemon** describes the recorded route. The model names, counts, rates and
timings are synthetic. The greeting is deliberately tiny. Its visible
characters are no way to count the system message, template or generated tokens.

## Should the replay have a Domain module?

Keep the replay declarations in [Model.hs](../design/Model.hs) for the offline demo. Several generators import the module, but they describe the same recording. Their use of each type explains where a future split would help.

| Replay type | How the current design uses it |
| --- | --- |
| `Route` (`Daemon`, `Local`, `Direct`) | The draft binding and scene list use it to skip Review for Local. The chart cycles routes and the layout describes the simulated destination. |
| `Ending` (`Complete`, `Stopped`, `Incomplete`) | Both the `End` action and the `Result` page carry it. Only Complete appends the terminal delta. Stopped and Incomplete keep the fragment and show distinct evidence for why it ended. |
| `Usage` (`input`, `cached`, `output`) | The layout uses the before/after fixtures and fictional rates to illustrate an estimate. `price` does exact integer arithmetic in half-microdollars and returns dollar text. There is no independent billing or storage consumer in the demo. |

SEC/EDGAR already has a reason to maintain a separate schema. Its `Filing` record derives `Generic` so the generator can compare record selectors with an explicitly reviewed field list. The replay has no field-coverage contract. Its tests instead exercise all nine route/ending combinations, including the sample estimates and unknown usage after a stop or a dropped connection. [Filing schema](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/02a8b7e206b6145995e5fd755b9850d048c76451/design/Domain.hs) · [Replay assertions](../mockup/test.mjs)

Revisit the split when a second consumer needs these facts on their own. For example, a SQLite history reader could need a recorded ending and usage totals without importing `Page` or `Action`. At that point a **demo-local** domain module could own the required types and numeric cost calculation. Keep fixture prompts, fragments and rates, dollar formatting, destination labels, pages, actions, keys and scene enumeration with the walkthrough. The shared kit needs only the physical bindings and generated artifact vocabulary. [Chart and guide](../design/Interaction.hs) · [Layout](../design/Studio.hs) · [Manifest](../design/Bindings.hs)

## The article and the first minute

| Step | Reader action | Observable result |
| --- | --- | --- |
| 1 | Start on the prepared draft. Press Enter. | Read the destination and what will travel. No provider traffic. Esc would return to the same draft. |
| 2 | Press Enter once more. | Replay `Hel` followed by a terminal record containing `lo!`. The transcript reads `Hello!` exactly once. Inspect the cost beside it. |
| 3 | Choose the same fixture again. Press Esc after `Hel`. | The reader requests a stop. When acknowledged, show **Stopped by you**. Keep the fragment visible and exclude the unfinished pair from the next context. |
| 4 | Choose the recorded connection loss. | HTTP 200 and the very same `Hel`, this time marked **Incomplete**. No invented token total. Enter restores the draft without sending. |
| 5 | Compare the local fixture. | A known local-only run has a speed and an elapsed time. The machine's energy cost remains unmeasured. There is no cloud inference charge. |

The recordings should pause at the first fragment in a guided demonstration
so the reader can reach Esc. A real request would run at its own speed.
The [client's offline cookbook](https://github.com/black-belt-badger/ollama-client/blob/7f1a5caaedb75cd099613c0156b6c0e3afb5a6d6/docs/user/cookbook.md#test-a-downstream-streaming-caller-offline)
already supplies these three endings. The
[CLI can pass a deliberate stop test](https://github.com/black-belt-badger/ollama-demo/blob/5704a13f988417cb74ee86ce8c8ec62aa1612820/docs/user/workflows.md)
while the user's answer is unfinished. That distinction is worth a whole post.

![Cloud preview with a local first hop, the real computing destination, context, example price and escape action](mockups/review.png)

![Interrupted reply with the HTTP status, missing final record, unknown usage and non-sending restoration](mockups/incomplete.png)

## Reduce the GUI to a conversation

Preserve the desktop app's familiar unit of work. Choose a model, write a
prompt, read the answer and return to it later. Keep one transcript, one
composer and a persistent destination line. Move history, model selection
and usage details behind short actions. Leave downloads, process management,
files, voice, tools, web search, raw reasoning and multi-pane settings out
of the first exercise. None helps distinguish those three endings.

| Reference | What works | Decision here |
| --- | --- | --- |
| [BOllama](https://github.com/andrevdm/bollama/tree/07aeb385ef700f08f5638c457e3c9955c6e01e80#usage-tips) · [chat screenshot](https://github.com/andrevdm/bollama/blob/07aeb385ef700f08f5638c457e3c9955c6e01e80/docs/4_chat_01_main.png) | An existing Haskell, Brick and SQLite chat client already demonstrates temporary and saved conversations, statistics and separate process controls. See [chat input](https://github.com/andrevdm/bollama/blob/07aeb385ef700f08f5638c457e3c9955c6e01e80/src/Widgets/TabChat.hs#L68-L101) and [storage](https://github.com/andrevdm/bollama/blob/07aeb385ef700f08f5638c457e3c9955c6e01e80/src/Storage/StoreImpl.hs#L175-L188). | Copy the separation of concerns. Keep **stop reading** distinct from **unload model**. Give a reviewer quick access to turn statistics. |
| [oterm commands](https://ggozad.github.io/oterm/commands/) and [configuration](https://ggozad.github.io/oterm/app_config/) | A palette collects less frequent actions. Chat search, new chat and Esc during inference are easy to teach. Editor shortcuts compete with global commands. | Adopt Ctrl+P, Ctrl+F, Ctrl+N and Esc in their appropriate modes. Let the editor own ordinary text. |
| [Ollama desktop](https://ollama.com/blog/new-app) and [chat implementation](https://github.com/ollama/ollama/blob/213dce9551b99ccf679f8b31fb5c095c3a46ae50/app/ui/app/src/Chat.tsx) | A conversation can grow while someone is reading an earlier message. | Follow only while the user is at the bottom. Preserve the logical reading position on rewrap. Show a new-text marker and an End action. |
| [gollama](https://github.com/sammcj/gollama) | Terminal model management is already a useful workflow in its own right. | Keep lifecycle and destructive actions outside chat. A missing model should lead to a clear explanation. Never pull one during inspection. |
| [The existing Haskell demo](https://github.com/black-belt-badger/ollama-demo/blob/5704a13f988417cb74ee86ce8c8ec62aa1612820/docs/user/chat-walkthrough.md) | Destination selection, cost opt-in and typed failures are already visible in a scriptable setting. | Preserve explicit intent. Show the user the consequence of each choice and the evidence after it. |

**Why build another one?** A smaller Haskell demonstration can make four
things inspectable in one place. Where did the prompt go? Which context went
with it? How did the stream end? Which numbers came from the response?
A general chat replacement would be a much larger bet with less to teach.

## The proposed keyboard contract

These bindings describe the later application. The checked-in mockups
exercise a subset. Common actions have one clear owner in each mode.

| Mode | Input | Consequence |
| --- | --- | --- |
| Composer | Type, including `q` and `/` | Insert text. A multiline bracketed paste is one edit. It never submits. Offer explicit multiline editing through the palette when terminal key reporting is limited. |
| Composer with a reviewed local-only route | Enter | Send one nonblank request. One action after typing. No automatic route change on failure. |
| Composer with a cloud route | Enter | Review route, model, prior turns, system content, token budget and estimated usage. A second deliberate Enter approves this request once. Ignore held-key repeats. |
| Approval or drawer | Esc | Return to the draft or prior focus. No request. If material details change, invalidate approval. |
| Receiving | Esc | Request a reader stop. Keep the UI responsive until the reader reports the actual outcome. Sending again is disabled. |
| Interrupted or stopped | Enter | Restore the original draft with an empty reply area. A new send requires another explicit action and a new attempt ID. |
| Reading | PgUp, PgDn, End | Scroll the transcript without moving the editor caret. End rejoins the stream. |
| Ordinary chat | Ctrl+P, Ctrl+F, Ctrl+N | Search actions, search saved conversations locally, start a blank chat. The palette also offers usage, model, retention, help and quit. Preserve unsent work on switch. |

Avoid relying on Ctrl+M for a separate newline or Ctrl+I for a separate
command. In common terminals these collide with Enter and Tab. Offer
discoverable alternatives to intercepted shortcuts, including paste mode
when bracketed paste is unavailable. Test in a multiplexer, over SSH and
with a screen reader. Do not execute escape sequences, terminal hyperlinks
or other control text supplied by a model. Copy only on explicit request.

**Changing model or route starts a blank conversation.** Retain the old draft
under its original conversation in memory. Carrying a selection over requires
a separate preview of exactly which turns and system instructions will be
sent. Prior approval cannot follow it. The history visible on screen can be
larger than the context selected for the next turn. Show both counts, omissions
and the reason. Never silently truncate a thread to fit a smaller model.

## Size and color are policy decisions

* At **132 × 20** there is room for the turn inspector beside a readable
  transcript. Let a user hide it. Keep a single composer.
* At **80 × 16** show the current conversation and a short outcome. Open an
  inspector or history as a temporary view. Approval gets the whole body.
* At **40 × 12** reserve rows for replay status, destination, outcome,
  uncertainty and recovery. Let long content scroll. Review must expose
  the whole outbound scope before approval. If that cannot be done, offer
  inspection and cancellation only until the terminal is enlarged.
* A short history can be a list. A long history should use local incremental
  search, bounded result pages and stable conversation IDs. Reflow changes
  presentation only. Selection, context, approval and the active attempt
  survive a resize. Never ask a model to decide the layout.
* Blue identifies the editing area and user, green supports completed or local
  labels, and amber calls attention to a remote boundary or interruption.
  Literal words carry each meaning. The [plain cell check](mockups/check.mjs)
  removes styling. The lowest occupied-cell contrast measured in the Studio
  grid was **5.998:1**, using the [WCAG relative luminance calculation](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)
  as a design check. Terminals may remap colors. Real keyboards, palettes
  and assistive technology still need human trials.

## Before scheduling a build

Use the [verification pilot](https://github.com/black-belt-badger/black-belt-badger/issues/66)
as the source for sequencing. It starts with SEC, excludes standalone Brick
and leaves Ollama adoption subject to review. Respect that boundary. Review
Liquid Haskell coverage, requirements ownership, negative witnesses and
the application [storage and cost decisions](evidence-and-cost.md) before
scheduling this demonstration. A prototype is cheap enough to discard.

1. **Now** review the eight snapshots and replay the recorded checks. Ask
   readers unfamiliar with the code to predict an ending before showing it.
2. **When scheduled** build the smallest offline Brick walkthrough using
   fixtures and a disposable SQLite workspace for a save, reopen and recovery
   exercise. Keep temporary mode the default. No provider access.
3. **Only after a separate decision** try an explicitly local server. Then
   review direct Cloud and daemon-backed Cloud separately. Never require
   either path to read the article or reproduce the demonstration.

For a first observation round, record actions, wrong sends, time to identify
the destination and unprompted explanations. Have readers (a) cancel the
preview, (b) tell stop from EOF with the same output, (c) explain the two
dollar figures and (d) predict what survives reopen. Repeat in monochrome at
the three sizes. A single mistaken external send, a false claim of zero
cost or a partial reply silently reused as context blocks that design.
No usability study has been run yet.

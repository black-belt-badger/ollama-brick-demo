# What the Ollama replay needs from a shared mockup library

**Follow-up.** The [binding manifest experiment](binding-manifest.md)
implements this proposal in both demos. The measurements below describe
the earlier extraction. The original sketch is retained for comparison.

**30 December 2026 · [Ollama #5](https://github.com/black-belt-badger/ollama-brick-demo/issues/5) · [Cross-demo results and runnable experiment](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/35afd3850c8622cc16a24c4c78931dd46cc77857/docs/shared-mockups/README.md)**

The [playable recording](player.md) is a useful second consumer. EDGAR
edits text and restores a selected filing. This replay never edits the
prompt. A common player handled both in temporary copies, including
bracketed paste and terminal restoration. Keep `./play` working as it does
today while the design is reviewed.

## What moved in the experiment

| Part of this demo | Before | Remaining locally | What the shared code did |
| --- | ---: | ---: | --- |
| Haskell model and generation | 390 lines | 368 lines | Typed binding shape, validation helpers, simple Studio and SCXML builders, output writing |
| JavaScript playback | 128 lines | 35 lines | Terminal lifecycle, queued dispatch, session and board loading, monochrome output |

The remaining 403 local lines depend on 78 Haskell lines and 105 JavaScript
lines shared across both demos. The local reduction is **115 lines**.
Counting the shared code once across both projects gives a **56-line net
reduction**. The Haskell module alone increased the combined Haskell count
by 29 lines. Keeping cost calculations, domain types and the actual meaning
of an ending in this repository makes the split easier to review.

The [Haskell trial](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/35afd3850c8622cc16a24c4c78931dd46cc77857/docs/shared-mockups/lab/Kit.hs)
and [consumer changes](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/35afd3850c8622cc16a24c4c78931dd46cc77857/docs/shared-mockups/lab/ollama.patch)
reproduced the [board](generated/chat.tui.yaml), [chart](generated/chat.scxml)
and [help](generated/guide.md) byte for byte. Generated YAML is excluded
from the counts. No production library was installed.

## Work one key all the way through

At the default draft, pressing Enter twice reaches `DaemonPause` with `Hel`.
Pressing `x` must produce exactly one observation of an incomplete stream.

| Owner | Decision at that step |
| --- | --- |
| [Model](../design/Model.hs) | The reading phase allows `End Incomplete`. The draft and review phases do not. |
| [Interaction compiler](../design/Interaction.hs) | Encode the event as `letter_x`. Choose `DaemonIncomplete`. Record that ending and leave the reply untouched. |
| Common terminal loop | Decode the physical key, reject bracketed paste under the replay policy, serialize delivery and await settlement. |
| [Manifest-driven player](https://github.com/black-belt-badger/tui-mockup-kit/blob/1c19135e98397b96183c9980aaa2c3d830add3e8/player/preview.mjs) | Read the new leaf and snapshot. Select `DaemonIncompleteWide`, `DaemonIncomplete` or `DaemonIncompleteCompact`. Fill the slots and checklist. |
| [Studio layout](../design/Studio.hs) | Show HTTP 200, missing terminal evidence, unknown usage and the reset key. Preserve the fragment. |

Sending EDGAR's `char` event with payload `x` leaves the chat paused.
Sending `escape` instead of `esc` does the same. A terminal library can
normalize the hardware key once. Each model still supplies the mapping
from that key to the active chart's vocabulary.

## Original sketch for the fourth Haskell output

This was the proposed shape before implementation. The actual
[JSON](generated/bindings.json) takes viewport sizes from Studio and
lists the slots separately for each view.

```yaml
version: 1
scene: DaemonPause
views:
  - {minimum: [132, 20], name: DaemonPauseWide}
  - {minimum: [80, 16],  name: DaemonPause}
  - {minimum: [40, 12],  name: DaemonPauseCompact}
keys: {Enter: enter, Esc: esc, x: letter_x, q: letter_q}
paste: ignore
slots:
  - {source: reply, type: text, target: bindText}
  - {source: progress, type: text, target: bindRight}
```

Generate these mappings from the same bindings and layout declarations
as the chart and key hints. The example omits the wide checklist flags.
The chart alone determines transitions. The mapping should never contain
a second copy of the transition rules. It should reject an unknown view,
missing slot, duplicate physical key or unsupported version before raw
terminal mode. The full manifest would cover every scene, with consistent
two-dimensional size selection.

## What would block adoption

* All three routes must still reach all three endings. Both Cloud paths
  require review. Local play goes straight to the first fragment. No
  route may invoke a provider, credential source or billing service.
* Completion appends the terminal delta once. A stop and an absent final
  record both preserve `Hel` and remain distinguishable without color.
  Neither can acquire an invented zero cost or a successful answer.
* Resizing during a pause cannot consume a key or create another attempt.
  A repeated ending leaves the distinct counter unchanged. Reset keeps
  the route. A fresh process clears the entire session.
* A key change in Haskell must update the chart, screen hints and guide
  together. A wrong-mode binding must still fail to typecheck. Keep the
  [tests](../mockup/test.mjs) and [tmux exercise](../mockup/terminal-test.sh)
  outside the generator so they can detect an incorrect result.

A future native Haskell renderer should pass these same observations and
the EDGAR editing and history traces before the reference player is retired.
The first shared component can be much smaller than a general UI framework.

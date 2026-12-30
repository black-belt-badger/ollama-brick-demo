# What a conversation can prove

**Engineering proposal · 30 December 2026 · [Walkthrough](chat-design.md) · [Review fixtures](mockups/README.md)**

The transcript, the context sent to a model and the usage charged to an
account are three different records. They can diverge after a single
interrupted turn. Keep them separate from the first type definition onward.

## Evidence from the published Haskell packages

The review used the following Hackage source distributions. Links below
pin the relevant GitHub declarations and guides. The current Client guide
also updates post-publication installation advice. The routing and stopping
rules agree with the archive. No model or account endpoint was exercised.

| Release | SHA-256 of source archive | Boundary to reuse |
| --- | --- | --- |
| [ollama-api 0.1.3.0](https://hackage-content.haskell.org/package/ollama-api-0.1.3.0/ollama-api-0.1.3.0.tar.gz) | `82e4d4c321d8182dc9939a942cbc789d85537b2bc19a8bd97284ede10ac62ac4` | Typed operations, record decoding and optional metrics |
| [ollama-client 0.1.0.0](https://hackage-content.haskell.org/package/ollama-client-0.1.0.0/ollama-client-0.1.0.0.tar.gz) | `edac0535f44b612b598120916f911c9de9d4bbbf6c1ad810a0856437e94272dd` | Scoped execution, typed failures, callback control and offline examples |
| [ollama-demo 0.1.1.1](https://hackage-content.haskell.org/package/ollama-demo-0.1.1.1/ollama-demo-0.1.1.1.tar.gz) | `89287b7f3e6af76106584b055a47313f3cdae80373f9402ee80b08b2d8d5d5a6` | A reference for explicit opt-ins, CLI checks and failure interpretation |

* [`prepareChatStream`](https://github.com/black-belt-badger/ollama-api/blob/fcf60e337bccb36418a6552f11d8897785a4053f/src/Ollama/Native/Operations.hs#L300-L360)
  accepts a destination and produces progress parts and a
  [`ChatFinal` with an optional-metrics record](https://github.com/black-belt-badger/ollama-api/blob/fcf60e337bccb36418a6552f11d8897785a4053f/src/Ollama/Native/Contracts.hs#L412-L448).
  Its final message is the terminal **delta**. Append it once. Configured-server
  `prepareNativeChatStream` can expose extra origin information. A portable
  reply cannot certify local execution. Evidence arriving after dispatch
  cannot replace informed consent before dispatch.
* The [client guide](https://github.com/black-belt-badger/ollama-client/blob/7f1a5caaedb75cd099613c0156b6c0e3afb5a6d6/docs/user/public-client-guide.md#choose-origins-and-credentials)
  separates origin, identity and permission to use a signed-in server account.
  A configured server can forward inference even with `DenyServerAccount`.
  One invocation makes at most one HTTP request. Resending a paid request
  is an explicit application decision.
* The [client cookbook](https://github.com/black-belt-badger/ollama-client/blob/7f1a5caaedb75cd099613c0156b6c0e3afb5a6d6/docs/user/cookbook.md#stream-an-answer)
  distinguishes completion, callback `Stop` and unexpected EOF. The
  [CLI walkthrough](https://github.com/black-belt-badger/ollama-demo/blob/5704a13f988417cb74ee86ce8c8ec62aa1612820/docs/user/chat-walkthrough.md#follow-the-single-chat-call)
  also checks for truncation and empty text. Preserve these distinctions
  in an application instead of treating every HTTP success as a usable turn.
* [`prepareUsage`](https://github.com/black-belt-badger/ollama-api/blob/fcf60e337bccb36418a6552f11d8897785a4053f/src/Ollama/Native/Operations.hs#L821-L831),
  [`prepareBalance`](https://github.com/black-belt-badger/ollama-api/blob/fcf60e337bccb36418a6552f11d8897785a4053f/src/Ollama/Native/Operations.hs#L926-L934)
  and [the account records](https://github.com/black-belt-badger/ollama-api/blob/fcf60e337bccb36418a6552f11d8897785a4053f/src/Ollama/Account.hs#L51-L134)
  cover account reads. They provide no settlement link from a bucket to
  one local attempt. The caller still owns consent, retention, metering
  policy, rate versions, context selection and SQLite recovery.

## Where a prompt goes

The [Ollama Cloud guide](https://docs.ollama.com/cloud) supports two ways to
reach Cloud. The [authentication guide](https://docs.ollama.com/api/authentication)
explains the difference. Keep the route at the top even during a stream.

| Label | First hop and execution | Required decision before a later live run |
| --- | --- | --- |
| **OFFLINE REPLAY** | Synthetic events only | The fixture cannot acquire a client, read credentials, refresh accounts or use the network. A route shown under this label is simulated. |
| **LOCAL ONLY** | Trusted numeric loopback, e.g. `http://127.0.0.1:11434`, with local execution enforced | Require an operator-controlled local model and daemon with Cloud disabled. Block direct cloud, remote-backed models and external tools in the app. A label, a model suffix or a loopback socket alone is insufficient. |
| **CLOUD via daemon** | A signed-in daemon accepts the request and forwards inference, for example a `:cloud` model | Show the daemon and remote execution. Require explicit consent for the exact outgoing context and possible cost. Never treat server account permission as a general inference safeguard. |
| **CLOUD direct** | `https://ollama.com/api/chat` with a direct cloud bearer | Separate, origin-bound credential source. Confirm the account, model, context and cost. No bearer in the command line, history, diagnostics or SQLite. |
| **UNKNOWN** | Custom, unverified or conflicting destination evidence | Disable send. Show which fact is missing. Require a deliberate configuration change. Never fall back to another route. |

The [daemon FAQ](https://docs.ollama.com/faq) documents `OLLAMA_NO_CLOUD=1`
and the restart requirement. An app still controls its own other HTTP paths.
Treat [provider privacy statements](https://docs.ollama.com/cloud/faq) as
specific to the service. They say nothing about terminal scrollback, local
backups, crash output or the user's permission to transmit workplace data.

Freeze a send plan containing the conversation revision, route, origin,
account reference, model identity, system text, exact included message IDs
and contents, options, output limit and rate version. Reveal the actual
outbound text on demand. A change to any material field invalidates the plan.
Authorize one attempt. Revalidate atomically when consuming approval.
Changing provider or model starts blank. Never copy a local thread to Cloud
as a side effect of model selection.

## Four numbers with four meanings

1. **Before sending** estimate usage from the entire assembled input,
   including templates and selected history, and a requested output allowance.
   Display the counting method and the conservative no-cache assumption.
   A token estimate and an output setting alone cannot guarantee a bill.
2. **After completion** display the observed final counters, their source
   and a new estimate using the frozen rates. Keep the original estimate.
3. **Account usage** is the provider's report for an account, range and
   scope. Timestamp it. Other clients and delayed measurements can contribute.
4. **Remaining credits** come from a separate balance observation. Included
   plan credit, purchased credit, cash expenditure and locally estimated
   usage are different quantities. Never subtract two balances and attribute
   the difference to the last answer.

### A worked example anyone can reproduce

[Ollama's pricing table](https://ollama.com/pricing) quotes input, cached
input and output per million tokens. Plans, models and time-dependent prices
can change. For a live design capture currency, provider, model, price class,
effective interval, source URL, observation time and applicable discounts.
Expire unknown or stale prices. Never silently reprice an old turn.

The screenshots use **fictional** rates of $2.00, $0.50 and $6.00 per
million respectively. [Final usage fields](https://docs.ollama.com/api/usage)
distinguish total prompt tokens from the subset read from cache. Let `I`
be total input, `C` cached input and `O` output.

```text
estimate USD = ((I - C) × input_rate + C × cached_rate + O × output_rate) / 1,000,000

before     1,000 × 2.00  +    0 × 0.50  +  50 × 6.00   →  $0.002300
after        600 × 2.00  +  400 × 0.50  +  10 × 6.00   →  $0.001460
offline    no request                                  →  $0 charged
speed      10 output tokens / (200,000,000 ns / 1e9)   →  50 tokens/s
```

Count cached tokens once. Compute with exact decimals or rational rates and
integer token counts. Round only for display. If a counter is missing,
negative or inconsistent (`C > I`), withhold the exact estimate. A labelled
range can still be useful when the only missing input is the cache split.
An absent duration or a zero denominator yields unavailable speed. Generation
throughput excludes loading and prompt evaluation. Measure time to first
visible text separately. Show elapsed time and token counts on local hardware.
Only compute energy or a monetary proxy if measured power, time and a
user-supplied tariff justify it.

**Spend policy for a possible live client.** A warning threshold is advisory.
If a user selects a protective budget, reject an unbounded or unpriced plan.
Reserve a conservative allowance for a single attempt in the same transaction
that records its approval. Reject simultaneous reservations beyond the local
limit. Replace a reservation with the best available turn estimate once,
retaining uncertainty. After a disconnect or crash keep an unresolved
allowance until evidence or an explicit user decision resolves it. Never
replay an uncertain send to obtain its price. A local policy cannot enforce
a provider-wide spending cap across devices. A new approval can never bypass
a configured hard local limit.

### Explicit account reads only

* [Usage](https://docs.ollama.com/api/cloud-usage) supports `24h`, `7d` and
  `30d`, with optional model grouping. Prefer self scope. Show the UTC
  interval, partial last bucket, retrieval time and missing fields. New
  usage can lag. Legacy ranges may expose only request counts. Model groups
  and their remainder subdivide the total. Do not add them to it again.
* [Balance](https://docs.ollama.com/api/balance) distinguishes the plan
  period from unexpired purchased credits. Some plans report session and
  weekly limits. Team balances may be shared. Preserve “unavailable”.
* These pages each document ten requests per minute per user, shared
  across keys and devices, and recommend at most one poll per minute.
  Prefer **Refresh account** on demand, separate from sending. Show the
  scope and destination first. Coalesce repeats, respect `Retry-After`
  and keep the last observation visibly dated on failure. No implicit
  account call on startup, chat selection, scrolling or replay.

## Which text is safe to send next?

The [native streaming format](https://docs.ollama.com/api/streaming)
and [error rules](https://docs.ollama.com/api/errors) allow an error
inside an already successful HTTP response. Distinguish protocol completion
from a satisfactory answer.

| Evidence | Display and persistence | Next-context default |
| --- | --- | --- |
| Final record, acceptable reason and nonblank answer | Append its delta once. Save the outcome and optional counters if retention allows. | Include the pair subject to context selection. |
| Terminal limit, blank answer or unsupported tool request | Mark truncated, empty or unsupported. Retain available counters. Never execute a tool. | Exclude for review. |
| Stop requested, reader still active | Show **Stopping**. A final record may still win. | Hold the next send. |
| Reader returned `Stopped` | Keep partial text labelled. Closing the reader does not establish provider cancellation or cost. | Exclude the unfinished pair. |
| EOF without final record, midstream error, timeout or lost process | Record the specific cause. Preserve only observed text. Show unknown usage when final metrics are absent. | Exclude. Offer restore, never automatic retry. |
| Rejection before dispatch vs ambiguous post-dispatch failure | Record which boundary was crossed. A 429 may include a retry delay. A busy server can return 503. | No silent replay, model substitution or local-to-cloud failover. |

## SQLite and selective event sourcing

**Temporary** is the default. Keep temporary prompts, drafts, responses,
search terms and derived titles out of SQLite, full-text indexes, ordinary
logs and diagnostics. A temporary live cloud request still consumes resources.
If a persistent budget is enabled, disclose the minimal cost-only record
before sending or block the incompatible mode. Saving a conversation is
explicit and previews the retained material. Never persist credentials or
raw reasoning. This is a local retention policy, with no promise of secure
erasure from terminal history, WAL files, snapshots or backups.

For **saved** work, use one local SQLite database. Give each fact a clear
owner. The following is a proposed logical model, separate from the mockups.

| Record | Authority and invariant |
| --- | --- |
| `conversation`, `message_body` | Mutable retained content, ordered by conversation and message ID. A versioned reference can become unavailable after deletion. Do not duplicate text in the event stream. |
| `attempt_event` | Append-only lifecycle facts with event ID, attempt ID, sequence, schema version, observation time and correlation to a command. Unique attempt and sequence. One terminal outcome. |
| `attempt_view`, `conversation_index` | Rebuildable state, eligible turns, previews and latest outcomes. Use stable IDs across reflow and reordering. |
| `rate_card`, `usage_observation`, `account_snapshot` | Versioned rate evidence and observations with source and units. Separate turn counters from time-bucket reports and balances. |
| `reservation`, `spend_view` | One outstanding allowance per attempt. Derive totals from accepted lifecycle and usage facts. Corrections supersede earlier values explicitly. |

Use [event sourcing](https://martinfowler.com/eaaDev/EventSourcing.html)
only for facts worth reconstructing. Project one lifecycle for each saved
attempt. A user command may be rejected before any external work.

```text
ApproveTurn → TurnApproved + AllowanceReserved
             → DispatchStarted → AnswerCompleted + UsageObserved
                               → ReaderStopped
                               → StreamInterrupted
                               → OutcomeUnknown after restart
RestoreDraft → local editor change only
RefreshAccount → AccountObserved or RefreshFailed
```

A saved attempt may omit an allowance on a local route and omit usage when
no counters arrive. A terminal transition is accepted only for its active
attempt and expected revision. Serialize writer transactions. Commit intent
before I/O, release the lock, then perform at most one dispatch. Batch text
checkpoints separately if preserving partial answers is important. Never
commit one event per token or hold a transaction over the network. Commit
outcome, retained text, revised allowance and projections together. An
ambiguous crash after dispatch cannot be made exactly-once by SQLite.

On restart mark nonterminal dispatched attempts uncertain. A tail after the
last checkpoint may be lost. Rebuild views without HTTP, credentials or new
charge events. Purge content, search entries, summaries and derived exports
under the selected retention policy. Replay must respect tombstones and
cannot restore deleted text. Retained metadata can itself be sensitive.
Bound it by an explicit policy and disclose when a purge also forfeits part
of the historical reconstruction. An empty index never means “fetch again”.

Use [short transactions](https://www.sqlite.org/lang_transaction.html),
enable [foreign keys](https://www.sqlite.org/foreignkeys.html) on each
connection and treat lock contention, disk full and migration failure as
visible states. Start with one writer. Consider [WAL](https://www.sqlite.org/wal.html)
only for local concurrent reads. Account for checkpoints, side files,
backup consistency and the [durability setting](https://www.sqlite.org/pragma.html#pragma_synchronous).
A failed save is not permission to resend a completed turn.

### CQRS and PP at the right level

[Command and query separation](https://martinfowler.com/bliki/CommandQuerySeparation.html)
is about intent. [CQRS can use one store](https://learn.microsoft.com/en-us/azure/architecture/patterns/cqrs).
Use separate write rules and read projections even in one process.

| Interaction | App-level interpretation |
| --- | --- |
| Read a saved thread, search local history, calculate a proposed estimate | Query. SQLite I/O does not make it a command. |
| Move the caret, scroll, resize, open a drawer | Transient UI change, normally neither a durable command nor a business event. |
| Save, forget, approve, stop, refresh an account snapshot | Command. It may persist a decision, cause external work or both. |
| Fetch the provider's current balance inside a refresh | An external read by the adapter. The enclosing refresh command records a new local observation. |
| Turn completed, reader stopped, snapshot observed | Past facts. An input event from the keyboard is a different kind of event. |

[Polyglot persistence](https://martinfowler.com/bliki/PolyglotPersistence.html)
asks which representation serves a workload. Local and Cloud are execution
routes. SQLite with [FTS5](https://www.sqlite.org/fts5.html) is still one
engine. Add a second store only after measuring a representative workload
such as year-long model comparisons and showing unacceptable latency or
contention. A disposable columnar projection could then hold anonymized
usage measures, keyed by an event watermark with deletion propagation,
rebuild and reconciliation tests. Avoid a second source of truth.

## From design to Haskell and Brick

Learn from the [EDGAR typed-view experiment](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/335218ff7f868039ded59c743d2ca1f2ffe70a7f/docs/haskell-ui-model.md).
Use ordinary ADTs for route, retention, evidence and terminal outcome.
A small indexed description can tie allowed actions to modes, distinguish
a query's result type from a command's result, and require a reviewed plan
before a cloud dispatch. Generic record traversal can suggest labels. It
cannot determine consent, cost, context eligibility or deletion policy.

After implementation, Haskell should own the reducer, view description,
command vocabulary and help. Derive Studio snapshots, the supported SCXML
subset, key reference and manual examples from that code. Keep the
independently authored failure traces as witnesses. Do not generate both a
claim and its only oracle from the same reducer. During refinement the
[handwritten views and chart](mockups/README.md) remain disposable.

Map the composer to [Brick Edit](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/Widgets/Edit.hs),
the transcript to a viewport and history to a list. A future adapter may
feed a bounded [BChan](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/BChan.hs)
with attempt-tagged batches. Coalesce redraws without dropping text or
terminal outcomes. Keep cancellation responsive during backpressure.
No SQL, filesystem access or network request belongs inside drawing.

### Requirements to take into refinement

These are proposed IDs for review. Project requirements history and user
conversation events have separate owners, retention and audiences.

| Candidate | Independent witness or failure control |
| --- | --- |
| O-01 · While offline the walkthrough shall perform no service or credential access. | Run with a failing transport and credential source. Any invocation fails the test. |
| O-02 · When the plan changes the app shall invalidate approval. | Swap a local model for a cloud-backed one, then inject stale confirmation. Expect zero sends. |
| O-03 · When EOF precedes the final record the app shall exclude the unfinished pair. | Same `Hel` under stop, EOF and finish. Assert final delta once and a different next context for completion. |
| O-04 · Where usage is absent the app shall distinguish it from zero. | Remove cached count, reverse the cache inequality and replay a legacy account bucket. Refuse an exact price. |
| O-05 · On restart the app shall never redispatch a prior attempt automatically. | Crash before send, after dispatch and during final commit. Rebuild twice and compare counts, reservations and transcript. |
| O-06 · While temporary mode is active content shall stay out of durable storage. | Look for a unique synthetic draft in the DB, search index, logs and backup. Purge a saved chat and repeat after replay. |

A future Liquid Haskell pass could target nonnegative counts, the cache
inequality and a positive throughput denominator. A separate Quint model
could explore stale approvals, a stop racing the last record, duplicate
delivery and recovery. Reconcile each requirement against the real code,
source evidence and a failing control. This design review ran screen,
trace and arithmetic checks only. No formal verification, live billing
test or persistence implementation is claimed.

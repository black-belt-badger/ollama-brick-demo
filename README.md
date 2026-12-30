# Ollama Brick demo

This standalone project is reserved for a future tutorial on how to step through a recorded Ollama workflow, including an interrupted stream.
The starter prints a short introduction and usage. It has no interactive screen,
service connection, credentials or sibling checkout requirements.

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

[Inspect the mockups](docs/mockups/README.md) to reproduce eight Studio
screens and eleven SCXML traces. This optional design check uses synthetic
data. It runs separately from the starter and never calls Ollama.

## Run locally

Use Stack 3.11.1 with LTS 24.67 and GHC 9.10.3. The first build may download
the toolchain. The executable runs offline.

```sh
stack build
stack exec ollama-brick-demo -- --help
bash ci/verify.sh
```

The check runs the installed executable from an empty directory, compares the
default and help output, checks rejection of an unknown argument and builds
a source distribution. Edit `package.yaml` and commit the regenerated Cabal
file and Stack lock alongside it.

#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
stack build
exe="$(stack path --local-install-root)/bin/ollama-brick-demo"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
(
  cd "$tmp"
  "$exe" >intro
  "$exe" --help >help
  cmp intro help
  grep -Fx 'Ollama Brick demo' intro
  grep -Fx 'Usage: ollama-brick-demo [--help]' help
  if "$exe" --invalid >out 2>err; then
    echo 'Unexpected success for an unknown argument' >&2
    exit 1
  fi
  test ! -s out
  grep -Fx 'Usage: ollama-brick-demo [--help]' err
)
stack sdist

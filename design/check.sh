#!/usr/bin/env bash
# Requires the same pinned tools as ./play. No worktree edits.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
generate() {
  stack exec runghc -- -Wall -Werror -i"$1" "$1/Generate.hs" "$tmp"
}
stack build
generate design
for file in chat.tui.yaml chat.scxml guide.md bindings.json; do
  diff -u "docs/generated/$file" "$tmp/$file"
done
echo 'PASS all generated artifacts match'

# Follow the edited key from the manifest through the chart and the layouts.
cp design/*.hs "$tmp/"
sed -i "s/Letter 'x'/Letter 'z'/" "$tmp/Model.hs"
generate "$tmp"
(cd mockup && node --input-type=module - "$tmp" <<'JS'
import test from 'node:test';
import { assertKeyRebinding } from '@black-belt-badger/tui-mockup-kit/testing';

test('rebinding drop updates all Pause hints and the guide and reaches Incomplete', async t => {
  await assertKeyRebinding(t, process.argv[2], {
    selectScreen: name => name.includes('Pause'),
    screenCount: 9,
    hint: { before: 'x drop', after: 'z drop' },
    guide: { before: '`x` drop', after: '`z` drop' },
    steps: [['enter', 'DaemonReview'], ['enter', 'DaemonPause'],
            ['x', 'DaemonPause'], ['z', 'DaemonIncomplete']],
  });
});
JS
)
cat > "$tmp/Rebind.hs" <<'HS'
import Control.Monad (foldM)
import Model
import Replay
import System.Exit (die)

pageAfter keys = do
  s <- foldM (flip press) initial keys
  case scene s of Scene r p -> pure (sceneName r p)

main = if map pageAfter [[Enter, Enter, Letter 'x'], [Enter, Enter, Letter 'z']] ==
          [Just "DaemonPause", Just "DaemonIncomplete"]
       then pure () else die "Brick handler ignored the rebound drop key"
HS
stack exec runghc -- -i"$tmp" -iapp "$tmp/Rebind.hs"
echo 'PASS one key change updates the generated player and the native Brick handler'

sed "s/Letter 'x'/Letter 'q'/" design/Model.hs > "$tmp/Model.hs"
if generate "$tmp" 2>"$tmp/error"; then echo 'Accepted duplicate binding' >&2; exit 1; fi
grep -q 'duplicate key' "$tmp/error" || { cat "$tmp/error" >&2; exit 1; }
echo 'PASS duplicate key rejected'

sed 's/Bind Esc Back/Bind Esc Reset/' design/Model.hs > "$tmp/Model.hs"
if generate "$tmp" 2>"$tmp/error"; then echo 'Accepted Reset during Review' >&2; exit 1; fi
grep -q Reviewing "$tmp/error" && grep -q Finished "$tmp/error" || { cat "$tmp/error" >&2; exit 1; }
echo 'PASS GHC rejected an action from the wrong mode'

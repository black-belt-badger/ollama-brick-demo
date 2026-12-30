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
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { compileDocument } from './.studio/dist/index.js';
import { loadPlayer } from '@black-belt-badger/tui-mockup-kit';
const read = file => readFileSync(process.argv[2] + '/' + file, 'utf8');
const frames = compileDocument(read('chat.tui.yaml')).screens.filter(s => s.name.includes('Pause'));
assert.equal(frames.length, 9);
for (const frame of frames) {
  const grid = frame.cells.map(row => row.map(c => c.char).join('')).join('\n');
  assert.ok(grid.includes('z drop') && !grid.includes('x drop'));
}
assert.ok(read('guide.md').includes('`z` drop'));
const player = await loadPlayer(process.argv[2] + '/bindings.json');
const s = await player.start();
try {
  for (const [key, state] of [['enter', 'DaemonReview'], ['enter', 'DaemonPause'],
                              ['x', 'DaemonPause'], ['z', 'DaemonIncomplete']]) {
    await player.press(s, key);
    assert.equal(s.activeStateIds().at(-1), state);
  }
} finally { s.dispose(); }
JS
)
echo 'PASS one key change updates help, layouts, bindings and behavior'

sed "s/Letter 'x'/Letter 'q'/" design/Model.hs > "$tmp/Model.hs"
if generate "$tmp" 2>"$tmp/error"; then echo 'Accepted duplicate binding' >&2; exit 1; fi
grep -q 'duplicate key' "$tmp/error" || { cat "$tmp/error" >&2; exit 1; }
echo 'PASS duplicate key rejected'

sed 's/Bind Esc Back/Bind Esc Reset/' design/Model.hs > "$tmp/Model.hs"
if generate "$tmp" 2>"$tmp/error"; then echo 'Accepted Reset during Review' >&2; exit 1; fi
grep -q Reviewing "$tmp/error" && grep -q Finished "$tmp/error" || { cat "$tmp/error" >&2; exit 1; }
echo 'PASS GHC rejected an action from the wrong mode'

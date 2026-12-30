// Design check only. Run from a disposable tools directory as described in README.md.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { compileDocument } from './studio/dist/index.js';
import { createSession } from '@tinyactors/scxmljs';

const read = file => readFileSync(new URL(file, import.meta.url), 'utf8');
const chart = read('chat.scxml');
const { screens } = compileDocument(read('chat.tui.yaml'));
const views = new Map(screens.map(s => [s.name, s]));
// Only the Studio palette can be measured here. Terminals may remap it.
const luminance = hex => {
  assert.match(hex, /^#[0-9a-f]{6}$/i);
  const [r, g, b] = hex.match(/[0-9a-f]{2}/gi)
    .map(x => parseInt(x, 16) / 255)
    .map(x => x <= 0.04045 ? x / 12.92 : ((x + 0.055) / 1.055) ** 2.4);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
};
let lowest = Infinity;
const plain = s => s.cells.map(row => row.map(c => c.char).join('')).join('\n');
const check = (name, ...labels) => {
  const view = views.get(name);
  assert.ok(view, name);
  for (const label of labels) assert.ok(plain(view).includes(label), name + ' missing ' + label);
};
assert.equal(views.size, 8);
for (const [name, s] of views) {
  const [cols, rows] = name === 'compact' ? [40,12] : name === 'complete' ? [132,20] : [80,16];
  assert.deepEqual(s.viewport, { cols, rows });
  for (const cell of s.cells.flat()) {
    if (!cell.char.trim()) continue;
    const fg = luminance(cell.fg) + 0.05, bg = luminance(cell.bg) + 0.05;
    const contrast = Math.max(fg, bg) / Math.min(fg, bg);
    assert.ok(contrast >= 4.5, name + ' ' + JSON.stringify(cell));
    lowest = Math.min(lowest, contrast);
  }
  check(name, 'OFFLINE REPLAY', 'Temporary', name === 'local' ? 'LOCAL ONLY' : 'CLOUD via daemon',
    'Greet me in one word.');
}
check('draft', 'Enter review', 'No request yet');
check('review', '127.0.0.1:11434', 'Ollama Cloud', '0 prior turns', 'Esc back');
check('streaming', 'Hel', 'Esc stop reading', 'Final usage pending');
check('stopped', 'Hel', 'Stopped by you', 'Final usage unknown', 'Enter restore draft');
check('incomplete', 'Hel', 'HTTP 200', 'Incomplete', 'Final usage unknown', 'Enter restore draft');
check('compact', 'Hel', 'Incomplete', 'Usage unknown', 'Enter restore draft');
check('local', 'Hello!', 'Energy cost unmeasured.');
for (const name of ['streaming', 'stopped', 'incomplete', 'compact']) {
  assert.doesNotMatch(plain(views.get(name)), /Hello!|\$0/);
}

// Synthetic rate card, in half-microdollars per token. No binary floats.
const estimate = (input, cached, output) => {
  if (![input, cached, output].every(x => typeof x === 'bigint' && x >= 0n) || cached > input) return null;
  return (input - cached) * 4n + cached + output * 12n;
};
const exactUSD = halves => {
  assert.equal(halves % 2n, 0n); // The two golden examples are whole microdollars.
  const micros = halves / 2n;
  return '$' + micros / 1000000n + '.' + String(micros % 1000000n).padStart(6, '0');
};
assert.equal(estimate(1000n, null, 10n), null);
assert.equal(estimate(1000n, 1001n, 10n), null);
assert.equal(estimate(1000n, 400n, -1n), null);
assert.equal(estimate(0n, 0n, 0n), 0n);
const before = exactUSD(estimate(1000n, 0n, 50n));
const after = exactUSD(estimate(1000n, 400n, 10n));
assert.equal(before, '$0.002300');
assert.equal(after, '$0.001460');
check('review', before);
check('complete', after, 'Hello!', '50 tokens per second', 'unchecked', '$0.000000');
assert.equal(10n * 1000000000n / 200000000n, 50n);

const traces = [
  ['play', 'draft', '', 0],
  ['review back play', 'draft', '', 0],
  ['review changed play', 'draft', '', 0],
  ['review play play', 'streaming', 'Hel', 1],
  ['review play last last', 'complete', 'Hello!', 1],
  ['review play escape', 'stopping', 'Hel', 1],
  ['review play escape readerStopped last', 'stopped', 'Hel', 1],
  ['review play escape last readerStopped', 'complete', 'Hello!', 1],
  ['review play eof last', 'incomplete', 'Hel', 1],
  ['review play eof restore play', 'draft', '', 1],
  ['review play escape readerStopped restore review play last', 'complete', 'Hello!', 2],
];
for (const [events, expected, reply, attempts] of traces) {
  const session = await createSession(chart);
  try {
    session.start();
    for (const event of events.split(' ')) {
      session.send(event);
      await session.settled();
    }
    assert.equal(session.activeStateIds().at(-1), expected, events);
    assert.deepEqual(session.snapshot(), { reply, attempts }, events);
    if (reply && views.has(expected)) check(expected, reply);
  } finally {
    session.dispose();
  }
}
console.log('PASS', views.size, 'screens,', traces.length, 'SCXML traces, sample costs', before, after);
console.log('Lowest occupied-cell contrast', lowest.toFixed(3) + ':1');
if (process.argv[2]) {
  const screen = views.get(process.argv[2]);
  assert.ok(screen, 'Choose one of ' + [...views.keys()].join(', '));
  console.log(process.argv.includes('--mono') ? plain(screen) : screen.ansi);
}

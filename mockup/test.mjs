import test from 'node:test';
import assert from 'node:assert/strict';
import { fileURLToPath } from 'node:url';
import { readFileSync } from 'node:fs';
import { compileDocument } from './.studio/dist/index.js';
import { loadPlayer, displayLines } from '@black-belt-badger/tui-mockup-kit';

const { start, press, project } = await loadPlayer(fileURLToPath(new URL('../docs/generated/bindings.json', import.meta.url)));

const board = readFileSync(new URL('../docs/generated/chat.tui.yaml', import.meta.url), 'utf8');
const screens = new Map(compileDocument(board).screens.map(s => [s.name, s]));
const sizes = [[40, 12], [80, 16], [132, 20]];
const routes = [
  ['Daemon', 'CLOUD via daemon', 0],
  ['Local', 'LOCAL ONLY', 1],
  ['Direct', 'CLOUD direct', 2],
];
const endings = [
  ['enter', 'Complete', 'Hello!', 'Final record received exactly once.'],
  ['escape', 'Stopped', 'Hel', 'Stopped by you'],
  ['x', 'Incomplete', 'Hel', 'HTTP 200, then EOF.'],
];

function inspect(s, name, ...labels) {
  assert.equal(s.activeStateIds().at(-1), name);
  for (const [width, height] of sizes) {
    const screen = project(s, width, height);
    assert.deepEqual(screen.viewport, { cols: width, rows: height });
    const text = displayLines(screen, true).join('\n');
    assert.doesNotMatch(text, /\x1b/);
    for (const label of ['OFFLINE REPLAY', 'Greet me in one word.', 'q quit', ...labels]) {
      assert.ok(text.includes(label), name + ' missing ' + label + '\n' + text);
    }
    const reference = screens.get(screen.name);
    assert.equal(screen.ansi, reference.ansi, screen.name);
  }
}

for (const [route, destination, tabs] of routes) {
  for (const [key, ending, reply, evidence] of endings) {
    test(route + ' / ' + ending, async t => {
      const s = await start();
      t.after(() => s.dispose());
      for (let i = 0; i < tabs; i++) await press(s, 'tab');
      inspect(s, route + 'Draft', destination, 'Tab route', 'Tried 0/3');
      await press(s, 'enter');
      if (route !== 'Local') {
        inspect(s, route + 'Review', destination, '$0.002300', 'Esc back');
        assert.equal(s.snapshot().attempts, 0);
        await press(s, 'enter');
      }
      inspect(s, route + 'Pause', destination, 'Hel', 'Choose an ending', 'Enter finish', 'Esc stop', 'x drop');
      await press(s, key);
      const data = s.snapshot();
      assert.equal(data.reply, reply);
      assert.equal(data.attempts, 1);
      assert.equal(data['tried' + ending], 1);
      const cost = ending !== 'Complete' ? 'Usage unknown' :
        route === 'Local' ? 'energy cost unmeasured' : '$0.001460';
      inspect(s, route + ending, destination, evidence, cost, reply, 'Tried 1/3', 'Enter reset');
      for (const size of sizes) {
        const grid = displayLines(project(s, ...size), true).join('\n');
        if (ending !== 'Complete') assert.doesNotMatch(grid, /Hello!|\$0\.001460/);
        if (route === 'Local') assert.doesNotMatch(grid, /Sample estimate/);
      }
      for (const ignored of ['x', 'escape', 'tab']) await press(s, ignored);
      assert.deepEqual(s.snapshot(), data);
      await press(s, 'enter');
      assert.equal(s.snapshot().reply, '');
      assert.equal(s.snapshot().attempts, 1);
      assert.equal(s.activeStateIds().at(-1), route + 'Draft');
      await press(s, 'q');
      assert.equal(s.status, 'done');
    });
  }
}

test('back, ignored input and resizing preserve the session', async t => {
  const s = await start();
  t.after(() => s.dispose());
  await press(s, 'enter');
  const before = s.snapshot();
  for (const key of ['x', 'tab', 'z']) await press(s, key);
  for (const [width, height, expected] of [[39, 20, null], [135, 11, null],
      [79, 16, 'Compact'], [80, 15, 'Compact'], [131, 20, ''], [132, 19, ''], [170, 45, 'Wide']]) {
    assert.equal(project(s, width, height)?.name ?? null, expected === null ? null : 'DaemonReview' + expected);
  }
  assert.deepEqual(s.snapshot(), before);
  await press(s, 'escape');
  inspect(s, 'DaemonDraft', 'Tried 0/3', 'No request yet.');
  assert.equal(s.snapshot().attempts, 0);
});

test('one session can try all endings, repeat one and keep distinct progress', async t => {
  const s = await start();
  t.after(() => s.dispose());
  let attempts = 0;
  for (const [key, n] of [['x', 1], ['x', 1], ['escape', 2], ['enter', 3]]) {
    for (const event of ['enter', 'enter', key]) await press(s, event);
    assert.equal(s.snapshot().attempts, ++attempts);
    for (const size of sizes) {
      const text = displayLines(project(s, ...size), true).join('\n');
      assert.ok(text.includes('Tried ' + n + '/3'));
      if (size[0] === 132) assert.equal(text.match(/\+ (Final record|Reader stop|Connection lost)/g)?.length, n);
    }
    await press(s, 'enter');
  }
  assert.equal(s.snapshot().progress, 'Tried 3/3');
  const fresh = await start();
  t.after(() => fresh.dispose());
  assert.equal(fresh.snapshot().progress, 'Tried 0/3');
  assert.equal(fresh.snapshot().attempts, 0);
});

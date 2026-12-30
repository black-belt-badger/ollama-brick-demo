import test from 'node:test';
import assert from 'node:assert/strict';
import { displayLines } from '@black-belt-badger/tui-mockup-kit';
import { loadTestBundle } from '@black-belt-badger/tui-mockup-kit/testing';

const { manifest, start, press, project, assertFrame, assertStudioSnapshot } =
  await loadTestBundle(new URL('../docs/generated/bindings.json', import.meta.url));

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

async function inspect(s, name, ...labels) {
  assert.equal(manifest.scenes.find(scene => scene.state === name).paste, 'ignore');
  const before = structuredClone(s.snapshot());
  for (const key of ['q', 'x']) await press(s, key, { paste: true });
  assert.deepEqual(s.snapshot(), before);
  assert.equal(s.activeStateIds().at(-1), name);
  for (const [width, height] of sizes) {
    const { screen, lines } = assertFrame(s, width, height);
    const text = lines.join('\n');
    for (const label of ['OFFLINE REPLAY', 'Greet me in one word.', 'q quit', ...labels]) {
      assert.ok(text.includes(label), name + ' missing ' + label + '\n' + text);
    }
    assertStudioSnapshot(screen);
  }
}

for (const [route, destination, tabs] of routes) {
  for (const [key, ending, reply, evidence] of endings) {
    test(route + ' / ' + ending, async t => {
      const s = await start(t);
      for (let i = 0; i < tabs; i++) await press(s, 'tab');
      await inspect(s, route + 'Draft', destination, 'Tab route', 'Tried 0/3');
      await press(s, 'enter');
      if (route !== 'Local') {
        await inspect(s, route + 'Review', destination, '$0.002300', 'Esc back');
        assert.equal(s.snapshot().attempts, 0);
        await press(s, 'enter');
      }
      await inspect(s, route + 'Pause', destination, 'Hel', 'Choose an ending', 'Enter finish', 'Esc stop', 'x drop');
      await press(s, key);
      const data = s.snapshot();
      assert.equal(data.reply, reply);
      assert.equal(data.attempts, 1);
      assert.equal(data['tried' + ending], 1);
      const cost = ending !== 'Complete' ? 'Usage unknown' :
        route === 'Local' ? 'energy cost unmeasured' : '$0.001460';
      await inspect(s, route + ending, destination, evidence, cost, reply, 'Tried 1/3', 'Enter reset');
      for (const size of sizes) {
        const grid = displayLines(project(s, ...size), true).join('\n');
        const wideComplete = size[0] === 132 && ending === 'Complete';
        assert.equal(grid.includes('50 tokens per second'), wideComplete);
        if (wideComplete && route !== 'Local') {
          assert.match(grid, /600 uncached input +\$0\.001200/);
          assert.match(grid, /400 cached input +\$0\.000200/);
          assert.match(grid, /10 output +\$0\.000060/);
        } else {
          assert.doesNotMatch(grid, /\$0\.(001200|000200|000060)/);
        }
        if (ending !== 'Complete') assert.doesNotMatch(grid, /Hello!|\$0\.001460/);
        if (route === 'Local') assert.doesNotMatch(grid, /Sample estimate/);
        if (size[0] === 40 && ending === 'Incomplete') assert.match(grid, /No retry\./);
        if (wideComplete) {
          assert.match(grid, /1000 input, 400 cached, 10 output/);
          assert.equal(/Account balance +unchecked/.test(grid), route !== 'Local');
          assert.match(grid, /Replay charge +\$0/);
          for (const label of ['+ Final record', '- Reader stop', '- Connection lost']) {
            assert.ok(grid.includes(label), label);
          }
        }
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
  const s = await start(t);
  await press(s, 'enter');
  const before = s.snapshot();
  for (const key of ['x', 'tab', 'z']) await press(s, key);
  for (const [width, height, expected] of [[39, 20, null], [135, 11, null],
      [79, 16, 'Compact'], [80, 15, 'Compact'], [131, 20, ''], [132, 19, ''], [170, 45, 'Wide']]) {
    assert.equal(project(s, width, height)?.name ?? null, expected === null ? null : 'DaemonReview' + expected);
  }
  assert.deepEqual(s.snapshot(), before);
  await press(s, 'escape');
  await inspect(s, 'DaemonDraft', 'Tried 0/3', 'No request yet.');
  assert.equal(s.snapshot().attempts, 0);
});

test('one session can try all endings, repeat one and keep distinct progress', async t => {
  const s = await start(t);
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
  const fresh = await start(t);
  assert.equal(fresh.snapshot().progress, 'Tried 0/3');
  assert.equal(fresh.snapshot().attempts, 0);
});

test('q quits on every playable route and page without recording an ending', async t => {
  for (const [route, , tabs] of routes) {
    const draft = Array(tabs).fill('tab');
    const opened = [...draft, 'enter'];
    const pause = route === 'Local' ? opened : [...opened, 'enter'];
    const paths = [['Draft', draft], ['Pause', pause]];
    if (route !== 'Local') paths.push(['Review', opened]);
    for (const [key, ending] of endings) paths.push([ending, [...pause, key]]);
    for (const [page, keys] of paths) {
      const session = await start(t);
      for (const key of keys) await press(session, key);
      assert.equal(session.activeStateIds().at(-1), route + page);
      const before = structuredClone(session.snapshot());
      await press(session, 'q');
      assert.equal(session.status, 'done', route + page);
      assert.deepEqual(session.snapshot(), before);
    }
  }
});

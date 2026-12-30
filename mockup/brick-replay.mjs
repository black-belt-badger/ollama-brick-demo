// Feed physical keys to Brick and project the same session through the generated bundle.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { createBrickRunner } from '@black-belt-badger/tui-mockup-kit/testing/brick';

const root = fileURLToPath(new URL('../', import.meta.url));
execFileSync('stack', ['exec', '--', 'bash', 'mockup/terminal-test.sh', '--suspend-runner', 'ollama-brick-demo', '--replay'],
  { cwd: root, stdio: 'inherit' });

const runBrick = await createBrickRunner({
  root, executable: 'ollama-brick-demo', args: ['--replay'],
});

// Ignore box drawing and alignment. Preserve every visible phrase and its multiplicity.
function phrases(lines) {
  return lines.flatMap(line => line.split(/[\u2500-\u257f]+| {2,}/).map(s => s.trim()).filter(Boolean)).sort();
}

function lineItems(lines) {
  return lines.flatMap(line => Array.from(
    line.matchAll(/(\d+ (?:uncached input|cached input|output)) +([$]\d+\.\d+)/g),
    ([, item, amount]) => [item, amount]
  ));
}

for (const [width, height] of [[40, 12], [80, 16], [132, 20]]) {
  await runBrick(width, height, async ({ session, referenceLines, waitFor, waitForExit, press, sendKey, paste, resize, checkResizeRecovery }) => {
    async function compare() {
      const reference = referenceLines();
      await waitFor(frame => {
        const actual = frame.split('\n');
        assert.deepEqual(phrases(actual), phrases(reference));
        assert.deepEqual(lineItems(actual), lineItems(reference));
      }, session.activeStateIds().at(-1) + ' (' + width + '×' + height + ' scenario)');
    }
    async function key(k) {
      await press(k);
      if (session.status === 'done') await waitForExit(0, 'quit');
      else await compare();
    }

    assert.equal(session.activeStateIds().at(-1), 'DaemonDraft');
    assert.equal(session.snapshot().reply, '');
    assert.equal(session.snapshot().attempts, 0);
    assert.equal(session.snapshot().progress, 'Tried 0/3');
    await compare();
    for (const route of ['Daemon', 'Local', 'Direct']) {
      if (route !== 'Daemon') await key('tab');
      for (const [k, ending] of [['enter', 'Complete'], ['escape', 'Stopped'], ['x', 'Incomplete']]) {
        await key('enter');
        if (route !== 'Local') {
          assert.equal(session.activeStateIds().at(-1), route + 'Review');
          await key('escape');  // cancel review before approving
          await key('enter');
          await key('enter');
        }
        assert.equal(session.activeStateIds().at(-1), route + 'Pause');
        if (width === 132) paste('xq\t\r\x03');
        if (width === 132 && route === 'Daemon' && ending === 'Stopped') {
          // Pause on attempt two, after the first Complete ending.
          const paused = structuredClone(session.snapshot());
          assert.equal(paused.attempts, 2);
          assert.equal(paused.reply, 'Hel');
          assert.equal(paused.progress, 'Tried 1/3');
          await checkResizeRecovery({ keys: ['x', 'enter'], pasted: 'qx', checkRestored: compare });
          resize(width, height);
          await compare();
          assert.deepEqual(session.snapshot(), paused);
        }
        await key(k);
        assert.equal(session.activeStateIds().at(-1), route + ending);
        await key('x');        // a result cannot consume another fragment
        await key('enter');    // reset keeps route and progress
        console.log('PASS', width + '×' + height, route, ending);
      }
    }
    await key('tab');
    assert.equal(session.activeStateIds().at(-1), 'DaemonDraft');
    if (width === 132) {
      paste('qx');
      await key('enter');
      await key('enter');
      // The decoder recognizes these keys. Pause binds none of them.
      for (const ignored of ['up', 'backspace', 'tab']) await key(ignored);
      resize(30, 8);
      await waitFor(f => assert.match(f, /Ctrl\+C exits/), 'interrupt hint');
      sendKey('ctrl+c');
      await waitForExit(130, 'interrupt');
      console.log('PASS paste, resize, preserved Pause and interrupt');
    } else {
      await key('enter');
      await key('enter');
      assert.equal(session.activeStateIds().at(-1), 'DaemonPause');
      if (width === 40) await key('q');
      else {
        sendKey('ctrl+c');
        await waitForExit(130, 'Ctrl+C in Pause');
      }
    }
  });
}

// Feed physical keys to Brick and project the same session through the generated bundle.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { setTimeout as delay } from 'node:timers/promises';
import { displayLines, loadPlayer } from '@black-belt-badger/tui-mockup-kit';

const root = fileURLToPath(new URL('../', import.meta.url));
const player = await loadPlayer(join(root, 'docs/generated/bindings.json'));
const install = execFileSync('stack', ['path', '--local-install-root'], { cwd: root, encoding: 'utf8' }).trim();
const exe = join(install, 'bin/ollama-brick-demo');
const dir = mkdtempSync(join(tmpdir(), 'ollama-brick-'));
const tmux = (...args) => execFileSync('tmux', ['-S', join(dir, 'socket'), '-f', '/dev/null', ...args], { encoding: 'utf8' });
const keyName = { enter: 'Enter', escape: 'Escape', tab: 'Tab' };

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

async function waitFor(check, description) {
  let last;
  for (let i = 0; i < 80; i++) {
    const frame = tmux('capture-pane', '-p', '-t', 'replay');
    try { check(frame); return; } catch (e) { last = e; }
    await delay(25);
  }
  throw new Error(description, { cause: last });
}

async function run(width, height) {
  const session = await player.start();
  async function compare() {
    const reference = displayLines(player.project(session, width, height), true);
    await waitFor(frame => {
      const actual = frame.split('\n');
      assert.deepEqual(phrases(actual), phrases(reference));
      assert.deepEqual(lineItems(actual), lineItems(reference));
    }, session.activeStateIds().at(-1) + ' at ' + width + '×' + height);
  }
  async function key(k) {
    tmux('send-keys', '-t', 'replay', keyName[k] ?? k);
    await player.press(session, k);
    if (session.status === 'done') await waitFor(frame => assert.match(frame, /tty restored, exit 0/), 'quit');
    else await compare();
  }
  tmux('new-session', '-d', '-s', 'replay', '-x', String(width), '-y', String(height),
    'bash', '-c', 'before=$(stty -g); "$1" --replay; code=$?; test "$(stty -g)" = "$before" && echo "tty restored, exit $code"; sleep 30',
    'brick-test', exe);
  try {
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
      tmux('set-buffer', 'qx');
      tmux('paste-buffer', '-p', '-t', 'replay');
      await key('enter');
      await key('enter');
      tmux('resize-window', '-t', 'replay', '-x', '30', '-y', '8');
      await waitFor(f => assert.match(f, /Resize to 40x12/), 'resize below minimum');
      tmux('send-keys', '-t', 'replay', 'x'); // ignored below minimum
      width = 40; height = 12;
      tmux('resize-window', '-t', 'replay', '-x', '40', '-y', '12');
      await compare();
      tmux('resize-window', '-t', 'replay', '-x', '30', '-y', '8');
      await waitFor(f => assert.match(f, /Ctrl\+C exits/), 'interrupt hint');
      tmux('send-keys', '-t', 'replay', 'C-c');
      await waitFor(f => assert.match(f, /tty restored, exit 130/), 'interrupt');
      console.log('PASS paste, resize, preserved Pause and interrupt');
    } else await key('q');
  } finally {
    session.dispose();
    tmux('kill-session', '-t', 'replay');
  }
}

try {
  for (const [width, height] of [[40, 12], [80, 16], [132, 20]]) await run(width, height);
} finally {
  rmSync(dir, { recursive: true, force: true });
}

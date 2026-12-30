import { readFileSync } from 'node:fs';
import { createSession } from '@tinyactors/scxmljs';
import { compileScreen, parseSpecContent } from './.studio/dist/index.js';

const read = file => readFileSync(new URL('../docs/generated/' + file, import.meta.url), 'utf8');
const spec = parseSpecContent(read('chat.tui.yaml'));
const screens = new Map(spec.states.map(s => [s.name, s]));
const fits = ({ cols, rows }, width, height) => cols <= width && rows <= height;
const compact = spec.states.find(s => s.name.endsWith('Compact')).viewport;
export const fitsPreview = (width, height) => fits(compact, width, height);

export async function start() {
  const session = await createSession(read('chat.scxml'));
  session.start();
  return session;
}

export async function press(session, key) {
  const event = /^[a-z]$/.test(key) ? 'letter_' + key : key;
  session.send(event);
  await session.settled();
}

function bind(node, data) {
  if (node.bindText) node.text = data[node.bindText];
  if (node.bindRight) node.right = data[node.bindRight] + ' ';
  if (node.flag && data[node.flag]) node.text = node.checked;
  for (const child of node.children ?? node.content ?? []) bind(child, data);
}

// Only the statechart owns decisions and counters. Resize selects a new
// projection of the same state and never sends an event to the interpreter.
export function project(session, width, height) {
  if (!fitsPreview(width, height)) return null;
  const leaf = session.activeStateIds().at(-1);
  const view = ['Wide', '', 'Compact'].map(suffix => screens.get(leaf + suffix))
    .find(s => fits(s.viewport, width, height));
  const layout = structuredClone(view.layout);
  bind(layout, session.snapshot());
  return compileScreen({ layout, theme: spec.theme, viewport: view.viewport }, view.name);
}

export function displayLines(screen, mono) {
  return mono ? screen.cells.map(row => row.map(cell => cell.char).join(''))
              : screen.ansi.split('\n');
}

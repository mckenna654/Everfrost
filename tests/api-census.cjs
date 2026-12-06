// Checks the addon against the game functions the real WoW Forever client reported
// (tests/fixtures/forever-api.json, written by scripts/evidence.cjs --fixture from an in-game
// census). Until one has been recorded this only says so: the other tests use hand-written
// stand-ins for the game, which can't prove a function exists.
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '..');
const fixtureFile = path.join(__dirname, 'fixtures/forever-api.json');
if (!fs.existsSync(fixtureFile)) {
  console.log('API census: no recording from the real client yet (tests/fixtures/forever-api.json). See docs/RELEASING.md: skipped');
  process.exit(0);
}
const fixture = JSON.parse(fs.readFileSync(fixtureFile, 'utf8'));
const toc = fs.readFileSync(path.join(root, 'addon/Everfrost/Everfrost.toc'), 'utf8');
const tocInterface = Number(toc.match(/## Interface: (\d+)/)[1]);
// A recording from another client version says nothing certain about this one.
assert.equal(fixture.interface, tocInterface, `the census is from interface ${fixture.interface}, the TOC targets ${tocInterface}: record a new one`);

const source = fs.readdirSync(path.join(root, 'addon/Everfrost')).filter(name => name.endsWith('.lua'))
  .map(name => fs.readFileSync(path.join(root, 'addon/Everfrost', name), 'utf8').replace(/--[^\n]*/g, '')).join('\n');
const calls = new Set([...source.matchAll(/\b(C_[A-Za-z]+)\.([A-Za-z]+)\b/g)].map(m => m[1] + '.' + m[2]));
const present = [], missing = [];
for (const call of [...calls].sort()) {
  const [space, fn] = call.split('.');
  const list = fixture.namespaces[space];
  (Array.isArray(list) && list.includes(fn) ? present : missing).push(call);
}
// Missing functions aren't failures: Everfrost checks for each one and falls back. They are
// listed so a test stand-in that pretends one exists can be removed or corrected.
console.log(`API census (client ${fixture.build}, recorded ${fixture.recorded}): ${present.length} of ${calls.size} game functions present.`);
if (missing.length) console.log('Not in this client (Everfrost uses its fallback): ' + missing.join(', '));
const coreSource = fs.readFileSync(path.join(root, 'addon/Everfrost/Core.lua'), 'utf8');
const unrecorded = Object.keys(fixture.spellIDs || {}).filter(name => !coreSource.includes(`["${name}"]=`));
if (unrecorded.length) console.log('Spell IDs recorded in game but not yet in NS.baseIDs: ' + unrecorded.sort().join(', '));
console.log('API census checks passed');

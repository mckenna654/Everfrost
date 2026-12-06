// Reads what Everfrost saw in the real WoW Forever client, from the game's saved-variables file.
//
// The game writes it on logout or /reload, per account:
//   <WoW folder>/_forever_/WTF/Account/<ACCOUNT>/SavedVariables/Everfrost.lua
// (the folder name before WTF can differ by install). Copy it anywhere and run:
//   node scripts/evidence.cjs path/to/Everfrost.lua            what each version has seen
//   node scripts/evidence.cjs path/to/Everfrost.lua --fixture  also write tests/fixtures/forever-api.json
//
// The fixture holds only the client build, the game functions that exist, and spell IDs: no
// account, character or realm names. Check it before committing anyway.
const fs = require('node:fs');
const path = require('node:path');
const {lua, lauxlib, lualib, to_luastring, to_jsstring} = require('fengari');

const args = process.argv.slice(2);
const file = args.find(a => !a.startsWith('--'));
if (!file) {
  console.error('Usage: node scripts/evidence.cjs path/to/Everfrost.lua [--fixture] [--version X.Y.Z]');
  process.exit(2);
}
const wantFixture = args.includes('--fixture');
const versionIndex = args.indexOf('--version');
const onlyVersion = versionIndex >= 0 ? args[versionIndex + 1] : null;

const L = lauxlib.luaL_newstate(); lualib.luaL_openlibs(L);
function run(code) {
  if (lauxlib.luaL_dostring(L, to_luastring(code)) !== lua.LUA_OK) throw Error(to_jsstring(lua.lua_tostring(L, -1)));
}
// The list of checks and their checklist numbers comes from the addon itself.
run('NS={}');
const evidenceSource = fs.readFileSync(path.join(__dirname, '../addon/Everfrost/Evidence.lua'), 'utf8');
run('local function addon(...)\n' + evidenceSource + '\nend\naddon("Everfrost",NS)');
// Saved variables are plain Lua assignments; run them with nothing else available.
run('ENV={}; assert(load(' + JSON.stringify(fs.readFileSync(file, 'utf8')) + ',"SavedVariables","t",ENV))()');
// A small JSON encoder, so the data crosses into JavaScript intact.
run(`
local function encode(v)
 local t=type(v)
 if t=="table" then
  local n,keys=#v,{}
  for k in pairs(v) do keys[#keys+1]=k end
  if n>0 and #keys==n then
   local out={}; for i=1,n do out[i]=encode(v[i]) end
   return "["..table.concat(out,",").."]"
  end
  local out={}
  for _,k in ipairs(keys) do out[#out+1]=string.format("%q",tostring(k))..":"..encode(v[k]) end
  return "{"..table.concat(out,",").."}"
 elseif t=="string" then return string.format("%q",v):gsub("\\\\\\n","\\\\n")
 elseif t=="number" then return v==v and v~=math.huge and v~=-math.huge and tostring(v) or "null"
 elseif t=="boolean" then return tostring(v) end
 return "null"
end
local account=ENV.EverfrostAccountDB
OUT=encode({evidence=type(account)=="table" and account.evidence or {},items=NS.Evidence.items})
`);
lua.lua_getglobal(L, to_luastring('OUT'));
const data = JSON.parse(to_jsstring(lua.lua_tostring(L, -1)));
const items = data.items;
const versions = Object.entries(data.evidence || {})
  .filter(([key, entry]) => entry && typeof entry === 'object' && (!onlyVersion || key === onlyVersion))
  .sort((a, b) => (b[1].first || 0) - (a[1].first || 0));
if (!versions.length) {
  console.log(onlyVersion ? `No evidence recorded for ${onlyVersion}.` : 'No Everfrost evidence in this file yet. Play with the addon loaded, then /reload or log out.');
  process.exit(0);
}
const day = t => t ? new Date(t * 1000).toISOString().slice(0, 10) : '?';
for (const [version, entry] of versions) {
  const seen = entry.seen || {};
  console.log(`\nEverfrost ${version} — client ${entry.build || '?'} (interface ${entry.interface || '?'}), first loaded ${day(entry.first)}`);
  const byItem = new Map();
  for (const item of items) {
    const key = item.item ? `Checklist ${item.item}` : 'Other';
    if (!byItem.has(key)) byItem.set(key, []);
    byItem.get(key).push(item);
  }
  let count = 0;
  for (const [group, list] of byItem) {
    const lines = list.map(item => {
      const s = seen[item.key];
      if (s) count++;
      return s ? `  ✓ ${item.label} (${s.class || '?'} level ${s.level || '?'}, ${s.device || '?'}, ${s.n || 1}×${s.detail ? ', ' + s.detail : ''})`
        : `  · ${item.label}`;
    });
    console.log(`${group}:\n${lines.join('\n')}`);
  }
  console.log(`Seen ${count} of ${items.length}.`);
  const errors = Object.entries(entry.errors || {});
  console.log(errors.length ? 'Errors:\n' + errors.map(([where, e]) => `  ${where} ×${e.n || 1}: ${e.msg}`).join('\n') : 'No Everfrost errors recorded.');
  const ids = Object.entries((entry.census || {}).spellIDs || {});
  if (ids.length) console.log('Spell IDs to add to NS.baseIDs in Core.lua: ' + ids.sort().map(([k, v]) => `["${k}"]=${v}`).join(', '));
}

if (wantFixture) {
  const [version, entry] = versions.find(([, e]) => e.census) || [];
  if (!entry) { console.error('\nNo API census in this file yet (it is taken at login, out of combat).'); process.exit(1); }
  const census = entry.census;
  const fixture = {
    note: 'Recorded by Everfrost in the real WoW Forever client. Regenerate with scripts/evidence.cjs --fixture.',
    everfrost: version, build: census.build, interface: census.interface, recorded: day(census.t),
    assistAvailable: census.assistAvailable ?? null, assistReason: census.assistReason ?? null,
    namespaces: census.namespaces, globals: census.globals, spellIDs: census.spellIDs || {},
  };
  const out = path.join(__dirname, '../tests/fixtures/forever-api.json');
  fs.mkdirSync(path.dirname(out), {recursive: true});
  fs.writeFileSync(out, JSON.stringify(fixture, null, 1) + '\n');
  console.log(`\nWrote ${path.relative(process.cwd(), out)} from client ${census.build}.`);
}

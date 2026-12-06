// Does stat-weight precision change levelling gear advice? For every talent tree this compares
// randomly generated (but repeatable) pairs of levelling-range items twice: once with the tree's
// real weights (wowsims or the Everfrost estimate), once with a rough two-tier rule ("the stats
// at the top of your order count fully, everything else a little"). It counts how often the
// verdict a player would see changes: Need (upgrade) versus Greed, and the upgrade tier.
// Run: node scripts/weights-experiment.cjs [pairs per tree, default 300]
const fs = require('node:fs');
const path = require('node:path');
const {lua, lauxlib, lualib, to_luastring, to_jsstring} = require('fengari');
const L = lauxlib.luaL_newstate(); lualib.luaL_openlibs(L);
function run(code) {
 if (lauxlib.luaL_dostring(L, to_luastring(code)) !== lua.LUA_OK) throw Error(to_jsstring(lua.lua_tostring(L, -1)));
}
run('NS={}; function InCombatLockdown() return false end; function issecretvalue() return false end');
for (const file of ['Profiles.lua', 'Core.lua', 'GearProfiles.lua', 'Gear.lua']) {
 const source = fs.readFileSync(path.join(__dirname, '../addon/Everfrost', file), 'utf8');
 run('local function addon(...)\n' + source + '\nend\naddon("Everfrost",NS)');
}
const pairs = Number(process.argv[2]) || 300;
run(`
PAIRS=${pairs}
local G=NS.Gear
-- A small, fixed pseudo-random sequence, so every run gives the same answer.
local seed=12345
local function rand(n) seed=(seed*1103515245+12345)%2147483648; return seed%n+1 end
local raw={strength='ITEM_MOD_STRENGTH_SHORT',agility='ITEM_MOD_AGILITY_SHORT',intellect='ITEM_MOD_INTELLECT_SHORT',
 stamina='ITEM_MOD_STAMINA_SHORT',spirit='ITEM_MOD_SPIRIT_SHORT',spell='ITEM_MOD_SPELL_POWER_SHORT',
 healing='ITEM_MOD_SPELL_HEALING_DONE_SHORT',mp5='ITEM_MOD_POWER_REGEN0_SHORT',attack='ITEM_MOD_ATTACK_POWER_SHORT',
 hit='ITEM_MOD_HIT_RATING_SHORT',crit='ITEM_MOD_CRIT_RATING_SHORT',haste='ITEM_MOD_HASTE_RATING_SHORT',
 expertise='ITEM_MOD_EXPERTISE_RATING_SHORT',defense='ITEM_MOD_DEFENSE_SKILL_RATING_SHORT',
 dodge='ITEM_MOD_DODGE_RATING_SHORT',parry='ITEM_MOD_PARRY_RATING_SHORT',block='ITEM_MOD_BLOCK_VALUE_SHORT'}
-- Percentage stats appear on levelling items as 1-2%; flat stats as a few points.
local percent={hit=true,crit=true,haste=true,expertise=true,dodge=true,parry=true}
local function amount(key) if percent[key] then return rand(2) end; if key=='mp5' then return rand(4) end; return rand(12)+2 end
local function make(id,pool)
 local stats={[raw.stamina]=rand(8)}
 for _=1,1+rand(2) do local key=pool[rand(#pool)]; stats[raw[key]]=(stats[raw[key]] or 0)+amount(key) end
 stats.RESISTANCE0_NAME=80
 return {id=id,link='item:'..id,name='Item '..id,loc='INVTYPE_CHEST',level=1,classID=4,subclassID=1,stats=assert(G.Normalize(stats))}
end
local function empty() local e={}; for i=1,19 do e[i]=false end; return e end
local function band(r) if r.kind=='need' then return r.verdict end; return 'greed' end
results={}
for class,trees in pairs(NS.trees) do
 for spec=1,3 do
  local base=NS.gearProfiles[class] and NS.gearProfiles[class][spec]
  if base then
   local role=base.kind=='healer' and 'heal' or 'damage'
   local p=NS.GearProfile(class,spec,role,30)
   -- The stats this tree values, as an item might carry them.
   local pool={}
   for key in pairs(raw) do if (p.weights[key] or 0)>0 and key~='stamina' then pool[#pool+1]=key end end
   table.sort(pool)
   -- The rough rule: the top two groups of the tree's own order count fully, the rest a tenth.
   local order=p.order or {}
   local top={}
   for index=1,math.min(2,#order) do for key in order[index]:gmatch('%S+') do top[key]=true end end
   local rough={armor=p.weights.armor}
   for key in pairs(raw) do
    local unit=NS.gearStatUnits[key] or 1
    rough[key]=(top[key] and 1 or 0.1)*unit
   end
   local context={class=class,spec=spec,role=role,level=30,dual=false}
   local flips,needFlips,compared=0,0,0
   for n=1,PAIRS do
    local worn=empty(); worn[5]=make(n*2,pool)
    local candidate=make(n*2+1,pool)
    NS.SetGearWeights(nil)
    local a=G.Compare(candidate,worn,context)
    NS.SetGearWeights({[p.id]=rough})
    local b=G.Compare(candidate,worn,context)
    NS.SetGearWeights(nil)
    if a.verdict~='unusable' and a.verdict~='unknown' then
     compared=compared+1
     if band(a)~=band(b) then flips=flips+1 end
     if (a.kind=='need')~=(b.kind=='need') then needFlips=needFlips+1 end
    end
   end
   results[#results+1]={tree=trees[spec]..' '..class:sub(1,1)..class:sub(2):lower(),
    source=(p.weightSource or ''):find('wowsims') and 'simulated' or 'estimate',
    compared=compared,flips=flips,needFlips=needFlips}
  end
 end
end
table.sort(results,function(a,b) if a.source~=b.source then return a.source>b.source end; return a.tree<b.tree end)
`);
// Hand the results back to JavaScript as plain text, one tree per line.
run(`OUT={}; for _,r in ipairs(results) do OUT[#OUT+1]=table.concat({r.tree,r.source,r.compared,r.flips,r.needFlips},'\\t') end; OUT=table.concat(OUT,'\\n')`);
lua.lua_getglobal(L, to_luastring('OUT'));
const rows = to_jsstring(lua.lua_tostring(L, -1)).split('\n').map(line => {
 const [tree, source, compared, flips, needFlips] = line.split('\t');
 return {tree, source, compared: +compared, flips: +flips, needFlips: +needFlips};
});
const pct = (a, b) => b ? (100 * a / b).toFixed(1) + '%' : '-';
console.log(`Pairs per tree: ${pairs}. "Verdict" = Need tier (clear/minor) or Greed; "Need/Greed" = only that split.\n`);
console.log('Tree'.padEnd(26) + 'Weights'.padEnd(11) + 'Verdict changes'.padEnd(17) + 'Need/Greed changes');
for (const r of rows) console.log(r.tree.padEnd(26) + r.source.padEnd(11) + pct(r.flips, r.compared).padEnd(17) + pct(r.needFlips, r.compared));
for (const source of ['simulated', 'estimate']) {
 const set = rows.filter(r => r.source === source);
 const total = set.reduce((n, r) => n + r.compared, 0);
 console.log(`\n${source}: ${set.length} trees, verdict changes ${pct(set.reduce((n, r) => n + r.flips, 0), total)}, Need/Greed changes ${pct(set.reduce((n, r) => n + r.needFlips, 0), total)}`);
}

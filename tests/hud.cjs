// Rotation HUD: enemy estimate, mode switching, the rotation engine, input layouts, the four
// HUD layouts and saved-settings migration. Simulated with mock game APIs; nothing here proves
// how the Forever client behaves.
const fs = require('fs');
const path = require('path');
const parser = require('luaparse');
const {lua, lauxlib, lualib, to_luastring, to_jsstring} = require('fengari');
const root = path.resolve(__dirname, '../addon/Everfrost');
const L = lauxlib.luaL_newstate(); lualib.luaL_openlibs(L);
function run(s) { if (lauxlib.luaL_dostring(L, to_luastring(s)) !== lua.LUA_OK) throw Error(to_jsstring(lua.lua_tostring(L, -1))); }
function load(name) {
 const src = fs.readFileSync(path.join(root, name), 'utf8');
 parser.parse(src, {luaVersion: '5.1'});
 run(`local function loadAddon(...)\n${src}\nend\nloadAddon('Everfrost',NS)`);
}
run(`
NS={}
function issecretvalue(v) return v=='SECRET' end
clock=100; function GetTime() return clock end
combat=false; function InCombatLockdown() return combat end
`);
load('Profiles.lua'); load('Core.lua'); load('Combat.lua');

run(`
-- Enemy tracker -----------------------------------------------------------------------------
local E=NS.Enemies
units={}
local function u(name) return units[name] end
function UnitExists(unit) return u(unit)~=nil end
function UnitCanAttack(_,unit) local x=u(unit); if x and x.secret then return 'SECRET' end; return x and not x.friend end
function UnitIsDead(unit) return u(unit) and u(unit).dead or false end
function UnitPlayerControlled(unit) return u(unit) and u(unit).pet or false end
function UnitCreatureType(unit) return u(unit) and u(unit).kind or 'Humanoid' end
function UnitAffectingCombat(unit) return u(unit) and u(unit).fighting or false end
function UnitThreatSituation(_,unit) local x=u(unit); if x and x.threat=='SECRET' then return 'SECRET' end; return x and x.threat end
function UnitIsUnit(a,b) return a==b end
function IsInGroup() return false end
local function enemy(token,extra)
 local x={fighting=true,threat=1}; for k,v in pairs(extra or {}) do x[k]=v end
 units[token]=x; E.PlateAdded(token)
end
E.Clear()
enemy('nameplate1'); assert(E.Scan(100)==1)
enemy('nameplate2'); enemy('nameplate3'); assert(E.Scan(100.25)==3)
-- Friendly, out-of-combat, pets, totems and enemies not on your threat table (solo) don't count.
enemy('nameplate4',{friend=true}); enemy('nameplate5',{fighting=false}); enemy('nameplate6',{pet=true})
enemy('nameplate7',{kind='Totem'}); enemy('nameplate8',{threat=false})
units.nameplate8.threat=nil
assert(E.Scan(100.5)==3)
-- In a group, an enemy fighting your party counts even if it isn't on your own threat table.
IsInGroup=function() return true end; assert(E.Scan(100.6)==4); IsInGroup=function() return false end
-- A death is removed at once, with no grace period.
units.nameplate3.dead=true; assert(E.Scan(101)==2)
E.PlateRemoved('nameplate3'); units.nameplate3=nil; assert(E.Scan(101.1)==2)
-- One that walks out of view is kept until it goes stale (5 s), even when its token is reused.
E.PlateRemoved('nameplate2'); units.nameplate2=nil
enemy('nameplate2',{friend=true})
assert(E.Scan(102)==2)
assert(E.Scan(106.5)==1)
-- No double counting: the target is the same unit as a counted plate.
units.target=units.nameplate1; UnitIsUnit=function(a,b) return (a=='nameplate1' and b=='target') or a==b end
assert(E.Scan(107)==1)
-- Enemy nameplates off: the target alone still counts.
for token in pairs(E.plates) do E.PlateRemoved(token) end
E.Clear(); units={target={fighting=true,threat=1}}
assert(E.Scan(110)==1)
-- Secret readings are unknown, never guessed.
E.Clear(); units={}; for token in pairs(E.plates) do E.plates[token]=nil end
enemy('nameplate1',{secret=true}); enemy('nameplate2',{secret=true})
assert(E.Scan(120)==nil and E.unknown)
-- Readable threat that is secret falls back to "fighting".
E.Clear(); units={}; for token in pairs(E.plates) do E.plates[token]=nil end
enemy('nameplate1',{threat='SECRET'}); assert(E.Scan(130)==1)
E.Clear(); assert(E.count==nil)
print('Enemy estimate: hostile/in-combat filter, pets/totems/friends out, deaths at once, out-of-view grace, token reuse, no double count, target fallback, secrets unknown: passed')

-- Modes -------------------------------------------------------------------------------------
local M=NS.Modes
assert(M.Normal('st')=='single' and M.Normal('clv')=='cleave' and M.Normal('aoe')=='aoe' and M.Normal('bogus')==nil)
local db={thresholds={PALADIN2={cleave=2,aoe=4}}}
local c,a=M.Thresholds(db,'PALADIN2'); assert(c==2 and a==4)
c,a=M.Thresholds(db,'MAGE3'); assert(c==2 and a==3)
c,a=M.Thresholds({thresholds={X={cleave=9,aoe=1}}},'X'); assert(c==5 and a==5)
assert(M.ForCount(1,2,3)=='single' and M.ForCount(2,2,3)=='cleave' and M.ForCount(5,2,3)=='aoe' and M.ForCount(nil,2,3)=='single')
M.Reset()
assert(M.Auto(1,2,3,1.5,0)=='single')
assert(M.Auto(3,2,3,1.5,1)=='aoe')        -- steps up at once
assert(M.Auto(1,2,3,1.5,1.5)=='aoe')      -- a brief dip doesn't flicker
assert(M.Auto(3,2,3,1.5,2)=='aoe')
assert(M.Auto(2,2,3,1.5,3)=='aoe')
assert(M.Auto(2,2,3,1.5,4.6)=='cleave')   -- after 1.5 s at the lower count
assert(M.Auto(nil,2,3,1.5,5)=='cleave')
assert(M.Auto(nil,2,3,1.5,6.6)=='single') -- unknown count settles on single target
print('Rotation modes: names, per-spec thresholds clamped, step up at once, step down after the grace period, unknown is single: passed')

-- Input layouts -----------------------------------------------------------------------------
local I=NS.Input
Enum={InputDeviceInterfaceType={Mkb=0,Gamepad=1}}
C_InputInterfaceStyle={GetCurrentStyle=function() return style end}
style=1; assert(I.Detect()=='pad'); style=0; assert(I.Detect()=='kbm')
style='SECRET'; C_GamePad={IsEnabled=function() return true end}; assert(I.Detect()=='pad')
C_InputInterfaceStyle=nil; C_GamePad=nil; assert(I.Detect()==nil)
I.device='kbm'
assert(I.Offer('pad',0)==false)          -- starts the debounce
assert(I.Offer('kbm',0.2)==false)        -- back to the mouse: cancelled
assert(I.Offer('pad',0.3)==false)
assert(I.Offer('pad',0.6)==false)
assert(I.Offer('pad',1.1)==true and I.device=='pad')
assert(I.Offer('pad',2)==false)
assert(I.Layout('auto')=='pad' and I.Layout('kbm')=='kbm' and I.Layout('custom')=='kbm' and I.Layout('pad')=='pad')
print('Input layouts: game input style, gamepad-mode fallback, debounce against quick switching, forced and custom layouts: passed')

-- Rotation engine ---------------------------------------------------------------------------
local R=NS.Rotation
local function spell(id,name) return {id=id,name=name} end
local known={['Righteous Fury']=spell(25780,'Righteous Fury'),['Seal of Righteousness']=spell(21084,'Seal of Righteousness'),
 Consecration=spell(26573,'Consecration'),Judgement=spell(20271,'Judgement'),['Holy Strike']=spell(9,'Holy Strike'),
 Exorcism=spell(879,'Exorcism'),['Holy Shield']=spell(20925,'Holy Shield'),['Divine Protection']=spell(498,'Divine Protection'),['Hammer of Justice']=spell(853,'Hammer of Justice')}
-- AoE rows: Protection uses Exorcism only on packs (guide of 4 Nov 2026).
local rows=NS.BuildRows('PALADIN',2,30,known,'aoe','damage')
local probe={usable={},cooldown={},buff={}}
function probe.Usable(id) local v=probe.usable[id]; if v==nil then return true end; return v end
function probe.CooldownLeft(id) return probe.cooldown[id] end
function probe.HasBuff(id) return probe.buff[id] end
local util={{name='Hammer of Justice',kind='interrupt',spell=known['Hammer of Justice']},{name='Divine Protection',kind='defensive',major=true,spell=known['Divine Protection']}}
local out=R.Build(rows,util,{probe=probe,count=3})
-- Buffs and seals are never the NOW spell; the guide order stands for the rest.
assert(out.now.key=='Consecration' and out.upcoming[1].key=='Judgement' and out.upcoming[2].key=='Holy Shield' and out.upcoming[3].key=='Exorcism')
assert(out.source=='guide' and #out.utility==2 and #out.reminders==0)
-- A missing buff becomes a reminder only when the game says it's missing.
probe.buff[25780]=false; out=R.Build(rows,util,{probe=probe}); assert(#out.reminders==1 and out.reminders[1].key=='Righteous Fury')
probe.buff[25780]=nil
-- Cooling down or unusable (out of mana, Exorcism on a non-Undead target) moves to the back.
probe.cooldown[26573]=6; probe.usable[879]=false
out=R.Build(rows,util,{probe=probe,count=4})
assert(out.now.key=='Judgement' and out.upcoming[1].key=='Holy Shield' and out.upcoming[2].key=='Holy Strike' and out.upcoming[3].key=='Consecration' and out.upcoming[4].key=='Exorcism')
assert(out.upcoming[4].usable==false)
-- Blizzard's suggestion is NOW, matched to the guide row by ID or by another rank's name.
out=R.Build(rows,util,{probe=probe,assist=9}); assert(out.now.key=='Holy Strike' and out.source=='assist')
for _,row in ipairs(out.upcoming) do assert(row.key~='Holy Strike') end
C_Spell={GetSpellName=function(id) return id==20999 and 'Judgement' or nil end}
out=R.Build(rows,util,{probe=probe,assist=20999}); assert(out.now.key=='Judgement')
-- A spell the guide doesn't list is still shown; a secret one is shown and compared with nothing.
out=R.Build(rows,util,{probe=probe,assist=4242}); assert(out.now.assist==4242 and not out.now.key and #out.upcoming==3)
out=R.Build(rows,util,{probe=probe,assist='SECRET'}); assert(out.now.secret and out.now.assist=='SECRET')
-- A proc step (Arcane Missiles waits for Missile Barrage) is never NOW on the guide's word alone.
local mageKnown={['Arcane Missiles']=spell(5143,'Arcane Missiles'),['Arcane Blast']=spell(30451,'Arcane Blast')}
out=R.Build(NS.BuildRows('MAGE',1,30,mageKnown,'single','damage'),{},{probe=probe})
assert(out.now.key=='Arcane Blast' and out.upcoming[1].key=='Arcane Missiles')
-- Blizzard's assistant can still pick it: it can see the proc.
out=R.Build(NS.BuildRows('MAGE',1,30,mageKnown,'single','damage'),{},{probe=probe,assist=5143}); assert(out.now.key=='Arcane Missiles')
-- Upcoming count is honoured, including zero.
out=R.Build(rows,util,{probe=probe,count=0}); assert(#out.upcoming==0)
-- Utility spells never enter the damage track (Lay on Hands is in Holy's healing list too).
local holyKnown={['Flash of Light']=spell(19750,'Flash of Light'),['Lay on Hands']=spell(633,'Lay on Hands')}
local holyRows=NS.BuildRows('PALADIN',1,30,holyKnown,'single','heal')
out=R.Build(holyRows,{{name='Lay on Hands',kind='emergency',major=true,spell=holyKnown['Lay on Hands']}},{probe=probe})
assert(out.now.key=='Flash of Light' and #out.upcoming==0)
-- Unknown readings (secret cooldowns in combat) keep guide order; nothing is invented.
probe.cooldown={}; probe.usable={}
local secretProbe={Usable=function() return nil end,CooldownLeft=function() return nil end,HasBuff=function() return nil end}
out=R.Build(rows,util,{probe=secretProbe}); assert(out.now.key=='Consecration' and #out.reminders==0)
print('Rotation engine: buffs out of the track, reminders only when known missing, cooldown/unusable ordering, Blizzard suggestion by ID or rank name, secret suggestion, utility kept apart, unknowns keep guide order: passed')

-- Cleave rows: single-target list plus AoE spells that pay off against two.
local warrior={Cleave=spell(845,'Cleave'),Whirlwind=spell(1680,'Whirlwind'),['Mortal Strike']=spell(12294,'Mortal Strike'),['Heroic Strike']=spell(78,'Heroic Strike')}
local function keys(list) local t={} for _,r in ipairs(list) do t[r.key]=true end return t end
local st=keys(NS.BuildRows('WARRIOR',1,50,warrior,'single','damage'))
local clv=keys(NS.BuildRows('WARRIOR',1,50,warrior,'cleave','damage'))
local aoe=keys(NS.BuildRows('WARRIOR',1,50,warrior,'aoe','damage'))
assert(clv.Cleave and not st.Cleave and aoe.Cleave)
assert(st['Mortal Strike'] and clv['Mortal Strike'])
-- A spec with no cleave spells learned uses its single-target list for two enemies.
local mage={Frostbolt=spell(116,'Frostbolt'),Blizzard=spell(10,'Blizzard')}
local mst=NS.BuildRows('MAGE',3,40,mage,'single','damage'); local mclv=NS.BuildRows('MAGE',3,40,mage,'cleave','damage')
assert(#mst==#mclv)
print('Cleave lists: AoE spells that suit two enemies join the single-target list; others fall back to single target: passed')
-- Every utility spell has an ID for other languages, and none collides with a rotation spell.
for class,list in pairs(NS.utility) do
 assert(NS.trees[class])
 for _,entry in ipairs(list) do assert(NS.baseIDs[entry.name],entry.name..' has no ID'); assert(not NS.upkeep[entry.name]) end
end
assert(NS.IsTank('PALADIN',2,'damage') and NS.IsTank('DRUID',2,'bear') and not NS.IsTank('MAGE',3,'damage'))
print('Utility data: every class known, IDs on record, tanks recognised: passed')
`);

// HUD drawing and Main integration ---------------------------------------------------------
run(`
frames={}
local methods={}
function methods:SetScript(e,cb) self.scripts[e]=cb end
function methods:GetScript(e) return self.scripts[e] end
function methods:RegisterEvent(e) self.events[e]=true end
function methods:Show() self.shown=true end
function methods:Hide() if self.shown~=false then self.shown=false; if self.scripts.OnHide then self.scripts.OnHide(self) end end end
function methods:IsShown() return self.shown~=false end
function methods:SetShown(v) if v then self:Show() else self:Hide() end end
function methods:SetText(v) self.text=v end
function methods:GetText() return self.text end
function methods:SetSize(w,h) self.width=w; self.height=h end
function methods:SetWidth(v) self.width=v end
function methods:SetHeight(v) self.height=v end
function methods:SetScale(v) self.scale=v end
function methods:GetScale() return self.scale or 1 end
function methods:GetFrameLevel() return 1 end
function methods:EnableMouse(v) self.mouse=v end
function methods:GetWidth() return self.width or 100 end
function methods:GetEffectiveScale() return 1 end
function methods:SetAlpha(v) self.alpha=v end
function methods:SetPoint(...) self.point={...} end
function methods:GetPoint() return 'CENTER',UIParent,'CENTER',12,34 end
function methods:SetTexture(v) self.texture=v end
function methods:SetDesaturated(v) self.desaturated=v end
function methods:SetChecked(v) self.checked=v end
function methods:GetChecked() return self.checked==true end
function methods:SetEnabled(v) self.enabled=v end
function methods:SetTabSelected(v) self.isSelected=v end
function methods:SetMinMaxValues(a,b) self.minimum=a; self.maximum=b end
function methods:SetValue(v) self.value=math.max(self.minimum,math.min(self.maximum,v)); if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self,self.value) end end
function methods:SetCooldownFromDurationObject(v) self.duration=v end
function methods:Clear() self.duration=nil end
local function object() return setmetatable({scripts={},events={}},{__index=function(_,k) return methods[k] or function() end end}) end
function methods:CreateFontString() return object() end
function methods:CreateTexture() return object() end
function CreateFrame(kind,name,parent,template)
 local f=object(); f.kind=kind; f.template=template; f.parent=parent; frames[#frames+1]=f
 if template=='DefaultPanelTemplate' then f.TitleContainer=object(); f.TitleContainer.TitleText=object() end
 if template=='UISliderTemplateWithLabels' then f.Text=object(); f.Low=object(); f.High=object() end
 if name then _G[name]=f end
 return f
end
UIParent=object(); GameTooltip=object(); Minimap=object(); SlashCmdList={}
function GetCursorPosition() return 0,0 end
function UnitClass() return 'Paladin','PALADIN' end
function UnitLevel() return 30 end
book={}
C_SpellBook={GetNumSpellBookSkillLines=function() return 1 end,
 GetSpellBookSkillLineInfo=function() return {itemIndexOffset=0,numSpellBookItems=#book} end,
 GetSpellBookItemInfo=function(slot) local s=book[slot]; return {spellID=s.id,name=s.name,isPassive=false,isOffSpec=false,iconID=s.id} end,
 GetSpellBookItemLevelLearned=function() return 1 end,IsSpellKnown=function() return true end}
Enum.SpellBookSpellBank={Player=0}
C_Spell={GetSpellInfo=function() return nil end,GetSpellCooldownDuration=function() return 'duration' end,
 IsSpellUsable=function() return true,false end,GetSpellTexture=function(id) return 'tex'..tostring(id) end}
GetTalentTabInfo=function(i) return 'Tree',nil,({0,11,0})[i] end
for _,s in ipairs({{25780,'Righteous Fury'},{26573,'Consecration'},{20271,'Judgement'},{20925,'Holy Shield'},{9,'Holy Strike'},{879,'Exorcism'},{498,'Divine Protection'},{853,'Hammer of Justice'}}) do
 book[#book+1]={id=s[1],name=s[2]}
end
function flush() for _,f in ipairs(frames) do local up=f.scripts.OnUpdate; if up and rawget(f,'kind')=='Frame' and rawget(f,'parent')==nil then up(f,0.05) end end end
function dispatch(e,...) for _,f in ipairs(frames) do if f.events[e] then f.scripts.OnEvent(f,e,...) end end end
function fire(e,...) dispatch(e,...); flush() end
NS.Gear=nil
`);
load('GearProfiles.lua'); load('Settings.lua'); load('HUD.lua'); load('Evidence.lua'); load('Main.lua');
run(`
local function icons(f,role)
 local n=0
 for _,b in ipairs(frames) do if rawget(b,'parent')==f and rawget(b,'role')==role and b:IsShown() and rawget(b,'spellID') then n=n+1 end end
 return n
end
-- Migration: an existing character's manual AoE choice is kept; its position and size stay.
EverfrostDB={aoe=true,scale=1.3,point='TOP',relativePoint='TOP',x=5,y=-50,opacity=0.8,locked=true}
fire('PLAYER_LOGIN')
local f=EverfrostFrame
assert(EverfrostDB.hud.mode=='aoe' and EverfrostDB.aoe==nil and EverfrostDB.version==2)
assert(EverfrostDB.scale==1.3 and f.scale==1.3 and f.point[1]=='TOP' and f.point[4]==5 and f.alpha==0.8)
assert(EverfrostDB.hud.layout=='track' and EverfrostDB.hud.upcoming==3 and EverfrostDB.hud.combatOnly)
-- Combat-only: hidden at rest (Righteous Fury's state is unknown here, so no reminder).
assert(not f:IsShown())
-- In combat: NOW plus three upcoming, and the defensive row for a Protection tank.
fire('PLAYER_REGEN_DISABLED')
assert(f:IsShown() and f.hud.now:IsShown() and icons(f,'up')==3 and icons(f,'util')==2)
assert(f.hud.now.spellID==26573 and f.hud.now.width==52 and f.hud.queue[1].width==36)
assert(f.mode.text=='AoE')
assert(f.hud.now.edge.point[2]==2 and f.hud.queue[1].edge.point[2]==1)
assert(f.hud.util[1].point[5]==f.hud.now.point[5]-52-14)
-- In combat the icons let clicks through to the world; locked, so does the HUD's background.
assert(f.hud.now.mouse==false and f.hud.queue[1].mouse==false and f.mouse==false)
-- Manual mode stays until changed; AUTO follows the enemy estimate.
SlashCmdList.EVERFROST('mode auto'); assert(EverfrostDB.hud.mode=='auto' and f.mode.text:find('Auto',1,true))
-- Enemy plates: three engaged enemies switch to AoE through the ticker.
units={}
function UnitExists(u) return units[u]~=nil end
function UnitCanAttack(_,u) return units[u]~=nil end
function UnitIsDead(u) return units[u] and units[u].dead or false end
function UnitPlayerControlled() return false end
function UnitCreatureType() return 'Undead' end
function UnitAffectingCombat(u) return units[u]~=nil end
function UnitThreatSituation() return 1 end
for i=1,3 do units['nameplate'..i]={}; fire('NAME_PLATE_UNIT_ADDED','nameplate'..i) end
clock=clock+1; flush(); flush(); flush(); flush(); flush(); flush()
assert(NS.Enemies.count==3 and f.mode.text:find('AoE',1,true) and f.mode.text:find('~3',1,true))
-- Two die: Cleave only after the grace period.
units.nameplate2.dead=true; units.nameplate3.dead=true
clock=clock+0.3; for _=1,6 do flush() end
assert(NS.Enemies.count==1 and f.mode.text:find('AoE',1,true))
clock=clock+2; for _=1,6 do flush() end
assert(f.mode.text:find('Single target',1,true))
-- Blizzard's suggestion becomes NOW.
C_AssistedCombat={IsAvailable=function() return true,'' end,GetNextCastSpell=function() return 879 end}
clock=clock+1; for _=1,4 do flush() end
assert(f.hud.now.spellID==879 and f.hud.now.row.assist)
-- Guide-only source ignores it.
SlashCmdList.EVERFROST('mode auto'); EverfrostDB.hud.source='guide'; NS.UpdateHUD(); assert(f.hud.now.spellID~=879)
EverfrostDB.hud.source='assist'; C_AssistedCombat=nil
-- Layouts share the engine: classic is a plain row, minimal caps upcoming at two, tank always has the utility row.
SlashCmdList.EVERFROST('layout classic'); assert(icons(f,'up')==3 and f.hud.queue[1].width==42 and not f.hud.lane:IsShown())
SlashCmdList.EVERFROST('layout minimal'); assert(icons(f,'up')==2 and f.hud.queue[1].width==31)
SlashCmdList.EVERFROST('utility off'); assert(icons(f,'util')==0)
SlashCmdList.EVERFROST('layout tank'); assert(icons(f,'util')==2)
SlashCmdList.EVERFROST('layout track'); SlashCmdList.EVERFROST('utility auto')
-- Only three other spells are learned, so six upcoming slots still show three.
SlashCmdList.EVERFROST('upcoming 6'); assert(icons(f,'up')==3)
SlashCmdList.EVERFROST('upcoming 3')
-- The track slides when the first upcoming spell becomes NOW.
local first,current=f.hud.queue[1].spellID,f.hud.now.spellID
C_Spell.IsSpellUsable=function(id) return id~=current,false end
fire('SPELL_UPDATE_USABLE')
assert(f.hud.now.spellID==first and f.hud.anim and f.hud.anim.shift==42)
for _=1,10 do local up=f.scripts.OnUpdate; if up then up(f,0.05) end end
assert(f.hud.anim==nil)
C_Spell.IsSpellUsable=function() return true,false end
-- The NOW spell turning usable again pulses without sliding.
-- (Everything out of mana keeps guide order, so NOW is the same spell before and after.)
C_Spell.IsSpellUsable=function() return false,true end; NS.UpdateHUD()
for _=1,10 do local up=f.scripts.OnUpdate; if up then up(f,0.05) end end
current=f.hud.now.spellID; assert(f.hud.anim==nil and f.hud.now.row.usable==false)
C_Spell.IsSpellUsable=function() return true,false end; NS.UpdateHUD()
assert(f.hud.now.spellID==current and f.hud.anim and f.hud.anim.flash and f.hud.anim.shift==nil)
for _=1,10 do local up=f.scripts.OnUpdate; if up then up(f,0.05) end end
-- Animations off: no movement.
EverfrostDB.hud.animate=false; current=f.hud.now.spellID; C_Spell.IsSpellUsable=function(id) return id~=current,false end
fire('SPELL_UPDATE_USABLE'); assert(f.hud.anim==nil); EverfrostDB.hud.animate=true
C_Spell.IsSpellUsable=function() return true,false end
-- Bindings.
EverfrostSetMode('cycle'); assert(EverfrostDB.hud.mode=='single')
EverfrostSetMode('cycle'); assert(EverfrostDB.hud.mode=='cleave')
EverfrostSetMode('aoe'); assert(EverfrostDB.hud.mode=='aoe'); EverfrostSetMode('auto')
assert(BINDING_NAME_EVERFROST_MODE_CYCLE and BINDING_NAME_EVERFROST_MODE_AOE)
-- Combat ends: enemy tracking cleared, back to hidden.
fire('PLAYER_REGEN_ENABLED'); assert(not f:IsShown() and NS.Enemies.count==nil)
EverfrostDB.hud.preview=true; NS.UpdateHUD(); assert(f.hud.now.mouse==true); EverfrostDB.hud.preview=false; NS.UpdateHUD()
print('HUD: migration keeps manual AoE, position and size; combat-only; NOW, upcoming and tank utility; automatic AoE from nameplates with step-down grace; Blizzard suggestion; four layouts; slide animation and off switch; bindings: passed')

-- Controller layout: its own position and size, switched without a reload.
Enum.InputDeviceInterfaceType={Mkb=0,Gamepad=1}
EverfrostDB.hud.preview=true; NS.UpdateHUD()
assert(f.hud.now.width==52)
fire('INPUT_DEVICE_INTERFACE_TRANSITION',1)
assert(NS.Input.device=='kbm')                         -- debouncing
clock=clock+1; flush()
assert(NS.Input.device=='pad' and f.hud.now.width==64 and f.hud.queue[1].width==44)
-- Never moved, so it starts where the keyboard layout was put (the same spot on screen: the
-- offsets are converted from the keyboard size, 1.3, to the controller size, 1), not in the middle.
assert(f.scale==1 and f.point[1]==EverfrostDB.point and f.point[3]==EverfrostDB.relativePoint)
assert(math.abs(f.point[4]-EverfrostDB.x*1.3)<1e-9 and math.abs(f.point[5]-EverfrostDB.y*1.3)<1e-9 and EverfrostDB.hud.pad==nil)
SlashCmdList.EVERFROST('scale 1.5'); assert(EverfrostDB.hud.padScale==1.5 and EverfrostDB.scale==1.3)
f.moving=true; f.StopDrag(); assert(EverfrostDB.hud.pad.x==12 and EverfrostDB.x==5)
fire('INPUT_DEVICE_INTERFACE_TRANSITION',0); clock=clock+1; flush()
assert(NS.Input.device=='kbm' and f.scale==1.3 and f.point[4]==5 and f.hud.now.width==52)
-- Forced layouts and turning auto-switch off.
SlashCmdList.EVERFROST('input pad'); assert(f.scale==1.5 and f.hud.now.width==64)
SlashCmdList.EVERFROST('input auto'); EverfrostDB.hud.autoSwitch=false
fire('INPUT_DEVICE_INTERFACE_TRANSITION',1); clock=clock+1; flush(); assert(NS.Input.device=='kbm')
EverfrostDB.hud.autoSwitch=true
-- Reset puts this layout back to its default spot and size.
SlashCmdList.EVERFROST('reset'); assert(EverfrostDB.scale==1 and EverfrostDB.point==nil and f.point[5]==-190)
-- With neither layout placed, the controller layout uses its own default, clear of the gamepad bars;
-- once it has a place of its own it keeps it, and resetting it follows the keyboard position again.
EverfrostDB.hud.pad=nil; SlashCmdList.EVERFROST('input pad'); assert(f.point[1]=='CENTER' and f.point[5]==-120)
EverfrostDB.hud.pad={point='TOP',relativePoint='TOP',x=3,y=-40}; EverfrostDB.point,EverfrostDB.relativePoint,EverfrostDB.x,EverfrostDB.y='LEFT','LEFT',50,20
SlashCmdList.EVERFROST('input pad'); assert(f.point[1]=='TOP' and f.point[4]==3 and f.point[5]==-40)
SlashCmdList.EVERFROST('reset'); assert(EverfrostDB.hud.pad==nil and f.point[1]=='LEFT' and f.point[4]==50 and f.point[5]==20)
EverfrostDB.point,EverfrostDB.relativePoint,EverfrostDB.x,EverfrostDB.y=nil,nil,nil,nil; SlashCmdList.EVERFROST('input auto')
assert(f.point[5]==-190)
-- Placing: Settings > HUD > Controller and keyboard holds the HUD on one layout so the mouse can drag it there.
-- Without this the mouse switches the HUD to the keyboard layout before the controller one can be moved.
local settingsWindow=NS.Settings.window; local inputPage=settingsWindow.pages.Input
NS.Settings.page='Input'; NS.Settings:Open()
assert(NS.Input.device=='kbm' and NS.Input.placing==nil and inputPage.placeNote.text=='' and not inputPage.placeDone.enabled)
EverfrostDB.point,EverfrostDB.relativePoint,EverfrostDB.x,EverfrostDB.y='LEFT','LEFT',50,20; EverfrostDB.hud.pad=nil
EverfrostDB.hud.padScale=1.5; EverfrostDB.locked=true
inputPage.placePad.scripts.OnClick()
assert(NS.Input.placing=='pad' and NS.Input.device=='kbm' and f.scale==1.5 and f.hud.now.width==64)
assert(inputPage.placeNote.text:find('Drag the HUD',1,true) and inputPage.current.text:find('controller · Placing HUD',1,true))
assert(not inputPage.placePad.enabled and inputPage.placeKbm.enabled and inputPage.placeDone.enabled)
-- Not placed yet, so it sits where the keyboard layout is (same spot on screen at its own size).
assert(f.point[1]=='LEFT' and math.abs(f.point[4]-50/1.5)<1e-9 and math.abs(f.point[5]-20/1.5)<1e-9)
-- A locked HUD can still be dragged while it is being placed, and the drag is saved to the
-- controller layout although the mouse (keyboard device) is doing it.
assert(f.grip:IsShown() and f.mouse==true)
f.StartDrag(); assert(f.moving==true); f.StopDrag()
assert(EverfrostDB.hud.pad.point=='CENTER' and EverfrostDB.hud.pad.x==12 and EverfrostDB.hud.pad.y==34 and EverfrostDB.x==50 and EverfrostDB.point=='LEFT')
-- The game reporting keyboard and mouse does not pull the HUD off the layout being placed.
fire('INPUT_DEVICE_INTERFACE_TRANSITION',0); clock=clock+1; flush(); assert(NS.Input.placing=='pad' and f.scale==1.5 and f.hud.now.width==64)
-- Placing the keyboard layout, then Done: back to the device in use, each layout where it was put.
inputPage.placeKbm.scripts.OnClick(); assert(NS.Input.placing=='kbm' and f.scale==1 and f.point[1]=='LEFT' and f.point[4]==50)
assert(inputPage.current.text:find('keyboard and mouse · Placing HUD',1,true))
inputPage.placeDone.scripts.OnClick(); assert(NS.Input.placing==nil and inputPage.placeNote.text=='' and f.point[4]==50)
-- Locked again once placing ends.
f.StartDrag(); assert(f.moving~=true and not f.grip:IsShown())
-- The controller layout now has its own place and keeps it when the controller is picked up.
fire('INPUT_DEVICE_INTERFACE_TRANSITION',1); clock=clock+1; flush()
assert(NS.Input.device=='pad' and f.scale==1.5 and f.point[1]=='CENTER' and f.point[4]==12 and f.point[5]==34)
fire('INPUT_DEVICE_INTERFACE_TRANSITION',0); clock=clock+1; flush(); assert(f.point[1]=='LEFT' and f.point[4]==50)
-- Closing settings ends placing too.
inputPage.placePad.scripts.OnClick(); assert(NS.Input.placing=='pad')
settingsWindow:Hide(); assert(NS.Input.placing==nil and f.scale==1 and f.point[4]==50)
-- One position for both: there is no separate controller layout to place.
NS.Settings:Open(); SlashCmdList.EVERFROST('input custom'); NS.Settings:Refresh()
assert(not inputPage.placePad.enabled and inputPage.placeNote.text:find('both layouts',1,true))
inputPage.placePad.scripts.OnClick(); assert(NS.Input.placing==nil)
SlashCmdList.EVERFROST('input auto'); settingsWindow:Hide()
EverfrostDB.locked=nil; EverfrostDB.hud.pad=nil; EverfrostDB.hud.padScale=1
EverfrostDB.point,EverfrostDB.relativePoint,EverfrostDB.x,EverfrostDB.y=nil,nil,nil,nil; SlashCmdList.EVERFROST('input auto')
print('Input layouts in the HUD: debounced automatic switch, separate positions and sizes, forced layouts, auto-switch off, reset, placing each layout from settings: passed')

-- Settings: the new pages drive the same saved values.
local window=NS.Settings.window
for _,key in ipairs({'Guide','Panel','Gear','Talents'}) do assert(window.pages[key] and window.tabs[key]) end
assert(not window.tabs.Input and not window.tabs.Detect)
local guide=window.pages.Guide
window.tabs.Guide.scripts.OnClick()
guide.detection.scripts.OnClick()
assert(window.pages.Detect:IsShown() and window.tabs.Guide.isSelected)
window.pages.Detect.back.scripts.OnClick(); assert(guide:IsShown())
window.tabs.Panel.scripts.OnClick(); window.pages.Panel.input.scripts.OnClick()
assert(window.pages.Input:IsShown() and window.tabs.Panel.isSelected)
inputPage.placePad.scripts.OnClick(); assert(NS.Input.placing=='pad')
inputPage.back.scripts.OnClick(); assert(NS.Input.placing==nil and window.pages.Panel:IsShown())
window.tabs.Guide.scripts.OnClick(); NS.Settings:Open()
C_AssistedCombat={IsAvailable=function() return false,'WRONG_WORLD_STATE_EXPRESSION' end}
NS.UpdateHUD()
assert(guide.assistNote.text=='No Blizzard suggestion right now. Everfrost is using your guide.')
assert(NS.Rotation.AssistReason()=='WRONG_WORLD_STATE_EXPRESSION')
assert(guide.assist.label.width==480 and guide.assistNote.width==480)
assert(guide.assistNote.point[2]==guide.assist.label and guide.assistNote.point[3]=='BOTTOMLEFT')
C_AssistedCombat={IsAvailable=function() return true end,GetNextCastSpell=function() return 879 end}
NS.UpdateHUD(); assert(guide.assistNote.text:find('Blizzard is suggesting',1,true))
guide.assist:SetChecked(false); guide.assist.scripts.OnClick(guide.assist)
assert(guide.assistNote.text=='Everfrost uses your guide for NOW.' and not f.hud.now.row.assist)
C_AssistedCombat=nil; guide.assist:SetChecked(true); guide.assist.scripts.OnClick(guide.assist)
window:Hide()
window.pages.Panel.layouts[4].scripts.OnClick(); assert(EverfrostDB.hud.layout=='tank')
window.pages.Guide.modes[3].scripts.OnClick(); assert(EverfrostDB.hud.mode=='cleave')
window.pages.Input.modes[2].scripts.OnClick(); assert(EverfrostDB.hud.input=='pad')
window.pages.Detect.aoe:SetValue(5); assert(EverfrostDB.hud.thresholds.PALADIN2.aoe==5)
window.pages.Guide.upcoming:SetValue(2); assert(EverfrostDB.hud.upcoming==2)
assert(guide.modes[3].tick:IsShown() and not guide.modes[1].tick:IsShown())
assert(window.pages.Panel.layouts[4].tick:IsShown() and not guide.utility.enabled)
window.pages.Panel.layouts[1].scripts.OnClick(); assert(guide.utility.enabled)
window.pages.Guide.utility.scripts.OnClick(); assert(EverfrostDB.hud.utility=='on')
-- Gear scoring focus: the Gear & Loot button cycles the spec's choices and hands them to the gear engine.
NS.Gear={SetContext=function() end,SetFocus=function(key) focusSet=key or 'default' end,Schedule=function() end,EmptySlots=function() return false,0 end}
NS.GearFocusChoices=function(class,spec) if class=='PALADIN' and spec==2 then return {{key='balanced',label='Balanced Tank',default=true},{key='survival',label='Tank Survivability'},{key='threat',label='Tank Threat'}} end end
NS.Settings:Refresh(); local focus=window.pages.Gear.focus
assert(focus:IsShown() and focus.label.text=='Scoring: Balanced Tank')
focus.scripts.OnClick(); assert(EverfrostDB.gearFocus.PALADIN2=='survival' and focusSet=='survival' and focus.label.text=='Scoring: Tank Survivability')
focus.scripts.OnClick(); assert(EverfrostDB.gearFocus.PALADIN2=='threat')
focus.scripts.OnClick(); assert(EverfrostDB.gearFocus.PALADIN2=='balanced' and focusSet=='balanced')
NS.Gear=nil
-- Conditional-only priorities must leave space for a placeholder above them.
local empty={upcoming={{spell={id=9}}},utility={{spell={id=498}}},reminders={}}
NS.HUD.Apply(f,{result=empty,layout='track',showUtility=true,placeholder='Waiting'},20)
assert(not f.hud.now:IsShown() and f.hud.placeholder:IsShown())
assert(f.hud.queue[1].baseY<=f.hud.placeholder.point[5]-32)
assert(f.hud.util[1].point[5]<=f.hud.queue[1].baseY-f.hud.queue[1].height-14)
window.pages.Panel.resetAll.scripts.OnClick(); assert(EverfrostDB.hud.layout=='track' and EverfrostDB.hud.mode=='auto' and EverfrostDB.hud.upcoming==3)
print('Settings: four tabs and nested pages; layout, mode, input, thresholds, upcoming count, defensive row and reset write the saved settings: passed')
`);
// Evidence log, spell debuts, proof and report -------------------------------------------
run(`
chat={}; local realPrint=print; print=function(s) chat[#chat+1]=tostring(s) end
local function said(text) for _,line in ipairs(chat) do if line:find(text,1,true) then return true end end end
clock=1000; function time() return clock end
GetBuildInfo=function() return '1.60.1','12345','Dec 1 2026',16001 end
C_AddOns={GetAddOnMetadata=function(_,key) return key=='Version' and '0.12.0' or nil end}
C_Timer={After=function(_,fn) fn() end}
UISpecialFrames={}
-- Old versions: this one plus the two most recent others are kept.
EverfrostAccountDB={evidence={['0.1.0']={first=1},['0.2.0']={first=2},['0.3.0']={first=3},broken='x'}}
-- Holy Shield is left out of the spellbook until this character trains it below.
for index,s in ipairs(book) do if s.name=='Holy Shield' then table.remove(book,index); break end end
EverfrostDB={}; combat=false; fire('PLAYER_LOGIN')
local E=NS.Evidence; local cur=E.Current()
local store=EverfrostAccountDB.evidence
assert(E.version=='0.12.0' and cur.build=='1.60.1.12345' and cur.interface==16001)
assert(store['0.12.0']==cur and store['0.3.0'] and store['0.2.0'] and not store['0.1.0'] and not store.broken)
assert(cur.seen.login and cur.seen.specDetected and cur.seen.login.class=='PALADIN' and cur.seen.login.level==30)
-- The census lists real namespaces, absent ones and global types; it is taken once per build.
local census=cur.census
assert(census.build=='1.60.1.12345' and census.interface==16001)
assert(type(census.namespaces.C_Spell)=='table' and census.namespaces.C_ActionBar==false and census.globals.CreateFrame=='function' and census.globals.GetAddOnMetadata=='nil')
fire('SPELLS_CHANGED'); assert(cur.census==census)
-- The first scan only records what is already known: nothing debuts.
assert(EverfrostDB.seenSpells.Judgement and next(EverfrostDB.debuts)==nil and not said('New spell'))
-- Training one guide spell: announced with its hint, tagged NEW, checked against the bars.
C_ActionBar={FindSpellActionButtons=function(id) if id==20925 then return nil end; return {13} end}
book[#book+1]={id=20925,name='Holy Shield'}
fire('LEARNED_SPELL_IN_SKILL_LINE',20925,1,false)
assert(said('New spell: Holy Shield. Use as often as you can.') and said("Holy Shield isn't on your action bars"))
assert(EverfrostDB.debuts['Holy Shield']==3 and cur.seen.spellDebut.detail=='Holy Shield' and cur.seen.notOnBars)
-- Its ID is added to the census when Everfrost has none on record.
NS.baseIDs['Holy Shield']=nil; fire('SPELLS_CHANGED'); assert(census.spellIDs['Holy Shield']==20925); NS.baseIDs['Holy Shield']=20925
EverfrostDB.hud.preview=true; NS.UpdateHUD()
local tagged
for _,f in ipairs(frames) do local row=rawget(f,'row'); if row and row.key=='Holy Shield' and f:IsShown() then tagged=f end end
assert(tagged and tagged.row.debut and tagged.newText:IsShown() and tagged.newBack:IsShown())
assert(EverfrostFrame.caption.text=='New spell: Holy Shield. Hover its icon to see how it\\'s used.')
assert(cur.seen.hudPreview and cur.seen.layout_track)
-- A spell already on a bar says nothing more; a burst of several at once is a catch-up, not training.
chat={}
local fresh={}
for _,list in ipairs({NS.profiles.PALADIN[1].steps,NS.profiles.PALADIN[3].steps}) do
 for _,entry in ipairs(list) do
  if not EverfrostDB.seenSpells[entry.name] and not fresh[entry.name] and NS.baseIDs[entry.name] then fresh[entry.name]=true; book[#book+1]={id=NS.baseIDs[entry.name],name=entry.name} end
 end
end
local count=0; for _ in pairs(fresh) do count=count+1 end; assert(count>3)
fire('SPELLS_CHANGED'); assert(not said('New spell'))
for name in pairs(fresh) do assert(EverfrostDB.seenSpells[name] and not EverfrostDB.debuts[name]) end
-- In combat the HUD is witnessed; each fight counts the NEW tag down.
EverfrostDB.hud.preview=false
fire('PLAYER_REGEN_DISABLED'); assert(cur.seen.hudCombat and (cur.seen.nowGuide or cur.seen.nowAssist) and cur.seen.cooldownSweep)
assert(cur.seen.enemyCount or cur.seen.enemyUnknown)
fire('PLAYER_REGEN_ENABLED'); assert(EverfrostDB.debuts['Holy Shield']==2)
fire('PLAYER_REGEN_DISABLED'); fire('PLAYER_REGEN_ENABLED'); fire('PLAYER_REGEN_DISABLED'); fire('PLAYER_REGEN_ENABLED')
assert(EverfrostDB.debuts['Holy Shield']==nil and EverfrostFrame.caption.text=='')
-- Saved debuts are cleaned at login.
EverfrostDB.debuts={Good=2,Bad='x',Big=99,[3]=1}; fire('PLAYER_LOGIN')
assert(EverfrostDB.debuts.Good==2 and EverfrostDB.debuts.Big==3 and EverfrostDB.debuts.Bad==nil and EverfrostDB.debuts[3]==nil)
EverfrostDB.debuts={}
-- Guide spells the spellbook lists for a later level.
C_SpellBook.IsSpellKnown=function(id) return id~=999001 end
C_SpellBook.GetSpellBookItemLevelLearned=function(slot) return book[slot].level or 1 end
local later
for name in pairs(NS.SpellNames('PALADIN')) do if not EverfrostDB.seenSpells[name] and (not later or name<later) then later=name end end
assert(later,'a guide spell this character has not learned')
book[#book+1]={id=999001,name=later,level=44}
fire('SPELLS_CHANGED'); chat={}; SlashCmdList.EVERFROST('soon')
assert(NS.futureSpells[later].level==44 and not EverfrostDB.seenSpells[later])
assert(said('Coming up from your trainer: '..later..' (44).'))
C_SpellBook.IsSpellKnown=function() return true end; table.remove(book)
-- Errors in Everfrost's handlers are remembered, then passed on unchanged.
local plate=NS.Enemies.PlateAdded
NS.Enemies.PlateAdded=function() error('boom') end
local ok,err=pcall(dispatch,'NAME_PLATE_UNIT_ADDED','nameplate1')
NS.Enemies.PlateAdded=plate
assert(not ok and tostring(err):find('boom') and cur.errors.event.msg:find('boom') and E.ErrorCount()==1)
-- /everfrost proof lists what has been seen and what hasn't.
chat={}; SlashCmdList.EVERFROST('proof')
assert(said('Everfrost 0.12.0 has seen') and said('Loaded in the real client') and said('Not seen yet:') and said('1 Everfrost error recorded'))
-- /everfrost report: one plain line in Everfrost's own box, selected for copying.
SlashCmdList.EVERFROST('report')
local box=EverfrostReport; local line=box.edit.text
assert(box:IsShown() and box.parent==UIParent and line==cur.lastReport)
assert(line:find('Everfrost 0.12.0; client 1.60.1.12345 (16001); PALADIN tree 2 level 30',1,true))
assert(line:find('tree Protection',1,true) and line:find('layout track/kbm',1,true) and line:find('seen: login,',1,true) and line:find('errors: event x1: ',1,true))
-- Typing can't change it; Escape closes it; it is only added to UISpecialFrames once.
box.edit.text='changed'; box.edit.scripts.OnTextChanged(box.edit,true); assert(box.edit.text==line)
box.edit.scripts.OnEscapePressed(box.edit); assert(not box:IsShown())
SlashCmdList.EVERFROST('report'); local n=0; for _,name in ipairs(UISpecialFrames) do if name=='EverfrostReport' then n=n+1 end end; assert(n==1)
assert(cur.seen.report)
print=realPrint
print('Evidence: version log with old versions trimmed, census, spell debuts (chat, NEW tag, caption, action-bar check, fight countdown, catch-up bursts), coming-soon spells, error capture, proof and report box: passed')
`);
console.log('HUD checks passed. The Forever client, its secret-value rules and the look on screen still need in-game testing.');

local _, NS = ...
function NS.Public(value) return not (issecretvalue and issecretvalue(value)) end
-- Notes that something worked in the real client (Evidence.lua); harmless when it isn't loaded.
function NS.Witness(key, detail) if NS.Evidence then NS.Evidence.Witness(key, detail) end end
local function pack(...) return {n=select("#",...),...} end
local function call(fn, ...)
 if type(fn)~="function" then return nil end
 local result=pack(pcall(fn,...))
 if not result[1] then return nil end
 local values={}; for i=2,result.n do values[i-1]=result[i] end
 return values
end
NS.Call=call
function NS.SelectTree(points)
 local best,amount,tied=0,0,false
 for i=1,3 do
  local n=points[i] or 0
  if n>amount then best,amount,tied=i,n,false elseif n==amount and n>0 then tied=true end
 end
 if tied then return 0,"Hybrid" end
 if amount==0 then return 0,"Unspent" end
 return best,"Auto"
end
local function public(value,kind) return NS.Public(value) and type(value)==kind end
local function nonnegative(value)
 return public(value,"number") and value>=0 and value<math.huge and value==math.floor(value)
end
local function first(fn,...)
 local result=call(fn,...); return result and result[1]
end
local function traitPoints(api,group)
 local traits=C_Traits
 local configGetter=api.GetCombatConfigIDForSpecGroup
 local activeGetter=C_ClassTalents and C_ClassTalents.GetActiveConfigID
 if not traits or (type(configGetter)~="function" and type(activeGetter)~="function") then return nil,false end
 if type(traits.GetConfigInfo)~="function" or type(traits.GetGroupDisplayInfoByTreeID)~="function" or type(traits.GetGroupCurrencyInfo)~="function" then return nil,true end
 local configID
 if type(configGetter)=="function" then
  if not nonnegative(group) or group<1 then return nil,true end
  configID=first(configGetter,group)
 else configID=first(activeGetter) end
 if not nonnegative(configID) or configID<1 then return nil,true end
 -- Do not let an uncommitted respec change the active gear guide.
 if type(traits.ConfigHasStagedChanges)=="function" then
  local staged=first(traits.ConfigHasStagedChanges,configID)
  if not public(staged,"boolean") or staged then return nil,true end
 end
 local info=first(traits.GetConfigInfo,configID)
 if not public(info,"table") or not public(info.treeIDs,"table") then return nil,true end
 local selected
 for _,treeID in ipairs(info.treeIDs) do
  if not nonnegative(treeID) or treeID<1 then return nil,true end
  local display=first(traits.GetGroupDisplayInfoByTreeID,treeID)
  if not public(display,"table") then return nil,true end
  if #display==3 then
   -- Match the group order and currency field used by Forever's native headers.
   local ids,seen={},{}
   for index=1,3 do
    local groupInfo=display[index]
    if not public(groupInfo,"table") or not nonnegative(groupInfo.groupID) then return nil,true end
    local id=groupInfo.groupID
    if seen[id] then return nil,true end
    ids[index]=id; seen[id]=true
   end
   local currencies=first(traits.GetGroupCurrencyInfo,configID,ids)
   if not public(currencies,"table") then return nil,true end
   local totals={}
   for _,groupInfo in ipairs(currencies) do
    if not public(groupInfo,"table") or not nonnegative(groupInfo.traitNodeGroupID) then return nil,true end
    local id=groupInfo.traitNodeGroupID
    if seen[id] then
     if totals[id]~=nil or not public(groupInfo.currencyInfos,"table") then return nil,true end
     local currency=groupInfo.currencyInfos[1]
     if not public(currency,"table") or not nonnegative(currency.spent) then return nil,true end
     totals[id]=currency.spent
    end
   end
   local points={}
   for index,id in ipairs(ids) do
    -- Native headers display zero for a group omitted from a valid currency list.
    points[index]=totals[id] or 0
   end
   if selected then return nil,true end
   selected=points
  end
 end
 return selected,true
end
function NS.DetectSpec(class)
 if not NS.trees[class] then return 0,"Unsupported" end
 if InCombatLockdown and InCombatLockdown() then return 0,"Spec unavailable",false end
 local api=C_SpecializationInfo or {}
 local groupGetter=api.GetActiveSpecGroup or GetActiveTalentGroup
 local group=1
 if type(groupGetter)=="function" then group=first(groupGetter) end
 if not nonnegative(group) or group<1 then return 0,"Spec unavailable",false end
 local traitTotals,handled=traitPoints(api,group)
 if handled then
  if not traitTotals then return 0,"Spec unavailable",false,nil,"Trait currency" end
  local tree,status=NS.SelectTree(traitTotals)
  return tree,status,true,traitTotals,"Trait currency"
 end
 local points,hasPoints,count={},false,0
 for i=1,3 do
  local data=call(api.GetSpecializationInfo,i,false,false,nil,nil,group)
  local n=data and data[7]
  if not (NS.Public(n) and type(n)=="number") then
   data=call(GetTalentTabInfo,i,false,false,group)
   if data then n=type(data[1])=="number" and data[5] or data[3] end
  end
  if NS.Public(n) and type(n)=="number" and n>=0 and n<math.huge then points[i]=n; hasPoints=true; count=count+1 end
 end
 if hasPoints then
  local tree,status=NS.SelectTree(points)
  return tree,status,count==3,count==3 and points or nil,"Specialization points"
 end
 local active=call(api.GetSpecialization or GetSpecialization)
 local i=active and active[1]
 if NS.Public(i) and type(i)=="number" and NS.trees[class][i] then return i,"Auto",false,nil,"Active specialization" end
 return 0,"Spec unavailable",false
end
-- IDs localize names only; learned IDs and ranks are read from the spellbook.
NS.baseIDs={
 ["Blizzard"]=10,["Cone of Cold"]=120,["Shield Block"]=2565,
 ["Mutilate"]=1329,["Garrote"]=703,["Blade Flurry"]=13877,["Riposte"]=14251,
 ["Devouring Plague"]=2944,["Siphon Life"]=18265,
 ["Frost Shock"]=8056,["Flametongue Totem"]=8227,["Magma Totem"]=8190,
 ["Curse of the Elements"]=1490,["Curse of Recklessness"]=704,
 ["Seal of the Crusader"]=21082,["Holy Shock"]=20473,["Seal of Light"]=20165,
 ["Raptor Strike"]=2973,["Mongoose Bite"]=1495,["Disengage"]=781,
 ["Blast Wave"]=11113,["Slam"]=1464,["Death Wish"]=12292,
 ["Hemorrhage"]=16511,["Rupture"]=1943,["Holy Fire"]=14914,
 ["Prayer of Healing"]=596,["Holy Nova"]=15237,["Amplify Curse"]=18288,
 ["Soul Link"]=19028,["Conflagrate"]=17962,["Hellfire"]=1949,
 ["Insect Swarm"]=5570,["Swiftmend"]=18562,["Stormstrike"]=17364,
 ["Seal of Righteousness"]=21084,["Seal of Command"]=20375,["Judgement"]=20271,
 ["Consecration"]=26573,["Exorcism"]=879,["Holy Light"]=635,["Flash of Light"]=19750,
 ["Righteous Fury"]=25780,["Lay on Hands"]=633,["Purify"]=1152,
 ["Hunter's Mark"]=1130,["Serpent Sting"]=1978,["Auto Shot"]=75,["Arcane Shot"]=3044,
 ["Aimed Shot"]=19434,["Multi-Shot"]=2643,["Fireball"]=133,["Frostbolt"]=116,
 ["Fire Blast"]=2136,["Pyroblast"]=11366,["Arcane Missiles"]=5143,["Arcane Blast"]=30451,
 ["Ice Lance"]=30455,["Frost Nova"]=122,["Flamestrike"]=2120,["Arcane Explosion"]=1449,["Shoot"]=5019,
 ["Battle Shout"]=6673,["Charge"]=100,["Demoralizing Shout"]=1160,["Rend"]=772,
 ["Victory Rush"]=34428,["Overpower"]=7384,["Sunder Armor"]=7386,["Heroic Strike"]=78,
 ["Cleave"]=845,["Revenge"]=6572,["Thunder Clap"]=6343,["Defensive Stance"]=71,
 ["Stealth"]=1784,["Ambush"]=8676,["Backstab"]=53,["Sinister Strike"]=1752,
 ["Slice and Dice"]=5171,["Eviscerate"]=2098,["Power Word: Shield"]=17,["Smite"]=585,
 ["Mind Blast"]=8092,["Shadow Word: Pain"]=589,["Mind Flay"]=15407,["Heal"]=2054,
 ["Lesser Heal"]=2050,["Renew"]=139,["Flash Heal"]=2061,["Cure Disease"]=528,["Dispel Magic"]=527,
 ["Corruption"]=172,["Immolate"]=348,["Drain Life"]=689,["Shadow Bolt"]=686,
 ["Drain Soul"]=1120,["Rain of Fire"]=5740,["Searing Pain"]=5676,["Shadowburn"]=17877,
 ["Moonfire"]=8921,["Wrath"]=5176,["Cat Form"]=768,["Bear Form"]=5487,["Claw"]=1082,
 ["Shred"]=5221,["Rip"]=1079,["Enrage"]=5229,["Swipe"]=779,["Maul"]=6807,
 ["Rejuvenation"]=774,["Healing Touch"]=5185,["Regrowth"]=8936,
 ["Searing Totem"]=3599,["Lightning Bolt"]=403,["Flame Shock"]=8050,["Earth Shock"]=8042,
 ["Lightning Shield"]=324,["Healing Wave"]=331,["Lesser Healing Wave"]=8004,["Healing Stream Totem"]=5394,
 -- Level 31-60 additions.
 ["Hammer of Wrath"]=24275,["Explosive Trap"]=13813,["Volley"]=1510,["Scorch"]=2948,["Frostfire Bolt"]=44614,
 ["Ice Barrier"]=11426,["Mortal Strike"]=12294,["Sweeping Strikes"]=12328,["Whirlwind"]=1680,["Bloodthirst"]=23881,
 ["Shield Slam"]=23922,["Execute"]=5308,["Cheap Shot"]=1833,["Ghostly Strike"]=14278,["Penance"]=402174,
 ["Incinerate"]=29722,["Starfire"]=2912,["Hurricane"]=16914,["Ravage"]=6785,["Rake"]=1822,["Faerie Fire"]=770,
 ["Lacerate"]=33745,["Tranquility"]=740,["Innervate"]=29166,["Chain Lightning"]=421,["Water Shield"]=52127,
 ["Riptide"]=61295,["Chain Heal"]=1064,["Mana Tide Totem"]=16190,
 -- Defensive and utility track (Profiles.lua NS.utility).
 ["Hammer of Justice"]=853,["Divine Protection"]=498,["Blessing of Protection"]=1022,["Divine Shield"]=642,
 ["Shield Bash"]=72,["Pummel"]=6552,["Taunt"]=355,["Mocking Blow"]=694,["Challenging Shout"]=1161,
 ["Last Stand"]=12975,["Shield Wall"]=871,["Bash"]=5211,["Growl"]=6795,["Challenging Roar"]=5209,
 ["Barkskin"]=22812,["Frenzied Regeneration"]=22842,["Kick"]=1766,["Gouge"]=1776,["Evasion"]=5277,
 ["Vanish"]=1856,["Counterspell"]=2139,["Ice Block"]=11958,["Fade"]=586,["Psychic Scream"]=8122,
 ["Feign Death"]=5384,["Death Coil"]=6789,["Grounding Totem"]=8177,
 -- 24 November 2026 guide review (IDs from Icy Veins' Forever spell links; rank 1 where known).
 ["Presence of Mind"]=12043,["Arcane Wrath"]=1326079,["Cold Snap"]=12472,["Blink"]=1953,
 ["Shadow Word: Death"]=1309636,["Vampiric Embrace"]=15286,["Shadowform"]=15473,["Inner Focus"]=14751,
 ["Life Tap"]=1454,["Wrack"]=1316697,["Bane of Agony"]=11713,["Bane of Doom"]=603,["Bane of Havoc"]=1225228,
 ["Shadow Ward"]=6229,["Howl of Terror"]=5484,
 ["Holy Shield"]=20925,["Holy Wrath"]=2812,["Seal of Wisdom"]=20166,["Oath of Light"]=1328548,
 ["Seal of Fury"]=1311649,["Holy Strike"]=10333,["Light's Vigil"]=1310911,
 ["Hamstring"]=1715,["Berserker Rage"]=18499,["Concussion Blow"]=12809,["Intimidating Shout"]=5246,["Disarm"]=676,
 ["Reckless Swings"]=1329555,["Spearing Strike"]=1310222,
 ["Ferocious Bite"]=22568,["Demoralizing Roar"]=99,["Rebirth"]=20484,["Nature's Grasp"]=16689,["Wild Growth"]=408120,
 ["Primal Bite"]=407995,["Shifting Power"]=1322605,
 ["Immolation Trap"]=13795,["Rapid Fire"]=3045,["Bestial Wrath"]=19574,["Aspect of the Beast"]=13161,["Aspect of the Hawk"]=13165,
 ["Summon Hawk"]=1293241,["Strider Kick"]=1317257,
 ["Expose Armor"]=8647,["Cold Blood"]=14177,["Adrenaline Rush"]=13750,["Premeditation"]=14183,["Death Mark"]=1316709,
 ["Shank"]=1329549,["Blind"]=2094,
 ["Earthbind Totem"]=2484,["Nature's Swiftness"]=16188,["Lightning Mastery"]=16582,["Rage of the Farseer"]=425336,["Fire Nova"]=8349,
 -- 6 December 2026 guide review (rank 1).
 ["Inner Fire"]=588,["Greater Heal"]=2060,
}
-- Localized names never change during a session. Cache a class's map only once
-- every known ID has resolved, so late-loading spell data is still picked up.
local spellNameCache={}
function NS.SpellNames(class)
 if spellNameCache[class] then return spellNameCache[class] end
 local names,complete={},true
 local lists={NS.utility and NS.utility[class] or {}}
 for _,p in pairs(NS.profiles[class] or {}) do
  for _,list in ipairs({p.steps,p.healing or {},p.bear or {},p.caster or {},p.melee or {}}) do lists[#lists+1]=list end
 end
 for _,list in ipairs(lists) do
  do
   for _,entry in ipairs(list) do
    names[entry.name]=entry.name
    local id=NS.baseIDs[entry.name]
    if id then
     local info=call(C_Spell and C_Spell.GetSpellInfo,id); info=info and info[1]
     if info and NS.Public(info.name) and type(info.name)=="string" then names[info.name]=entry.name
     else complete=false end
    end
   end
  end
 end
 if complete then spellNameCache[class]=names end
 return names
end
function NS.SpellNamesReady(class) return spellNameCache[class]~=nil end
function NS.ScanSpells(class)
 if InCombatLockdown() then return nil,"Waiting for combat to end" end
 local api=C_SpellBook or {}
 if not (api.GetNumSpellBookSkillLines and api.GetSpellBookSkillLineInfo and api.GetSpellBookItemInfo) then return nil,"Spellbook API unavailable" end
 local names,known,future=NS.SpellNames(class),{},{}
 local count=call(api.GetNumSpellBookSkillLines)
 if not count or type(count[1])~="number" then return nil,"Spellbook not ready" end
 local bank=Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
 if not bank then return nil,"Spellbook bank unavailable" end
 for tab=1,count[1] do
  local line=call(api.GetSpellBookSkillLineInfo,tab); line=line and line[1]
  if line and line.itemIndexOffset and line.numSpellBookItems then
   for slot=line.itemIndexOffset+1,line.itemIndexOffset+line.numSpellBookItems do
    local item=call(api.GetSpellBookItemInfo,slot,bank); item=item and item[1]
    if item and NS.Public(item.spellID) and NS.Public(item.name) and item.spellID
     and NS.Public(item.isPassive) and NS.Public(item.isOffSpec) and not item.isPassive and not item.isOffSpec then
     local key=names[item.name]
     local learned=call(api.IsSpellKnown or IsPlayerSpell,item.spellID,bank); learned=learned and learned[1]
     -- A guide spell the spellbook lists but you haven't learned yet: kept for "coming soon".
     if key and NS.Public(learned) and learned==false then
      local due=call(api.GetSpellBookItemLevelLearned,slot,bank); due=due and due[1]
      if NS.Public(due) and type(due)=="number" and (not future[key] or due<future[key].level) then future[key]={id=item.spellID,level=due} end
     end
     if key and NS.Public(learned) and learned then
      local required=call(api.GetSpellBookItemLevelLearned,slot,bank); required=required and required[1]
      if not NS.Public(required) or type(required)~="number" then required=0 end
      local rank=NS.Public(item.subName) and type(item.subName)=="string" and tonumber(item.subName:match("(%d+)")) or 0
      local old=known[key]
      if not old or required>old.level or (required==old.level and rank>old.rank) then
       known[key]={id=item.spellID,name=item.name,icon=item.iconID,level=required,rank=rank}
      end
     end
    end
   end
  end
 end
 for key in pairs(known) do future[key]=nil end
 NS.futureSpells=future
 return known
end


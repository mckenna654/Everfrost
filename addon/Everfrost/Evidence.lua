local _, NS = ...
-- In-game evidence. Simulated tests can't see the game, and checking a release by hand takes a
-- 20-minute walkthrough (docs/INGAME_CHECKLIST.md). So Everfrost notes, quietly and once per
-- version, the first time each checklist behaviour actually happens in the real client, and
-- which game functions exist there. Nothing is sent anywhere: it stays in EverfrostAccountDB,
-- which the game writes to WTF/Account/<account>/SavedVariables/Everfrost.lua on logout or
-- /reload. scripts/evidence.cjs reads that file. /everfrost proof lists what has been seen,
-- /everfrost report builds a line a player can paste into a GitHub issue.
--
-- Only plain facts are kept: names, counts, booleans and whether a reading was secret. Secret
-- values are never stored, compared or branched on; they are counted as "secret".
local V={}
NS.Evidence=V

-- What can be witnessed, in checklist order. item is the docs/INGAME_CHECKLIST.md number.
V.items={
 {key="login",item=1,label="Loaded in the real client"},
 {key="hudPreview",item=2,label="HUD drawn out of combat (preview)"},
 {key="hudMoved",item=2,label="HUD dragged to a new place"},
 {key="specDetected",item=3,label="Talent tree detected from your talents"},
 {key="hudCombat",item=4,label="HUD drawn in combat"},
 {key="cooldownSweep",item=4,label="Cooldown handed to an icon"},
 {key="bagMark",item=5,label="Upgrade marked in your bags"},
 {key="questMark",item=7,label="Quest reward marked"},
 {key="vendorMark",item=8,label="Vendor item marked"},
 {key="rollNeed",item=10,label="Need ring on a loot roll"},
 {key="rollGreed",item=10,label="Greed ring on a loot roll"},
 {key="talentNext",item=15,label="NEXT talent highlight drawn"},
 {key="reminder",item=17,label="Missing-buff reminder shown"},
 {key="nowAssist",item=18,label="NOW from Blizzard's assistant (readable)"},
 {key="nowAssistSecret",item=18,label="NOW from Blizzard's assistant (kept secret)"},
 {key="nowGuide",item=18,label="NOW from the guide"},
 {key="upcoming",item=19,label="Upcoming icons in combat"},
 {key="enemyCount",item=20,label="Enemy count read in combat"},
 {key="enemyUnknown",item=20,label="Enemy count unknown (?) in combat"},
 {key="autoCleave",item=20,label="Automatic mode switched to cleave"},
 {key="autoAoe",item=20,label="Automatic mode switched to AoE"},
 {key="utilityRow",item=22,label="Defensive row in combat"},
 {key="layout_track",item=23,label="Sliding Track layout drawn"},
 {key="layout_classic",item=23,label="Classic layout drawn"},
 {key="layout_minimal",item=23,label="Minimal layout drawn"},
 {key="layout_tank",item=23,label="Tank layout drawn"},
 {key="padCombat",item=24,label="Controller layout in combat"},
 {key="deviceSwitch",item=24,label="Switched between controller and keyboard"},
 {key="gainText",item=26,label="Upgrade percentage on an item icon"},
 {key="placedPad",item=30,label="Controller HUD placed"},
 {key="placedKbm",item=30,label="Keyboard HUD placed"},
 {key="padTalent",item=31,label="NEXT talent highlight while using a controller"},
 {key="spellDebut",label="New spell introduced on the HUD"},
 {key="notOnBars",label="New spell found missing from your action bars"},
}
V.byKey={}
for _,entry in ipairs(V.items) do V.byKey[entry.key]=entry end

-- Game namespaces Everfrost uses: their whole function lists are recorded once per client
-- build, so tests can be checked against the real client instead of a hand-written guess.
V.namespaces={"C_AssistedCombat","C_ActionBar","C_ClassTalents","C_Container","C_GamePad","C_InputInterfaceStyle",
 "C_Item","C_SpecializationInfo","C_Spell","C_SpellBook","C_Timer","C_TooltipInfo","C_Traits","C_UnitAuras","C_AddOns"}
-- Plain global functions Everfrost calls.
V.globals={"CreateFrame","GetBuildInfo","GetTime","InCombatLockdown","issecretvalue","hooksecurefunc","UnitClass","UnitLevel",
 "UnitExists","UnitCanAttack","UnitIsDead","UnitPlayerControlled","UnitCreatureType","UnitAffectingCombat",
 "UnitThreatSituation","UnitIsUnit","IsInGroup","IsPlayerSpell","GetCursorPosition","GetInventoryItemLink",
 "GetContainerItemLink","GetContainerNumSlots","GetItemInfo","GetItemStats","GetLootRollItemInfo",
 "GetLootRollItemLink","GetMerchantItemLink","CanAffordMerchantItem","GetQuestItemLink","GetQuestLogItemLink",
 "GetSpecialization","GetActiveTalentGroup","GetTalentTabInfo","GetNumTalentTabs","GetNumTalents","GetTalentInfo",
 "GetAddOnMetadata","time","date"}

local state={class="",spec=0,level=0,device="kbm"}
local current
local function stamp() return type(time)=="function" and time() or 0 end
local function public(value,kind) return NS.Public(value) and (kind==nil or type(value)==kind) end
function V.Version()
 local get=C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
 local result=NS.Call(get,"Everfrost","Version")
 local version=result and result[1]
 return public(version,"string") and version~="" and version or "unknown"
end
-- The client's build and interface number, as the game reports them.
function V.Build()
 local result=NS.Call(GetBuildInfo)
 if not result then return nil,nil end
 local version,build,interface=result[1],result[2],result[4]
 local text=public(version,"string") and version or nil
 if text and public(build,"string") then text=text.."."..build end
 return text,public(interface,"number") and interface or nil
end
-- Called at login, once the saved variables exist.
function V.Start(version)
 if type(EverfrostAccountDB)~="table" then EverfrostAccountDB={} end
 local store=EverfrostAccountDB.evidence
 if type(store)~="table" then store={}; EverfrostAccountDB.evidence=store end
 version=version or V.Version()
 local entry=store[version]
 if type(entry)~="table" then entry={first=stamp()}; store[version]=entry end
 if type(entry.seen)~="table" then entry.seen={} end
 if type(entry.errors)~="table" then entry.errors={} end
 entry.build,entry.interface=V.Build()
 entry.last=stamp()
 current=entry; V.version=version
 -- This version and the two most recent others are kept; older ones are dropped.
 local versions={}
 for key,value in pairs(store) do
  if key~=version then
   if type(value)=="table" then versions[#versions+1]={key=key,first=tonumber(value.first) or 0} else store[key]=nil end
  end
 end
 table.sort(versions,function(a,b) return a.first>b.first end)
 for index=3,#versions do store[versions[index].key]=nil end
 return entry
end
function V.Current() return current end
-- Who is playing, so each record says on what it was seen.
function V.SetContext(class,spec,level,device)
 state.class,state.spec,state.level,state.device=class or state.class,spec or state.spec,level or state.level,device or state.device
end
-- The first time something is seen in this version; later sightings only add to the count.
function V.Witness(key,detail)
 if not current then return end
 local seen=current.seen[key]
 if seen then seen.n=(seen.n or 1)+1; return end
 current.seen[key]={t=stamp(),class=state.class,spec=state.spec,level=state.level,device=state.device,n=1,
  detail=type(detail)=="string" and detail or nil}
end
function V.Seen(key) return current~=nil and current.seen[key]~=nil end
-- An Everfrost error: where it happened and its first line, counted. The error still reaches
-- the game's own error display; this only remembers it for /everfrost proof and reports.
function V.Error(where,message)
 if not current then return end
 local text=tostring(message or "error"):match("^[^\n]*"):sub(1,200)
 local entry=current.errors[where]
 if entry then entry.n=(entry.n or 1)+1; return end
 current.errors[where]={msg=text,t=stamp(),n=1}
end
function V.ErrorCount()
 local n=0
 for _,entry in pairs(current and current.errors or {}) do n=n+(entry.n or 1) end
 return n
end
-- Runs fn and remembers any error under `where` before passing it on unchanged.
function V.Guard(where,fn,...)
 local ok,err=pcall(fn,...)
 if not ok then V.Error(where,err); error(err,0) end
end

-- Guide spells Everfrost has no ID on record for (the old /everfrost spellids step), added as
-- each character learns them.
local function addSpellIDs(census,known)
 for key,spell in pairs(known or {}) do
  if not NS.baseIDs[key] and type(spell)=="table" and public(spell.id,"number") then census.spellIDs[key]=spell.id end
 end
end
-- API census: once per client build, out of combat: every function in the game namespaces
-- Everfrost uses, the type of each global it calls, and whether Blizzard's assistant answers.
-- Later calls only add spell IDs. Returns true when a new census was taken.
function V.Census(known,force)
 if not current or (InCombatLockdown and InCombatLockdown()) then return false end
 local build=current.build or "unknown"
 if not force and type(current.census)=="table" and current.census.build==build then
  if type(current.census.spellIDs)~="table" then current.census.spellIDs={} end
  addSpellIDs(current.census,known)
  return false
 end
 local census={build=build,interface=current.interface,t=stamp(),namespaces={},globals={},spellIDs={}}
 for _,name in ipairs(V.namespaces) do
  local space=_G[name]
  if type(space)=="table" then
   local list={}
   for key,value in pairs(space) do if type(key)=="string" and type(value)=="function" then list[#list+1]=key end end
   table.sort(list)
   census.namespaces[name]=list
  else census.namespaces[name]=false end
 end
 for _,name in ipairs(V.globals) do census.globals[name]=type(_G[name]) end
 -- Blizzard's assistant: whether it answers for this character, and why not if it doesn't.
 local api=C_AssistedCombat
 local answer=api and NS.Call(api.IsAvailable)
 if answer then
  census.assistAvailable=public(answer[1],"boolean") and answer[1] or (public(answer[1]) and "other" or "secret")
  census.assistReason=public(answer[2],"string") and answer[2] or nil
 end
 addSpellIDs(census,known)
 current.census=census
 return true
end

-- What this version has seen and not seen, for /everfrost proof.
function V.Proof()
 local seen,missing={},{}
 for _,entry in ipairs(V.items) do
  if V.Seen(entry.key) then seen[#seen+1]=entry else missing[#missing+1]=entry end
 end
 return seen,missing
end
-- One line a player can paste into a GitHub issue. Plain text, no personal data: the
-- character's class, tree and level, the settings in use, what this version has seen and any
-- Everfrost errors. Readable as it is, so nothing needs decoding.
function V.ReportLine(extra)
 local parts={"Everfrost "..(V.version or V.Version())}
 local build,interface=V.Build()
 parts[#parts+1]="client "..(build or "?")..(interface and (" ("..interface..")") or "")
 parts[#parts+1]=state.class.." tree "..tostring(state.spec).." level "..tostring(state.level)
 for _,text in ipairs(extra or {}) do parts[#parts+1]=text end
 local keys={}
 for _,entry in ipairs(V.items) do if V.Seen(entry.key) then keys[#keys+1]=entry.key end end
 parts[#parts+1]="seen: "..(#keys>0 and table.concat(keys,",") or "none")
 local errors={}
 for where,entry in pairs(current and current.errors or {}) do errors[#errors+1]=where.." x"..(entry.n or 1)..": "..(entry.msg or "") end
 table.sort(errors)
 parts[#parts+1]="errors: "..(#errors>0 and table.concat(errors," | ") or "none")
 return table.concat(parts,"; ")
end

-- The report box: Everfrost's own small window on UIParent (never inside a game window), with
-- the line selected so Ctrl+C copies it. Escape closes it.
function V.ShowReport(line)
 local box=V.reportBox
 if not box then
  box=CreateFrame("Frame","EverfrostReport",UIParent,"BackdropTemplate")
  box:SetSize(460,170); box:SetPoint("CENTER",0,120); box:SetFrameStrata("DIALOG"); box:EnableMouse(true)
  box:SetClampedToScreen(true)
  if box.SetBackdrop then
   box:SetBackdrop({bgFile="Interface\\Tooltips\\UI-Tooltip-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",tile=true,tileSize=16,edgeSize=16,insets={left=4,right=4,top=4,bottom=4}})
   box:SetBackdropColor(0.055,0.05,0.04,0.98); box:SetBackdropBorderColor(0.65,0.6,0.46,1)
  end
  box.title=box:CreateFontString(nil,"OVERLAY","GameFontNormal"); box.title:SetPoint("TOPLEFT",14,-12)
  box.title:SetText("Everfrost report")
  box.help=box:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); box.help:SetPoint("TOPLEFT",14,-32)
  box.help:SetWidth(430); box.help:SetJustifyH("LEFT")
  box.help:SetText("Press Ctrl+C to copy, then paste it into a new issue at github.com/mckenna654/Everfrost/issues with a sentence about what looked wrong. On a controller, it is also saved for the next /reload.")
  local close=CreateFrame("Button",nil,box,"UIPanelCloseButton")
  close:SetSize(24,24); close:SetPoint("TOPRIGHT",-4,-4); close:SetScript("OnClick",function() box:Hide() end)
  local edit=CreateFrame("EditBox",nil,box)
  edit:SetMultiLine(true); edit:SetAutoFocus(false); edit:SetFontObject("ChatFontNormal")
  edit:SetPoint("TOPLEFT",18,-74); edit:SetPoint("BOTTOMRIGHT",-18,14)
  edit:SetScript("OnEscapePressed",function() box:Hide() end)
  -- Typing can't change the line: it is put back, selected, after any edit.
  edit:SetScript("OnTextChanged",function(self,user) if user then self:SetText(box.line or ""); self:HighlightText() end end)
  box.edit=edit
  if type(UISpecialFrames)=="table" then table.insert(UISpecialFrames,"EverfrostReport") end
  V.reportBox=box
 end
 box.line=line
 box.edit:SetText(line); box:Show(); box.edit:SetFocus(); box.edit:HighlightText()
 if current then current.lastReport=line end
 V.Witness("report")
 return box
end

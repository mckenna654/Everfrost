local _, NS = ...
local S={page="Guide"}
NS.Settings=S
local api,window,minimap
local function label(parent,value,size,x,y,width)
 local font=(size or 12)>=14 and "GameFontNormalLarge" or (size or 12)<=11 and "GameFontHighlightSmall" or "GameFontHighlight"
 local t=parent:CreateFontString(nil,"OVERLAY",font)
 t:SetPoint("TOPLEFT",x,y)
 t:SetJustifyH("LEFT"); t:SetJustifyV("TOP"); t:SetText(value)
 if width then t:SetWidth(width); t:SetWordWrap(true) end
 return t
end
local function button(parent,value,x,y,width,action)
 local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
 b:SetSize(width or 130,22); b:SetPoint("TOPLEFT",x,y); b:SetText(value)
 b:SetScript("OnClick",action); return b
end
-- Settings use quiet selectors for navigation and choices. Red buttons perform actions.
local function selector(parent,title,x,y,width,action,mark)
 local b=CreateFrame("Button",nil,parent)
 b:SetSize(width,26); b:SetPoint("TOPLEFT",x,y)
 b.edge=b:CreateTexture(nil,"BACKGROUND"); b.edge:SetAllPoints()
 b.edge:SetColorTexture(0.39,0.34,0.24,1)
 b.fill=b:CreateTexture(nil,"BORDER"); b.fill:SetPoint("TOPLEFT",1,-1); b.fill:SetPoint("BOTTOMRIGHT",-1,1)
 b.fill:SetColorTexture(0.12,0.12,0.13,1)
 b.label=b:CreateFontString(nil,"ARTWORK","GameFontHighlight")
 b.label:SetPoint("CENTER",mark and 6 or 0,0); b.label:SetTextColor(0.9,0.92,0.96)
 if mark then
  b.tick=b:CreateTexture(nil,"OVERLAY"); b.tick:SetSize(16,16); b.tick:SetPoint("LEFT",3,0)
  b.tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
 end
 b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
 function b:SetText(value) self.label:SetText(value) end
 b:SetText(title); b:SetScript("OnClick",action)
 return b
end
local function divider(parent,y)
 local line=parent:CreateTexture(nil,"BACKGROUND")
 line:SetPoint("TOPLEFT",0,y); line:SetSize(510,1); line:SetColorTexture(0.6,0.52,0.36,0.42)
end
local function hint(parent,x,y,width)
 local t=label(parent,"",11,x,y,width); t:SetTextColor(0.76,0.8,0.86)
 return t
end
local function check(parent,value,y,action,x,width)
 local b=CreateFrame("CheckButton",nil,parent,"UICheckButtonTemplate")
 b:SetSize(24,24); b:SetPoint("TOPLEFT",x or 0,y)
 b.label=label(b,value,12,26,-6,width or 480)
 b:SetScript("OnClick",function(self) action(self:GetChecked()==true) end)
 return b
end
local function command(value) api.Command(value) end
local function positionMinimap()
 if not minimap then return end
 local db=api.DB()
 local angle=db.minimapAngle
 if type(angle)~="number" or angle~=angle or angle==math.huge or angle==-math.huge then angle=225 end
 local width=Minimap:GetWidth()
 local radius=type(width)=="number" and width/2+10 or 80
 minimap:ClearAllPoints()
 minimap:SetPoint("CENTER",Minimap,"CENTER",math.cos(math.rad(angle))*radius,math.sin(math.rad(angle))*radius)
 minimap:SetShown(db.minimap~=false)
end
local function createMinimap()
 if not Minimap or minimap then return end
 minimap=CreateFrame("Button","EverfrostMinimapButton",Minimap)
 S.minimap=minimap
 minimap:SetSize(31,31); minimap:SetFrameStrata("MEDIUM"); minimap:SetFrameLevel(Minimap:GetFrameLevel()+5)
 minimap:RegisterForClicks("LeftButtonUp","RightButtonUp"); minimap:RegisterForDrag("LeftButton")
 minimap:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
 local icon=minimap:CreateTexture(nil,"BACKGROUND")
 icon:SetTexture("Interface\\AddOns\\Everfrost\\Media\\Icon.tga")
 icon:SetSize(20,20); icon:SetPoint("TOPLEFT",7,-5); icon:SetTexCoord(0.08,0.92,0.08,0.92)
 local border=minimap:CreateTexture(nil,"OVERLAY")
 border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder"); border:SetSize(54,54); border:SetPoint("TOPLEFT")
 minimap:SetScript("OnClick",function(_,mouse)
  if mouse=="RightButton" then command(api.DB().hidden and "show" or "hide") else S:Toggle() end
 end)
 minimap:SetScript("OnEnter",function(self)
  GameTooltip:SetOwner(self,"ANCHOR_LEFT"); GameTooltip:SetText("Everfrost",1,0.82,0)
  GameTooltip:AddLine("Left-click: settings",1,1,1)
  GameTooltip:AddLine("Right-click: show / hide HUD",0.8,0.8,0.8)
  GameTooltip:AddLine("Drag to move around the minimap",0.8,0.8,0.8); GameTooltip:Show()
 end)
 minimap:SetScript("OnLeave",function() GameTooltip:Hide() end)
 minimap:SetScript("OnDragStart",function(self)
  if InCombatLockdown() then return end
  GameTooltip:Hide()
  self:SetScript("OnUpdate",function()
   if InCombatLockdown() then self:SetScript("OnUpdate",nil); return end
   local x,y=GetCursorPosition(); local cx,cy=Minimap:GetCenter(); local scale=Minimap:GetEffectiveScale()
   if not (NS.Public(x) and NS.Public(y) and type(x)=="number" and type(y)=="number" and cx and cy and scale and scale>0) then return end
   x,y=x/scale-cx,y/scale-cy
   local angle
   if x>0 then angle=math.atan(y/x)
   elseif x<0 then angle=math.atan(y/x)+(y>=0 and math.pi or -math.pi)
   else angle=y>=0 and math.pi/2 or -math.pi/2 end
   api.DB().minimapAngle=math.deg(angle); positionMinimap()
  end)
 end)
 minimap:SetScript("OnDragStop",function(self) self:SetScript("OnUpdate",nil) end)
 minimap:SetScript("OnHide",function(self) self:SetScript("OnUpdate",nil); GameTooltip:Hide() end)
end
function S:Open()
 if not window then return end
 if InCombatLockdown() then print("|cffb8c6d9Everfrost:|r Open settings after combat."); return end
 api.CloseGuide(); self:Refresh(); window:Show(); window:Raise()
end
function S:Toggle()
 if window and window:IsShown() then window:Hide() else self:Open() end
end
local function registerSettings()
 local panel=CreateFrame("Frame","EverfrostOptionsPanel",UIParent)
 panel.name="Everfrost"; panel:Hide(); S.gamePanel=panel
 label(panel,"Everfrost",16,20,-20)
 label(panel,"Basic spell guides and gear priorities",12,20,-46,400)
 label(panel,"Configure guides, HUD layout and gear upgrade hints for this character.",11,20,-72,400)
 S.gameButton=button(panel,"Open Everfrost settings",20,-110,200,function() S:Open() end)
 label(panel,"You can also use /everfrost or the minimap button.",11,20,-148,400)
 if Settings and type(Settings.RegisterCanvasLayoutCategory)=="function" and type(Settings.RegisterAddOnCategory)=="function" then
  local result=NS.Call(Settings.RegisterCanvasLayoutCategory,panel,"Everfrost")
  if result and result[1] then NS.Call(Settings.RegisterAddOnCategory,result[1]); S.category=result[1]; return end
 end
 if type(InterfaceOptions_AddCategory)=="function" then NS.Call(InterfaceOptions_AddCategory,panel) end
end
local function pct(value) return string.format("%d%%",math.floor((value or 1)*100+0.5)) end
-- A weight as short as it can be written: 2.2, 0.06, 50.3, 12.
local function weightText(value)
 local text=string.format("%.2f",value or 0):gsub("%.?0+$","")
 return text=="" and "0" or text
end
local function available(control,on)
 control:SetEnabled(on)
 control.label:SetTextColor(on and 0.94 or 0.65,on and 0.95 or 0.68,on and 1 or 0.72)
end
local function choiceRow(row,current)
 for _,b in ipairs(row) do
  local active=b.value==current
  b.tick:SetShown(active)
  if active then
   b.edge:SetColorTexture(0.93,0.73,0.32,1); b.fill:SetColorTexture(0.28,0.19,0.08,1)
   b.label:SetTextColor(1,0.86,0.5)
  else
   b.edge:SetColorTexture(0.39,0.34,0.24,1); b.fill:SetColorTexture(0.12,0.12,0.13,1)
   b.label:SetTextColor(0.9,0.92,0.96)
  end
 end
end
local parentTab={Weights="Gear",Input="Panel",Detect="Guide"}
local function navigate(name)
 local leavingInput=S.page=="Input" and name~="Input"
 S.page=name
 if leavingInput then api.PlaceLayout(nil) end
 S:Refresh()
end
-- Only the two live lines need to change when the HUD updates during a fight.
function S.UpdateRotation(hud,mode,source)
 local guide=window.pages.Guide
 local active=NS.Modes and NS.Modes.label[mode or "single"] or "Single target"
 guide.modeNote:SetText(hud.mode=="auto" and (hud.autoDetect==false and "Single target (detection off)" or active) or ("Manual · "..active))
 local note
 if not source then note="No NOW spell to show yet."
 elseif hud.source=="guide" then note="Everfrost uses your guide for NOW."
 elseif source=="assist" then note="Blizzard is suggesting the NOW spell."
 else note="No Blizzard suggestion right now. Everfrost is using your guide." end
 guide.assistNote:SetText(note)
end
function S:Refresh()
 if not window or not api then return end
 local db=api.DB(); local state=api.State(); local hud=db.hud or {}
 local trees=NS.trees[state.class] or {}
 local active=trees[state.spec] or "Levelling"
 window.status:SetText("Level "..state.level.." "..state.className)
 window.active:SetText(active..(state.pending and " · Changes after combat" or db.spec~=nil and " · Manual guide" or " · Automatic"))
 for name,page in pairs(window.pages) do
  page:SetShown(name==self.page)
  local tab=window.tabs[name]
  if tab then tab:SetTabSelected(name==(parentTab[self.page] or self.page)) end
 end
 local guide=window.pages.Guide
 guide.picker:SetText((db.spec==nil and "Automatic" or trees[db.spec] or "Levelling").."  >")
 guide.detected:SetText("Detected: "..state.detected)
 guide.note:SetText((state.pending and "Until combat ends: " or db.spec==nil and "Following: " or "Using: ")..active)
 choiceRow(guide.modes,hud.mode)
 guide.role:SetShown(state.hasRole); guide.role:SetText("View: "..state.roleLabel)
 guide.assist:SetChecked(hud.source=="assist")
 S.UpdateRotation(hud,state.activeMode,state.nowSource)
 guide.updating=true; guide.upcoming:SetValue(hud.upcoming or 3); guide.updating=false
 guide.upcomingValue:SetText(tostring(hud.upcoming or 3))
 local utility=hud.utility=="on" and "On" or hud.utility=="off" and "Off" or ("Tanks only"..(state.tank and " (on)" or " (off)"))
 guide.utility:SetText("Defensive row: "..(hud.layout=="tank" and "On (Tank layout)" or utility))
 available(guide.utility,hud.layout~="tank")
 -- HUD
 local panel=window.pages.Panel
 local shown=state.panelShown; if shown==nil then shown=not db.hidden end
 panel.visible:SetChecked(shown); panel.locked:SetChecked(db.locked==true); panel.minimap:SetChecked(db.minimap~=false)
 panel.combatOnly:SetChecked(hud.combatOnly~=false); panel.preview:SetChecked(hud.preview==true)
 panel.animate:SetChecked(hud.animate~=false)
 choiceRow(panel.layouts,hud.layout)
 panel.layoutNote:SetText(NS.HUD and NS.HUD.layoutHelp[hud.layout] or "")
 panel.scaleLabel:SetText(state.layout=="pad" and "Size (controller)" or "Size (keyboard)")
 local scale=state.layoutScale or db.scale or 1
 panel.scale:SetText(pct(scale)); panel.opacity:SetText(pct(db.opacity))
 panel.updating=true
 panel.slider:SetValue(scale); panel.opacitySlider:SetValue((db.opacity or 1)*100)
 panel.updating=false
 -- Controller
 local input=window.pages.Input
 choiceRow(input.modes,hud.input)
 input.autoSwitch:SetChecked(hud.autoSwitch~=false)
 input.current:SetText("Using "..(state.layout=="pad" and "controller" or "keyboard and mouse")..
  (state.placing and " · Placing HUD" or hud.input=="custom" and " · Shared position" or hud.input~="auto" and " · Fixed" or hud.autoSwitch==false and " · Switching paused" or " · Automatic"))
 available(input.autoSwitch,hud.input=="auto")
 -- One position for both means there is only the keyboard position to place.
 local shared=hud.input=="custom"
 input.placeKbm:SetEnabled(state.placing~="kbm"); input.placePad:SetEnabled(not shared and state.placing~="pad")
 input.placeDone:SetEnabled(state.placing~=nil)
 input.placeNote:SetText(state.placing and "Drag the HUD with your mouse, then press Done."
  or shared and "Use Place keyboard HUD to move both layouts." or "")
 -- Detection
 local detect=window.pages.Detect
 detect.auto:SetChecked(hud.autoDetect~=false); detect.count:SetChecked(hud.enemyCount~=false)
 detect.title:SetText("Thresholds for "..active.." "..state.className)
 detect.updating=true
 detect.cleave:SetValue(state.cleave or 2); detect.aoe:SetValue(state.aoe or 3)
 detect.grace:SetValue(hud.grace or 1.5); detect.stale:SetValue(hud.stale or 5)
 detect.updating=false
 detect.cleaveValue:SetText(tostring(state.cleave or 2)); detect.aoeValue:SetText(tostring(state.aoe or 3))
 detect.graceValue:SetText(string.format("%.1fs",hud.grace or 1.5)); detect.staleValue:SetText(string.format("%ds",hud.stale or 5))
 -- Gear
 local gear=window.pages.Gear
 gear.enabled:SetChecked(db.gear~=false)
 gear.levelNote:SetShown(state.level<(NS.gearMinLevel or 10))
 gear.priorityTitle:SetText(state.gearTitle or "Current stat priority")
 gear.priority:SetText(state.priority or state.gearReason or "Choose a specialisation or spend talent points to score gear.")
 gear.source:SetText(state.gearSource and (state.gearSource..".") or "")
 gear.empty:SetText(state.emptySlots or "")
 gear.rescan:SetEnabled(not InCombatLockdown())
 available(gear.weights,state.gearProfile~=nil)
 -- Stat weights: the active profile's numbers, yours in gold.
 local weights=window.pages.Weights
 local p=state.gearProfile
 weights.profile=p
 local base=p and (p.base or p)
 local changed=0
 for _,row in ipairs(weights.rows) do
  row.box:SetShown(p~=nil); row.label:SetShown(p~=nil)
  if p then
   local value=NS.GearWeight(p,row.key)
   local mine=math.abs(value-NS.GearWeight(base,row.key))>1e-9
   if mine then changed=changed+1; row.label:SetTextColor(1,0.82,0) else row.label:SetTextColor(1,1,1) end
   -- Never overwrite a number while it is being typed.
   if not row.box:HasFocus() then row.box:SetText(weightText(value)) end
  end
 end
 if p then
  weights.title:SetText("Stat weights: "..(p.starter and (state.className.." starter (levels 1-9)") or ((p.specName or "")..(p.focusLabel and (" / "..p.focusLabel) or ""))))
  local origin=base.sim and ("Defaults: "..NS.gearWeightSource.name.." simulator, "..base.sim.." preset ("..NS.gearWeightSource.url.."). Level 60 with levelling allowances.")
   or base.starter and "Defaults: an Everfrost starter estimate from your class's usual stats."
   or "Defaults: an Everfrost estimate from the Icy Veins stat order. No simulator publishes weights for this spec yet."
  weights.source:SetText(origin)
  weights.changed:SetText(changed==0 and "Using the defaults." or (changed.." changed (gold). Reset brings back the defaults."))
 else
  weights.title:SetText("Stat weights")
  weights.source:SetText(state.gearReason or "Choose a specialisation or spend talent points to score gear.")
  weights.changed:SetText("")
 end
 weights.reset:SetEnabled(p~=nil and changed>0)
 local choices=NS.GearFocusChoices and NS.GearFocusChoices(state.class,state.gearSpec or 0)
 gear.focus:SetShown(choices~=nil and #choices>1)
 if choices and #choices>1 then
  local current=type(db.gearFocus)=="table" and db.gearFocus[state.class..tostring(state.gearSpec)] or nil
  local labelText=choices[1].label
  for _,choice in ipairs(choices) do if choice.key==current then labelText=choice.label end end
  gear.focus:SetText("Scoring: "..labelText)
 end
 -- Talents
 local talents=window.pages.Talents
 talents.enabled:SetChecked(db.talents~=false)
 local plan=db.talents~=false and NS.Talents and NS.Talents.Preview(5)
 talents.title:SetText(plan and plan.title or "Talent guide")
 local fallback=NS.Talents and NS.Talents.state and "Open the talent window outside combat to read your talents."
  or "Choose a specialisation or spend a talent point to see the build."
 talents.summary:SetText(db.talents==false and "Talent highlights are off." or plan and plan.pick or state.talents or fallback)
 talents.detail:SetText(plan and plan.detail or "")
 talents.heading:SetShown(plan and #plan.rows>0 or false)
 for index,row in ipairs(talents.rows) do
  local pick=plan and plan.rows[index]
  row.name:SetText(pick and pick.name or "")
  row.level:SetText(pick and pick.level or "")
 end
 positionMinimap()
end
local function slider(parent,title,x,y,low,high,step,lowText,highText,onChange)
 local caption=label(parent,title,12,x,y)
 local s=CreateFrame("Slider",nil,parent,"UISliderTemplateWithLabels")
 s:SetPoint("TOPLEFT",x+150,y+4); s:SetSize(260,16)
 s:SetOrientation("HORIZONTAL"); s:SetMinMaxValues(low,high)
 s:SetValueStep(step); s:SetObeyStepOnDrag(true)
 s.Text:Hide(); s.Low:SetText(lowText); s.High:SetText(highText)
 s:SetScript("OnValueChanged",function(_,value) if not parent.updating then onChange(value) end end)
 local value=label(parent,"",12,x+430,y,80); value:SetJustifyH("RIGHT"); value:SetTextColor(0.62,0.86,1)
 return s,value,caption
end
local function choices(parent,y,list,action,width)
 local row={}
 for index,entry in ipairs(list) do
  local b=selector(parent,entry[2],(index-1)*(width+6),y,width,function() action(entry[1]) end,true)
  b.value=entry[1]; row[index]=b
 end
 return row
end
local function hudSet(key,value) api.DB().hud[key]=value; api.Redraw() end
function NS.CreateSettings(controller)
 api=controller
 if window then S:Refresh(); return end
 window=CreateFrame("Frame","EverfrostSettingsWindow",UIParent,"DefaultPanelTemplate")
 S.window=window
 window:SetSize(560,430); window:SetPoint("CENTER"); window:SetFrameStrata("DIALOG")
 window:SetClampedToScreen(true); window:SetMovable(true); window:EnableMouse(true)
 window.TitleContainer.TitleText:SetText("Everfrost Settings")
 window:Hide()
 -- The HUD shows while settings are open, so changes can be seen as they're made.
 window:SetScript("OnShow",function() if NS.UpdateHUD then NS.UpdateHUD() end end)
 -- Closing the window ends any layout placing, so the HUD goes back to following the device in use.
 window:SetScript("OnHide",function()
  api.CloseGuide()
  if api.PlaceLayout then api.PlaceLayout(nil) end
  if NS.UpdateHUD then NS.UpdateHUD() end
 end)
 local drag=CreateFrame("Frame",nil,window)
 drag:SetPoint("TOPLEFT",8,-1); drag:SetPoint("TOPRIGHT",-30,-1); drag:SetHeight(24)
 drag:EnableMouse(true); drag:RegisterForDrag("LeftButton")
 drag:SetScript("OnDragStart",function() window:StartMoving() end)
 drag:SetScript("OnDragStop",function() window:StopMovingOrSizing() end)
 local close=CreateFrame("Button",nil,window,"UIPanelCloseButton")
 close:SetPoint("TOPRIGHT",-2,-1); close:SetScript("OnClick",function() window:Hide() end)
 window.close=close; window.pages={}; window.tabs={}
 window.inset=CreateFrame("Frame",nil,window,"InsetFrameTemplate")
 window.inset:SetPoint("TOPLEFT",8,-62); window.inset:SetPoint("BOTTOMRIGHT",-8,30)
 local pages={{"Guide","Rotation"},{"Panel","HUD"},{"Gear","Gear & Loot"},{"Talents","Talents"},
  {"Input","Controller and keyboard"},{"Detect","Enemy detection"},{"Weights","Stat weights"}}
 for index,entry in ipairs(pages) do
  local name=entry[1]
  if not parentTab[name] then
   local tab=CreateFrame("Button",nil,window,"TabSystemButtonArtTemplate")
   tab.isTabOnTop=true; tab:HandleRotation(); tab:SetSize(130,28); tab:SetTabHeight(28)
   tab:SetPoint("TOPLEFT",14+(index-1)*134,-34); tab:SetText(entry[2])
   tab:SetScript("OnClick",function() navigate(name) end); window.tabs[name]=tab
  end
  local page=CreateFrame("Frame",nil,window.inset)
  page:SetPoint("TOPLEFT",16,-14); page:SetSize(510,310)
  window.pages[name]=page
 end
 -- Rotation. The HUD and settings open the same single-choice menu.
 local guide=window.pages.Guide
 label(guide,"Active guide",14,0,-4)
 guide.picker=selector(guide,"",310,0,200,function() api.OpenGuide(guide.picker) end)
 guide.detected=hint(guide,0,-34,264)
 guide.note=hint(guide,268,-34,242); guide.note:SetJustifyH("RIGHT"); guide.note:SetTextColor(0.62,0.86,1)
 divider(guide,-58)
 label(guide,"Target mode",14,0,-70)
 guide.modeNote=hint(guide,185,-72,325); guide.modeNote:SetJustifyH("RIGHT"); guide.modeNote:SetTextColor(0.62,0.86,1)
 guide.modes=choices(guide,-96,{{"auto","Automatic"},{"single","Single"},{"cleave","Cleave"},{"aoe","AoE"}},api.SetMode,123)
 guide.detection=selector(guide,"Enemy detection  >",0,-130,176,function() navigate("Detect") end)
 divider(guide,-166)
 guide.assist=check(guide,"Use Blizzard's rotation assistant when available",-175,function(on) hudSet("source",on and "assist" or "guide") end)
 guide.assistNote=hint(guide,0,0,480)
 guide.assistNote:ClearAllPoints(); guide.assistNote:SetPoint("TOPLEFT",guide.assist.label,"BOTTOMLEFT",0,-5)
 guide.upcoming,guide.upcomingValue=slider(guide,"Guide priorities",0,-236,0,6,1,"0","6",function(value) hudSet("upcoming",math.floor(value+0.5)) end)
 guide.utility=selector(guide,"Defensive row",0,-277,250,function()
  local hud=api.DB().hud
  hudSet("utility",hud.utility=="auto" and "on" or hud.utility=="on" and "off" or "auto")
 end)
 guide.utility:SetScript("OnEnter",function(self)
  GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:SetText("Defensive and utility row",1,1,1)
  GameTooltip:AddLine("Interrupts, taunts and defensive cooldowns you've learned, apart from the damage track. Everfrost can't see how much danger you're in, so these show as available, and big cooldowns are marked situational.",0.8,0.8,0.8,true)
  GameTooltip:Show()
 end)
 guide.utility:SetScript("OnLeave",function() GameTooltip:Hide() end)
 guide.role=selector(guide,"View",260,-277,250,function() api.ToggleRole() end)
 -- HUD: layout and look.
 local panel=window.pages.Panel
 label(panel,"HUD layout",14,0,0)
 panel.layouts=choices(panel,-25,{{"track","Sliding Track"},{"classic","Classic"},{"minimal","Minimal"},{"tank","Tank"}},function(layout) hudSet("layout",layout) end,123)
 panel.layoutNote=hint(panel,0,-58,500)
 divider(panel,-80)
 panel.visible=check(panel,"Show the HUD",-88,function(on) command(on and "show" or "hide") end,0,224)
 panel.combatOnly=check(panel,"Combat only (plus reminders)",-115,function(on) hudSet("combatOnly",on) end,0,224)
 panel.preview=check(panel,"Preview out of combat",-142,function(on) hudSet("preview",on) end,0,224)
 panel.locked=check(panel,"Lock position",-88,function(on) command(on and "lock" or "unlock") end,262,220)
 panel.animate=check(panel,"Animate spell changes",-115,function(on) hudSet("animate",on) end,262,220)
 panel.minimap=check(panel,"Show minimap button",-142,function(on) command(on and "minimap on" or "minimap off") end,262,220)
 divider(panel,-177)
 panel.slider,panel.scale,panel.scaleLabel=slider(panel,"Size",0,-195,0.6,2,0.1,"60%","200%",function(value) command("scale "..string.format("%.1f",value)) end)
 panel.opacitySlider,panel.opacity=slider(panel,"Opacity",0,-234,10,100,5,"10%","100%",function(value) command("opacity "..math.floor(value+0.5)) end)
 panel.input=selector(panel,"Controller and keyboard  >",0,-277,196,function() navigate("Input") end)
 panel.reset=button(panel,"Reset size & position",204,-279,156,function() command("reset") end)
 panel.resetAll=button(panel,"Reset HUD settings",368,-279,142,api.ResetHUD)
 local input=window.pages.Input
 label(input,"Controller and keyboard",14,0,-4)
 input.back=selector(input,"<  Back to HUD",370,0,140,function() navigate("Panel") end)
 input.modes=choices(input,-40,{{"auto","Automatic"},{"pad","Controller"},{"kbm","Keyboard"},{"custom","One position"}},function(mode) command("input "..mode) end,123)
 input.autoSwitch=check(input,"Switch when the game changes input style",-75,function(on) hudSet("autoSwitch",on) end)
 input.current=label(input,"",12,0,-108,500); input.current:SetTextColor(0.62,0.86,1)
 divider(input,-137)
 label(input,"Position each layout",14,0,-151)
 label(input,"Choose a layout and drag it with your mouse. Each saves its own position and size. Press Done or leave this page to finish.",11,0,-175,500):SetTextColor(0.76,0.8,0.86)
 input.placeKbm=button(input,"Place keyboard HUD",0,-212,180,function() api.PlaceLayout("kbm"); S:Refresh() end)
 input.placePad=button(input,"Place controller HUD",188,-212,180,function() api.PlaceLayout("pad"); S:Refresh() end)
 input.placeDone=button(input,"Done",376,-212,134,function() api.PlaceLayout(nil); S:Refresh() end)
 input.placeNote=label(input,"",11,0,-244,500); input.placeNote:SetTextColor(1,0.82,0)
 input.reset=button(input,"Reset this layout's size & position",0,-279,250,function() command("reset") end)
 local detect=window.pages.Detect
 label(detect,"Enemy detection",14,0,-4)
 detect.back=selector(detect,"<  Back to Rotation",340,0,170,function() navigate("Guide") end)
 detect.auto=check(detect,"Detect single target, cleave and AoE in automatic mode",-34,function(on) hudSet("autoDetect",on) end)
 detect.count=check(detect,"Show the estimated enemy count",-60,function(on) hudSet("enemyCount",on) end)
 detect.title=label(detect,"",12,0,-100,500); detect.title:SetTextColor(1,0.82,0)
 local function threshold(field,value)
  local db=api.DB(); local key=api.State().specKey
  db.hud.thresholds=db.hud.thresholds or {}
  local t=db.hud.thresholds[key] or {}
  t[field]=math.floor(value+0.5); db.hud.thresholds[key]=t; api.Redraw()
 end
 detect.cleave,detect.cleaveValue=slider(detect,"Cleave from",0,-129,2,5,1,"2","5",function(value) threshold("cleave",value) end)
 detect.aoe,detect.aoeValue=slider(detect,"AoE from",0,-164,2,8,1,"2","8",function(value) threshold("aoe",value) end)
 detect.grace,detect.graceValue=slider(detect,"Step-down delay",0,-199,0,5,0.5,"0s","5s",function(value) hudSet("grace",value) end)
 detect.stale,detect.staleValue=slider(detect,"Forget unseen after",0,-234,1,15,1,"1s","15s",function(value) hudSet("stale",value) end)
 label(detect,"Turn on enemy nameplates for a better estimate. If the count is unavailable, the HUD shows ? and uses single target. Choose a manual mode to override it.",11,0,-269,510):SetTextColor(0.76,0.8,0.86)
 -- Gear
 local gear=window.pages.Gear
 label(gear,"Gear upgrades",14,0,0)
 gear.enabled=check(gear,"Highlight upgrades in bags, rolls, quest rewards and shops",-27,function(on) command(on and "gear on" or "gear off") end)
 label(gear,"Green shows an upgrade. UP uses estimated weights. NEW means there is no meaningful score to compare. You choose what to equip or roll on.",11,0,-59,510):SetTextColor(0.76,0.8,0.86)
 divider(gear,-100)
 gear.priorityTitle=label(gear,"Current stat priority",14,0,-113,510)
 gear.priority=label(gear,"",12,0,-141,510)
 gear.source=hint(gear,0,-194,510)
 gear.levelNote=hint(gear,0,-214,510); gear.levelNote:SetText(NS.gearLevelNote)
 gear.empty=label(gear,"",12,0,-251,510); gear.empty:SetTextColor(1,0.82,0)
 gear.rescan=button(gear,"Rescan bags",0,-279,124,function() command("refresh") end)
 gear.rescan:SetScript("OnEnter",function(self)
  GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:SetText("Rescan bags",1,1,1)
  GameTooltip:AddLine("Refresh gear comparisons outside combat. Scores are estimates; check item effects and group loot rules.",0.8,0.8,0.8,true)
  GameTooltip:Show()
 end)
 gear.rescan:SetScript("OnLeave",function() GameTooltip:Hide() end)
 gear.focus=selector(gear,"Scoring",134,-277,240,function()
  local state=api.State(); local db=api.DB()
  local list=NS.GearFocusChoices and NS.GearFocusChoices(state.class,state.gearSpec or 0)
  if not list or #list<2 then return end
  local key=state.class..tostring(state.gearSpec)
  db.gearFocus=type(db.gearFocus)=="table" and db.gearFocus or {}
  local current,nextKey=db.gearFocus[key],list[1].key
  for index,choice in ipairs(list) do if choice.key==current then nextKey=list[index%#list+1].key end end
  if current==nil then nextKey=list[2].key end
  db.gearFocus[key]=nextKey
  command("refresh")
 end)
 gear.weights=selector(gear,"Stat weights  >",384,-277,126,function() navigate("Weights") end)
 gear.weights:SetScript("OnEnter",function(self)
  GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:SetText("Stat weights",1,1,1)
  GameTooltip:AddLine("See the value Everfrost gives each stat for your spec, where the numbers come from, and change any of them.",0.8,0.8,0.8,true)
  GameTooltip:Show()
 end)
 gear.weights:SetScript("OnLeave",function() GameTooltip:Hide() end)
 -- Stat weights: a page of Gear & Loot, reached from its button rather than a tab.
 local weights=window.pages.Weights
 weights.title=label(weights,"Stat weights",14,0,0)
 weights.source=label(weights,"",11,0,-22,500); weights.source:SetTextColor(0.8,0.8,0.8)
 weights.rows={}
 local function commit(row)
  local p=weights.profile
  if not p then return end
  local text=row.box:GetText()
  local value=type(text)=="string" and tonumber((text:gsub(",","."))) or nil
  -- Anything that isn't a number from 0 to the limit is dropped and the old value comes back.
  if value then NS.GearSetWeight(p,row.key,value) end
  S:Refresh()
 end
 for index,entry in ipairs(NS.gearWeightRows or {}) do
  local column,line=math.floor((index-1)/7),(index-1)%7
  local x,y=column*172,-58-line*24
  local row={key=entry[1]}
  row.label=label(weights,entry[2],12,x,y-4,118)
  local box=CreateFrame("EditBox",nil,weights,"InputBoxTemplate")
  box:SetSize(42,20); box:SetPoint("TOPLEFT",x+124,y); box:SetAutoFocus(false); box:SetMaxLetters(6)
  box:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
  box:SetScript("OnEscapePressed",function(self) row.cancelled=true; self:ClearFocus() end)
  box:SetScript("OnEditFocusLost",function()
   if row.cancelled then row.cancelled=nil; S:Refresh() else commit(row) end
  end)
  row.box=box; weights.rows[index]=row
 end
 label(weights,"Values apply per point or per 1% where marked. Press Enter to save a weight or set it to 0 to ignore that stat.",11,0,-230,500):SetTextColor(0.8,0.8,0.8)
 weights.changed=label(weights,"",11,0,-262,500); weights.changed:SetTextColor(1,0.82,0)
 weights.reset=button(weights,"Reset to defaults",0,-284,150,function()
  if weights.profile then NS.GearResetWeights(weights.profile) end
  S:Refresh()
 end)
 weights.back=selector(weights,"<  Back to Gear & Loot",160,-282,180,function() navigate("Gear") end)
 -- Talents
 local talents=window.pages.Talents
 talents.enabled=check(talents,"Highlight the next talent in the Icy Veins build",0,function(on) command(on and "talents on" or "talents off") end)
 divider(talents,-36)
 talents.title=label(talents,"",14,0,-50,510)
 talents.summary=label(talents,"",12,0,-77,510); talents.summary:SetTextColor(0.62,0.86,1)
 talents.detail=hint(talents,0,-100,510)
 talents.heading=label(talents,"Remaining guide picks",14,0,-146,510)
 talents.rows={}
 for i=1,5 do
  local y=-174-(i-1)*26
  local row={name=label(talents,"",12,0,y,320),level=hint(talents,326,y,184)}
  row.level:SetJustifyH("RIGHT"); talents.rows[i]=row
 end
 window.status=hint(window,16,-409,190)
 window.active=hint(window,206,-409,338); window.active:SetJustifyH("RIGHT"); window.active:SetTextColor(0.62,0.86,1)
 -- Escape closes it. Only the entry is added: assigning the global itself from addon code would
 -- taint the list the game reads whenever it closes windows, the controller's B button included.
 if type(UISpecialFrames)=="table" then table.insert(UISpecialFrames,"EverfrostSettingsWindow") end
 createMinimap(); registerSettings(); S:Refresh()
end

A.editor:Hide(); A.Initialize()
local oldMythic,oldChallenge=C_MythicPlus,C_ChallengeMode
local season,active,ready=42,true,true
local maps={108,101,106,103,102,107,104,105}
local requests=0
C_MythicPlus={
 GetCurrentSeason=function() return season end,
 IsMythicPlusActive=function() return active end,
 RequestMapInfo=function() requests=requests+1 end,
}
C_ChallengeMode={
 GetMapTable=function() return ready and maps or {} end,
 GetMapUIInfo=function(id) return 'Dungeon Test '..id,id,1800,1000+id,2000+id end,
}
local function refresh() A.RefreshSeasonDungeons() end
local function open(index,isNew)
 A.editor:Hide(); A.Activate('application'); A.panel:Show(); A.OpenEditor(index or 1,isNew)
 return A.editor
end
A.RequestSeasonDungeons()
assert(requests==1 and A.seasonID==42 and #A.seasonDungeons==8)
assert(A.seasonDungeons[1].id==101 and A.seasonDungeons[8].id==108)
assert(A.seasonDungeons[1].texture==1101 and A.seasonDungeons[1].short=='DT1')
assert(A.DungeonInitials('Mists of Tirna Scithe')=='MOTS')
assert(A.DungeonInitials('École des ombres')=='ÉDO')
local p=A.Get('application',1)
local savedNote=p.note
local e=open()
assert(e.dungeonPicker:IsShown() and e:GetHeight()==464 and e.bodyHolder:GetHeight()==148)
assert(not rawget(e,'resizeGrip'))
local buttons=e.dungeonPicker.buttons
assert(#buttons==8)
for i,b in ipairs(buttons) do
 assert(b.point[1]=='TOPLEFT' and b.point[2]==11+((i-1)%4)*60)
 assert(b.point[3]==-24-math.floor((i-1)/4)*54)
 assert(b.text.point[1]=='BOTTOMRIGHT' and b.text.fontFlags=='THICKOUTLINE')
 assert(not b.selected)
 assert(not b.checkBadge:IsShown() and not b.selectionGlow:IsShown() and not b.flash:IsShown())
end
buttons[1].scripts.OnClick(); buttons[8].scripts.OnClick()
assert(buttons[1].selected and buttons[8].selected and not p.dungeonTags)
assert(buttons[1].checkBadge:IsShown() and buttons[1].selectionGlow:IsShown())
assert(buttons[1].flash:IsShown() and buttons[1].pulse.playing)
buttons[1].pulse:Stop(); buttons[1].pulse.scripts.OnFinished()
assert(not buttons[1].flash:IsShown() and buttons[1].selectionGlow:IsShown())
buttons[8].scripts.OnClick()
assert(not buttons[8].checkBadge:IsShown() and not buttons[8].selectionGlow:IsShown())
assert(not buttons[8].flash:IsShown() and not buttons[8].pulse.playing)
e:Hide(); e=open()
assert(not buttons[1].selected and not p.dungeonTags and p.note==savedNote)
buttons[1].scripts.OnClick(); buttons[2].scripts.OnClick()
e.bodyBox:SetText('a clean note')
A.SaveEditor()
assert(p.note=='a clean note' and p.dungeonTags.seasonID==42)
assert(#p.dungeonTags.maps==2 and p.dungeonTags.maps[1]==101 and p.dungeonTags.maps[2]==102)
local row=A.panels.application.rows[1]
local badges=row.dungeonBadges
assert(#badges==2 and badges[1]:IsShown() and badges[2]:IsShown())
assert(badges[1].point[1]=='CENTER' and badges[1].point[2]==row and badges[1].point[3]=='TOPLEFT')
assert(badges[1].point[4]==28 and badges[1].point[5]==0)
assert(badges[2].point[4]==62 and badges[1]:GetFrameLevel()>row:GetFrameLevel())
assert(row.point[3]==-16 and row.body.point[3]==-25)
assert(badges[1].text.point[1]=='BOTTOMRIGHT' and badges[1].text.point[3]==-1)
assert(not badges[1].scripts.OnClick and not badges[1].scripts.OnMouseDown and not badges[1].scripts.OnLeave)
assert(not badges[1].picker and not badges[1].highlight:IsShown())
local tooltip=A.GetTooltip()
local previousSetText=tooltip.SetText
tooltip.SetText=function() error('Passive dungeon badges must never show a tooltip') end
tooltip:Show(); badges[1].scripts.OnEnter()
assert(not tooltip:IsShown() and not badges[1].highlight:IsShown() and not e:IsShown())
tooltip.SetText=previousSetText
A.Initialize(); assert(A.Get('application',1).dungeonTags==p.dungeonTags)
e=open(); assert(buttons[1].selected and buttons[2].selected)
assert(buttons[1].checkBadge:IsShown() and buttons[1].selectionGlow:IsShown() and not buttons[1].flash:IsShown())
local originalSelection=e.dungeonSelection
e.bodyBox:SetText('unsaved working draft'); e.bodyBox:SetFocus()
A.SetTheme('modern'); A.SetLanguage('tr')
assert(e.dungeonSelection==originalSelection and e.bodyBox:GetText()=='unsaved working draft' and e.bodyBox:HasFocus())
assert(buttons[1].selected and buttons[2].selected)
A.SetLanguage('en'); A.SetTheme('classic')
buttons[1].scripts.OnClick(); A.SaveEditor()
assert(#p.dungeonTags.maps==1 and p.dungeonTags.maps[1]==102 and p.note=='unsaved working draft')
assert(badges[1]:IsShown() and not badges[2]:IsShown())
e=open(); buttons[2].scripts.OnClick(); A.SaveEditor()
assert(not p.dungeonTags and not badges[1]:IsShown() and row.point[3]==0 and row.body.point[3]==-16)
e=open(); for _,b in ipairs(buttons) do b.scripts.OnClick() end
A.SaveEditor(); assert(#p.dungeonTags.maps==8)
assert(row.dungeonBadges[8].point[4]+A.dungeonBadgeSize/2<=row:GetWidth())
e=open(); buttons[1].scripts.OnClick(); buttons[1].scripts.OnClick()
e.bodyBox:SetText('copy saves tags too'); e.bodyBox.scripts.OnKeyDown(e.bodyBox,'C'); flush()
assert(not e:IsShown() and #p.dungeonTags.maps==8 and p.note=='copy saves tags too')
local stored=p.dungeonTags
e=open(); e.bodyBox:SetText('draft survives missing data'); e.bodyBox:SetFocus()
ready=false; refresh()
assert(not e.dungeonPicker:IsShown() and e:GetHeight()==326)
assert(not badges[1]:IsShown() and row.point[3]==0)
assert(e.bodyBox:GetText()=='draft survives missing data' and e.bodyBox:HasFocus())
A.SaveEditor(); assert(p.dungeonTags==stored and p.note=='draft survives missing data')
e=open(); assert(not e.dungeonPicker:IsShown())
e.bodyBox:SetText('waiting for season data'); e.bodyBox:SetFocus()
ready=true; refresh(); assert(badges[1]:IsShown() and buttons[1].selected)
assert(e.bodyBox:GetText()=='waiting for season data' and e.bodyBox:HasFocus())
e=open(); assert(buttons[1].selected)
season=43; refresh()
assert(e.dungeonPicker:IsShown() and not buttons[1].selected and not badges[1]:IsShown())
A.SaveEditor(); assert(p.dungeonTags==stored and stored.seasonID==42)
season=42; refresh(); assert(badges[1]:IsShown())
e=open(); active=false; refresh()
assert(#A.seasonDungeons==0 and not e.dungeonPicker:IsShown() and not badges[1]:IsShown())
active=true; refresh(); assert(e.dungeonPicker:IsShown() and buttons[1].selected)
season=0; refresh(); assert(#A.seasonDungeons==0)
season=42; maps[8]=nil; refresh(); assert(#A.seasonDungeons==0)
maps[8]=105; maps[9]=999; refresh(); assert(#A.seasonDungeons==0)
maps[9]=nil; maps[8]=101; refresh(); assert(#A.seasonDungeons==0)
maps[8]=105
local info=C_ChallengeMode.GetMapUIInfo
C_ChallengeMode.GetMapUIInfo=function(id) if id~=105 then return info(id) end end
refresh(); assert(#A.seasonDungeons==0)
C_ChallengeMode.GetMapUIInfo=function(id) return 'Fallback Dungeon',id,1800,nil,8000+id end
refresh(); assert(#A.seasonDungeons==8 and A.seasonDungeons[1].texture==8101)
C_ChallengeMode.GetMapUIInfo=info
refresh()
e=open(#A.db.presets.application+1,true)
buttons[3].scripts.OnClick(); e.bodyBox:SetText('new tagged slot')
local before=#A.db.presets.application
A.SaveEditor()
local new=A.Get('application',before+1)
assert(new.note=='new tagged slot' and new.dungeonTags.maps[1]==103)
local f=A.panels.application
assert(f.scroll:GetVerticalScroll()==math.max(0,f.content:GetHeight()-f.scroll:GetHeight()))
e=open(before+1); e.delete.scripts.OnClick(); A.deleteDialog.yes.scripts.OnClick()
assert(#A.db.presets.application==before)
A.ResetPresets('application'); assert(not p.dungeonTags and p.note=='')
for _,b in ipairs(badges) do assert(not b:IsShown()) end
C_MythicPlus=nil; refresh(); assert(#A.seasonDungeons==0)
C_MythicPlus={}; refresh(); assert(#A.seasonDungeons==0)
C_MythicPlus=oldMythic; C_ChallengeMode=oldChallenge; refresh()
print('PASS: API-only active season, complete eight-map gate, async refresh, 4x2 multi-select, border overlap/spacing/layering, bottom abbreviations, draft cancellation, save/copy/reload/reset/delete, no note text pollution, missing data and season changes')

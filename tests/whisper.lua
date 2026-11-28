local previousDB=LFGPresetsByWadenownDB
LFGPresetsByWadenownDB={schemaVersion=4,presets={application={{id='application-1',note='existing note'}}}}
assert(A.Initialize())
assert(A.db.schemaVersion==5 and A.Get('application',1).note=='existing note')
assert(#A.db.presets.whisper==3 and not A.GetActiveWhisper())
A.RefreshAll()
A.Activate('whisper'); A.panel:Show(); A.OpenEditor(1)
assert(not A.editor.titleHolder:IsShown() and A.editor.bodyBox:HasFocus())
assert(A.editor.bodyBox.maxLetters==255 and A.editor.bodyBox.maxBytes==255)
A.editor.bodyBox:SetText('Hello! Ready to join.'); A.SaveEditor()
A.Store('whisper',2,'','Alternative message')
A.ToggleActiveWhisper(1)
local firstID=A.GetActiveWhisper().id
assert(A.panels.whisper.rows[1].activate.text:GetText()=='Deactivate')
A.ToggleActiveWhisper(2)
assert(A.GetActiveWhisper().id==A.Get('whisper',2).id)
assert(A.panels.whisper.rows[1].activate.text:GetText()=='Set Active')
A.ToggleActiveWhisper(2); assert(not A.GetActiveWhisper())
A.ToggleActiveWhisper(3); assert(not A.GetActiveWhisper())
A.Store('whisper',3,'',string.rep('ş',128))
A.ToggleActiveWhisper(3); assert(not A.GetActiveWhisper())
A.Store('whisper',3,'',string.rep('a',255))
A.ToggleActiveWhisper(3); assert(A.GetActiveWhisper())
A.ToggleActiveWhisper(3); A.Store('whisper',3,'',''); A.RefreshAll()
assert(not A.panels.whisper.rows[3].activate:IsEnabled())
local tipText
local oldSetText=A.GetTooltip().SetText
A.GetTooltip().SetText=function(_,value) tipText=value end
A.panels.whisper.rows[3].activate.scripts.OnEnter()
assert(tipText=='Please fill the template first.')
local status,pending='applied',nil
local infos={[101]={leaderName='First-Realm'},[202]={leaderName='Second-Realm'}}
C_LFGList.GetApplicationInfo=function(id) return id,status,pending end
C_LFGList.GetSearchResultInfo=function(id) return infos[id] end
local sent={}
C_ChatInfo={SendChatMessage=function(...) table.insert(sent,{...}) end}
local entry=CreateFrame('Button')
entry.resultID=101
entry.CancelButton=CreateFrame('Button',nil,entry)
entry.CancelButton:SetPoint('RIGHT',entry,'RIGHT',-9,-1)
entry.ExpirationTime=entry:CreateFontString()
entry.ExpirationTime:SetPoint('RIGHT',entry,'RIGHT',-35,-1)
A.UpdateWhisperEntry(entry)
local controls=A.whisperEntries[entry]
assert(controls.send:IsShown() and not controls.send:IsEnabled())
assert(entry.CancelButton.point[5]==12 and controls.send.point[5]==-14)
assert(entry.ExpirationTime.point[4]==-46)
controls.send.scripts.OnEnter()
assert(tipText=='Please activate a whisper template first.')
controls.send.scripts.OnClick(); assert(#sent==0)
A.ToggleActiveWhisper(1)
assert(controls.send:IsEnabled())
controls.send.scripts.OnClick()
assert(#sent==1 and sent[1][1]=='Hello! Ready to join.' and sent[1][2]=='WHISPER' and sent[1][4]=='First-Realm')
entry.resultID=202
controls.send.scripts.OnClick()
assert(#sent==2 and sent[2][4]=='Second-Realm')
local previousUnitFactionGroup=UnitFactionGroup
UnitFactionGroup=function() error('Faction must never be queried when sending a listing whisper') end
for _,faction in ipairs({0,1,'hidden'}) do
 infos[202].leaderFactionGroup=faction
 A.RefreshWhisperControls()
 assert(controls.send:IsEnabled() and not A.WhisperUnavailable(entry))
end
infos[202].leaderFactionGroup=nil
UnitFactionGroup=previousUnitFactionGroup
print('PASS: Send availability is independent of faction; no faction API lookup is made')
infos[202].leaderName=nil
A.RefreshWhisperControls(); assert(not controls.send:IsEnabled())
controls.send.scripts.OnClick(); assert(#sent==2)
infos[202].leaderName='hidden'
issecretvalue=function(value) return value=='hidden' end
assert(not A.SendListingWhisper(entry) and #sent==2)
issecretvalue=nil
infos[202].leaderName='Second-Realm'
status='declined'; A.UpdateWhisperEntry(entry)
assert(not controls.send:IsShown() and not controls.expand:IsShown())
assert(entry.CancelButton.point[4]==-9 and entry.CancelButton.point[5]==-1)
assert(entry.ExpirationTime.point[4]==-35)
controls.send.scripts.OnClick(); assert(#sent==2)
status='applied'; pending='cancelled'; A.UpdateWhisperEntry(entry)
assert(not controls.send:IsShown())
pending=nil; A.UpdateWhisperEntry(entry)
assert(controls.send:IsShown())
A.Store('whisper',1,'','   ')
assert(not A.GetActiveWhisper() and not controls.send:IsEnabled())
A.Store('whisper',1,'','Saved across all categories'); A.ToggleActiveWhisper(1)
for _,kind in ipairs({'dungeon','raid','application'}) do
 A.Activate(kind); assert(A.GetActiveWhisper().id==firstID)
end
assert(A.Initialize() and A.GetActiveWhisper().id==firstID)
A.DeletePreset('whisper',firstID)
assert(not A.GetActiveWhisper() and not controls.send:IsEnabled())
A.ToggleActiveWhisper(1)
local keptID=A.GetActiveWhisper().id
A.DeletePreset('whisper',A.Get('whisper',2).id)
assert(A.GetActiveWhisper().id==keptID)
A.ResetPresets('whisper'); assert(not A.GetActiveWhisper())
for i=#A.db.presets.whisper,1,-1 do A.DeletePreset('whisper',A.Get('whisper',i).id) end
A.Initialize(); assert(#A.db.presets.whisper==0)
A.Append('whisper','','Added message'); A.ToggleActiveWhisper(1)
assert(A.GetActiveWhisper().note=='Added message')
local panel=CreateFrame('Frame')
LFGListFrame.SearchPanel=panel
panel.ScrollBox={ForEachFrame=function(_,callback) callback(entry) end}
local originalHook=hooksecurefunc
local hooks=0
hooksecurefunc=function(name,fn) assert(name=='LFGListSearchEntry_Update'); hooks=hooks+1 end
LFGListSearchEntry_Update=function() end
A.InstallWhisperControls(); A.InstallWhisperControls(); assert(hooks==1)
hooksecurefunc=originalHook
A.panels.whisper:Hide()
local originalPlace=A.Place
local placeAnchor,placePosition,placeAdjacent
A.Place=function(frame,anchor,position,adjacent)
 placeAnchor,placePosition,placeAdjacent=anchor,position,adjacent
 originalPlace(frame,anchor,position,adjacent)
end
A.db.settings.whisper.position={x=.9,y=.9}
controls.expand.scripts.OnClick(); assert(A.panels.whisper:IsShown())
assert(placeAnchor==controls.expand and placePosition==nil and placeAdjacent==true)
assert(A.panels.whisper.point[2]==UIParent)
assert(controls.expand:GetWidth()==16)
assert(A.whisperAnchor==controls.expand and controls.expand.text:GetText()=='' and controls.expand.chevron:IsShown())
assert(not A.panels.whisper.close:IsShown() and A.roles[A.panels.whisper]=='menu')
assert(A.menuBackgrounds[A.panels.whisper])
A.Place=originalPlace
A.Update(); assert(A.panels.whisper:IsShown())
local originalFoci,originalAncestry=GetMouseFoci,DoesAncestryIncludeAny
local mouseFoci={}
GetMouseFoci=function() return mouseFoci end
DoesAncestryIncludeAny=function(frame,foci)
 for _,candidate in ipairs(foci) do
  while candidate do
   if candidate==frame then return true end
   candidate=candidate:GetParent()
  end
 end
 return false
end
local popup=A.panels.whisper
local function mouseDown(target)
 mouseFoci=target and {target} or {}
 A.whisperDismiss.scripts.OnEvent(A.whisperDismiss,'GLOBAL_MOUSE_DOWN','LeftButton')
end
mouseDown(popup.rows[1].activate); assert(popup:IsShown())
mouseDown(controls.expand); assert(popup:IsShown())
local anotherEntry=CreateFrame('Button')
anotherEntry.resultID=101
anotherEntry.CancelButton=CreateFrame('Button',nil,anotherEntry)
anotherEntry.CancelButton:SetPoint('RIGHT',anotherEntry,'RIGHT',-9,-1)
A.UpdateWhisperEntry(anotherEntry)
local anotherControls=A.whisperEntries[anotherEntry]
A.ToggleWhisperTemplates(anotherControls.expand)
assert(A.whisperAnchor==anotherControls.expand)
assert(controls.expand.chevron:IsShown() and controls.expand.text:GetText()=='')
A.ToggleWhisperTemplates(controls.expand)
assert(A.whisperAnchor==controls.expand)
assert(anotherControls.expand.chevron:IsShown() and anotherControls.expand.text:GetText()=='')
A.Activate('whisper'); A.OpenEditor(1)
mouseDown(A.editor.bodyBox); assert(popup:IsShown() and A.editor:IsShown())
assert(not A.dockWatching and A.editor.point[2]==UIParent)
local fixedPopupPoint,fixedEditorPoint=popup.point,A.editor.point
entry:SetPoint('TOPLEFT',UIParent,'TOPLEFT',0,-200)
entry.resultID=101; A.UpdateWhisperEntry(entry)
A.Update()
assert(popup:IsShown() and A.editor:IsShown())
assert(popup.point==fixedPopupPoint and A.editor.point==fixedEditorPoint)
assert(not A.whisperAnchor and controls.expand.chevron:IsShown())
entry.resultID=202; A.UpdateWhisperEntry(entry)
A.SetEditorAttached(false); assert(not A.dockWatching)
A.SetEditorAttached(true); assert(not A.dockWatching and A.editor.point[2]==UIParent)
A.editor.delete.scripts.OnClick()
mouseDown(A.deleteDialog.yes); assert(popup:IsShown() and A.deleteDialog:IsShown())
A.deleteDialog.no.scripts.OnClick()
mouseDown(nil); assert(not popup:IsShown() and not A.editor:IsShown() and not A.whisperAnchor)
assert(not A.whisperAnchor and controls.expand:GetWidth()==16)
controls.expand.scripts.OnClick(); assert(popup:IsShown())
entry.resultID=101; A.UpdateWhisperEntry(entry); assert(popup:IsShown() and not A.whisperAnchor)
popup:Hide()
entry.resultID=202; A.UpdateWhisperEntry(entry)
controls.expand.scripts.OnClick(); assert(popup:IsShown())
GetMouseFoci,DoesAncestryIncludeAny=originalFoci,originalAncestry
print('PASS: whisper popup opens flush beside clicked arrow, ignores saved positions, stays open for descendants/editor/confirmation, dismisses outside and stays stationary through scrolling/recycled results')
controls.expand.scripts.OnClick(); assert(not A.panels.whisper:IsShown())
assert(controls.expand.chevron:IsShown() and controls.expand.text:GetText()=='')
controls.expand.scripts.OnClick(); panel:Hide(); assert(not A.panels.whisper:IsShown())
combat=true; A.RefreshWhisperControls()
assert(not controls.send:IsShown() and not A.SendListingWhisper(entry))
combat=false; A.RefreshWhisperControls(); assert(controls.send:IsShown())
A.ToggleActiveWhisper(1)
A.SetLanguage('tr'); controls.send.scripts.OnEnter()
assert(tipText=='Lütfen önce bir whisper şablonunu aktif edin.')
A.SetLanguage('en')
A.GetTooltip().SetText=oldSetText
LFGPresetsByWadenownDB=previousDB
print('PASS: whisper schema migration, three initial shared slots, single-field editor, exclusive persistent activation, empty tooltips, live leader sends, recycled rows, status/combat hiding, deletion, zero-slot recovery, idempotent hooks and expand/close lifecycle')

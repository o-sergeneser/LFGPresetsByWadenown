A.editor:Hide()
A.Initialize()
local pressed=true
IsMouseButtonDown=function() return pressed end
for _,kind in ipairs({'application','dungeon','raid'}) do
 A.Activate(kind); A.RefreshCards()
 local f=A.panel
 local minimum=f.minimumHeight
 local width=f:GetWidth()
 local height=math.min(1000,minimum+180)
 assert(f.resizable and f.resizeGrip.mouseEnabled)
 assert(not f.resizeGrip.mark:IsShown())
 f.resizeGrip.scripts.OnEnter(); assert(f.resizeGrip.mark:IsShown())
 f.resizeGrip.scripts.OnLeave(); assert(not f.resizeGrip.mark:IsShown() and f.resizeGrip.mouseEnabled)
 assert(f.resizeBounds[1]==width and f.resizeBounds[3]==width and f.resizeBounds[2]==minimum)
 A.db.settings[kind].locked=true
 f.resizeGrip.scripts.OnMouseDown(f.resizeGrip,'LeftButton')
 assert(f.resizing and f.sizing=='BOTTOM')
 f:SetHeight(height)
 assert(f.scroll:GetHeight()==height-(kind=='whisper' and 92 or 118))
 f.resizeGrip.scripts.OnMouseUp()
 assert(not f.resizing and not f.sizing and not f.resizeGrip.scripts.OnUpdate)
 A.RefreshCards(); assert(f:GetHeight()==height)
 assert(A.db.windowHeights['panel:'..kind]==height)
 A.OpenEditor(1)
 local e=A.editor
 local base=kind=='application' or kind=='whisper'
 base=base and 326 or 399
 assert(not rawget(e,'resizeGrip') and not rawget(e,'resizable'))
 assert(e:GetHeight()==base and e.bodyHolder:GetHeight()==148)
 A.db.windowHeights['editor:'..kind]=base+120
 e:Hide(); A.OpenEditor(1)
 assert(e:GetHeight()==base and e.bodyHolder:GetHeight()==148)
 e:Hide()
 f.resizeGrip.scripts.OnMouseDown(f.resizeGrip,'LeftButton')
 pressed=false; f.resizeGrip.scripts.OnUpdate(); pressed=true
 assert(not f.resizing and not f.resizeGrip.scripts.OnUpdate)
 local point=f.resizeGrip.point
 assert(point[1]=='BOTTOMRIGHT' and point[2]==0 and point[3]==0)
 combat=true
 f.resizeGrip.scripts.OnMouseDown(f.resizeGrip,'LeftButton'); assert(not f.resizing)
 combat=false
 f.resizeGrip.scripts.OnMouseDown(f.resizeGrip,'LeftButton')
 f.resizeGrip.scripts.OnEnter(); assert(f.resizeGrip.mark:IsShown())
 f.resizeGrip.scripts.OnHide(); assert(not f.resizing and not f.resizeGrip.scripts.OnUpdate)
 assert(not f.resizeGrip.mark:IsShown())
end
local whisper=A.panels.whisper
assert(not rawget(whisper,'resizable') and not rawget(whisper,'resizeGrip'))
local savedList=A.db.presets.whisper
A.db.presets.whisper={}
A.db.windowHeights['panel:whisper']=1000
for i=1,8 do
 A.Append('whisper','','note '..i)
 A.Activate('whisper'); A.RefreshCards()
 assert(whisper:GetHeight()==(i<=5 and i*67-5+92 or 458))
 assert(whisper.scroll.ScrollBar:IsShown()==(i>5))
end
for i=8,4,-1 do
 A.DeletePreset('whisper',A.Get('whisper',i).id)
 A.RefreshCards()
 local n=i-1
 assert(whisper:GetHeight()==(n<=5 and n*67-5+92 or 458))
 assert(whisper.scroll.ScrollBar:IsShown()==(n>5))
end
A.db.presets.whisper=savedList
for f,role in pairs(A.roles) do
 if role=='window' and not f.kind then
  assert(not rawget(f,'resizable') and not rawget(f,'resizeGrip'))
 end
end
local f=A.panels.application
A.db.windowHeights[f.resizeKey]=1
A.SetWindowMinimum(f,f.minimumHeight); assert(f:GetHeight()==f.minimumHeight)
A.db.windowHeights[f.resizeKey]=99999
A.SetWindowMinimum(f,f.minimumHeight); assert(f:GetHeight()==1080)
A.Initialize(); assert(A.db.windowHeights[f.resizeKey]==99999)
print('PASS: three lists resize along full bottom border; whisper ignores saved sizes, grows through five slots, scrolls at six and shrinks after deletion; editors/options/dialogs stay fixed')

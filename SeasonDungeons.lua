local _,A=...
A.seasonDungeons={}
A.dungeonBadgeSize=32
function A.DungeonInitials(name)
    local letters={}
    for word in name:gmatch('[^%s%-%:]+') do
        local first=word:match('^([%z\1-\127\194-\244][\128-\191]*)')
        if first then letters[#letters+1]=first:upper() end
        if #letters==5 then break end
    end
    return table.concat(letters)
end
local function readSeason()
    local mythic,challenge=C_MythicPlus,C_ChallengeMode
    if not mythic or not challenge or not mythic.IsMythicPlusActive or not mythic.GetCurrentSeason or
        not challenge.GetMapTable or not challenge.GetMapUIInfo or not mythic.IsMythicPlusActive() then return end
    local season=mythic.GetCurrentSeason()
    if type(season)~='number' or season<=0 then return end
    local maps=challenge.GetMapTable()
    if type(maps)~='table' or #maps~=8 then return end
    local dungeons,seen={},{}
    for _,id in ipairs(maps) do
        if type(id)~='number' or id<=0 or seen[id] then return end
        local name,_,_,texture,background=challenge.GetMapUIInfo(id)
        if not texture or texture==0 then texture=background end
        if type(name)~='string' or not name:find('%S') or type(texture)~='number' or texture<=0 then return end
        seen[id]=true
        dungeons[#dungeons+1]={id=id,name=name,texture=texture,short=A.DungeonInitials(name)}
    end
    table.sort(dungeons,function(a,b) return a.id<b.id end)
    return season,dungeons
end
function A.GetDungeonTags(p)
    local tags=p.dungeonTags
    local result={}
    if type(tags)~='table' or tags.seasonID~=A.seasonID or type(tags.maps)~='table' then return result end
    local selected={}
    for _,id in ipairs(tags.maps) do selected[id]=true end
    for _,d in ipairs(A.seasonDungeons) do if selected[d.id] then result[#result+1]=d end end
    return result
end
local edge={bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Buttons\\WHITE8X8',edgeSize=2}
local badgeEdge={bgFile=edge.bgFile,edgeFile=edge.edgeFile,edgeSize=1}
local function paintIcon(b)
    local bright=b.selected or b.hover
    b:SetBackdropBorderColor(bright and 1 or .45,bright and .82 or .45,bright and .15 or .45,1)
    b.icon:SetVertexColor(1,1,1)
    b.highlight:SetShown(b.picker and b.hover)
    if b.picker then
        b.selectionGlow:SetShown(not not b.selected)
        b.checkBadge:SetShown(not not b.selected)
        if not b.selected then b.pulse:Stop(); b.flash:Hide() end
    end
end
local function icon(parent,size,compact)
    local b=CreateFrame(compact and 'Frame' or 'Button',nil,parent,'BackdropTemplate')
    b.picker=not compact; b.hover=false
    local inset=compact and 1 or 2
    b:SetSize(size,size); b:SetBackdrop(compact and badgeEdge or edge); b:SetBackdropColor(0,0,0,1)
    b:SetFrameLevel(parent:GetFrameLevel()+4)
    A.BlockMouseThrough(b)
    b.icon=b:CreateTexture(nil,'ARTWORK')
    b.icon:SetPoint('TOPLEFT',inset,-inset); b.icon:SetPoint('BOTTOMRIGHT',-inset,inset)
    b.icon:SetTexCoord(.08,.92,.08,.92)
    if b.picker then
        b.selectionGlow=b:CreateTexture(nil,'OVERLAY')
        b.selectionGlow:SetColorTexture(1,.72,.1,.10)
        b.selectionGlow:SetAllPoints(b.icon); b.selectionGlow:Hide()
        b.flash=b:CreateTexture(nil,'OVERLAY')
        b.flash:SetColorTexture(1,.85,.4,.4); b.flash:SetAllPoints(b.icon); b.flash:Hide()
        b.pulse=b.flash:CreateAnimationGroup()
        local fade=b.pulse:CreateAnimation('Alpha')
        fade:SetFromAlpha(1); fade:SetToAlpha(0); fade:SetDuration(.3)
        b.pulse:SetScript('OnFinished',function() b.flash:Hide() end)
        b.checkBadge=CreateFrame('Frame',nil,b,'BackdropTemplate')
        b.checkBadge:SetSize(16,16); b.checkBadge:SetPoint('TOPRIGHT',-2,-2)
        b.checkBadge:SetFrameLevel(b:GetFrameLevel()+1); b.checkBadge:EnableMouse(false)
        b.checkBadge:SetBackdrop(badgeEdge); b.checkBadge:SetBackdropColor(.015,.015,.015,.95)
        b.checkBadge:SetBackdropBorderColor(1,.82,.15,1)
        local check=b.checkBadge:CreateTexture(nil,'OVERLAY')
        check:SetTexture('Interface\\Buttons\\UI-CheckBox-Check'); check:SetAllPoints(b.checkBadge)
        check:SetVertexColor(1,.82,.15,1)
        b.checkBadge:Hide()
    end
    b.highlight=b:CreateTexture(nil,'OVERLAY')
    b.highlight:SetColorTexture(1,.82,.2,.18); b.highlight:SetAllPoints(b.icon); b.highlight:Hide()
    b.text=b:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
    local textOffset=compact and 2 or 1
    b.text:SetPoint('BOTTOMLEFT',inset+textOffset,-1); b.text:SetPoint('BOTTOMRIGHT',-inset+textOffset,-1)
    b.text:SetJustifyH('CENTER'); b.text:SetJustifyV('BOTTOM')
    b.text:SetTextColor(1,1,1,1); b.text:SetShadowColor(0,0,0,1); b.text:SetShadowOffset(0,-1)
    if compact then
        b:SetScript('OnEnter',function() A.GetTooltip():Hide() end)
        return b
    end
    b:SetScript('OnEnter',function()
        b.hover=true; paintIcon(b)
        local tip=A.GetTooltip(); tip:SetOwner(b,'ANCHOR_RIGHT')
        tip:SetText(b.dungeon.name)
        if b.picker then tip:AddLine(A.L('Select dungeons for this note. Tags stay inside the addon.'),1,1,1,true) end
        A.ShowTooltip(b.text,b)
    end)
    b:SetScript('OnLeave',function() b.hover=false; paintIcon(b); A.GetTooltip():Hide() end)
    b:SetScript('OnHide',function()
        if b.hover then A.GetTooltip():Hide() end
        b.hover=false; b.pulse:Stop(); b.flash:Hide(); b.highlight:Hide()
    end)
    return b
end
local function setDungeon(b,d,selected)
    if b.dungeon~=d then
        b.dungeon=d; b.icon:SetTexture(d.texture); b.text:SetText(d.short)
        local length=math.max(1,strlenutf8(d.short))
        local size=math.max(b.picker and 10 or 8,math.min(b.picker and 16 or 12,(b:GetWidth()-8)/(length*.6)))
        b.text:SetFont(A.fontPath,size,'THICKOUTLINE')
        b.text:SetHeight(size+4)
    end
    b.selected=selected; paintIcon(b); b:Show()
end
function A.UpdateDungeonBadges(row,tags)
    row.dungeonBadges=row.dungeonBadges or {}
    for i,d in ipairs(tags) do
        local b=row.dungeonBadges[i]
        if not b then
            b=icon(row,A.dungeonBadgeSize,true)
            b:SetPoint('CENTER',row,'TOPLEFT',12+A.dungeonBadgeSize/2+(i-1)*(A.dungeonBadgeSize+2),0)
            row.dungeonBadges[i]=b
        end
        setDungeon(b,d,true)
    end
    for i=#tags+1,#row.dungeonBadges do row.dungeonBadges[i]:Hide() end
end
function A.BuildDungeonPicker(e)
    local picker=CreateFrame('Frame',nil,e)
    picker:SetSize(e:GetWidth()-32,126); picker:SetPoint('BOTTOMLEFT',16,64)
    A.Label(picker,'Dungeon tags',11,0,'GameFontHighlightSmall')
    picker.buttons={}; e.dungeonPicker=picker
    for i=1,8 do
        local b=icon(picker,46)
        b:SetPoint('TOPLEFT',11+((i-1)%4)*60,-24-math.floor((i-1)/4)*54)
        b:SetScript('OnClick',function()
            if e.kind~='application' or not e.session or not picker:IsShown() or
                (A.deleteDialog and A.deleteDialog:IsShown()) then return end
            local id=b.dungeon.id
            e.dungeonSelection[id]=not e.dungeonSelection[id] or nil
            e.dungeonTagsDirty=true
            setDungeon(b,b.dungeon,not not e.dungeonSelection[id])
            if b.selected then b.pulse:Stop(); b.flash:Show(); b.pulse:Play() end
        end)
        picker.buttons[i]=b
    end
    picker:Hide()
end
function A.RefreshDungeonPicker()
    local e=A.editor
    if not e or not e.kind then return end
    local show=e.kind=='application' and #A.seasonDungeons==8
    e.dungeonPicker:SetShown(show)
    e:SetHeight(A.IsNoteKind(e.kind) and (show and 464 or 326) or 399)
    if not show then return end
    if e.dungeonSeasonID~=A.seasonID then
        e.dungeonSelection={}; e.dungeonSeasonID=A.seasonID; e.dungeonTagsDirty=false
        local preset=not e.isNew and A.Get(e.kind,e.index) or {}
        for _,d in ipairs(A.GetDungeonTags(preset)) do e.dungeonSelection[d.id]=true end
    end
    for i,d in ipairs(A.seasonDungeons) do setDungeon(e.dungeonPicker.buttons[i],d,not not e.dungeonSelection[d.id]) end
end
function A.PrepareDungeonEditor(p)
    local e=A.editor
    for _,b in ipairs(e.dungeonPicker.buttons) do b.pulse:Stop(); b.flash:Hide() end
    e.dungeonSelection={}; e.dungeonSeasonID=A.seasonID; e.dungeonTagsDirty=false
    for _,d in ipairs(A.GetDungeonTags(p)) do e.dungeonSelection[d.id]=true end
    A.RefreshDungeonPicker()
end
function A.SaveDungeonTags(p)
    local e=A.editor
    if not e.dungeonTagsDirty then return end
    local maps={}
    for id,selected in pairs(e.dungeonSelection) do if selected then maps[#maps+1]=id end end
    table.sort(maps)
    p.dungeonTags=#maps>0 and {seasonID=e.dungeonSeasonID,maps=maps} or nil
end
function A.RefreshSeasonDungeons()
    A.seasonID,A.seasonDungeons=readSeason()
    A.seasonDungeons=A.seasonDungeons or {}
    if not A.uiReady then return end
    local previous=A.kind
    A.Activate('application'); A.RefreshCards()
    if previous then A.Activate(previous) else A.kind=nil end
    local e=A.editor
    if e:IsShown() and e.kind=='application' then
        A.RefreshDungeonPicker()
        if A.EditorFollows(e.kind) and e.owner and e.owner:IsShown() then A.Dock(e,e.owner) end
    end
end
function A.RequestSeasonDungeons()
    A.RefreshSeasonDungeons()
    if C_MythicPlus and C_MythicPlus.RequestMapInfo then C_MythicPlus.RequestMapInfo() end
end

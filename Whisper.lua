local _,A=...
local entries=setmetatable({},{__mode='k'})
local installed=false
local function public(value) return not issecretvalue or not issecretvalue(value) end
local function releaseAnchor(button)
    if A.whisperAnchor~=button then return end
    A.whisperAnchor=nil; A.whisperResultID=nil
end
local function tooltip(button,text)
    local tip=A.GetTooltip()
    tip:SetOwner(button,'ANCHOR_RIGHT'); tip:SetText(A.L(text)); A.ShowTooltip()
end
local function applicationInfo(entry)
    local id=entry.resultID
    if not public(id) or not id or not C_LFGList or not C_LFGList.GetApplicationInfo then return end
    local _,status,pending=C_LFGList.GetApplicationInfo(id)
    if not public(status) or not public(pending) or status~='applied' or pending then return end
    local info=C_LFGList.GetSearchResultInfo(id)
    if not info or not public(info.isDelisted) or info.isDelisted then return end
    return info
end
function A.WhisperUnavailable(entry)
    if not A.GetActiveWhisper() then return 'Please activate a whisper template first.' end
    if InCombatLockdown() then return 'Whispers are unavailable during combat.' end
    local info=applicationInfo(entry)
    if not info or not public(info.leaderName) or type(info.leaderName)~='string' or info.leaderName=='' then
        return 'The group leader is not available yet.'
    end
end
function A.SendListingWhisper(entry)
    if A.WhisperUnavailable(entry) then return false end
    local preset=A.GetActiveWhisper()
    local info=applicationInfo(entry)
    local send=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if not send then return false end
    send(preset.note,'WHISPER',nil,info.leaderName)
    return true
end
local function installDismiss()
    if A.whisperDismiss then return end
    local watcher=CreateFrame('Frame')
    A.whisperDismiss=watcher
    watcher:SetScript('OnEvent',function(_,event)
        local f=A.panels.whisper
        if event~='GLOBAL_MOUSE_DOWN' or not f:IsShown() then return end
        local foci=GetMouseFoci()
        local function inside(frame)
            return frame and frame:IsShown() and DoesAncestryIncludeAny(frame,foci)
        end
        if inside(f) or inside(A.whisperAnchor) then return end
        local e=A.editor
        if e.owner==f and e:IsShown() and (inside(e) or inside(A.deleteDialog)) then return end
        f:Hide()
    end)
    A.panels.whisper:HookScript('OnHide',function()
        watcher:UnregisterEvent('GLOBAL_MOUSE_DOWN')
        A.whisperAnchor=nil; A.whisperResultID=nil; A.whisperHost=nil
    end)
end
function A.ToggleWhisperTemplates(anchor)
    if InCombatLockdown() then return end
    local f=A.panels.whisper
    if f:IsShown() and A.whisperAnchor==anchor then f:Hide(); return end
    installDismiss()
    A.whisperAnchor=anchor
    A.whisperResultID=anchor:GetParent().resultID
    A.whisperHost=_G.LFGListFrame and LFGListFrame.SearchPanel or _G.PVEFrame or anchor:GetParent()
    local previous=A.kind
    A.Activate('whisper'); A.RefreshCards()
    A.Place(f,anchor,nil,true)
    A.StackAbove(f,anchor); f:Show()
    A.whisperDismiss:RegisterEvent('GLOBAL_MOUSE_DOWN')
    if previous then A.Activate(previous) else A.kind=nil end
end
local function makeControls(entry)
    local cancel=entry.CancelButton
    local state={points={},expirationPoints={}}
    if entry.ExpirationTime then
        for i=1,entry.ExpirationTime:GetNumPoints() do state.expirationPoints[i]={entry.ExpirationTime:GetPoint(i)} end
    end
    for i=1,cancel:GetNumPoints() do state.points[i]={cancel:GetPoint(i)} end
    local send=A.Button(entry,'',26,24)
    send:SetPoint('RIGHT',entry,'RIGHT',-17,-14)
    send:SetMotionScriptsWhileDisabled(true)
    local icon=send:CreateTexture(nil,'OVERLAY')
    icon:SetTexture('Interface\\AddOns\\LFGPresetsByWadenown\\Media\\WhisperSend.tga')
    icon:SetSize(18,18); icon:SetPoint('CENTER')
    icon:SetVertexColor(.85,.94,1)
    icon:SetSnapToPixelGrid(false); icon:SetTexelSnappingBias(0)
    send:SetScript('OnClick',function() A.SendListingWhisper(entry); A.RefreshWhisperControls() end)
    send:HookScript('OnEnter',function() tooltip(send,A.WhisperUnavailable(entry) or 'Send active template to the group leader') end)
    send:HookScript('OnLeave',function() A.GetTooltip():Hide() end)
    local expand=A.Button(entry,'',16,24,true)
    expand.chevron=expand:CreateTexture(nil,'OVERLAY')
    expand.chevron:SetTexture('Interface\\AddOns\\LFGPresetsByWadenown\\Media\\WhisperChevron.tga')
    expand.chevron:SetSize(14,14); expand.chevron:SetPoint('CENTER')
    expand.chevron:SetVertexColor(1,.82,0)
    expand.chevron:SetSnapToPixelGrid(false); expand.chevron:SetTexelSnappingBias(0)
    expand:SetPoint('LEFT',send,'RIGHT',0,0)
    expand:SetScript('OnClick',function()
        A.ToggleWhisperTemplates(expand)
    end)
    expand:HookScript('OnEnter',function() tooltip(expand,'Whisper Templates') end)
    expand:HookScript('OnLeave',function() A.GetTooltip():Hide() end)
    expand:HookScript('OnHide',function()
        releaseAnchor(expand)
    end)
    state.send,state.expand=send,expand
    entries[entry]=state
    A.ApplyTheme()
    return state
end
function A.UpdateWhisperEntry(entry)
    if not A.uiReady or not entry.CancelButton then return end
    local state=entries[entry]
    local show=not InCombatLockdown() and applicationInfo(entry) and entry.CancelButton:IsShown()
    if not state and not show then return end
    state=state or makeControls(entry)
    if A.whisperAnchor==state.expand and (A.whisperResultID~=entry.resultID or not show) then releaseAnchor(state.expand) end
    state.send:SetShown(not not show); state.expand:SetShown(not not show)
    if show then
        entry.CancelButton:ClearAllPoints()
        entry.CancelButton:SetPoint('RIGHT',entry,'RIGHT',-17,12)
        if entry.ExpirationTime then
            entry.ExpirationTime:ClearAllPoints()
            entry.ExpirationTime:SetPoint('RIGHT',entry,'RIGHT',-46,-1)
        end
        state.moved=true
        local enabled=not A.WhisperUnavailable(entry)
        state.send:SetEnabled(enabled); state.send:SetAlpha(enabled and 1 or .35)
    elseif state.moved then
        entry.CancelButton:ClearAllPoints()
        for _,point in ipairs(state.points) do entry.CancelButton:SetPoint((unpack or table.unpack)(point)) end
        if entry.ExpirationTime then
            entry.ExpirationTime:ClearAllPoints()
            for _,point in ipairs(state.expirationPoints) do entry.ExpirationTime:SetPoint((unpack or table.unpack)(point)) end
        end
        state.moved=false
    end
end
function A.RefreshWhisperControls()
    for entry in pairs(entries) do A.UpdateWhisperEntry(entry) end
end
function A.InstallWhisperControls()
    if not A.uiReady or InCombatLockdown() then return end
    if not installed and type(_G.LFGListSearchEntry_Update)=='function' then
        hooksecurefunc('LFGListSearchEntry_Update',A.UpdateWhisperEntry)
        installed=true
    end
    local panel=_G.LFGListFrame and LFGListFrame.SearchPanel
    if panel and not A.whisperSearchPanel then
        A.whisperSearchPanel=panel
        panel:HookScript('OnHide',function() A.panels.whisper:Hide() end)
    end
    if panel and panel.ScrollBox and panel.ScrollBox.ForEachFrame then
        panel.ScrollBox:ForEachFrame(A.UpdateWhisperEntry)
    end
end
A.whisperEntries=entries

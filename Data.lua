local _, A = ...
A.names = { dungeon = "Dungeon Templates", raid = "Raid Templates", application = "Application Templates", whisper = "Whisper Templates" }
function A.IsNoteKind(kind) return kind == "application" or kind == "whisper" end
function A.Initialize()
    if type(LFGPresetsByWadenownDB) ~= "table" then LFGPresetsByWadenownDB = {} end
    A.db = LFGPresetsByWadenownDB
    A.db.windowHeights = A.db.windowHeights or {}
    if A.db.schemaVersion and A.db.schemaVersion > 5 then
        print(A.L("LFG Templates By Wadenown: newer saved data detected; addon disabled."))
        return false
    end
    A.db.schemaVersion = 5
    if A.db.language~='en' and A.db.language~='tr' then A.db.language='en' end
    if A.db.persistApplicationNote==nil then A.db.persistApplicationNote=true end
    A.db.nextSlotID=A.db.nextSlotID or {}
    A.db.settings = A.db.settings or {}
    A.db.appearance = A.db.appearance or { scale = 1, opacity = .98 }
    if A.db.appearance.theme~='classic' and A.db.appearance.theme~='modern' then
        A.db.appearance.theme='classic'
    end
    A.db.presets = A.db.presets or {}
    for kind in pairs(A.names) do
        A.db.settings[kind] = A.db.settings[kind] or { automatic = true, locked = false }
        if A.db.settings[kind].attached==nil then A.db.settings[kind].attached=false end
        if A.db.settings[kind].editorAttached==nil then A.db.settings[kind].editorAttached=true end
        if A.db.settings[kind].attached then A.db.settings[kind].locked=true end
        if A.db.position and not A.db.settings[kind].position then
            A.db.settings[kind].position={x=A.db.position.x,y=A.db.position.y}
        end
        local initialSlots=kind=='whisper' and 3 or 5
        local newList=A.db.presets[kind]==nil
        local list = A.db.presets[kind] or {}
        A.db.presets[kind] = list
        A.db.nextSlotID[kind]=math.max(A.db.nextSlotID[kind] or (initialSlots+1),#list+1)
        for i = 1, newList and initialSlots or 0 do
            if not list[i] then
                list[i] = { id = kind .. "-" .. i }
                if A.IsNoteKind(kind) then list[i].note = ""
                else list[i].title, list[i].description = "", "" end
            end
        end
    end
    A.GetActiveWhisper()
    A.db.position=nil
    return true
end
function A.DeletePreset(kind,id)
    local list=A.db.presets[kind]
    for i,p in ipairs(list) do
        if p.id==id then
            table.remove(list,i)
            if kind=="whisper" and A.db.activeWhisperID==id then A.db.activeWhisperID=nil end
            if A.RefreshWhisperControls then A.RefreshWhisperControls() end
            return true
        end
    end
    return false
end
function A.ResetPresets(kind)
    for i=1,#A.db.presets[kind] do
        A.Store(kind,i,"","")
        if kind=='application' then A.Get(kind,i).dungeonTags=nil end
    end
    if A.editor and A.editor.kind==kind then A.editor:Hide() end
    A.RefreshAll()
end
function A.Append(kind,title,body)
    local list=A.db.presets[kind]
    local id=A.db.nextSlotID[kind]
    A.db.nextSlotID[kind]=id+1
    list[#list+1]={id=kind..'-'..id}
    A.Store(kind,#list,title,body)
    return #list
end
function A.Get(kind, index) return A.db.presets[kind][index] end
function A.Store(kind, index, title, body)
    local p = A.Get(kind, index)
    if A.IsNoteKind(kind) then p.note = body
    else p.title, p.description = title, body end
    if kind=="whisper" then
        A.GetActiveWhisper()
        if A.RefreshWhisperControls then A.RefreshWhisperControls() end
    end
end
function A.InitialField(title, body, application)
    if application then return "body" end
    if title:find("%S") or not body:find("%S") then return "title" end
    return "body"
end

function A.GetActiveWhisper()
    for _,p in ipairs(A.db.presets.whisper or {}) do
        if p.id==A.db.activeWhisperID and type(p.note)=='string' and p.note:find('%S') and #p.note<=255 then return p end
    end
    A.db.activeWhisperID=nil
end
function A.ToggleActiveWhisper(index)
    local p=A.Get('whisper',index)
    if not p or not p.note or not p.note:find('%S') or #p.note>255 then return end
    A.db.activeWhisperID=A.db.activeWhisperID~=p.id and p.id or nil
    A.RefreshAll()
    A.RefreshWhisperControls()
end
